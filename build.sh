#!/usr/bin/env bash
# Assemble the deployable static site at dist/.
#
# Environment variables (all optional):
#   CUSTOM_DOMAIN    e.g. "nosox.example.com" — writes CNAME for GH Pages
#   BASE_PATH        e.g. "/nosox-site" — repo-name prefix for GitHub
#                    project pages (no custom domain). All hrefs and
#                    Astro `base` are rebased under this prefix.
#
# Layout:
#   dist/
#     index.html       ← marketing landing
#     compare.html     ← v1 → NosoX comparison
#     style.css        ← SIGMA tokens
#     tokens.css
#     _redirects       ← Cloudflare/Netlify SPA fallback
#     CNAME            ← custom domain (set CUSTOM_DOMAIN env)
#     .nojekyll        ← so GH Pages serves files starting with "_"
#     docs/            ← Astro Starlight build
#
# Drop dist/ on any static host.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
DIST="$ROOT/dist"
PUBLIC="$ROOT/public"
DOCS_SRC="$ROOT/docs"
BASE_PATH="${BASE_PATH:-}"
# Normalize: strip trailing slash, ensure leading slash if non-empty.
if [[ -n "$BASE_PATH" ]]; then
  BASE_PATH="/${BASE_PATH#/}"
  BASE_PATH="${BASE_PATH%/}"
fi

echo "==> cleaning $DIST"
rm -rf "$DIST"
mkdir -p "$DIST"

echo "==> installing Astro deps (if needed)"
if [[ ! -d "$DOCS_SRC/node_modules" ]]; then
  ( cd "$DOCS_SRC" && npm install --no-audit --no-fund )
fi

echo "==> building Astro docs (base=${BASE_PATH}/docs)"
( cd "$DOCS_SRC" && ASTRO_BASE="${BASE_PATH}/docs" npm run build > /dev/null )

echo "==> copying marketing site"
cp "$PUBLIC"/*.html "$DIST"/
cp "$PUBLIC"/*.css "$DIST"/
# Data snapshots (e.g. balances.json for the audit explorer), if present.
shopt -s nullglob
for j in "$PUBLIC"/*.json; do cp "$j" "$DIST"/; done
shopt -u nullglob

echo "==> copying docs into /docs"
cp -r "$DOCS_SRC/dist" "$DIST/docs"

# When deploying under a repo-name prefix (GitHub project pages without
# custom domain), Astro already prefixed dist/docs/* internally via
# ASTRO_BASE. We only need to rebase marketing HTML at dist root.
if [[ -n "$BASE_PATH" ]]; then
  echo "==> rebasing marketing HTML under $BASE_PATH"
  for f in "$DIST"/*.html; do
    sed -i \
      -e "s|href=\"/|href=\"${BASE_PATH}/|g" \
      -e "s|src=\"/|src=\"${BASE_PATH}/|g" \
      -e "s|action=\"/|action=\"${BASE_PATH}/|g" \
      "$f"
  done
  # Astro emits absolute /<slug> for MDX markdown links because
  # those are treated as raw URLs, not framework routes. Patch them
  # to include the deploy prefix + /docs/. The slug list mirrors
  # docs/src/content/docs/.
  echo "==> rebasing MDX hardcoded slug links in docs HTML"
  for slug in intro launch whitepaper protocol migration mining wallet exchanges security audit reproducible readiness pitch forking limits; do
    find "$DIST/docs" -name '*.html' -exec sed -i \
      -e "s|href=\"/${slug}\"|href=\"${BASE_PATH}/docs/${slug}\"|g" \
      -e "s|href=\"/${slug}/\"|href=\"${BASE_PATH}/docs/${slug}/\"|g" \
      {} +
  done
  # Also patch the "back to marketing site" link in docs that points at /
  find "$DIST/docs" -name '*.html' -exec sed -i \
    -e "s|href=\"/\"|href=\"${BASE_PATH}/\"|g" \
    {} +
fi

echo "==> writing _redirects (Cloudflare/Netlify)"
cat > "$DIST/_redirects" <<'EOF'
/docs/    /docs/index.html    200
EOF

if [[ -n "${CUSTOM_DOMAIN:-}" ]]; then
  echo "==> writing CNAME = $CUSTOM_DOMAIN"
  echo "$CUSTOM_DOMAIN" > "$DIST/CNAME"
fi

# Disable Jekyll on GitHub Pages so files starting with "_" are served.
touch "$DIST/.nojekyll"

echo ""
echo "Deployable bundle ready at: $DIST"
echo ""
echo "Pages:"
echo "  /              landing"
echo "  /compare.html  v1 → NosoX"
echo "  /docs/         Astro Starlight"
echo ""
echo "Quick local preview:"
echo "  cd $DIST && python3 -m http.server 8080"
