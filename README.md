# nosox-site

The marketing landing, comparison page, and full documentation site
for **NosoX** — a Mimblewimble-based, Pi-mineable cryptocurrency that
inherits the original Noso v1 ledger 1:1.

```
nosox.example.com/                 → marketing landing
nosox.example.com/compare.html     → v1 ↔ NosoX comparison + peer-network comparison
nosox.example.com/docs/            → Astro Starlight reference site
```

## Layout

```
nosox-site/
├── public/                 ← marketing static files (deploy root)
│   ├── index.html
│   ├── compare.html
│   ├── style.css
│   └── tokens.css
├── docs/                   ← Astro Starlight project
│   ├── astro.config.mjs
│   ├── package.json
│   └── src/
│       ├── assets/
│       ├── styles/sigma.css   ← SIGMA tokens applied to Starlight
│       └── content/docs/      ← all .md / .mdx pages
├── .github/workflows/
│   └── pages.yml           ← GitHub Pages auto-deploy
├── Makefile
├── build.sh                ← assembles dist/ for any static host
└── README.md (this file)
```

## Develop locally

```bash
make install     # one-time: install Astro deps
make dev         # http://localhost:4321 — Astro hot reload
make build       # produces dist/
make serve       # http://localhost:8080 — preview dist/
```

## Deploy

### GitHub Pages (auto)

Push to `main`. The workflow at `.github/workflows/pages.yml` builds
the site and publishes it to the `gh-pages` branch. In your repo
settings, set **Pages → Build and deployment → Source: GitHub Actions**.

For a custom domain (`nosox.example.com`):

1. Add a `CNAME` record at your DNS provider pointing to
   `<username>.github.io`.
2. In repo settings → Pages → Custom domain, enter `nosox.example.com`.
3. The workflow also writes the CNAME file into `dist/` so the
   redirect persists across deploys.

### Cloudflare Pages

1. Connect this repo in the Cloudflare Pages dashboard.
2. Build command: `./build.sh`
3. Build output: `dist`
4. No environment variables required.

### Vercel

```bash
vercel --prod
```

`vercel.json` is configured to run `./build.sh` and serve `dist/`.

### Netlify

`netlify.toml` is configured. Drag-and-drop `dist/` onto Netlify or
connect the repo for auto-deploys.

### Plain static host (S3, GCS, nginx)

```bash
./build.sh
aws s3 sync dist/ s3://your-bucket/ --delete
```

The bundle is fully static — no server required.

## What "rebuild" means

`./build.sh` does two things:

1. Runs `npm install && npm run build` inside `docs/` (Astro Starlight).
   The Astro output lands in `docs/dist/`.
2. Copies `public/*` into `dist/` and `docs/dist/*` into `dist/docs/`.

The resulting `dist/` is a single deployable directory.

## Identity / branding

The SIGMA design tokens (white background, navy text, violet `#635bff`
accent, IBM Plex Sans/Serif/Mono) are defined in
`public/tokens.css` and replicated for Starlight in
`docs/src/styles/sigma.css`. Update both when changing the theme.

The wordmark is **NosoX**. The glyph is **Σ** rendered as a violet
rounded square. Use them together in nav: `Σ NosoX`.

## License

MIT. Anyone can fork the site, rebrand it, and host their own
version.
