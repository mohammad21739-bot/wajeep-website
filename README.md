# Wajeep Website

Static website for Cloudflare Pages.

## Deploy to Cloudflare Pages

Use Direct Upload and upload the contents of this folder:

- `index.html`
- `styles.css`
- `assets/`
- `download/`
- `terms/`
- `privacy/`
- `contact/`
- `invite/`
- `track/`
- `_redirects`

Recommended custom domains:

- `wajeep.com`
- `www.wajeep.com`

## Public Tracking

Before using public tracking links, run this file in Supabase SQL Editor:

`supabase/public-tracking-policy.sql`

Supported tracking URL formats:

- `https://wajeep.com/track/?id=<tracking_uuid>`
- `https://wajeep.com/track/<tracking_uuid>`
