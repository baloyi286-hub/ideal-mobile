# Admin setup for iDeal Mobile SA

1. Create a **new Supabase project** specifically for iDeal Mobile SA. Do not use the Flutter Budget or WatchCue databases.
2. In Supabase SQL Editor run `supabase/setup.sql`.
3. Under Authentication > Users, create an admin user with an email and strong password. Copy the user's UUID.
4. In SQL Editor execute `insert into public.store_admins(user_id) values ('UUID_HERE');` replacing UUID_HERE.
5. In Vercel project settings, add build environment variables `SUPABASE_URL` and `SUPABASE_ANON_KEY` (publishable key, **never service_role**).
6. In `scripts/vercel-build.sh`, pass those values to Flutter build using `--dart-define=SUPABASE_URL="$SUPABASE_URL" --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY"`. Redeploy.
7. Visit `https://YOUR-DOMAIN/admin` and sign in. Add inventory, set prices and upload pictures. Public products are loaded from Supabase on page load or pull-to-refresh.

## Images
Use images you own or have permission to use commercially. Apple Newsroom media may have editorial-only conditions; do not automatically copy it into a commercial product catalogue without verifying usage rights. For pre-owned phones, photographs of the actual device are preferable.

## Security
The admin route alone is not security. Supabase Auth and row-level security restrict writes to users listed in `store_admins`. The public site can only read products. The public storage bucket exposes uploaded product photos, but only admins may upload or delete them.

## WhatsApp
Replace `27XXXXXXXXX` in `lib/main.dart` with the business number before launch.
