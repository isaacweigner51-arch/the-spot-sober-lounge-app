# The Spot: Events & Deals Alerts

The app exposes an explicit opt-in and an in-app opt-out under More. No member login
is needed. Staff send selected announcements from Firebase Console rather than
automatically broadcasting every website edit.

## Build setup

1. Register the existing Android package `com.thespot.soberlounge` and iOS bundle
   `com.thespotphoenix.thespot` in the same Firebase project. Download their app
   config files (`google-services.json` and `GoogleService-Info.plist`).
2. Install a Godot 4.7 compatible [Godotx Firebase release](https://github.com/godot-x/firebase/releases)
   and follow its export setup for Core and Messaging only. Enable the editor
   plugin, select the platform config file in the export preset, and enable Core
   and Messaging. Android uses the existing Gradle template: add the Google
   Services Gradle plugin per upstream setup. Check for duplicate plugin entries.
3. On iOS, enable Push Notifications for the existing App ID and refresh the
   provisioning profile if needed. Upload the APNs authentication key to Firebase
   Project Settings → Cloud Messaging. Keep the private APNs key out of the app
   and repository.
4. Export updated builds and test on physical Android and iOS devices before
   uploading to the stores. Use a separate Firebase test project for any topic
   tests so a test cannot reach production subscribers.

## Send an announcement

In Firebase Console → Messaging, compose a notification and target topic
`spot_events_and_deals`. Schedule in Phoenix time if needed. Send only to the
topic, never to all app installs. Tapping an alert opens the app using the
default platform behavior; direct navigation to individual events is not included.

Example: “Christmas at The Spot” — “Open Events for the date, time, and details.”
Publish the details in the app's existing Events or Shop feed before sending.

## Device checks before release

- No alert permission prompt on a fresh launch until tapping Turn On.
- Test allowed and denied permission states, and verify denial leaves the app usable.
- Test an actual topic send after opting in, with the app in the background and closed.
- Opt out while online, allow the unsubscribe to sync, then verify a second send
  does not arrive. Repeat with opt-out offline and relaunch online. The Firebase
  bridge reports sync failures but does not expose a success acknowledgement for
  topic changes; the UI describes a saved preference rather than claiming delivery.
- Verify previous app builds upgrade normally and existing screens still work.
- Review store privacy disclosures for Firebase Messaging before release.
