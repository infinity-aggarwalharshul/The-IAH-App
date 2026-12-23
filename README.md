# The IAH

The IAH is a static, single-page preview app. The quiz, arcade game, currency converter, blog cards, and local demo tools run in the browser. Account registration, cloud database access, and private file storage require a separately configured Supabase project.

## Run locally

Open `index.html` from a local HTTP server or host it on GitHub Pages. Cloud authentication requires HTTPS (localhost is also supported by Supabase for local development).

## Configure accounts, database, and file storage

1. Create a Supabase project and review its authentication, backup, region, and retention settings.
2. In the Supabase SQL Editor, run [`supabase\schema.sql`](supabase/schema.sql) once. It creates the profile and file-metadata tables, row-level security policies, and a private `user-vault` bucket with a 10 MB per-file limit.
3. In `index.html`, replace the empty values in `window.IAH_CONFIG` with the project URL and the project's **publishable/anon key**. These values are public in a browser app. Never put a `service_role` key, database password, or other privileged secret in this repository or frontend.
4. In Supabase Auth settings, configure the production site URL and allowed redirect URLs, enable email confirmation as appropriate, and set password/security policies.
5. Serve the updated page over HTTPS. Register with an email and a password of at least 12 characters. Authenticated users can upload, download, and delete their own vault files.

The SQL policies restrict each account to its own profile, file metadata, and storage folder. The app does not store passwords itself. The Supabase client keeps the sign-in session in browser `sessionStorage` (not an encrypted vault). Supabase provides TLS for network connections and provider-managed encryption at rest; this is **not** end-to-end encryption, and the browser app does not independently encrypt file contents. Verify the provider's current security documentation and your project's plan/configuration before storing real data.

## Preview-only features and limitations

- The AI chat, novelty/impact scores, problem solver, audit button, payment controls, payroll, social buttons, contact form, and security-check button are demonstrations, not connected services. They do not call an AI model, search patents, process payments, send contact messages, or perform threat scans.
- Quiz scores, game best scores, and demo Pro-preview state are stored in the current browser only. The leaderboard is not global.
- The displayed FX rates for CHC, BTC, and ETH are example values, not live market quotes. The public FX endpoint is used only for the listed fiat currencies.
- The page uses Tailwind's browser CDN for its preview styling. Compile and self-host CSS and add production security headers before production deployment.
- No production compliance assessment or certification is claimed.

Do not enter identity numbers, bank details, payment credentials, or other sensitive personal data. Before production use, add a real payment provider, AI/API backend, contact delivery, monitoring, privacy/retention workflows, and an independent security review.
