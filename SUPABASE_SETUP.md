# SwiftLane production backend setup

The app uses Supabase Auth, PostgreSQL, Storage, Realtime, and an Edge Function.
No secret or service-role key belongs in the Flutter client.

## 1. Create and link the project

Install the current Supabase CLI, then from this directory run:

```powershell
supabase login
supabase link --project-ref YOUR_PROJECT_REF
supabase db push
```

The migration in `supabase/migrations` creates the normalized tables, indexes,
audit/status-history triggers, private storage buckets, explicit Data API grants,
and row-level-security policies.

Run the database security and performance advisors before release:

```powershell
supabase db advisors
supabase migration list
```

## 2. Deploy protected Google routing

Enable Google Maps SDKs, Directions API, Geocoding API, and Places API. Use a
separate server-restricted key for Directions; never put that key in Flutter.

```powershell
supabase secrets set GOOGLE_MAPS_SERVER_KEY=YOUR_SERVER_RESTRICTED_KEY
supabase functions deploy google-route
```

The function requires a valid Supabase JWT and proxies route requests without
exposing the server key.

## 3. Run Flutter with public configuration

Get the Project URL and publishable key from the Supabase Connect panel.

```powershell
flutter run -d chrome `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY `
  --dart-define=USE_GOOGLE_MAPS=true
```

The publishable key is safe in a public client when RLS is enabled. Never use a
`service_role`, secret API key, database password, or Google server key here.

## 4. Platform keys

Follow `GOOGLE_MAPS_SETUP.md` for restricted Android, iOS, and web Maps SDK
keys. Add the production web origin and mobile application restrictions.

## 5. Authentication and email verification

Configure Site URL and redirect URLs in Supabase Auth. If email confirmation is
enabled, a business user verifies their email and signs in before private
documents can be uploaded. For an uninterrupted registration transaction,
configure an approved server-side onboarding flow rather than exposing admin
credentials to Flutter.

## Offline behavior

The latest 50 orders are cached locally for read access. Local status changes
are reflected optimistically, while PostgreSQL remains authoritative and
Realtime refreshes state after connectivity returns. Production payment and
wallet writes should always be server-side idempotent transactions.
