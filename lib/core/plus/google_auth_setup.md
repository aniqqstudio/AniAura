# Google Sign-In (FREE — no Play Console)

Play Console (\$25) is **not** required for Google login.
You need **Google Cloud Console** (free) + **Supabase** (you already have it).

## What to send Grok / put in the app

1. **Web client ID** (for Supabase Google provider)  
2. **Android client ID** (package `com.spyou.watch_app`, and nightly `.nightly` if needed)  
3. Optional: **iOS client ID** later  

## Steps (about 15 minutes)

### A. Google Cloud
1. Open https://console.cloud.google.com/ → create/select a project  
2. **APIs & Services → OAuth consent screen** → External → app name AniAura  
3. **Credentials → Create credentials → OAuth client ID**  
   - Type **Web application** → name `AniAura Supabase`  
   - Authorized redirect URIs: add from Supabase (Auth → Providers → Google shows the callback URL, like `https://<project>.supabase.co/auth/v1/callback`)  
   - Copy **Client ID** and **Client Secret**  
4. Create another OAuth client: type **Android**  
   - Package name: `com.spyou.watch_app`  
   - SHA-1: from your keystore (`keytool -list -v -keystore ...`)  
   - For debug/nightly, add a second Android client with package `com.spyou.watch_app.nightly` and debug SHA-1  

### B. Supabase
1. Dashboard → **Authentication → Providers → Google** → Enable  
2. Paste Web **Client ID** + **Client Secret**  
3. Save  

### C. App
Once you paste the Web client ID here, we wire `AuthCubit.loginWithGoogle()` fully.

```
GOOGLE_WEB_CLIENT_ID=....apps.googleusercontent.com
```

No \$25 Play fee for this path.
