# Dcp-Data

Mobile registration form and server handler for a Cloudflare Worker. The public form accepts Kenyan mobile numbers and records either an ID number or a request for ID assistance. Follow up in Supabase by filtering registrations for id_status = No ID yet and follow_up_complete = false.

## Setup

1. For a fresh Supabase project only, generate a random secret with openssl rand -hex 32. Store it as REGISTER_SECRET in the Worker secret manager. Compute its SHA-256 digest without a trailing newline and replace REPLACE_WITH_SHA256_HEX in supabase/schema.sql with that hex digest before running the SQL. Keep the edited copy outside Git.
2. Set SUPABASE_KEY to the matching publishable key in the Worker environment. Set SUPABASE_URL to the project URL without a trailing slash.
3. Run bash scripts/build.sh and node scripts/validate-artifact.mjs. The Worker entry point is dist/server/index.js. Replace the placeholder in .openai/hosting.json with your Site ID when deploying on Sites. Publishing this repository elsewhere requires separate deployment configuration.

The existing database is already configured. Do not rerun the schema there. No registration data or runtime secrets are included.

## Vercel

Deploy the repository root with the Other framework preset. The build generates public/index.html from the same Worker page. The /register route uses api/register.js to forward submissions to the existing public DCP intake service. Keep that service online. No Supabase keys are needed on Vercel. For a separate installation, configure the service URL in api/register.js to point to your own Worker before collecting data.
