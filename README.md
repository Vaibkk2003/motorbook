# Motorbook

A responsive family vehicle organizer. Vehicle details and service logs are stored in a shared Supabase database; uploaded insurance and service documents use a private Supabase Storage bucket. All family members use one email/password account.

## One-time setup

1. Create a Supabase project.
2. In **Authentication → Users**, create the family email/password account. Do not enable public sign-ups.
3. Copy the new user UUID from the Users page. In the Supabase SQL Editor, run `supabase-setup.sql` after replacing `AUTH_USER_UUID` in its final insert statement with that UUID. If you already ran the script, run the insert statement separately.
4. In Supabase **Project Settings → API**, copy the Project URL and the publishable key (or legacy anon key). Put them in `config.js`. Do not use a `service_role` or secret key in this website.
5. Push this folder to a GitHub repository on the `main` branch. In the repository settings, enable **Pages → Build and deployment → GitHub Actions**. The included workflow publishes the site after each push.
6. Open the GitHub Pages URL, sign in with the family account, and add the first vehicle.

The shared state row is restricted by RLS to the account UUID inserted into `family_access`; the documents bucket is private and uses the same access check. The site code and `config.js` are public through Pages, so only put the public publishable/anon key there. Never commit a secret or service-role key.

## Family use

Use the same account email and password on each phone or computer. Changes sync through Supabase Realtime and are saved in the hosted database. Uploaded files are stored in Supabase Storage, so they are available from the other devices after sign-in. Keep exported backups as an extra copy.

## If data is already in the browser version

On the original device, export a Motorbook backup. After the cloud login is configured, restore that backup while signed in to upload its records and documents to the family workspace.
