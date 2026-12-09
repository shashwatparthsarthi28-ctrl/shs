# QuoTrade

Flutter Android app with a sci-fi HUD look: animated space backdrop, neon login terminal, then a connection screen with a radar scan, a random demo API key and a "Disconnected" status.

## Get the APK from GitHub

1. Create a new GitHub repository and upload everything in this folder (keep the `.github` folder).
2. Push to the `main` branch. The workflow "Build QuoTrade APK" starts by itself.
3. Open the repo -> Actions -> latest run -> Artifacts -> download `QuoTrade-APK`.
4. Unzip it and install `app-release.apk` on your phone.

You can also start a build manually: Actions -> Build QuoTrade APK -> Run workflow.

## Flow

- Login screen: starfield + synthwave grid, hologram candlestick chart, scrolling ticker, glitch logo, Operator ID + Access Code (validated), staged authenticate animation.
- After login: red radar scan, DISCONNECTED status, decrypting sandbox API key (copy button), disclaimer, and a simulated retry log.

Sandbox build: credentials are never sent anywhere and the app has no network code.
