# 🚀 Google Play Store Auto-Deploy Setup Guide

This repository is configured with GitHub Actions to automatically deploy your Flutter app to Google Play Store's **Internal Testing** track when you commit with the message `PLAY CONSOLE UPDATE`.

## 📋 Prerequisites

Before the GitHub Action can work, you need to set up the following secrets in your GitHub repository:

## 🔐 Required GitHub Secrets

Navigate to your GitHub repository → Settings → Secrets and variables → Actions, then add these secrets:

### 1. Android Signing Secrets

| Secret Name                 | Description                  | How to Get                                            |
| --------------------------- | ---------------------------- | ----------------------------------------------------- |
| `ANDROID_KEYSTORE_BASE64`   | Base64 encoded keystore file | See [Android Keystore Setup](#android-keystore-setup) |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password            | Same password used to create keystore                 |
| `ANDROID_KEY_PASSWORD`      | Key password                 | Same password used for the key alias                  |
| `ANDROID_KEY_ALIAS`         | Key alias name               | Alias name used when creating the key                 |

### 2. Google Play Console Secret

| Secret Name                        | Description                               | How to Get                                          |
| ---------------------------------- | ----------------------------------------- | --------------------------------------------------- |
| `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` | Service account JSON for Play Console API | See [Google Play Setup](#google-play-console-setup) |

## 🔑 Android Keystore Setup

If you don't have a keystore yet, create one:

```bash
# Generate new keystore
keytool -genkey -v -keystore app-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias idzo-key

# Convert keystore to base64 for GitHub secret
base64 -i app-release-key.jks | tr -d '\n' | pbcopy
```

Then paste the copied base64 string as `ANDROID_KEYSTORE_BASE64` secret.

### If you already have a keystore:

```bash
# Convert existing keystore to base64
base64 -i android/app-release-key.jks | tr -d '\n' | pbcopy
```

## 🎮 Google Play Console Setup

### Step 1: Enable Google Play Console API

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing one
3. Enable "Google Play Android Developer API"
4. Go to "APIs & Services" → "Credentials"

### Step 2: Create Service Account

1. Click "Create Credentials" → "Service Account"
2. Name: `github-actions-deploy`
3. Description: `Service account for GitHub Actions Play Store deployment`
4. Click "Create and Continue"
5. Skip role assignment for now
6. Click "Done"

### Step 3: Generate Service Account Key

1. Click on the created service account
2. Go to "Keys" tab
3. Click "Add Key" → "Create new key"
4. Choose "JSON" format
5. Download the JSON file

### Step 4: Add Service Account to Play Console

1. Go to [Google Play Console](https://play.google.com/console/)
2. Select your app
3. Go to "Setup" → "API access"
4. Click "Link project" and select your Google Cloud project
5. Under "Service accounts", find your service account
6. Click "Grant access"
7. Set permissions:
   - **Releases**: View and edit releases, View release information
   - **App information**: View app information
   - **Financial data**: None needed
8. Click "Apply"

### Step 5: Add JSON to GitHub Secret

Copy the entire content of the downloaded JSON file and paste it as the `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` secret in GitHub.

## 🚀 How to Deploy

### Automatic Deployment

Simply commit and push with the exact message:

```bash
git add .
git commit -m "PLAY CONSOLE UPDATE"
git push origin main
```

### Manual Trigger (Alternative)

You can also manually trigger the workflow by:

1. Going to your GitHub repository
2. Click "Actions" tab
3. Select "Deploy to Google Play Store Internal Testing"
4. Click "Run workflow"
5. Ensure the commit message check passes

## 📱 Deployment Details

### What Gets Deployed

- **Target**: Google Play Store Internal Testing track
- **Format**: Android App Bundle (.aab)
- **Status**: Completed (immediately available to internal testers)
- **Update Priority**: Level 2 (recommended)
- **Rollout**: 100% of internal testers

### Build Configuration

The GitHub Action will:

1. ✅ Set up Flutter (v3.24.3)
2. ✅ Set up Java 17
3. ✅ Install dependencies
4. ✅ Run build_runner (for code generation)
5. ✅ Build release APK and AAB
6. ✅ Sign with your keystore
7. ✅ Upload to Play Store Internal Testing
8. ✅ Store build artifacts for 30 days

## 🔍 Monitoring Deployments

### GitHub Actions

Check deployment status at: `https://github.com/YOUR_USERNAME/idzo_lite/actions`

### Play Console

1. Go to [Google Play Console](https://play.google.com/console/)
2. Select your app
3. Go to "Release" → "Testing" → "Internal testing"
4. Your new release should appear there

## 🐛 Troubleshooting

### Common Issues

#### 1. "Keystore not found" error

- **Solution**: Ensure `ANDROID_KEYSTORE_BASE64` secret is correctly set
- **Check**: The base64 string should not have line breaks

#### 2. "Service account authentication failed"

- **Solution**: Verify `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` is valid JSON
- **Check**: Service account has proper permissions in Play Console

#### 3. "Package name mismatch"

- **Solution**: Ensure the `packageName` in workflow matches your app's package name
- **Current**: `com.idzo.idzo_lite`

#### 4. Build failures

- **Solution**: Check if all dependencies are compatible
- **Action**: Run `flutter doctor` and `flutter pub get` locally first

### Debug Steps

1. **Check commit message**: Must be exactly `PLAY CONSOLE UPDATE`
2. **Verify secrets**: All 5 secrets must be set in GitHub
3. **Check workflow logs**: Go to Actions tab for detailed error messages
4. **Test locally**: Try building AAB locally first:
   ```bash
   flutter build appbundle --release
   ```

## 📋 Checklist Before First Deploy

- [ ] Android keystore created and working
- [ ] All 5 GitHub secrets configured
- [ ] Google Play Console API enabled
- [ ] Service account created and configured
- [ ] Service account added to Play Console with proper permissions
- [ ] App already exists in Play Console (uploaded at least once manually)
- [ ] Internal testing track is set up

## 🔒 Security Notes

- Never commit keystore files or passwords to Git
- Use GitHub secrets for all sensitive data
- Service account JSON should never be shared
- Regularly rotate service account keys
- Monitor GitHub Actions logs for any exposed data

## 📞 Support

If you encounter issues:

1. Check the [GitHub Actions logs](https://github.com/mojanth/idzo_lite/actions)
2. Verify all secrets are correctly set
3. Ensure your Google Play Console permissions are correct
4. Test the build process locally first

## 🎯 Quick Commands

```bash
# Trigger deployment
git commit -m "PLAY CONSOLE UPDATE" && git push

# Check workflow status
gh run list --workflow=deploy-to-playstore.yml

# View latest workflow run
gh run view --web
```

---

🎉 **Happy Deploying!** Your app will automatically be available in Google Play Store Internal Testing after a successful deployment.
