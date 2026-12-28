# Kaya Play Store launch milestones

**Goal:** get a reviewable Play test build out first, then make a public MVP
release only after the release gates below are met. An internal/closed test is a
Play-distributed build, not a public production listing.

## 1. Confirm the release path

- Check the Play Console developer account type, creation date, verification,
  and whether production access is available.
- Personal accounts created after **November 13, 2023** must complete a closed
  test with at least **12 testers opted in continuously for 14 days** before
  applying for production access. Internal testing does not satisfy this gate.
- Recruit testers and collect feedback. Google’s production-access review
  usually takes seven days or less, but may take longer.
- Declare trader/non-trader status in Play Console as required for the EEA/UK
  marketplace rules.

## 2. Lock Android release identity and signing

- Choose the permanent application ID and user-facing app name before the first
  upload. The current Android ID is still `com.example.kaya_volley`.
- Replace the current debug signing setup with a protected upload key and enroll
  in Play App Signing. Never commit keystore credentials.
- Build an Android App Bundle (`.aab`) targeting **API 36 or newer**; verify the
  target in the built artifact.
- Set a unique version/build number for each upload.

## 3. Finish the MVP reliability pass

- Start a real match rather than relying on the seeded demo: configure teams,
  lineup, first server, and starting score.
- Verify point attribution, court-side meaning, set progression, undo, and the
  event log against real match scenarios.
- Confirm local SQLite data and the audit/undo history survive force-close,
  restart, and airplane mode on a physical Android device.
- Ensure sample observations are clearly marked or replaced with statistics
  calculated from actual match events.
- Run `flutter analyze`, `flutter test`, a release build, and Play’s
  pre-launch report; smoke-test phone and tablet landscape layouts.

## 4. Complete Play listing, policy, and legal declarations

- Prepare the listing: title, accurate descriptions, contact email, app icon,
  and current screenshots; use only assets and marks you have rights to use.
- Publish a Kaya-specific HTTPS privacy policy and link it both in the listing
  and inside the app.
- Complete Data safety, ads, target-audience, content-rating, app-access, and
  permissions declarations as applicable. Disclosures must match the shipped
  app, its SDKs, and its local-data/backup behavior.
- Decide the intended user age group and minimize player information stored,
  especially if match records may include minors.

## 5. Submit and graduate from testing

- Upload the signed AAB to an internal track for quick installation, or a
  closed track if starting the production-access testing period.
- Fix release-blocking tester and pre-launch-report findings; keep the required
  tester count opted in continuously if the account is subject to that rule.
- Apply for production access when eligible, complete the production review,
  then publish the production release.
- After launch, monitor crash reports and user feedback and prepare a tested
  follow-up build.

**Current code note:** local SQLite state/event/undo persistence has been added,
but it still needs physical-device restart/offline validation. The demo match,
debug signing configuration, and placeholder application ID are not ready to
represent a public production MVP.
