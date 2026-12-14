#!/usr/bin/env bash
# =============================================================================
# Deploy asifkhanofficial.in (static portfolio) to AWS: S3 + CloudFront + ACM
#
# Run in AWS CloudShell from the unpacked folder:
#   bash ~/asif-site/scripts/deploy-site.sh
#
# Safe to run again: it finds what already exists and only creates what is
# missing. Later runs just upload the changed files and clear the CDN cache.
#
# Override any default with an env var, e.g.  REGION=ap-south-1 bash deploy-site.sh
# =============================================================================
set -euo pipefail

DOMAIN="${DOMAIN:-asifkhanofficial.in}"
WWW="www.${DOMAIN}"
REGION="${REGION:-ap-southeast-2}"            # where the S3 bucket lives
CERT_REGION="us-east-1"                        # CloudFront needs its certificate here
PROJECT_TAG="asifkhanofficial-site"
SITE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
BUCKET="${BUCKET:-asifkhanofficial-in-site-${ACCOUNT_ID}}"
OAC_NAME="${BUCKET}-oac"

# Managed CloudFront policies (AWS-provided, same IDs in every account)
CACHE_POLICY_OPTIMIZED="658327ea-f89d-4fab-a63d-7e88639e58f6"     # Managed-CachingOptimized
HEADERS_POLICY_SECURITY="67f7725c-6f97-4210-82d7-5512b31e9d03"    # Managed-SecurityHeadersPolicy

bold() { printf '\n\033[1m%s\033[0m\n' "$*"; }
info() { printf '  • %s\n' "$*"; }

bold "Deploying ${DOMAIN} from ${SITE_DIR}"
info "Account ${ACCOUNT_ID} · bucket ${BUCKET} (${REGION})"

# -----------------------------------------------------------------------------
# 1. S3 bucket (private; only CloudFront can read it)
# -----------------------------------------------------------------------------
bold "1/6  S3 bucket"
if aws s3api head-bucket --bucket "$BUCKET" 2>/dev/null; then
  info "exists"
else
  if [ "$REGION" = "us-east-1" ]; then
    aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" >/dev/null
  else
    aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" \
      --create-bucket-configuration "LocationConstraint=${REGION}" >/dev/null
  fi
  aws s3api put-public-access-block --bucket "$BUCKET" --public-access-block-configuration \
    BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
  aws s3api put-bucket-tagging --bucket "$BUCKET" --tagging "TagSet=[{Key=Project,Value=${PROJECT_TAG}}]"
  info "created (public access blocked)"
fi

# -----------------------------------------------------------------------------
# 2. TLS certificate (ACM, us-east-1) for the domain + www
# -----------------------------------------------------------------------------
bold "2/6  SSL certificate"
CERT_ARN="$(aws acm list-certificates --region "$CERT_REGION" \
  --certificate-statuses ISSUED PENDING_VALIDATION \
  --query "CertificateSummaryList[?DomainName=='${DOMAIN}'].CertificateArn | [0]" --output text)"

if [ -z "$CERT_ARN" ] || [ "$CERT_ARN" = "None" ]; then
  CERT_ARN="$(aws acm request-certificate --region "$CERT_REGION" \
    --domain-name "$DOMAIN" --subject-alternative-names "$WWW" \
    --validation-method DNS --idempotency-token asifsite \
    --tags "Key=Project,Value=${PROJECT_TAG}" \
    --query CertificateArn --output text)"
  info "requested ${CERT_ARN}"
  sleep 10   # ACM needs a moment to generate the validation records
else
  info "found ${CERT_ARN}"
fi

CERT_STATUS="$(aws acm describe-certificate --region "$CERT_REGION" --certificate-arn "$CERT_ARN" \
  --query Certificate.Status --output text)"

if [ "$CERT_STATUS" != "ISSUED" ]; then
  # wait until both validation records are available
  for _ in $(seq 1 12); do
    n="$(aws acm describe-certificate --region "$CERT_REGION" --certificate-arn "$CERT_ARN" \
      --query "length(Certificate.DomainValidationOptions[?ResourceRecord])" --output text)"
    [ "$n" -ge 1 ] && break; sleep 5
  done

  bold "ACTION NEEDED: add these CNAME records in GoDaddy (DNS → Add New Record → CNAME)"
  printf '  %-8s %-48s %s\n' "Type" "Name (Host)" "Value (Points to)"
  aws acm describe-certificate --region "$CERT_REGION" --certificate-arn "$CERT_ARN" \
    --query "Certificate.DomainValidationOptions[].ResourceRecord.[Name,Value]" --output text |
    sort -u | while read -r name value; do
      host="${name%.}"; host="${host%.${DOMAIN}}"         # GoDaddy wants the host part only
      printf '  %-8s %-48s %s\n' "CNAME" "$host" "${value%.}"
    done
  echo
  info "Waiting for the certificate to be issued (usually 5–30 min after you add the records)."
  info "You can press Ctrl+C now and simply run this script again later."
  aws acm wait certificate-validated --region "$CERT_REGION" --certificate-arn "$CERT_ARN"
fi
info "certificate ISSUED"

# -----------------------------------------------------------------------------
# 3. Origin Access Control (lets CloudFront read the private bucket)
# -----------------------------------------------------------------------------
bold "3/6  CloudFront origin access"
OAC_ID="$(aws cloudfront list-origin-access-controls \
  --query "OriginAccessControlList.Items[?Name=='${OAC_NAME}'].Id | [0]" --output text)"
if [ -z "$OAC_ID" ] || [ "$OAC_ID" = "None" ]; then
  OAC_ID="$(aws cloudfront create-origin-access-control --origin-access-control-config \
    "Name=${OAC_NAME},SigningProtocol=sigv4,SigningBehavior=always,OriginAccessControlOriginType=s3" \
    --query OriginAccessControl.Id --output text)"
  info "created ${OAC_ID}"
