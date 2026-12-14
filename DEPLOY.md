# Deploy asifkhanofficial.in to AWS

**Setup:** S3 (private bucket) → CloudFront (HTTPS CDN) → free ACM SSL certificate.
The one script `scripts/deploy-site.sh` does everything, and it is safe to run again on every deploy.
The only manual step is adding DNS records in **GoDaddy**, where the domain's DNS is hosted.

| What | Value |
|---|---|
| Live URL | `https://www.asifkhanofficial.in` |
| Bare domain | `asifkhanofficial.in` forwards to `www` (GoDaddy forwarding) |
| Bucket region | Asia Pacific (Sydney) `ap-southeast-2` |
| Certificate region | `us-east-1`, which CloudFront requires (the script handles this) |

> **Why `www`?** GoDaddy can't point the bare domain at CloudFront, because it has no ALIAS/ANAME record type.
> So the site lives on `www`, and GoDaddy forwards `asifkhanofficial.in` there. This is the same setup as
> `befocus.asifkhanofficial.in`, which already uses a CNAME to CloudFront.

---

## 1. Pack the site (every deploy)

PowerShell, in the project folder (`asifofficialwebsite`):

```powershell
tar -czf "$HOME\Downloads\asif-site.tar.gz" index.html styles.css script.js robots.txt sitemap.xml assets scripts
```

The archive has no secrets. It contains only the public site and the deploy script.

## 2. Deploy in CloudShell

1. AWS console → region **Asia Pacific (Sydney) ap-southeast-2** → **CloudShell** `>_`.
2. **Actions → Upload file** → `Downloads\asif-site.tar.gz`.
3. Paste:

```bash
rm -rf ~/asif-site && mkdir ~/asif-site \
&& tar -xzf ~/asif-site.tar.gz -C ~/asif-site && rm ~/asif-site.tar.gz \
&& bash ~/asif-site/scripts/deploy-site.sh
```

The script runs six steps:

| Step | First run | Later runs |
|---|---|---|
| 1. S3 bucket | creates a private bucket `asifkhanofficial-in-site-<account-id>` | reuses it |
| 2. SSL certificate | requests one for `asifkhanofficial.in` + `www`, **prints the GoDaddy records**, and waits | already issued, so it skips |
| 3. Origin access | lets CloudFront (and only CloudFront) read the bucket | reuses it |
| 4. CloudFront | HTTPS, HTTP/2 and HTTP/3, gzip/brotli, security headers | reuses it |
| 5. Upload | syncs the files (HTML `no-cache`, assets cached for 1 day) and deletes removed files | same |
| 6. Cache clear | invalidates `/*` so changes show within a minute or two | same |

## 3. DNS records in GoDaddy (first deploy only)

GoDaddy → **My Products → asifkhanofficial.in → DNS → Add New Record**.

**a) Certificate validation.** The script prints two CNAME records like these. Use the exact values it shows:

| Type | Name | Value |
|---|---|---|
| CNAME | `_3f2a…` | `_9c1d….acm-validations.aws` |
| CNAME | `_7b4e….www` | `_1a2b….acm-validations.aws` |

Add them, then wait. The script continues once the certificate is **ISSUED**, usually 5–30 minutes.
If CloudShell times out, run the step 2 paste again and it picks up where it left off.
**Keep these records** so the certificate auto-renews every year.

**b) Point `www` at CloudFront.** The script prints the `dxxxx.cloudfront.net` value at the end:

| Type | Name | Value |
|---|---|---|
| CNAME | `www` | `dxxxxxxxxxxxx.cloudfront.net` |

If a `www` record already exists (GoDaddy often adds `www → @`), **edit** it rather than adding a second one.

**c) Forward the bare domain.** GoDaddy → **Domain → Forwarding → Add forwarding**:

- Forward to: `https://www.asifkhanofficial.in`
- Redirect type: **Permanent (301)**
- Settings: **Forward only**

This replaces the current GoDaddy parking/forwarding `A` records (`3.33.130.190`, `15.197.148.33`).
GoDaddy manages those automatically when you turn forwarding on.

Done. Open **https://www.asifkhanofficial.in**. DNS changes usually show up within minutes and can take up to a few hours.
`befocus.` and `mytownkart.` are separate records and are not affected.

---

## Updating the site later

Edit the files, then repeat **step 1** and **step 2**. That's it: no DNS changes and no new certificate.

## Useful checks (CloudShell)

```bash
# certificate status
aws acm list-certificates --region us-east-1 --query "CertificateSummaryList[].[DomainName,Status]" --output table
# distribution status (Deployed = live)
aws cloudfront list-distributions --query "DistributionList.Items[].[Id,DomainName,Status,Aliases.Items[0]]" --output table
```

## Troubleshooting

| Symptom | Fix |
|---|---|
| Script stops at "Waiting for the certificate" for a long time | Check the two `_…` CNAMEs in GoDaddy. The **Name** must be only the host part (`_abc…` or `_abc….www`), without `.asifkhanofficial.in`. |
| `CNAMEAlreadyExists` when creating CloudFront | Another CloudFront distribution already uses `www.asifkhanofficial.in` or `asifkhanofficial.in`. Remove that alias there, then rerun. |
| Old content still showing | Wait 1–2 minutes for the invalidation, or hard-refresh (`Ctrl+F5`). |
| YouTube videos show "Error 153" | This only happens when opening the file locally. It is fine on the live HTTPS site. |

## Cost

For a personal site this is roughly free to a few cents a month: S3 storage is tiny, the ACM certificate is free,
and CloudFront's always-free tier includes 1 TB of transfer and 10M requests per month.
