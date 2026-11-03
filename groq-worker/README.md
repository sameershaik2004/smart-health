# SmartHealth Groq proxy

This Cloudflare Worker keeps the Groq API key out of Android and keeps AI requests off Firebase Cloud Functions, so the Firebase Spark project can remain on Spark.

## Before deploying

1. Create a Cloudflare account and stay on the Free plan.
2. Install Node.js and Wrangler (`npm install --global wrangler`), then sign in with `npx wrangler login`.
3. From a terminal in the `groq-worker` folder, deploy the Worker code:

   ```powershell
   npx wrangler deploy
   ```

   Copy the Worker URL from the output. Until the key is added, requests safely receive a configuration error.

4. Add the Groq key as a Worker secret. Enter it only when prompted in your terminal; never add it to Flutter, this file, chat, or source control:

   ```powershell
   npx wrangler secret put GROQ_API_KEY
   ```

   `wrangler secret put` creates and deploys an updated Worker version.

5. Build the Android app with the Worker URL printed by Wrangler:

   ```powershell
   flutter build apk --dart-define=USE_LOCAL_WORKOUT_PREVIEW=false --dart-define=GROQ_WORKER_URL=https://YOUR-WORKER.YOUR-SUBDOMAIN.workers.dev
   ```

The app continues to use local plan generation by default. No key, account, billing method, or deployment is part of this source change. Groq free limits vary by account and model; hitting a limit produces a retry-later response. Cloudflare's published Workers Free quota is 100,000 requests/day, though this app should use far fewer.

## Data sent for an AI workout draft

After you agree on the screen, the Worker reads the signed-in user's own saved profile from Firestore, then sends the goal, experience level, schedule/location, selected equipment, age in years (not date of birth), and selected measurements to Groq. Name, email, photo, and health/accessibility selections are not sent. The Worker checks health/accessibility selections and blocks generation until reviewed adaptations exist. Groq says inference inputs and outputs are not retained by default, but may be temporarily logged for reliability or abuse monitoring for up to 30 days unless Zero Data Retention is enabled; review its current [data policy](https://console.groq.com/docs/your-data) before inviting other people to use this feature.

The Worker verifies Firebase ID tokens against Google's Secure Token signing keys, loads the matching user profile through Firestore security rules, and limits exercises to saved equipment. It does not save generated plans; the app displays them in the current session. Treat all generated plans as drafts, not medical advice.
