# VoiceSpend - Deployment Guide

Complete guide for building, testing, and deploying VoiceSpend to production.

## Pre-Release Checklist

- [ ] All dependencies updated to latest stable versions
- [ ] Code analysis passes: `flutter analyze`
- [ ] All tests pass: `flutter test`
- [ ] No deprecation warnings
- [ ] Version number updated in `pubspec.yaml`
- [ ] CHANGELOG.md updated
- [ ] README.md reviewed and current
- [ ] Android manifest configured correctly
- [ ] Signing key created and secured
- [ ] Privacy policy ready
- [ ] Terms of service ready

## Build Process

### Step 1: Clean Build

```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter gen-l10n
```

### Step 2: Test Build

```bash
flutter test
```

### Step 3: Build APK

**Debug APK:**
```bash
flutter build apk --debug
```

**Release APK:**
```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### Step 4: Build App Bundle

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

## Testing

### Manual Testing Checklist

**Voice Input:**
- [ ] Microphone permission requests
- [ ] Real-time transcription works
- [ ] Parsing extracts correct amounts
- [ ] Category detection works
- [ ] Date parsing handles all formats
- [ ] Merchant extraction works
- [ ] Edit dialog saves changes
- [ ] Save persists to database

**Dashboard:**
- [ ] Summary cards display correct totals
- [ ] Category pie chart renders
- [ ] Recent transactions show latest expenses
- [ ] FAB navigates to voice input
- [ ] Bottom navigation works
- [ ] Data persists after app restart

**Expenses:**
- [ ] Expense list shows all expenses
- [ ] Search functionality works
- [ ] Sorting works
- [ ] Delete removes expense
- [ ] Edit updates expense

**Settings:**
- [ ] Theme switching works
- [ ] Language switching works
- [ ] Currency selection saves
- [ ] Settings persist across sessions

**Multi-Device Testing:**
- [ ] Test on API 21 (Android 5.0)
- [ ] Test on API 28 (Android 9.0)
- [ ] Test on API 34 (Android 14)
- [ ] Test on different screen sizes
- [ ] Test on different device types

### Device Specifications

**Minimum:**
- Android 5.0 (API 21)
- 2GB RAM
- 100MB storage

**Recommended:**
- Android 9.0+ (API 28+)
- 4GB+ RAM
- 200MB+ storage

## Google Play Store Submission

### 1. Create Play Store Account

- Go to [Google Play Console](https://play.google.com/console)
- Create a developer account ($25 one-time fee)
- Complete profile information

### 2. Create New App

- Click "Create app"
- Select language and app name
- Agree to terms
- Create app

### 3. Prepare Store Listing

**Basic Information:**
- App title (50 chars max)
- Short description (80 chars max)
- Full description (4000 chars max)
- Category: Productivity/Finance
- Content rating: Complete questionnaire

**Graphics:**
- **Icon**: 512x512 PNG (rounded corners)
- **Feature Graphic**: 1024x500 PNG
- **Screenshots** (minimum 2, max 8):
  - Dashboard screen
  - Voice input screen
  - Expenses list
  - Analytics screen
  - Settings screen
- **Video**: Promotional video (optional)

**Content Rating:**
- Complete questionnaire
- Get content rating certificate

### 4. Release Management

**APK or AAB:**
- Use App Bundle (.aab) for Play Store
- Select "Production" track
- Upload .aab file

**Release Notes:**
```
Version 1.0.0 - Initial Release

Experience a new way to track family expenses with VoiceSpend:

• Record expenses by speaking naturally
• Smart parsing of amounts, categories, and dates
• Multi-language support (English & Arabic)
• Offline-first with local storage
• Beautiful Material Design 3 interface
• Family expense management
• Spending analytics and insights

Get started by tapping the microphone button!
```

**Version Code:** Increment with each build
**Version Name:** Follow semantic versioning

### 5. Set Pricing and Distribution

- Select "Free" pricing
- Choose countries for distribution
- Set content rating

### 6. Complete Compliance

**Privacy Policy:**
- Explain data collection (minimal - local only)
- Explain permissions (microphone, storage)
- Explain security practices
- Provide contact information

**Target Audience:**
- Select appropriate age groups
- Mark families as intended audience

### 7. Review and Release

- Review all store listing details
- Check compliance
- Submit for review
- Google reviews within 24-48 hours
- If approved, release to production

## Post-Release

### Monitoring

- Monitor crash reports in Play Console
- Check user ratings and reviews
- Monitor ANR (Application Not Responding) rate
- Track active installs
- Monitor uninstall rate

### Support

- Respond to user reviews
- Create FAQ section
- Set up support email
- Monitor GitHub issues

### Updates

- Maintain release schedule
- Push bug fixes quickly
- Plan feature updates
- Maintain backward compatibility

## Versioning Strategy

Follow semantic versioning: MAJOR.MINOR.PATCH

**Version Code (Android):**
- Increment with each release
- Never decrease
- Example: v1.0.0 = code 1000, v1.1.0 = code 1100, v1.0.1 = code 1001

**Release Timeline:**
- v1.0.0: Initial release
- v1.1.x: Bug fixes and patches
- v1.2.0: Feature releases
- v2.0.0: Major version with breaking changes

## Troubleshooting

### Build Issues

**Gradle build fails:**
```bash
flutter clean
cd android && ./gradlew clean
cd ..
flutter pub get
flutter pub run build_runner build
```

**Code generation missing:**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

**Java version conflict:**
- Ensure JDK 11 or higher
- Check JAVA_HOME environment variable

### Runtime Issues

**App crashes on launch:**
- Check logcat: `adb logcat`
- Verify Hive database initialization
- Check permission handling

**Microphone not working:**
- Check permission manifest
- Verify permission requests at runtime
- Check device microphone access

**Performance issues:**
- Profile with DevTools
- Check database query efficiency
- Optimize list rendering
- Monitor memory usage

## Security Considerations

### Before Release

- [ ] Remove debug logging
- [ ] Enable ProGuard/R8 obfuscation
- [ ] Review data encryption
- [ ] Verify secure storage implementation
- [ ] Check permission usage
- [ ] Audit input validation
- [ ] Review error messages (no sensitive data exposed)

### After Release

- [ ] Monitor security reports
- [ ] Keep dependencies updated
- [ ] Patch vulnerabilities promptly
- [ ] Follow security best practices

## Maintenance Schedule

**Weekly:**
- Monitor crash reports
- Check user reviews
- Monitor performance metrics

**Monthly:**
- Plan next release
- Review analytics
- Respond to feature requests

**Quarterly:**
- Major feature planning
- Architecture review
- Dependency updates

## Rollback Plan

If critical issues occur after release:

1. Pause promotion in Play Console
2. Create hotfix branch from last release tag
3. Fix issue
4. Test thoroughly
5. Build and sign new APK/AAB
6. Increment version code
7. Re-upload to Play Console
8. Release to limited audience first (25% → 50% → 100%)

## Success Metrics

- **Installation Rate**: Target 1000+ downloads in first month
- **Rating**: Target 4.5+ stars
- **Crash Rate**: Keep below 0.1%
- **ANR Rate**: Keep below 0.01%
- **User Retention**: Target 30% monthly active users

## Additional Resources

- [Google Play Console Help](https://support.google.com/googleplay/android-developer)
- [Android App Security](https://developer.android.com/topic/security)
- [Flutter Deployment Guide](https://flutter.dev/docs/deployment/android)
- [Material Design Guidelines](https://material.io/design)

## Contact & Support

For deployment assistance or questions:
- Review Flutter documentation
- Check Google Play Console help articles
- Contact development team
- Review project issues and PRs
