# mailer_demo

A new Flutter project.

## Getting Started

Gmail API with OAuth2
----------------------
Steps:

1. Go to [Google Cloud Console → APIs & Services].
2. Create a new project (or select existing).
3. Enable the Gmail API for that project. 
4. Configure OAuth consent screen:
5. Use External (for testing) or Internal (G Suite accounts). 
6. Add app name, support email, developer contact info. 
7. Add the scope https://www.googleapis.com/auth/gmail.send. 
8. Add test users (your Google account) while in testing mode. 
9. Create OAuth 2.0 Client IDs:
10. For Android: supply package name and SHA-1 fingerprint. 
11. For iOS: supply bundle id and reversed client id into Info.plist (see plugin docs). 
12. For Web: configure authorized origins and redirect URIs if you use Flutter Web. 
13. Download any config (client IDs). Keep them safe.

Important: While testing you can use test users. To go public you must verify sensitive scopes (may require Google review).

-------------
Add SHA-1 & package name to Google Cloud Console
1. Open Google Cloud Console → APIs & Services → Credentials. 
2. Locate or create an OAuth 2.0 Client ID of type Android (or create a new one). 
3. Set Package name = your app applicationId (e.g. com.example.myapp) and SHA-1 = fingerprint from above. 
4. Save. (If you had an existing Android OAuth client, update it or create a new one.)

5. Tip: If you used Firebase console to set up authentication earlier, you can add the SHA-1 there too (Firebase → Project settings → Add fingerprint). Firebase will propagate OAuth client config for you.

--------------------------
Production: submit the app for Google verification (when you want public users)

If you want any Google user to be able to use the app (not just test users), you must publish and go through Google’s verification for sensitive scopes. Steps and required items:

1. Go to APIs & Services → OAuth consent screen.

2. Make sure all required fields are filled:
   - App name, support email 
   - App logo (recommended)
   - Authorized domains (domains used by privacy policy / homepage)
   - Developer contact email 
   - Privacy policy URL (required)
   - Terms of service URL (optional but recommended)

3. Under Scopes, add https://www.googleapis.com/auth/gmail.send. Provide accurate justification for why your app needs it.

4. Under Test users you can still test during verification.

5. Click Publish App / submit for verification.

6. Google will ask for verification materials:
    - Privacy policy URL on an allowed domain 
    - A screencast (video) showing the OAuth consent flow and how the app uses the Gmail data (you must show sign-in and the feature using the scope)
    - Justification text for each sensitive scope 
    - Possibly a contact email and more details

7. After submission Google reviews the app. If approved, the app can be used by the general public.

Typical review items Google looks for:
- Clear privacy policy and contact info 
- Only request scopes you actually need 
- A working demo or step-by-step screens showing why the scope is used 
- Branding & authorized domains that match the URLs you provide