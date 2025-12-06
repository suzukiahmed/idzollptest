# 🚀 Quick Deploy Reference

## Trigger Deployment

```bash
git add .
git commit -m "PLAY CONSOLE UPDATE"
git push origin main
```

## Required GitHub Secrets

- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`

## Deployment Target

- **Platform**: Google Play Store
- **Track**: Internal Testing
- **Package**: com.idzo.idzo_lite
- **Format**: AAB (Android App Bundle)

## Status Check

- **GitHub Actions**: [View Workflows](https://github.com/mojanth/idzo_lite/actions)
- **Play Console**: [Internal Testing](https://play.google.com/console/)

## Version Info

- **Current Version**: 1.1.04+15
- **Flutter**: 3.24.3
- **Java**: 17
- **Target SDK**: 36

---

📖 **Full Setup Guide**: `.github/DEPLOY_SETUP.md`
