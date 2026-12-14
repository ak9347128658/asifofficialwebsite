# asifkhanofficial.in — Portfolio

Static portfolio for Asif Khan (Full-Stack & Generative AI Developer). Plain HTML, CSS and JS, with [Lucide](https://lucide.dev) icons from a CDN. There is no build step.

```
index.html          page + SEO meta + JSON-LD (Person, software, app)
styles.css          design tokens, dark-first + light theme, aurora/spotlight lighting, responsive
script.js           theme toggle, mobile menu, card spotlight, YouTube grid (click-to-load)
assets/             logo (logo.svg, logo-mark.svg, favicon.svg), photo, OG image, resume PDF
assets/logos/       company logos (Kavion.ai, ideyalabs, Tenna)
assets/tech/        tech-stack logos (Devicon / Simple Icons)
resume/resume.html  resume source; print it to assets/Asif-Khan-Resume.pdf
robots.txt, sitemap.xml
KEYWORD-RESEARCH.md market + keyword research and an off-page SEO checklist
```

## Run locally
Serve the folder over HTTP; YouTube embeds won't play from `file://` (Error 153):

```
python -m http.server 8000   # then open http://localhost:8000
```

## Deploy
Upload the folder to any static host (Netlify, Vercel, Cloudflare Pages, GitHub Pages, S3 + CloudFront) and point `asifkhanofficial.in` at it.

## Update videos
Edit the `VIDEOS` object at the top of `script.js`. Each entry is `[videoId, title, optionalEpisodeLabel]`.

## Rebuild the resume PDF
```
chrome --headless=new --no-pdf-header-footer --print-to-pdf=assets/Asif-Khan-Resume.pdf resume/resume.html
```
