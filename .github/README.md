# 🤖 GitHub Actions CI/CD

This repository uses GitHub Actions for automated building, testing, and deployment to Google Play Store.

## 🔄 Workflows

### 1. Build and Validate (`build-validation.yml`)

**Triggers**: Every push and pull request

- ✅ Sets up Flutter environment
- ✅ Runs code analysis and formatting checks
- ✅ Executes tests
- ✅ Builds debug APK to verify compilation

### 2. Deploy to Play Store (`deploy-to-playstore.yml`)

**Trigger**: Commit with message `PLAY CONSOLE UPDATE`

- ✅ Builds release APK and AAB
- ✅ Signs with production keystore
- ✅ Uploads to Google Play Store Internal Testing
- ✅ Stores build artifacts

## 🚀 Quick Deployment

### Option 1: Manual Deploy Script (Recommended)

```bash
# Bump patch version and deploy
./.github/deploy.sh patch

# Bump minor version and deploy
./.github/deploy.sh minor

# Bump major version and deploy
./.github/deploy.sh major
```

### Option 2: Manual Git Commands

```bash
# Update your code
git add .
git commit -m "Your regular commit message"
git push

# Trigger deployment
git commit --allow-empty -m "PLAY CONSOLE UPDATE"
git push
```

## 📋 Prerequisites

Before deploying, ensure you have set up:

1. **GitHub Secrets** (5 required):

   - `ANDROID_KEYSTORE_BASE64`
   - `ANDROID_KEYSTORE_PASSWORD`
   - `ANDROID_KEY_PASSWORD`
   - `ANDROID_KEY_ALIAS`
   - `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`

2. **Google Play Console Setup**:
   - Service account with API access
   - App uploaded to Play Console at least once
   - Internal testing track configured

📖 **Detailed setup instructions**: `.github/DEPLOY_SETUP.md`

## 🔍 Monitoring Builds

### GitHub Actions Dashboard

- **URL**: `https://github.com/mojanth/idzo_lite/actions`
- **Validation Builds**: Run on every commit
- **Deploy Builds**: Run only with `PLAY CONSOLE UPDATE` message

### Build Status Badges

Add to your README:

```markdown
![Build Status](https://github.com/mojanth/idzo_lite/workflows/Build%20and%20Validate/badge.svg)
![Deploy Status](https://github.com/mojanth/idzo_lite/workflows/Deploy%20to%20Google%20Play%20Store%20Internal%20Testing/badge.svg)
```

## 🛠️ Troubleshooting

### Common Issues

#### Build Failures

1. **Dependencies**: Run `flutter pub get` locally
2. **Code Generation**: Run `flutter packages pub run build_runner build --delete-conflicting-outputs`
3. **Analysis**: Check `flutter analyze` output

#### Deploy Failures

1. **Wrong Commit Message**: Must be exactly `PLAY CONSOLE UPDATE`
2. **Missing Secrets**: Check all 5 secrets are configured
3. **Keystore Issues**: Verify base64 encoding is correct
4. **Play Console**: Ensure service account permissions

#### Secret Setup Issues

1. **Keystore**: Convert to base64 without line breaks
2. **Service Account**: Must be valid JSON from Google Cloud
3. **Permissions**: Service account needs Play Console access

### Debug Commands

```bash
# Test local build
flutter build appbundle --release

# Check dependencies
flutter doctor

# Analyze code
flutter analyze

# Run tests
flutter test

# Format code
dart format .
```

## 📊 Workflow Details

### Build Environment

- **OS**: Ubuntu Latest
- **Flutter**: 3.24.3 (Stable)
- **Java**: 17 (Zulu Distribution)
- **Build Tools**: Latest Android SDK

### Deploy Process

1. 🔍 Check commit message for exact match
2. 🐦 Setup Flutter and Java environments
3. 🔐 Decode keystore and create key.properties
4. 📦 Install dependencies and run code generation
5. 🔨 Build release APK and AAB
6. 🚀 Upload AAB to Play Store Internal Testing
7. 📁 Archive build artifacts for 30 days

### Security

- 🔒 All secrets encrypted in GitHub
- 🚫 No sensitive data in logs
- 🔑 Keystore created dynamically
- 🗑️ Cleanup after build

## 📱 App Details

- **Package Name**: `com.idzo.idzo_lite`
- **Current Version**: `1.1.04+15`
- **Target SDK**: `36`
- **Min SDK**: Flutter default
- **Signing**: Production keystore
- **Format**: Android App Bundle (AAB)

## 🎯 Deployment Targets

### Current Setup

- **Track**: Internal Testing
- **Rollout**: 100% immediate
- **Status**: Completed (live)
- **Priority**: 2 (recommended update)

### Future Tracks (Manual Promotion)

- Internal Testing → Alpha → Beta → Production

## 📞 Support

Need help? Check these resources:

1. 📖 **Setup Guide**: `.github/DEPLOY_SETUP.md`
2. 🚀 **Quick Reference**: `.github/QUICK_DEPLOY.md`
3. 🤖 **GitHub Actions**: Repository Actions tab
4. 🎮 **Play Console**: [console.play.google.com](https://console.play.google.com)

---

🎉 **Happy Deploying!** Your app updates will be automatically available to internal testers.
