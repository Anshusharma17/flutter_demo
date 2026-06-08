# Deep-link domain association files (Task 5)

Universal Links (iOS) and App Links (Android) require **server-hosted** files at
your domain — they cannot live in the app bundle. Host the contents of the
`.well-known/` folder here at the root of your HTTPS domain:

```
https://pulsetrack.app/.well-known/apple-app-site-association   (no extension, Content-Type: application/json)
https://pulsetrack.app/.well-known/assetlinks.json
```

Before deploying, replace the placeholders:

| Placeholder | Where | Replace with |
|---|---|---|
| `TEAMID123` | apple-app-site-association | Your Apple Developer **Team ID** |
| `com.pulsetrack.pulsetrack` | both files | Your real bundle id / `applicationId` |
| `AA:BB:...:99` | assetlinks.json | Output of `keytool -list -v -keystore <release.jks> -alias <alias>` (SHA-256) |

The custom scheme `pulsetrack://habit/:id` works without these files; they are
only needed for the `https://` Universal/App Link variants.

Verify after hosting:

* iOS: `https://app-site-association.cdn-apple.com/a/v1/pulsetrack.app`
* Android: `https://digitalassetlinks.googleapis.com/v1/statements:list?source.web.site=https://pulsetrack.app&relation=delegate_permission/common.handle_all_urls`