else
  info "found ${OAC_ID}"
fi

# -----------------------------------------------------------------------------
# 4. CloudFront distribution (HTTPS, both hostnames, security headers)
# -----------------------------------------------------------------------------
bold "4/6  CloudFront distribution"
DIST_ID="$(aws cloudfront list-distributions \
  --query "DistributionList.Items[?Aliases.Items && contains(Aliases.Items, '${WWW}')].Id | [0]" --output text)"

if [ -z "$DIST_ID" ] || [ "$DIST_ID" = "None" ]; then
  CFG="$(mktemp)"
  cat > "$CFG" <<JSON
{
  "CallerReference": "${PROJECT_TAG}-$(date +%s)",
  "Comment": "${DOMAIN} portfolio",
  "Enabled": true,
  "Aliases": { "Quantity": 2, "Items": ["${DOMAIN}", "${WWW}"] },
  "DefaultRootObject": "index.html",
  "HttpVersion": "http2and3",
  "IsIPV6Enabled": true,
  "PriceClass": "PriceClass_All",
  "Origins": { "Quantity": 1, "Items": [{
    "Id": "s3-site",
    "DomainName": "${BUCKET}.s3.${REGION}.amazonaws.com",
    "OriginAccessControlId": "${OAC_ID}",
    "S3OriginConfig": { "OriginAccessIdentity": "" }
  }]},
  "DefaultCacheBehavior": {
    "TargetOriginId": "s3-site",
    "ViewerProtocolPolicy": "redirect-to-https",
    "Compress": true,
    "CachePolicyId": "${CACHE_POLICY_OPTIMIZED}",
    "ResponseHeadersPolicyId": "${HEADERS_POLICY_SECURITY}",
    "AllowedMethods": { "Quantity": 2, "Items": ["GET", "HEAD"],
      "CachedMethods": { "Quantity": 2, "Items": ["GET", "HEAD"] } }
  },
  "CustomErrorResponses": { "Quantity": 2, "Items": [
    { "ErrorCode": 403, "ResponsePagePath": "/index.html", "ResponseCode": "200", "ErrorCachingMinTTL": 60 },
    { "ErrorCode": 404, "ResponsePagePath": "/index.html", "ResponseCode": "200", "ErrorCachingMinTTL": 60 }
  ]},
  "ViewerCertificate": {
    "ACMCertificateArn": "${CERT_ARN}",
    "SSLSupportMethod": "sni-only",
    "MinimumProtocolVersion": "TLSv1.2_2021"
  }
}
JSON
  DIST_ID="$(aws cloudfront create-distribution --distribution-config "file://${CFG}" \
    --query Distribution.Id --output text)"
  rm -f "$CFG"
  info "created ${DIST_ID} (takes ~5 min to roll out worldwide)"
else
  info "found ${DIST_ID}"
fi
DIST_DOMAIN="$(aws cloudfront get-distribution --id "$DIST_ID" --query Distribution.DomainName --output text)"
DIST_ARN="arn:aws:cloudfront::${ACCOUNT_ID}:distribution/${DIST_ID}"

# Bucket policy: only this distribution may read objects
POLICY="$(mktemp)"
cat > "$POLICY" <<JSON
{
  "Version": "2012-10-17",
  "Statement": [{
    "Sid": "AllowCloudFrontRead",
    "Effect": "Allow",
    "Principal": { "Service": "cloudfront.amazonaws.com" },
    "Action": "s3:GetObject",
    "Resource": "arn:aws:s3:::${BUCKET}/*",
    "Condition": { "StringEquals": { "AWS:SourceArn": "${DIST_ARN}" } }
  }]
}
JSON
aws s3api put-bucket-policy --bucket "$BUCKET" --policy "file://${POLICY}"
rm -f "$POLICY"

# -----------------------------------------------------------------------------
# 5. Upload the site
# -----------------------------------------------------------------------------
bold "5/6  Uploading files"
STAGE="$(mktemp -d)"
cp -r "$SITE_DIR"/. "$STAGE"/
# never publish tooling, sources or docs
rm -rf "$STAGE/scripts" "$STAGE/resume" "$STAGE/.git" "$STAGE"/*.md "$STAGE/.gitattributes"

# assets: cache 1 day in browsers (CloudFront is cleared on every deploy)
aws s3 sync "$STAGE" "s3://${BUCKET}" --delete --only-show-errors \
  --exclude "*.html" --cache-control "public, max-age=86400"
# html: always revalidate so new deploys show immediately
aws s3 sync "$STAGE" "s3://${BUCKET}" --only-show-errors \
  --exclude "*" --include "*.html" --cache-control "no-cache" --content-type "text/html; charset=utf-8"
rm -rf "$STAGE"
info "uploaded to s3://${BUCKET}"

# -----------------------------------------------------------------------------
# 6. Clear the CDN cache
# -----------------------------------------------------------------------------
bold "6/6  Clearing CloudFront cache"
INV_ID="$(aws cloudfront create-invalidation --distribution-id "$DIST_ID" --paths "/*" \
  --query Invalidation.Id --output text)"
info "invalidation ${INV_ID} started"

# -----------------------------------------------------------------------------
bold "Done ✓"
cat <<TXT

  CloudFront URL (works right away, before DNS): https://${DIST_DOMAIN}

  If not already done, add these in GoDaddy → DNS for ${DOMAIN}:

    Type    Name   Value
    CNAME   www    ${DIST_DOMAIN}

  And make the bare domain go to www:
    GoDaddy → Domain → Forwarding → Add forwarding
      forward to:  https://${WWW}
      type:        Permanent (301)   ·   Forward only

  Then open: https://${WWW}

TXT
