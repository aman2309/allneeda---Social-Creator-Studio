# Android App Links - Digital Asset Links

This folder contains the association files for Android App Links and iOS
Universal Links.

## Deployment

Host `assetlinks.json` at:

- **api-dev.allneeda.com**: `https://api-dev.allneeda.com/.well-known/assetlinks.json`
- **api-dev.allneeda.com**: `https://api-dev.allneeda.com/.well-known/apple-app-site-association`

Both files must be served with:
- `Content-Type: application/json`
- HTTPS (no redirects)

## Production: Add release keystore fingerprint

The current `sha256_cert_fingerprints` includes the **debug** keystore only. For production:

1. Get your release keystore SHA-256:
   ```bash
   keytool -list -v -keystore your-release.keystore -alias your-alias
   ```

2. If using **Google Play App Signing**, get the fingerprint from Play Console:
   - Release → Setup → App integrity → App signing key certificate

3. Add the release fingerprint to the `sha256_cert_fingerprints` array in `assetlinks.json`:
   ```json
   "sha256_cert_fingerprints": [
     "B2:E1:48:89:96:08:8F:5E:80:15:F1:E3:37:E1:95:95:11:14:26:DD:2F:E3:54:CE:98:CB:56:F4:E5:35:AE:30",
     "YOUR_RELEASE_FINGERPRINT_HERE"
   ]
   ```

## Verify

After deployment, verify the file is accessible:
- https://api-dev.allneeda.com/.well-known/assetlinks.json

Then test verification on device:
```bash
adb shell pm set-app-links --package com.amani.group 0 all
adb shell pm verify-app-links --re-verify com.amani.group
adb shell pm get-app-links com.amani.group
```
