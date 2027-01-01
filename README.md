# Mukami MCA Seat Data for Nomination

Mobile registration form and server handler for a Cloudflare Worker. The public form accepts Kenyan mobile numbers and records either an ID number or a request for ID assistance. Follow up in Supabase by filtering registrations for id_status = No ID yet and follow_up_complete = false.

## Setup

1. For a fresh Supabase project only, generate a random secret with openssl rand -hex 32. Store it as REGISTER_SECRET in the Worker secret manager. Compute its SHA-256 digest without a trailing newline and replace REPLACE_WITH_SHA256_HEX in supabase/schema.sql with that hex digest before running the SQL. Keep the edited copy outside Git.
2. Set SUPABASE_KEY to the matching publishable key in the Worker environment. Set SUPABASE_URL to the project URL without a trailing slash.
3. Run bash scripts/build.sh and node scripts/validate-artifact.mjs. The Worker entry point is dist/server/index.js. Replace the placeholder in .openai/hosting.json with your Site ID when deploying on Sites. Publishing this repository elsewhere requires separate deployment configuration.

The existing database is already configured. Do not rerun the schema there. No registration data or runtime secrets are included.

## Vercel

Deploy the repository root with the Other framework preset. The build generates public/index.html from the same Worker page. The /register route uses api/register.js to forward submissions to the existing public DCP intake service. Keep that service online. No Supabase keys are needed on Vercel. For a separate installation, configure the service URL in api/register.js to point to your own Worker before collecting data.

## Staff register

Run supabase/directory.sql once after the baseline schema. In the private Supabase Table Editor, insert a row in staff_devices with a device label and leave all other defaults. Share the generated invite_link privately with one trusted staff member. It expires unused after seven days and activates one browser for 30 days. Set revoked to true to block future requests. Use a fresh row for each device. Never commit or publish invitation links.

The /directory endpoint relies on the same Worker as /register. Each search requires a valid device cookie. Searches are submitted in the POST body and results are paginated. Existing records keep their original full name.

## Public thank-you list

Apply supabase/public_names.sql after the other schema files. Sharing is optional and off by default. Only the chosen single name appears on the public list. To remove a name, set public_consent to false and public_name to null in the same update. The thank-you dialog appears only after a successful response.

Apply supabase/community_summary.sql after public_names.sql for the public totals and opt-in list. Mobile entries accept 01, 07 and international Kenyan mobile formats.

Run node scripts/test-registration.mjs to check input validation. Review prefixes against the Communications Authority of Kenya numbering plan when allocations change. The mobile rules use the December 2026 plan. The 6–9 digit ID range is an app input check, not an official identity verification service. Existing submissions are retained.
