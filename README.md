# stockline

StockLine: inventory and stock movements in a single static HTML file (data lives in the browser's localStorage).

## Run locally
Open `index.html`, or serve it so cookies work:

    python -m http.server 8080

Demo accounts: `admin@demo.com / admin123`, `op@demo.com / op123`, `audit@demo.com / audit123`.

## Branch flow
- `main`: stable, deployable. Only changed through pull requests.
- `develop`: integration branch.
- `feature/*`, `fix/*`: short-lived branches that open a PR into `develop`.

## Verification (local and CI)

    node scripts/check.mjs index.html

CI (`.github/workflows/ci.yml`) runs the same check on every push and pull request to `main` and `develop`.

## Configuration
Settings live in `.env.example`. Copy it to `.env` (git-ignored). `APP_NAME` and `ENABLE_PAGES` are mirrored as GitHub repository variables. The app is static, so it needs no secrets; never put credentials in `index.html`.

## Security note
This is a demo: passwords use a non-cryptographic hash and all data is stored client-side. Do not use it for real data without a backend.