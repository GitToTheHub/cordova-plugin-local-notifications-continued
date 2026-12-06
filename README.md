# Cordova Plugin Local Notifications — Continued

<img src="images/logo.png" width="558" alt="Local Notifications plugin logo">

[![npm - Latest](https://img.shields.io/npm/v/cordova-plugin-local-notifications-continued/latest?label=Latest%20Release%20(npm))](https://npmjs.com/package/cordova-plugin-local-notifications-continued)
[![GitHub](https://img.shields.io/github/package-json/v/GitToTheHub/cordova-plugin-local-notifications-continued?label=Development%20(Git))](https://github.com/GitToTheHub/cordova-plugin-local-notifications-continued)
<a href="https://opensource.org/licenses/Apache-2.0">
    <img src="https://img.shields.io/badge/License-Apache%202.0-blue.svg" alt="License" />
</a>

> [!NOTE]
> Since plugin version 1.2.4 (28th August 2026) this plugin will be continued to be maintained here. The original plugin [cordova-plugin-local-notifications](https://github.com/katzer/cordova-plugin-local-notifications) will not be maintained anymore.

Schedule local notifications on Android and iOS from your Cordova app. Local notifications are created on the device; they do not require a push notification server.

Notifications can display text, play a sound, update a badge, and offer action buttons. Their appearance and behavior depend on the platform, device capabilities, and the user's notification settings.

<table align="center">
  <tr>
    <th><a href="images/android-notification-example-android17-full.png">Android 17 - Notification Drawer</a></th>
    <th><a href="images/ios-notification-example-ios27-full.png">iOS 27.2 - Notification Center</a></th>
  </tr>
  <tr>
    <td colspan="2" align="center"><img width="634" src="images/notification-examples-android17-ios27.png" alt="Appointment reminder in the Android 17 Notification Drawer on a Pixel 10 Pro and the iOS 27.2 Notification Center on an iPhone 18 Pro"></td>
  </tr>
</table>

*Notifications created with this plugin in the Pixel 10 Pro emulator (Android 17) and iPhone 18 Pro simulator (iOS 27.2). The screenshots show the notification drawer on Android and Notification Center on iOS.*

- **Android:** The plugin uses [`IMPORTANCE_DEFAULT`](#property-androidchannelimportance) by default. Notifications appear in the notification drawer without a heads-up banner under the default system settings. Use [`IMPORTANCE_HIGH`](#property-androidchannelimportance) on a separate channel for notifications that should be eligible for a heads-up banner.
- **iOS:** [`iOSForeground`](#property-iosforeground) defaults to `true`, so the plugin requests a banner even while the app is open. When the app is in the background, iOS presents the notification according to the user's alert settings.

On both platforms, the user's notification settings affect whether a banner appears.

## Sponsoring

[![GitHub Sponsors](https://img.shields.io/badge/GitHub-Sponsors-EA4AAA?logo=githubsponsors&logoColor=white)](https://github.com/sponsors/GitToTheHub)
[![Buy me AI tokens](https://img.shields.io/badge/Buy%20me-AI%20tokens-6D28D9)](https://buymeatokens.com/gittothehub?ref=badge)
[![Support with PayPal](https://img.shields.io/badge/Support%20with-PayPal-003087?logo=paypal&logoColor=white)](https://www.paypal.com/donate/?hosted_button_id=PNQVNP98L47XW)

If this plugin is useful to you, you can support its maintenance and development.

## Contents

- [Installation](#installation) and [supported platforms](#supported-platforms)
- [Quick start](#basics)
- [Notification examples](#notification-examples): shared options and [one notification with platform-specific options](#one-notification-with-platform-specific-options)
- [Permissions](#permissions), [Android notification settings](#check-android-notification-settings), and [notification limits](#notification-limits)
- [Android behavior](#android-specials), [channels](#android-channels), and [exact alarms](#android-schedule-exact-alarms)
- [Actions](#actions), [triggers](#triggers), and [events](#events)
- [Troubleshooting](#troubleshooting)
- [Methods](#methods) and [Notification Records](#notification-records)
- [Property reference](#properties-1): [common](#common-properties), [Android](#android-properties), and [iOS](#ios-properties)
- [Upgrade notes](#upgrade-notice) and [renamed properties](#changed-properties)

Starting with **version 1.2.5**, asynchronous methods support Promises. The examples use `async` / `await`; native failures reject the Promise and can be handled with `try` / `catch`. Existing callback-based calls remain supported for backward compatibility, but this API style is planned for removal in a future version. No removal version has been set; use Promises for new code. This does not apply to event listeners such as `on()` and `un()`.

The global `LocalNotifications` alias, channel queries ([`getChannel()`](#getchannel)), `channel.enabled`, and channel-group APIs are also available from version 1.2.5.

### Supported Platforms

- Android 7.0+ with cordova-android 13.0.0 or newer and Android WebView 60 or newer. Update the WebView if the installed version is older.
- iOS 11.3+ with cordova-ios 7.0.0 or newer.

These are the plugin's baseline requirements. The Cordova platform version selected for your app may require a newer operating system.

The examples use Promises with `async` / `await`. This syntax is supported from **Android WebView 55** and **iOS 10.3**, so it is covered by the plugin's minimum versions above. On Android, JavaScript syntax support depends on the installed WebView version, not just the Android version. See [MDN: await compatibility](https://github.com/mdn/browser-compat-data/blob/main/javascript/operators/await.json) and [WebKit: Safari 10.1 and iOS 10.3](https://webkit.org/blog/7477/new-web-features-in-safari-10-1/).

Use `await` inside an `async` function, as shown in [Quick Start](#basics). Using `await` in a function without `async`, or directly in a regular `<script>`, causes a JavaScript `SyntaxError`. Top-level `await` in JavaScript modules requires newer versions and is not needed by these examples.

### Installation

#### NPM

##### Since Version 1.2.4

```bash
cordova plugin add cordova-plugin-local-notifications-continued
```

Install a specific version:

```bash
cordova plugin add cordova-plugin-local-notifications-continued@1.2.4
```

##### Version Older Than 1.2.4 (Original From [katzer/cordova-plugin-local-notifications](https://github.com/katzer/cordova-plugin-local-notifications))

```bash
cordova plugin add cordova-plugin-local-notification@1.2.3
```

#### GitHub

Install the latest development version from GitHub:

```bash
cordova plugin add https://github.com/GitToTheHub/cordova-plugin-local-notifications-continued
```

Install from a tag:

```bash
cordova plugin add https://github.com/GitToTheHub/cordova-plugin-local-notifications-continued#v1.2.4
```

Install from a specific commit:

```bash
cordova plugin add https://github.com/GitToTheHub/cordova-plugin-local-notifications-continued#5e4f131
```

<a id="basics"></a>
## Quick Start

Wait for Cordova's `deviceready` event before using `LocalNotifications`. The Quick Start shows the full event handler. Later examples use named `async` functions to make the required context explicit; call them only after `deviceready`. You can also place their bodies inside an existing `async` function or event handler. The global `LocalNotifications` object and the legacy `cordova.plugins.notification.local` namespace refer to the same plugin instance. Existing applications can keep their current namespace. Avoid declaring your own global variable with the name `LocalNotifications`.
Check the current notification permission before scheduling so your app can respond if notifications are disabled. Users can revoke permission in system settings at any time; do not assume that an earlier grant still applies. This example uses [`requestPermission()`](#requestpermission) to check the current app-level permission and request it when the system allows a prompt.

```js
document.addEventListener('deviceready', async () => {
    try {
        // Check the current app-level permission; the user may have revoked it.
        // Request permission if needed and handle a denial before scheduling.
        const granted = await LocalNotifications.requestPermission();
        if (!granted) {
            console.log('Notification permission was not granted.');
            return;
        }

        await LocalNotifications.schedule({
            id: 1,
            title: 'My first notification',
            text: 'Your reminder is ready.',
            trigger: { in: 5, unit: 'second' }
        });
    } catch (error) {
        console.error('Notification operation failed:', error);
    }
}, false);
```

On Android, app-level permission does not tell you whether an individual channel is blocked. For apps that rely on reminders, also check the selected channel as shown in [Check Android Notification Settings](#check-android-notification-settings).

The trigger requests delivery after five seconds. Android may deliver it later when exact alarms are not permitted; see [exact alarms](#android-schedule-exact-alarms).

[`schedule()`](#schedule) also checks and requests app-level permission automatically. The explicit check above lets your app explain a denial and offer a way to open settings before attempting to schedule. It does not check whether an individual Android channel is blocked. Request permission at a point where the user understands why your app needs it. See [Permissions](#permissions).

Give each notification a unique numeric [`id`](#property-id). If omitted, the ID defaults to `1`; reusing an ID replaces the previous notification with that ID.

Without a [`trigger`](#triggers), the plugin requests immediate delivery:

```js
async function quickStartExample() {
    try {
        await LocalNotifications.schedule({
            id: 2,
            title: 'Ready now',
            text: 'Your download is complete.'
        });
    } catch (error) {
        console.error(error);
    }
}

quickStartExample();
```

To schedule several notifications, pass an array:

```js
async function quickStartExample2() {
    try {
        await LocalNotifications.schedule([
            { id: 3, title: 'First reminder', trigger: { in: 1, unit: 'minute' } },
            { id: 4, title: 'Second reminder', trigger: { in: 2, unit: 'minute' } }
        ]);
    } catch (error) {
        console.error(error);
    }
}

quickStartExample2();
```

### Check Android Notification Settings

Use this check when revisiting notification settings, for example after the app resumes. It checks a channel your app already uses. This example assumes that the [Quick Start](#basics) has successfully scheduled a notification and created `default_channel`. If your app uses a custom channel, use that existing channel's [`androidChannelId`](#property-androidchannelid) instead.

Android 7 has no notification channels, so only app-level settings are checked there. On Android 8 and newer, [`getChannel()`](#getchannel) combines app-level and channel-level blocking in `channel.enabled`. On Android 9 and newer, it also includes channel-group blocking.

```js
async function checkAndroidNotificationSettingsExample() {
    try {
        // Run inside an async function after deviceready.
        if (cordova.platformId !== 'android') return;

        const androidVersion = parseInt(device.version, 10);

        if (androidVersion < 8) {
            const enabled = await LocalNotifications.hasPermission();
            console.log('Android 7 app notifications enabled:', enabled);
            return;
        }

        // The default channel was created by the Quick Start notification.
        const channelId = 'default_channel';
        const channel = await LocalNotifications.getChannel(channelId);
        if (channel === null) {
            console.warn('Expected an existing channel. Check the channel ID and notification setup:', channelId);
            return;
        }

        if (!channel.enabled) {
            console.log('Notifications are blocked by app, channel, or channel-group settings. Please review Android notification settings.');
            return;
        }

        console.log('Notifications are enabled for this channel.');
    } catch (error) {
        console.error(error);
    }
}

checkAndroidNotificationSettingsExample();
```

The version check uses `device.version` from `cordova-plugin-device`, a dependency of this plugin. Read it after `deviceready`.

**A missing channel is not a permission result.** In Android's notification settings, users can disable individual channels, but cannot delete them. A disabled channel still exists and returns `enabled: false`. In this example, `null` therefore indicates an unexpected missing channel: check the ID, whether the initial scheduling completed, or whether your app deleted the channel with [`deleteChannel()`](#deletechannel). Do not treat `null` as permission denial or ask the user to grant permission because of it.

`channel.enabled` includes the app-level status, so a separate [`hasPermission()`](#haspermission) call is unnecessary on Android 8 and newer. The fields `appNotificationsEnabled`, `blocked`, and `groupBlocked` explain the individual reasons; see [getChannel](#getchannel). An enabled channel does not guarantee sound, exact timing, or delivery in every device mode. Offer [openNotificationSettings](#opennotificationsettings) when the user wants to change their settings.

## Notification Examples

Run these examples after `deviceready`. Each example is independent. They show common combinations; you do not need to specify every option. Omitted options use the [default values](#default-values).

### Shared Options Example

This example uses properties supported on both Android and iOS:

```js
async function sharedOptionsExampleExample() {
    try {
        await LocalNotifications.schedule({
            id: 10,
            title: 'Appointment reminder',
            text: 'Your appointment starts in 30 minutes.',
            trigger: { in: 30, unit: 'minute' },
            sound: 'default',
            launch: true,
            data: { appointmentId: 'appointment-42' }
        });

        LocalNotifications.on('click', (notification) => {
            console.log('Open appointment:', notification.data.appointmentId);
        });
    } catch (error) {
        console.error(error);
    }
}

sharedOptionsExampleExample();
```

`data` carries your own application data; it is not displayed in the notification. Use it to decide what to open when the user taps the notification. See [common properties](#common-properties), [triggers](#triggers), and [events](#events).

### One Notification With Platform-Specific Options

Combine shared content and conditional platform options in a single [`schedule()`](#schedule) call. Object spread (`...`) includes only the options for the current platform:

```js
async function oneNotificationWithPlatformSpecificOptionsExample() {
    try {
        await LocalNotifications.schedule({
            id: 15,
            title: 'Appointment reminder',
            text: 'Your appointment starts in 30 minutes.',
            trigger: { in: 30, unit: 'minute' },
            sound: 'default',
            launch: true,
            data: { appointmentId: 'appointment-42' },

            ...(cordova.platformId === 'android' ? {
                androidChannelId: 'appointment_reminders',
                androidChannelName: 'Appointment reminders',
                androidChannelImportance: 'IMPORTANCE_DEFAULT',
                androidAutoCancel: true,
                androidColor: '#1565C0'
            } : {}),

            ...(cordova.platformId === 'ios' ? {
                iOSForeground: true,
                badgeNumber: 1
            } : {})
        });
    } catch (error) {
        console.error(error);
    }
}

oneNotificationWithPlatformSpecificOptionsExample();
```

See [Notification Records](#notification-records) for the value returned by `getScheduled()` after running this example.

> [!NOTE]
> Object spread in `{ ...options }` requires Android WebView 60 or newer and iOS 11.3 or newer, matching the minimum versions listed in [Supported Platforms](#supported-platforms). Android 7 devices with an older, non-updated WebView may not understand this syntax; use `Object.assign()` instead if your application needs to support them. The plugin uses `Object.assign()` internally in some places for this compatibility reason. Rest parameters such as `function (event, ...args) {}` are a different JavaScript feature with earlier support; their presence in the plugin does not imply support for object spread. See [MDN: Spread Syntax](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Operators/Spread_syntax#browser_compatibility).

Both platforms use the same ID, title, text, trigger, and application data. Android adds channel and appearance settings; iOS adds foreground presentation and badge settings. Only the current platform's options are passed to the plugin, avoiding warnings about unknown properties. [`badgeNumber`](#property-badgenumber) is shared by both platforms, but this example deliberately sets it only on iOS because its behavior differs by platform.

On Android 8 and newer, channel settings control sound, vibration, and importance for all notifications using that channel. [`schedule()`](#schedule) creates the selected channel if needed; without channel properties, it uses the [default channel](#default-channel). You do not need to call [`createChannel()`](#createchannel) first. Reusing a channel ID does not reset its settings, which the user can change in Android's system settings. See [Android Channels](#android-channels) for details, including separate channel creation. Android 7 has no notification channels; applicable settings are applied to individual notifications.

On iOS, [`iOSForeground`](#property-iosforeground) allows a banner while the app is open. `badgeNumber: 1` sets the badge to one rather than incrementing it. Vibration cannot be configured independently of sound. See [iOS Properties](#ios-properties), [badgeNumber](#property-badgenumber), and [sound](#property-sound).

For other notification types, see [action buttons and text input](#actions), [images and attachments](#property-attachments), [progress indicators](#progress), [message summaries](#summarizing), and [grouping](#grouping). These features are documented separately because they are not all applicable to the same notification.

## Notification Limits
The number of pending notifications is limited by the platform:

- iOS: 64
- Android: 500

A repeating notification counts as one pending notification.

<a id="properties"></a>
## Choosing Notification Options

Start with [`id`](#property-id), `title`, and `text`, then add a [`trigger`](#triggers) for delayed or repeating delivery.

- [Common properties](#common-properties) are supported on both platforms, although behavior can differ.
- [Android properties](#android-properties) configure Android channels, appearance, and delivery behavior.
- [iOS properties](#ios-properties) configure iOS-specific behavior.
- [Available properties](#available-properties) explain individual options in more detail.

Use the current property names in new code. If you are adapting an older example, check [Changed properties](#changed-properties).

## Permissions

On iOS and Android 13 or newer, the user must allow notifications before your app can post them. [`schedule()`](#schedule) requests this permission automatically. You can also call [requestPermission](#requestpermission) explicitly, as shown in the [quick start](#basics).

### Recheck Permission After Settings Changes

A previous grant is not permanent. Users can disable notifications later, including while your app is in the background. Do not rely on a permanently cached permission result.

Choose the method according to what your app is doing:

- **Enabling or scheduling reminders:** call [requestPermission](#requestpermission) directly and handle its result, as shown in the [Quick Start](#basics). You do not need to call [`hasPermission()`](#haspermission) first. If permission is already granted, no new dialog is needed.
- **Displaying the current permission status:** use [hasPermission](#haspermission) to check without requesting permission. For example, refresh a status indicator when your app resumes after the user visits system settings.

[`schedule()`](#schedule) already checks and requests app-level permission automatically. An explicit [`requestPermission()`](#requestpermission) call lets your app respond to a denial before attempting to schedule, for example by explaining how to enable notifications in settings.

The following example only reads the status when the app resumes; it does not request permission. Register the listener after `deviceready`:

```js
document.addEventListener('resume', async () => {
    try {
        const granted = await LocalNotifications.hasPermission();
        // Update your app's permission status indicator.
        console.log('Notifications allowed:', granted);
    } catch (error) {
        console.error('Notification operation failed:', error);
    }
}, false);
```

The system decides whether to show a permission dialog. Calling [`requestPermission()`](#requestpermission) does not guarantee another prompt if the user has already made a choice. Users can change permissions later in system settings; see [openNotificationSettings](#opennotificationsettings).

| Android | iOS |
| :------ | :-- |
| <img width="240" src="images/android-request-permission.png" alt="Android notification permission dialog"> | <img width="240" src="images/ios-request-permission.png" alt="iOS notification permission dialog"> |

### Android: App Permission and Channel Settings

Android has two separate levels of notification control:

- **App level:** users can disable notifications for the entire app. On Android 13 and newer, this includes the `POST_NOTIFICATIONS` runtime permission. Earlier Android versions also allow notifications to be disabled in system settings.
- **Channel level (Android 8 and newer):** users can block an individual channel or change its sound, vibration, and importance while leaving notifications enabled for the app. See [Android channel settings](https://developer.android.com/develop/ui/views/notifications/channels).

**App and channel checks are separate:** [`hasPermission()`](#haspermission) and [`requestPermission()`](#requestpermission) check the app-level status. On Android they use `areNotificationsEnabled()`; they do not inspect a specific channel. Use [getChannel](#getchannel) to read the channel's current settings, including whether the channel or its group is blocked. App-level permission alone does not guarantee that a notification on a particular channel will be displayed or make a sound.

If reminders are missing despite app-level permission being granted, ask the user to check the relevant channel in Android's notification settings. [openNotificationSettings](#opennotificationsettings) opens the app's notification settings; it does not automatically re-enable a blocked channel.


For platform details, see [Android notification permission](https://developer.android.com/develop/ui/views/notifications/notification-permission) and [Apple: Asking permission to use notifications](https://developer.apple.com/documentation/usernotifications/asking-permission-to-use-notifications).

Notification permission and Android's **exact alarm permission** are separate. Notification permission allows your app to display notifications; exact alarm permission affects when scheduled notifications can be delivered. See [exact alarms](#android-schedule-exact-alarms).

## Troubleshooting

| Problem | What to check |
| :------ | :------------ |
| `LocalNotifications` is unavailable | Install the plugin, rebuild the native app, and wait for `deviceready`. The plugin supports Android and iOS, not a regular browser page. |
| A notification does not appear | Check [notification permission](#permissions), system notification settings, and the selected Android channel. Make sure the trigger is not in the past. |
| A reminder arrives later than requested on Android | Check [exact alarm permission](#android-schedule-exact-alarms), [Doze](#doze-and-standby), and battery restrictions. Notification permission alone does not enable exact timing. |
| A notification replaces an earlier one | Give each notification a unique numeric [ID](#property-id). The default is `1`. |
| Changing sound or vibration has no effect on Android | Check whether the [channel](#android-channels) already exists. New values do not reset an existing channel's settings. |
| No banner appears while the app is open on Android | Check the selected channel's [importance](#property-androidchannelimportance). `IMPORTANCE_DEFAULT` normally shows a notification in the drawer; a heads-up banner requires `IMPORTANCE_HIGH` and compatible user settings. The app being open does not by itself suppress notifications. |
| No banner appears while the app is open on iOS | Check [iOSForeground](#property-iosforeground) and the user's notification settings. |
| Local notifications appear in another plugin's push handler on iOS | Use the current plugin build. Local notifications from this plugin should be handled here, while other notifications are forwarded to the previous iOS notification delegate. See [iOSForeground](#property-iosforeground) for integration requirements. |
| A completion log appears before the permission result | Await [`schedule()`](#schedule) before logging that scheduling completed. Completion does not mean the notification has been displayed. |
| iOS action buttons are not visible | Press and hold the notification to expand it. See [Actions](#actions). |
| A custom image or sound cannot be found | Check the property's supported platforms and [resource patterns](#resource-resolving). |

## Android Specials

### Notification Channels
Android 8 and newer require a channel for each notification. The plugin creates a [default channel](#default-channel) if you do not specify one. Create your own channel with [createChannel](#createchannel) or by [scheduling a notification with channel properties](#create-channel-by-posting-a-notification). Use [deleteChannel](#deletechannel) to remove a channel. See the [combined platform example](#one-notification-with-platform-specific-options) for the complete flow.

### Inexact Alarms Since Android 12
Since Android 12 alarms will be scheduled inexact by default. On Android 12 (API level 31) and higher, the system invokes the alarm within one hour of the supplied trigger time, unless any battery-saving restrictions are in effect such as battery saver or Doze. Most apps can schedule tasks and events using inexact alarms to complete several common use cases. If your app's core functionality depends on a precisely-timed alarm — such as for an alarm clock app or a calendar app — then it's OK to use an exact alarm instead.

See [Schedule exact alarms](#android-schedule-exact-alarms), if you want use exact alarms.

See [Android documentation](https://developer.android.com/develop/background-work/services/alarms/schedule) for more information.

### App Hibernation / App Unused
If your app runs on Android 12 and newer and the user doesn't interact with your app for 3 months, the system places your app in a hibernation state which will cancel all pending notifications and revokes permissions. When the user interacts with your app again, the app exits hibernation and the notifications will be re-scheduled. It doesn't count as app usage if the user dismisses a notification. If the app is hibernated, the user will get informed about it:

<img width="320" src="images/android-app-hibernation-notification.png" alt="Android unused-app notification">

The documentation says that permissions are also revoked, but testing the hibernation behavior on an Android 15 emulator showed, that the app keeps the permission to post notifications.

#### Notes
- Android introduced this behavior in Android 11 and additionally backported this to Android 6 to 10 through the Google Play Store but only the permissions are revoked and not the pending notifications. Because permissions are only needed since Android 13, this does not affect this plugin. Since Android 12 notifications are also canceled besides revoking the permissions.
- You can manually test the hibernation behavior, see [App hibernation > Manually invoke hibernation behavior](https://developer.android.com/topic/performance/app-hibernation#manually-invoke).
- To see a complete list, what counts as app usage and what not, see [App hibernation > App usage](https://developer.android.com/topic/performance/app-hibernation#app-usage).
- 3 months are based on executing `adb shell device_config get permissions \ auto_revoke_unused_threshold_millis2` which will return `7776000000` milliseconds on an Android 15 Emulator which are nearly 3 months (~2.96 months).

#### Manage App Hibernation

You can get the status of the setting by calling [getUnusedAppRestrictionsStatus](#getunusedapprestrictionsstatus). To redirect the user to the setting, call [openManageUnusedAppRestrictions](#openmanageunusedapprestrictions). Before opening the setting, you can inform the user about this behavior and explain which setting he has to deactivate. When opening the settings, the system will not scroll to the right entry and the setting is named differently on different Android versions:

Sample Android 12:

<img width="240" src="images/android-app-hibernation-settings-android-12.png" alt="Android app hibernation settings android 12">

On other Android versions it is named differently:

Android 13/14:

<img width="320" src="images/android-app-hibernation-settings-android-13-14.png" alt="Android app hibernation settings android 13 14">

Android 15:

<img width="320" src="images/android-app-hibernation-settings-android-15.png" alt="Android app hibernation settings android 15">

### Doze and Standby

Android has two power-saving features that extend battery life for users by managing how apps behave when a device isn't connected to a power source: Doze and App Standby. Doze reduces battery consumption by deferring background CPU and network activity for apps when the device is unused for long periods of time. App Standby defers background network activity for apps with no recent user activity.

To fire notifications when the device is in doze mode, you can schedule notifications with the property [androidAllowWhileIdle](#property-androidallowwhileidle).

App Standby does not affect you when showing a notification.

You can read everything about it in the [Android documentatation](https://developer.android.com/training/monitoring-device-state/doze-standby).

### Alarm Rescheduling

On Android, restoration runs on a background worker. Before restoring alarms, the plugin removes expired final occurrences that cannot be displayed because notifications are disabled for the app, their channel, or their channel group. These records otherwise cannot be cleared by clicking or dismissing a notification. Cleanup is written in one batch.

Future notifications and recurring requests with remaining occurrences are retained even when their channel is currently blocked. Overdue notifications that can still be displayed are restored as before. A missing channel is not treated as blocked, since scheduling can recreate it.

#### App Update
Android removes all alarms when the app is updated. The plugin reschedules all alarms by a [BroadcastReceiver](https://developer.android.com/develop/background-work/background-tasks/broadcasts) listening to [ACTION_MY_PACKAGE_REPLACED](https://developer.android.com/reference/android/content/Intent#ACTION_MY_PACKAGE_REPLACED).

See [Notification Records](#notification-records) for how app updates affect `meta.version`.

#### Device Reboot

Android removes all alarms when the device reboots. The plugin reschedules all alarms by a [BroadcastReceiver](https://developer.android.com/develop/background-work/background-tasks/broadcasts) listening to [ACTION_BOOT_COMPLETED](https://developer.android.com/reference/android/content/Intent#ACTION_BOOT_COMPLETED), but only after the device has been unlocked.

#### User Grants Exact Alarms

If you use [SCHEDULE_EXACT_ALARM](#exact-alarms-user-grants-permission) for scheduling exact alarms and the user permits the permission in the "Alarms & Reminders", inexact alarms will be rescheduled as exact alarms. This is done by a [BroadcastReceiver](https://developer.android.com/develop/background-work/background-tasks/broadcasts) listening to [ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED](https://developer.android.com/reference/android/app/AlarmManager#ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED). This action will not be called if the user revokes the permission. All exact alarms will be canceled then.

#### Android 15: Alarms Get Canceled on `Force stop`
Since Android 15 all pending alarms will get canceled if the user force stops an app, this is a change by Google, see https://developer.android.com/about/versions/15/behavior-changes-all#enhanced-stop-states. The alarms will be re-registered, if the user starts the app again. If the user clears the app from the app stack the alarms will not get canceled.

Keep in mind, that force stopping is only known by advised users and if they do it, they have a reason to do this and they should be aware, that the app will no longer function correctly as the System also states when clicking on `Force stop` by showing an alert with the message `If you force stop an app, it may misbehave.`

## Actions

You can add actions to a notification, which can be a button or an input.
Before you can use them you have to create an action group with some actions.

```js
async function actionsExample() {
    try {
        // Creates an action group with the id 'YES_NO_CATEGORY' and two actions.
        await LocalNotifications.addActions('YES_NO_CATEGORY', [
            {
                id: 'YES_ACTION', // Action id
                title: 'Yes', // Action button title
                launch: true // Click on action will open the app
            },
            {
                id: 'NO_ACTION',
                title: 'No'
            }
        ]);
    } catch (error) {
        console.error(error);
    }
}

actionsExample();
```

To see which properties can be set see [Action properties](#action-properties).

By default a click on an action will not open the app. To launch the app when a notification was clicked, set `launch: true`.

Note for Android: If `launch` is not set and the app is killed, the event will be hold back in a background process of the app to wait for the next time the app starts, but could be lost, if the system kills the app background process.

If the `type` of an action is not set, it defaults to `button`.

After the action group is defined, you can assign it to a notification:

```js
async function actionsExample2() {
    try {
        await LocalNotifications.schedule({
            id: 1,
            title: 'Justin Rhyss',
            text: 'Do you want to go see a movie tonight?',
            actions: 'YES_NO_CATEGORY'
        });
    } catch (error) {
        console.error(error);
    }
}

actionsExample2();
```

<p style="text-align: center;">
    <img width="320" src="images/ios-actions.png" alt="iOS notification with action buttons">
    <img width="320" src="images/android-actions.png" alt="Android notification with action buttons">
</p>

On iOS the actions are not visible by default. You have to long press on the notification to see them.

### Action Input

Create an action group with an action input:

```js
async function actionInputExample() {
    try {
        await LocalNotifications.addActions('REPLY_NO_CATEGORY', [
            {
                id: 'REPLY_ACTION',
                type: 'input',
                title: 'Reply',
                emptyText: 'Type message',
                launch: true // Will open the app
            },
            {
                id: 'NO_ACTION',
                title: 'No'
            }
        ]);
    } catch (error) {
        console.error(error);
    }
}

actionInputExample();
```

To see which properties can be set for an action input see [Action properties](#action-properties).

Schedule notification with the defined action group:

```js
async function actionInputExample2() {
    try {
        await LocalNotifications.schedule({
            id: 1,
            title: 'Justin Rhyss',
            text: 'Do you want to go see a movie tonight?',
            actions: 'REPLY_NO_CATEGORY'
        });
    } catch (error) {
        console.error(error);
    }
}

actionInputExample2();
```

| iOS          | Android      |
| :----------- | :----------- |
| <img width="240" src="images/ios-actions-with-input.png" alt="iOS notification with a text reply field"> | <img width="240" src="images/android-actions-with-input-not-clicked.png" alt="Android notification with a reply action"><br><img width="240" src="images/android-actions-with-input-clicked.png" alt="Android notification with an expanded reply field"> |

#### Read Input Data

You have to subscribe to the event of the action id. The parameter `event` in the event callback will contain the input data of the user:

```js
LocalNotifications.on('REPLY_ACTION', (notification, event) => {
    // User made an input, event.text contains the input
    console.log("user input data=" + event.text);
});
```


##### Android Specifics

When a notification has an input action, it can't be cleared from the statusbar (see
[Stackoverflow](https://stackoverflow.com/questions/54219914/cancel-notification-with-remoteinput-not-working) or [plugin issue #2080](https://github.com/katzer/cordova-plugin-local-notifications/issues/2080)).
Google recommends to update the notification after the user made an input and show the reply without the actions. This plugin does this, but without showing the reply of the user and directly clear the notification after the update. Because the notiification will be updated after the input, you will get also an [`update`](#methods) event for that notification.

### Handle Action Events

See [Subscribe to an action event](#subscribe-to-an-action-event).

### Action Properties

#### Common

These common properties can be specified for an action of type `button` or `input`:

| Property     | Android | iOS | Description |
| :----------- | :------ | :-- | :---------- |
| id           | x       | x   | Action id. Also needed to listen to the [action event](#subscribe-to-an-action-event). |
| title        | x       | x   | Title of the action button |
| launch       | x       | x   | If the app should be launched, when the user clicks on an action button or sends the input of an action input. Default is `false`. |
| ui           |         | x   | <img src="images/apple-icon.svg" width="16" alt="iOS"> Can be set to `decline` which will display the action button with special highlighting to indicate that it performs a destructive task. Sets natively [UNNotificationActionOptionDestructive](https://developer.apple.com/documentation/usernotifications/unnotificationactionoptions/destructive?language=objc). |
| needsAuth    |         | x   | <img src="images/apple-icon.svg" width="16" alt="iOS"> If set to `true` the action can be performed only on an unlocked device. When the user selects an action with this option, the system prompts the user to unlock the device. After unlocking, the system notifies your app of the selected action. You might use option to perform actions that require accessing data that is encrypted while the device is locked. Sets natively [UNNotificationActionOptionAuthenticationRequired](https://developer.apple.com/documentation/usernotifications/unnotificationactionoptions/authenticationrequired?language=objc). |
| icon         | x       |     | <img src="images/android-icon.svg" width="16" alt="Android"> Is not supported anymore for normal notifications since Android 7, see [Google Blog article for notifications on Android 7](https://android-developers.googleblog.com/2016/06/notifications-in-android-n.html). It will be only used on Android Wear. |

#### Action Input Properties

These properties can additionally be specified for an `input` action:

| Property     | Android | iOS | Description |
| :----------- | :------ | :-- | :---------- |
| emptyText    | x       | x   | Placeholder text for input field. |
| submitTitle  |         | x   | <img src="images/apple-icon.svg" width="16" alt="iOS"> Title for submit button. Defaults to `Submit`. |
| editable     | x       |     | <img src="images/android-icon.svg" width="16" alt="Android"> Specifies whether the user can provide arbitrary text values. If you specify `false`, you must provide a non-null and non-empty array for `choices`. Default is `true`. |
| choices      | x       |     | <img src="images/android-icon.svg" width="16" alt="Android"> A String array of pre-defined choices for users input. You must provide a non-null and non-empty array if you disabled free form input by setting `editable` to `false`. |

## Triggers

Notifications may trigger immediately or depend on calendar or location.

Omit `trigger` to request immediate delivery. On iOS, the plugin uses Apple's [request without a native trigger](https://developer.apple.com/documentation/usernotifications/unnotificationrequest/init(identifier:content:trigger:)); a calendar date that has already passed is not a reliable way to request immediate delivery. On Android, the plugin posts an already-due notification directly.

After the permission check, `schedule()` skips explicit timestamps that are five seconds or more in the past. A one-off timestamp less than five seconds overdue requests immediate delivery. A future one-off iOS timestamp is converted to a native time interval so subsecond dates are not rounded down to an already-past calendar second. Repeating calendar triggers retain their calendar behavior.

`await schedule(...)` waits for the scheduling operation, including its permission check, to finish. It does not wait until a notification is delivered, displayed, or clicked. System settings still determine sound and banner presentation. Use a distinct [ID](#property-id) for each notification you want to keep; scheduling another notification with the same ID replaces the earlier request, even when both calls are awaited.

### Fixed Date
Trigger at a fixed date:

```js
async function fixedDateExample() {
    try {
        await LocalNotifications.schedule({
            id: 1,
            title: 'Design team meeting',
            text: '3:00 - 4:00 PM',
            trigger: { at: new Date(Date.now() + 60 * 60 * 1000) }
        });
    } catch (error) {
        console.error(error);
    }
}

fixedDateExample();
```

| Property      | Type    | Value            | Android | iOS |
| :------------ | :------ | :--------------- | :------ | :-- |
| at            | Date    |                  | x       | x   |

### Relative
Relative from now:

```js
async function relativeExample() {
    try {
        await LocalNotifications.schedule({
            id: 1,
            title: 'Design team meeting',
            trigger: { in: 1, unit: 'hour' }
        });
    } catch (error) {
        console.error(error);
    }
}

relativeExample();
```

| Property      | Type    | Value            | Android | iOS |
| :------------ | :------ | :--------------- | :------ | :-- |
| in            | Int     |                  | x       | x   |
| unit          | String  | `second`, `minute`, `hour`, `day`, `week`, `month`, `quarter`, `year` | x       | x   |

### Repeating

Repeat relative from now:

```js
async function repeatingExample() {
    try {
        await LocalNotifications.schedule({
            id: 1,
            title: 'Design team meeting',
            trigger: { every: 'day', count: 5 } // count is only supported by Android
        });
    } catch (error) {
        console.error(error);
    }
}

repeatingExample();
```

| Property      | Type    | Value            | Android | iOS | Note |
| :------------ | :------ | :--------------- | :------ | :-- | :--- |
| before        | Date    |                  | x       |     | |
| firstAt       | Date    |                  | x       |     | |
| count         | Int     |                  | x       |     |      |
| every         | String  | `minute`, `hour`, `day`, `week`, `month`, `quarter` <img src="images/android-icon.svg" width="16" alt="Android">, `year` | x       | x   | |

Trigger every time the date matches:

```js
async function repeatingExample2() {
    try {
        await LocalNotifications.schedule({
            id: 1,
            title: 'Happy Birthday!!!',
            trigger: { every: { month: 10, day: 27, hour: 9, minute: 0 } }
        });
    } catch (error) {
        console.error(error);
    }
}

repeatingExample2();
```

| Property      | Type    | Value            | Android | iOS | Note |
| :------------ | :------ | :--------------- | :------ | :-- | :--- |
| before        | Date    |                  | x       |     | |
| after         | Date    |                  | x       |     | |
| count         | Int     |                  | x       |     |      |
| every         | Object  | `minute`, `hour`, `day`, `weekday`, `weekdayOrdinal` <img src="images/apple-icon.svg" width="16" alt="iOS">, `week` <img src="images/apple-icon.svg" width="16" alt="iOS">, `weekOfMonth`, `month`, `quarter`  <img src="images/apple-icon.svg" width="16" alt="iOS"> | x       | x   | |

### Location Based
<img src="images/apple-icon.svg" width="16" alt="iOS"> iOS only

To trigger when the user enters a region:

```js
async function locationBasedExample() {
    try {
        await LocalNotifications.schedule({
            id: 1,
            title: 'Welcome to our office',
            trigger: {
                type: 'location',
                center: [52.52, 13.405], // Example latitude and longitude; replace with your location.
                radius: 15,
                notifyOnEntry: true
            }
        });
    } catch (error) {
        console.error(error);
    }
}

locationBasedExample();
```

| Property      | Type    | Value            | Android | iOS | Note |
| :------------ | :------ | :--------------- | :------ | :-- | :--- |
| center        | Array   | `[lat, long]`    |         | x   |      |
| radius        | Int     |                  |         | x   |      |
| notifyOnEntry | Boolean |                  |         | x   |      |
| notifyOnExit  | Boolean |                  |         | x   |      |
| single        | Boolean |                  |         | x   |      |

## Progress
<img src="images/android-icon.svg" width="16" alt="Android"> Android only

Notifications can include an animated progress indicator that shows users the status of an ongoing operation.

```js
async function progressExample() {
    try {
        await LocalNotifications.schedule({
            id: 1,
            title: 'Sync in progress',
            text: 'Copied 2 of 10 files',
            androidProgressBar: {
                value: 20, // Default 0
                maxValue: 100, // Default 100
                indeterminate: false // Default false
            }
        });
    } catch (error) {
        console.error(error);
    }
}

progressExample();
```

<p style="text-align: center;">
    <img src="images/android-progress.png" alt="Android notification with a progress bar">
</p>

Calls [NotificationCompat.Builder#setProgress(int,int,boolean)](https://developer.android.com/reference/androidx/core/app/NotificationCompat.Builder#setProgress(int,int,boolean))

### Indeterminate Progress

Use indeterminate mode for the progress bar when you do not know how long an operation will take. It shows a cyclic animation without a specific amount of progress indicated.

See [ProgressBar#indeterminate-progress](https://developer.android.com/reference/android/widget/ProgressBar.html#indeterminate-progress)

### Determinate Progress

Use determinate mode for the progress bar when you want to show that a specific quantity of progress has occurred. For example, the percent remaining of a file being retrieved, the amount records in a batch written to database, or the percent remaining of an audio file that is playing.

See [ProgressBar#determinate-progress](https://developer.android.com/reference/android/widget/ProgressBar.html#determinate-progress)

## Patterns
<img src="images/android-icon.svg" width="16" alt="Android"> Android only

Split the text by line breaks if the message comes from a single person and just too long to show in a single line.

```js
async function patternsExample() {
    try {
        await LocalNotifications.schedule({
            id: 1,
            title: 'The Big Meeting',
            text: '4:15 - 5:15 PM\nBig Conference Room',
            androidSmallIcon: 'res://ic_menu_my_calendar',
            androidLargeIcon: 'res://large_icon'
        });
    } catch (error) {
        console.error(error);
    }
}

patternsExample();
```

<p style="text-align: center;">
    <img src="images/android-inbox.png" alt="Android inbox-style notification">
</p>

## Summarizing
<img src="images/android-icon.svg" width="16" alt="Android"> Android only

Instead of displaying multiple notifications, you can create one notification that summarizes them all.

```js
async function summarizingExample() {
    try {
        await LocalNotifications.schedule({
            id: 15,
            title: 'Chat with Irish',
            androidLargeIcon: 'res://large_icon',
            androidMessages: [
                { person: 'Me', message: 'I miss you' },
                { person: 'Irish', message: 'I miss you more!' },
                { person: 'Me', message: 'I always miss you more by 10%' }
            ]
        });
    } catch (error) {
        console.error(error);
    }
}

summarizingExample();
```

<p style="text-align: center;">
    <img src="images/android-chat.png" alt="Android messaging-style notification">
</p>

To add a new message to the existing chat:

```js
async function summarizingExample2() {
    try {
        await LocalNotifications.update({
            id: 15,
            androidMessages: [{ person: 'Irish', message: 'Bye bye' }]
        });
    } catch (error) {
        console.error(error);
    }
}

summarizingExample2();
```

For displaying the messages, [NotificationCompat.MessagingStyle](https://developer.android.com/reference/androidx/core/app/NotificationCompat.MessagingStyle) will be used.

### Properties for `androidMessages`
```js
androidMessags: [
    {
        message: "The message", // Default is `null`
        date: 1234567890, // Timestamp in milliseconds for e.g. by Date.getTime(), default is System.currentTimeMillis()
        person: "Michael", // Default is `null`
        personIcon: "www/personIcon.png" // Default is `null`
    }
]
```

#### Property `personIcon`
Will be drawn as a circle icon.

Possible values:
- `res://personIcon.png` - Resource from the app bundle, see [documentation](#resource-pattern-res)
- `www/personIcon.png` - Resource from the `www` folder, see [documentation](#resource-pattern-www)
- `shared://personIcon.png` - Resource from the shared folder, see [documentation](#resource-pattern-shared)

## Grouping
<img src="images/android-icon.svg" width="16" alt="Android"> Android only

Your app can present multiple notifications as a single group:

- A parent notification displays a summary of its child notifications.
- The child notifications are presented without duplicate header information.

```js
async function groupingExample() {
    try {
        await LocalNotifications.schedule([
            {
                id: 1,
                title: 'Design team meeting',
            },
            {
                id: 2,
                androidSummary: 'me@gmail.com',
                androidGroup: 'email',
                androidGroupSummary: true
            },
            {
                id: 3,
                title: 'Please take all my money',
                androidGroup: 'email'
            },
            {
                id: 4,
                title: 'A question regarding this plugin',
                androidGroup: 'email'
            },
            {
                id: 5,
                title: 'Welcome back home',
                androidGroup: 'email'
            }
        ]);
    } catch (error) {
        console.error(error);
    }
}

groupingExample();
```

<p style="text-align: center;">
    <img src="images/android-stack.png" alt="Grouped Android notifications">
</p>

## Android Channels

A channel represents a category such as reminders or messages. On Android 8 and newer, sound, vibration, lights, and importance belong to the channel, rather than to each individual notification.

Choose a stable channel ID and a name the user can recognize in system settings. Set sound, vibration, and importance when the channel is first created. Changing these options in a later [`schedule()`](#schedule), [`createChannel()`](#createchannel), or [`setDefaults()`](#setdefaults) call does not override an existing channel's settings. Users control these settings after creation. Android still allows the channel name and description to be updated. See [Android: Create and manage notification channels](https://developer.android.com/develop/ui/views/notifications/channels).

On Android 7, channel IDs do not select system channels; applicable sound, vibration, and priority settings are applied to individual notifications instead.


### Android Channel With a Custom Sound

Add your audio file to `www/audio/reminder.mp3` in your Cordova app, then rebuild the app so the file is packaged with it. Run this example after `deviceready`:

```js
async function androidChannelWithACustomSoundExample() {
    try {
        if (cordova.platformId === 'android') {
            const granted = await LocalNotifications.requestPermission();
            if (!granted) {
                console.log('Android: notification permission is denied.');
                return;
            }

            await LocalNotifications.schedule({
                id: 70,
                title: 'Appointment reminder',
                text: 'Your appointment starts soon.',
                androidChannelId: 'reminders_custom_sound',
                androidChannelName: 'Reminders',
                androidChannelDescription: 'Appointment reminders with a custom sound',
                sound: 'www/audio/reminder.mp3',
                trigger: { in: 10, unit: 'second' }
            });
        }
    } catch (error) {
        console.error(error);
    }
}

androidChannelWithACustomSoundExample();
```

On Android 8 and newer, [`schedule()`](#schedule) creates the channel automatically if needed and sets its sound. The default importance is [`IMPORTANCE_DEFAULT`](#property-androidchannelimportance), so it does not need to be specified. Expect the notification in the notification drawer. For a heads-up banner, create a new channel with [`IMPORTANCE_HIGH`](#property-androidchannelimportance), subject to the user's settings. Each notification selects that channel using the same [`androidChannelId`](#property-androidchannelid). The [`sound`](#property-sound) on the notification also supports Android 7, which has no channels.

If you already created this channel ID with another sound (or without sound), changing the code will not replace its sound. Deleting the channel and recreating it with the same ID also restores its previous settings; see [Android: deleteNotificationChannel](https://developer.android.com/reference/android/app/NotificationManager#deleteNotificationChannel(java.lang.String)). During development, test with a new channel ID. In a released app, respect the user's channel settings; users can change the sound or disable the channel in Android settings. App notification permission alone does not guarantee that the channel is audible: channel settings, silent mode, volume, and Do Not Disturb can affect it.

Separate [`createChannel()`](#createchannel) calls are useful when preparing categories before posting notifications. See [sound](#property-sound) for other supported sound sources.

### Channel Groups

Channel groups organize channels in Android's notification settings, for example by account or household. They are different from [notification grouping](#grouping), which bundles posted notifications in the notification drawer. The plugin does not create a default group; channels remain ungrouped unless you assign one.

Create a group first, then pass its ID as [`androidChannelGroupId`](#channel-groups) when creating a channel or scheduling a notification. Await group creation so the group exists before scheduling the notification:

```js
async function channelGroupsExample() {
    try {
        if (cordova.platformId === 'android') {
            const supported = await LocalNotifications.createChannelGroup({
                id: 'household',
                name: 'Household',
                description: 'Reminders for this household'
            });
            if (!supported) return; // Channel groups require Android 8 or newer.

            await LocalNotifications.schedule({
                id: 50,
                title: 'Collection reminder',
                text: 'Put out the recycling bin tonight.',
                androidChannelId: 'recycling',
                androidChannelName: 'Recycling',
                androidChannelGroupId: 'household',
                trigger: { in: 30, unit: 'minute' }
            });
        }
    } catch (error) {
        console.error(error);
    }
}

channelGroupsExample();
```

The group must already exist when using [`androidChannelGroupId`](#channel-groups). On Android 7 this property is ignored because channels and channel groups are unsupported. On iOS, omit Android-specific options.

An existing ungrouped channel can be assigned to a group without resetting its sound or importance. Once a channel belongs to a group, Android does not allow moving it to another group; reusing its ID with another [`androidChannelGroupId`](#channel-groups) leaves the original group unchanged.

Groups are available from Android 8 (API 26). Android 9 (API 28) adds group descriptions and the ability to block an entire group. On Android 8, group queries return `description: null` and `blocked: false`. On Android 9 and newer, [getChannel](#getchannel) includes the actual group blocking status in `groupBlocked`.

Use [getChannelGroup](#getchannelgroup) to inspect a group, or [deleteChannelGroup](#deletechannelgroup) to delete it. Deleting a group also deletes every channel in it, affecting notifications that use those channels. Do not use deletion as a way to bypass the user's notification settings. Pending notification schedules are not canceled by this method; cancel or update them separately if needed.

See [Android: Create and Manage Notification Channels](https://developer.android.com/develop/ui/views/notifications/channels) for the platform behavior.


### Default Channel
If no channel is specified, the plugin uses these default channel settings:

```js
const defaultChannel = {
    androidChannelId: "default_channel",
    androidChannelName: "Default channel",
    androidChannelImportance: "IMPORTANCE_DEFAULT"
}
```

Use [setDefaults](#setdefaults) to select defaults for future calls, or pass channel properties when scheduling a notification or [creating a channel](#createchannel). These values configure a new channel; they do not reset an existing channel.

The default channel id was changed in version 1.1.0 from `default-channel-id` to `default_channel`.

### Create Channel by Posting a Notification
A channel can be created directly when posting a notification:

```js
async function createChannelByPostingANotificationExample() {
    try {
        await LocalNotifications.schedule({
            id: 1,
            title: 'My first notification',
            androidChannelId: "my_channel_01",
            androidChannelName: "My Channel Name"
        });
    } catch (error) {
        console.error(error);
    }
}

createChannelByPostingANotificationExample();
```

If you omit some channel properties the [default channel properties](#default-channel) will be used.

## Android: Schedule Exact Alarms
Since Android 12 notifications will be scheduled inexact by default. On Android 12 (API level 31) and higher, the system invokes the alarm within one hour of the supplied trigger time, unless any battery-saving restrictions are in effect such as battery saver or Doze. Most apps can schedule tasks and events using inexact alarms to complete several common use cases. If your app's core functionality depends on a precisely-timed alarm — such as for an alarm clock app or a calendar app — then it's OK to use an exact alarm instead.

See [Android documentation](https://developer.android.com/develop/background-work/services/alarms/schedule) for more information.

You have two options, to schedule exact alarms.

### Exact Alarms: User Grants Permission
You must add the [SCHEDULE_EXACT_ALARM](https://developer.android.com/reference/android/Manifest.permission#SCHEDULE_EXACT_ALARM) permission to `AndroidManifest.xml`. You can do this with your `config.xml`.

First add the Android xml namespace to your `widget` tag:

```xml
<widget ... xmlns:android="http://schemas.android.com/apk/res/android">
```

Then add the following [config-file](https://cordova.apache.org/docs/en/12.x/plugin_ref/spec.html#config-file) declaration to your `config.xml`:

```xml
<config-file target="AndroidManifest.xml" parent="/manifest">
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
</config-file>
```

This tells Android that your app wants to have the permission to schedule exact alarms.

|      |      |
| :--- | :--- |
| <img width="320" src="images/android-alarms-and-reminders-in-app-settings.png"  alt="Alarms and reminders entry in Android app settings" /> | After declaring `SCHEDULE_EXACT_ALARM` as permission, your app have a new entry in the app settings called `Alarms & reminders`, where the user can enable/disable exact alarms. |
| <img width="320" src="images/android-alarms-and-reminders-setting.png"  alt="Android exact-alarm permission setting" /> | Clicking on this entry will open the setting to enable/disable exact alarms. This screen will also been shown if you call [openAlarmSettings](#openalarmsettings) |

Starting with Android 14, `SCHEDULE_EXACT_ALARM` is denied by default for most newly installed apps targeting Android 13 (API 33) or newer. Exemptions and upgrade history can affect the initial status, so always read the current value with [canScheduleExactAlarms](#canscheduleexactalarms). If permission is needed, explain why and offer [openAlarmSettings](#openalarmsettings) to open "Alarms & reminders". You can use the [resume](https://cordova.apache.org/docs/en/12.x/cordova/events/events.html#resume) event of Cordova to check if exact alarms are permitted by [canScheduleExactAlarms](#canscheduleexactalarms). If you have already posted inexact alarms, before the user granted the exact alarm permission, inexact alarms will be automatically rescheduled by this plugin as exact alarms. The downside is, when the user revokes the exact alarm permission, your app will be killed and all exact alarms will be canceled without rescheduling them as inexact alarms. You have to reschedule them the next time the user starts your app. You can read everything about it in the [Android documentation](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms).

### Exact Alarms: Define Your App as a Calendar or Alarm Clock App
This is a very special case you should think about. When you declare your app as a calendar or alarm clock app, the app have to fullfill the requirements and must be approved by Google in the Play Store. Google could remove the app from the store if the app is found to be misusing the permission.

Calendar or alarm clock apps need to send calendar reminders, wake-up alarms, or alerts when the app is no longer running. These apps can request the [USE_EXACT_ALARM](https://developer.android.com/reference/android/Manifest.permission#USE_EXACT_ALARM) permission. The `USE_EXACT_ALARM` permission will be granted on install, and apps holding this permission will be able to schedule exact alarms just like apps with the `SCHEDULE_EXACT_ALARM` permission. The advantage is, that this permission can't be revoked by the user.

To declare the `USE_EXACT_ALARM` permission in the `AndroidManifest.xml`, you can do this with your `config.xml`.

First add the Android xml namespace to your `widget` tag:

```xml
<widget ... xmlns:android="http://schemas.android.com/apk/res/android">
```

Then add the following [config-file](https://cordova.apache.org/docs/en/12.x/plugin_ref/spec.html#config-file) declaration to your `config.xml`:

```xml
<config-file target="AndroidManifest.xml" parent="/manifest">
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" android:maxSdkVersion="32" />
    <uses-permission android:name="android.permission.USE_EXACT_ALARM" />
</config-file>
```

The permission `SCHEDULE_EXACT_ALARM` must be declared to be backward compatible with Android 12. This is why the permission is limited by `android:maxSdkVersion="32"`, see [StackOverflow](https://stackoverflow.com/questions/73972021/android-permission-schedule-exact-alarm-required-with-use-exact-alarm-for-alarm) or the documentation of [USE_EXACT_ALARM](https://developer.android.com/reference/android/Manifest.permission#USE_EXACT_ALARM).

The permission `USE_EXACT_ALARM` exists since Android 13 and will be used from then on.

## Events

The following events are supported: `add`, [`trigger`](#triggers), `click`, [`clear`](#methods), [`cancel`](#methods), [`update`](#methods), `clearall` and `cancelall`. Clicks on actions will trigger an event for the action id.

### Subscribe to an Event

```js
LocalNotifications.on('click', (notification, event) => {
    // A notification was clicked
});
```

### Subscribe to an Action Event

If you want to listen when an action was clicked or an input was made, you have to subscribe to the action id:

Example:

```js
async function subscribeToAnActionEventExample() {
    try {
        // Define an action group with the action ids 'YES_ACTION' and 'NO_ACTION'
        await LocalNotifications.addActions('YES_NO_CATEGORY', [
            {
                id: 'YES_ACTION',
                title: 'Yes'
            },
            {
                id: 'NO_ACTION',
                title: 'No'
            }
        ]);

        // Subscribe to the action click event for 'YES_ACTION'
        LocalNotifications.on('YES_ACTION', (notification, event) => {
            // yes action was clicked
        });
    } catch (error) {
        console.error(error);
    }
}

subscribeToAnActionEventExample();
```

__Note:__
A click on an action will **not** open the app by default. In Android, the event will be hold back in a background process of the app to wait for the next time the app starts, but could be lost, if the system kills the app background process. To avoid this, define the action with property `launch: true`.

#### Content of `event` Parameter

The `event` parameter of the event callback can contain the following properties:

| Property     | Type         | Android | iOS | Description |
| :----------- | :----------- | :------ | :-- | :---------- |
| event        | String       | x       | x   | Contains the event name like `click`, [`clear`](#methods) or the action id, if an action was clicked. |
| foreground   | Boolean      | x       | x   | If the app was in foreground, when the event was fired. |
| queued       | Boolean      | x       | x   | If the event was hold, because `deviceready` was not yet fired. |
| notification | int          | x       | x   | Notification id |
| text         | String       | x       | x   | Contains the input data of a user made to an input action. |

### Unsubscribe From an Event

To unsubscribe from an event, you have to use the same callback you used for subscribing to the event.

Example:

```js
const clickEventCallback = (notification, event) => {
    // Click event was triggered
};

// Register to the click event with the given callback
LocalNotifications.on('click', clickEventCallback);

// Unregister from the click event
LocalNotifications.un('click', clickEventCallback);
```

### Fire Manually

Not an official interface, however its possible to manually fire events.

```js
LocalNotifications.fireEvent(event, ...args);
```

## Launch Details

Check the `launchDetails` to find out if the app was launched by clicking on a notification.

```js
document.addEventListener('deviceready', function () {
    console.log(LocalNotifications.launchDetails);
}, false);
```

It might be possible that the underlying framework like __Ionic__ is not compatible with the launch process defined by cordova. With the result that the plugin fires the click event on app start before the app is able to listen for the events.

Therefore its possible to fire the queued events manually by defining a global variable.

```js
window.skipLocalNotificationReady = true;
```

Once the app and Ionic is ready, you can fire the queued events manually.

```js
LocalNotifications.fireQueuedEvents();
```

## Methods

Most methods that communicate with the native platform are asynchronous. Use `await` to receive their results or wait for an operation to complete. The examples run after `deviceready`; each self-contained example catches rejected Promises.

[`getDefaults()`](#getdefaults) returns a value synchronously. [`setDefaults()`](#setdefaults), [`on()`](#methods), and [`un()`](#methods) are synchronous JavaScript operations.

```js
async function methodsExample() {
    try {
        const pending = await LocalNotifications.getScheduled();
        console.log('Pending notifications:', pending);

        await LocalNotifications.cancel(10);
        console.log('Notification 10 canceled.');
    } catch (error) {
        console.error(error);
    }
}

methodsExample();
```

Asynchronous methods return a Promise. Use `await` inside an `async` function and handle failures with `try` / `catch`:

```js
async function methodsExample2() {
    try {
        if (!await LocalNotifications.requestPermission()) {
            console.log('Notification permission was denied.');
            return;
        }
        await LocalNotifications.schedule({
            id: 1,
            title: 'Appointment reminder',
            text: 'Your appointment starts soon.',
            trigger: { in: 10, unit: 'minute' }
        });
    } catch (error) {
        console.error('Could not schedule the reminder:', error);
    }
}

methodsExample2();
```

The Promise resolves with the operation result. Native failures and JavaScript validation errors reject it. Permission denial (`false`) and missing channels (`null`) are normal fulfilled results. `get()` without arguments returns all notifications. For scheduling options, use `schedule(options, { skipPermission: true })` or `update(options, { skipPermission: true })`.

Synchronous methods such as [`getDefaults()`](#getdefaults) and [`setDefaults()`](#setdefaults), and event registration through `on()` / `un()`, keep their existing behavior.

Native scheduling failures reject the Promise. A batch stops at its first failed request; earlier successful operations are not rolled back. On Android, failures can include invalid channel/group or alarm settings, denied alarm or sound access, or system limits (commonly 500 alarms per app, depending on the device). A blocked channel is a normal system setting and is not itself a scheduling exception. On iOS, scheduling and updating wait for the native completion handlers, and authorization errors also reject the Promise.

In the table, **pending** means scheduled for future delivery; **delivered** means already posted by the system. `x` indicates platform support and `—` means the method is platform-specific.

The return type column shows the value you receive after `await`. `void` means the operation completes without a result value. Methods marked **synchronous** return their value directly.

| Method | Android | iOS | Return type | Description |
| :----- | :------ | :-- | :---------- | :---------- |
| [addActions](#addactions) | x | x | `void` | Register a reusable action group. See [Actions](#actions). |
| [cancel](#cancel) | x | x | `void` | Remove notifications and cancel their pending delivery. Accepts an ID or array of IDs. |
| [cancelAll](#cancelall) | x | x | `void` | Remove all notifications and cancel all pending delivery. |
| [canScheduleExactAlarms](#canscheduleexactalarms) | x | — | `boolean` | Check whether exact alarms are permitted. |
| [clear](#clear) | x | x | `void` | Dismiss delivered notifications without canceling pending delivery. Accepts an ID or array of IDs. |
| [clearAll](#clearall) | x | x | `void` | Dismiss all delivered notifications without canceling pending delivery. |
| [createChannel](#createchannel) | x | — | `void` | Create an Android notification channel. |
| [createChannelGroup](#createchannelgroup) | x | — | `boolean` | Create or update an Android notification channel group. |
| [getChannelGroup](#getchannelgroup) | x | — | `object` or `null` | Read a channel group and its channel IDs. |
| [deleteChannelGroup](#deletechannelgroup) | x | — | `boolean` | Delete a group and all of its channels. |
| [getChannel](#getchannel) | x | — | `object` or `null` | Read current Android channel settings without creating or changing the channel. |
| [deleteChannel](#deletechannel) | x | — | `void` | Delete an Android channel by ID. |
| [fireEvent](#fireevent) | x | x | `undefined` (synchronous) | Invoke JavaScript event listeners synchronously; does not post a notification. |
| [getKey](#getkey) | x | x | `string` or `undefined` (synchronous) | Find the first matching key in a JavaScript object; utility method. |
| [fireQueuedEvents](#firequeuedevents) | x | x | `undefined` (synchronous) | Deliver queued events after listeners are registered. Normally called automatically; see [Launch Details](#launch-details). |
| [get](#get) | x | x | `get(id)` resolves to an `object`, `undefined` (Android) or `null` (iOS). `get(ids)` and `get()` resolve to `object[]`. | Retrieve one notification by ID, or an array of notifications by an array of IDs. |
| [getAll](#getall) | x | x | `object[]` | Retrieve all pending and delivered notifications. |
| [getDefaults](#getdefaults) | x | x | `object` (synchronous) | Return current property defaults synchronously. |
| [getIds](#getids) | x | x | `number[]` | Retrieve the IDs of all pending and delivered notifications. |
| [getScheduled](#getscheduled) | x | x | `object[]` | Retrieve pending notifications. |
| [getScheduledIds](#getscheduledids) | x | x | `number[]` | Retrieve the IDs of pending notifications. |
| [getTriggered](#gettriggered) | x | x | `object[]` | Retrieve delivered notifications. |
| [getTriggeredIds](#gettriggeredids) | x | x | `number[]` | Retrieve the IDs of delivered notifications. |
| [getType](#gettype) | x | x | `string` | Retrieve the state of an ID: `scheduled`, `triggered`, or `unknown`. |
| [getUnusedAppRestrictionsStatus](#getunusedapprestrictionsstatus) | x | — | `number` | Retrieve the Android unused-app restrictions status. |
| [hasActions](#hasactions) | x | x | `boolean` | Check whether an action group is registered. |
| [hasPermission](#haspermission) | x | x | `boolean` | Check notification permission without requesting it. |
| [hasType](#hastype) | x | x | `boolean` | Check whether a notification matches the requested state. |
| [iOSClearBadge](#iosclearbadge) | — | x | `void` | Clear the app icon badge. |
| [isPresent](#ispresent) | x | x | `boolean` | Check whether an ID belongs to a pending or delivered notification. |
| [isScheduled](#isscheduled) | x | x | `boolean` | Check whether an ID belongs to a pending notification. |
| [isTriggered](#istriggered) | x | x | `boolean` | Check whether an ID belongs to a delivered notification. |
| [on](#on) | x | x | `undefined` (synchronous) | Register a listener for an [event](#events). |
| [openAlarmSettings](#openalarmsettings) | x | — | `void` | Open the exact alarm settings on Android 12 and newer. |
| [openManageUnusedAppRestrictions](#openmanageunusedapprestrictions) | x | — | `number` (Android activity result code) | Open the unused-app restriction settings. |
| [openNotificationSettings](#opennotificationsettings) | x | x | `void` | Open notification settings on Android 8 and newer, or app settings on iOS. |
| [removeActions](#removeactions) | x | x | `void` | Remove a registered action group by ID. |
| [requestPermission](#requestpermission) | x | x | `boolean` | Request notification permission and return the current grant status. |
| [schedule](#schedule) | x | x | `boolean` | Schedule one notification object or an array of notification objects. |
| [setDefaults](#setdefaults) | x | x | `undefined` (synchronous) | Change property defaults synchronously for subsequent calls. |
| [un](#un) | x | x | `undefined` (synchronous) | Unregister an [event](#events) listener. |
| [update](#update) | x | x | `boolean` | Update existing notifications by ID. Accepts an object or array of objects. |

### update

`update(options, args)`.

Update existing notifications by numeric ID. Accepts one object or an array; each object must contain `id`. Unknown IDs are ignored. Unspecified properties remain unchanged. The optional `args` supports `skipPermission` as described under [schedule](#schedule).

On iOS, a one-time notification scheduled with `trigger.in` keeps its original delivery time when an update omits `trigger`. For example, if you schedule a notification for 30 minutes from now and edit its text 10 minutes later, it is still due in 20 minutes. The plugin stores the original delivery time in `relativeTriggerDate` in the native notification’s `userInfo` for this case. This field is internal to the iOS plugin. Apps configure delivery through `trigger`, and the plugin omits the internal field from notification options returned to JavaScript. Supplying a new `trigger` replaces the previous schedule on iOS.

On Android, this merges stored options and refreshes a currently displayed notification; changing `trigger` does not recalculate an already scheduled alarm. To change delivery time consistently across platforms, call [schedule](#schedule) with the same ID and the complete new options instead.

Resolves to the current app-level notification permission status. Permission denial is `false`; native failures reject the Promise. On iOS, completion waits for native update requests.

```js
async function updateExample() {
    try {
        await LocalNotifications.update({ id: 1, title: 'Updated reminder', text: 'The appointment time has changed.' });
    } catch (error) {
        console.error(error);
    }
}

updateExample();
```

### clear

`clear(ids)`.

Dismiss currently displayed notifications by numeric ID or an array of IDs. Future occurrences of recurring notifications remain scheduled. Unknown IDs are ignored.

Use this method for displayed notifications. On Android, clearing a final occurrence removes its saved data even if its ID is only pending; this can prevent later delivery without explicitly canceling the alarm. Use [cancel](#cancel) to manage pending notifications.

Resolves without a result value after the native operation completes. Native failures reject the Promise.

```js
async function clearExample() {
    try {
        const displayedIds = await LocalNotifications.getTriggeredIds();
        await LocalNotifications.clear(displayedIds);
    } catch (error) {
        console.error(error);
    }
}

clearExample();
```

### clearAll

`clearAll()`.

Dismiss all displayed notifications without canceling their future alarms or repetitions. Use [cancelAll](#cancelall) to remove both pending and displayed notifications.

Resolves without a result value after the native operation completes. Native failures reject the Promise.

```js
async function clearAllExample() {
    try {
        await LocalNotifications.clearAll();
    } catch (error) {
        console.error(error);
    }
}

clearAllExample();
```

### cancel

`cancel(ids)`.

Cancel pending delivery and dismiss displayed notifications for a numeric ID or an array of IDs. Stored notification data is removed. Unknown IDs are ignored.

Resolves without a result value after the native operation completes. Native failures reject the Promise.

```js
async function cancelExample() {
    try {
        await LocalNotifications.cancel([1, 2]);
    } catch (error) {
        console.error(error);
    }
}

cancelExample();
```

### cancelAll

`cancelAll()`.

Cancel all pending notifications and dismiss all displayed notifications managed by the plugin. On iOS this also clears the app icon badge.

Resolves without a result value after the native operation completes. Native failures reject the Promise.

```js
async function cancelAllExample() {
    try {
        await LocalNotifications.cancelAll();
    } catch (error) {
        console.error(error);
    }
}

cancelAllExample();
```

### get

`get(id), get(ids), or get()`.

Read notification options. A numeric ID returns a single options object; an array returns the matching options objects, omitting missing IDs. Without arguments, the Promise returns all notifications. An explicit empty array returns an empty selection.

A missing single ID returns no options object (Android: no result value; iOS: `null`). Check the result before reading its properties. Native failures reject the Promise.

See the JSON example in [Notification Records](#notification-records).

```js
async function getExample() {
    try {
        const notification = await LocalNotifications.get(1);
        if (notification != null) console.log(notification.title);
        const selected = await LocalNotifications.get([1, 2]);
        const all = await LocalNotifications.get();
    } catch (error) {
        console.error(error);
    }
}

getExample();
```

### getAll

`getAll()`.

Read all pending and displayed notifications as an array of saved options objects. Returns an empty array when none match. These are plugin notification records, not arbitrary notifications posted by other apps.

Native failures reject the Promise.

See the JSON example in [Notification Records](#notification-records).

```js
async function getAllExample() {
    try {
        const notifications = await LocalNotifications.getAll();
        console.log(notifications);
    } catch (error) {
        console.error(error);
    }
}

getAllExample();
```

### getScheduled

`getScheduled()`.

Read pending notifications as an array of saved options objects. Returns an empty array when none match. These are plugin notification records, not arbitrary notifications posted by other apps. On Android, a stored record that is not currently displayed is classified as scheduled; this is not proof that an alarm is still pending or will be delivered.

Native failures reject the Promise.

See the JSON example in [Notification Records](#notification-records).

```js
async function getScheduledExample() {
    try {
        const notifications = await LocalNotifications.getScheduled();
        console.log(notifications);
    } catch (error) {
        console.error(error);
    }
}

getScheduledExample();
```

### getTriggered

`getTriggered()`.

Read currently displayed notifications as an array of saved options objects. Returns an empty array when none match. These are plugin notification records, not arbitrary notifications posted by other apps.

Native failures reject the Promise.

See the JSON example in [Notification Records](#notification-records).

```js
async function getTriggeredExample() {
    try {
        const notifications = await LocalNotifications.getTriggered();
        console.log(notifications);
    } catch (error) {
        console.error(error);
    }
}

getTriggeredExample();
```

### getIds

`getIds()`.

Read the numeric IDs of all pending and displayed notifications. Resolves to an array of numbers, or `[]` when none match. See [getScheduled](#getscheduled) for Android state-classification details.

```js
async function getIdsExample() {
    try {
        const ids = await LocalNotifications.getIds();
        console.log(ids);
    } catch (error) {
        console.error(error);
    }
}

getIdsExample();
```

### getScheduledIds

`getScheduledIds()`.

Read the numeric IDs of pending notifications. Resolves to an array of numbers, or `[]` when none match. See [getScheduled](#getscheduled) for Android state-classification details.

```js
async function getScheduledIdsExample() {
    try {
        const ids = await LocalNotifications.getScheduledIds();
        console.log(ids);
    } catch (error) {
        console.error(error);
    }
}

getScheduledIdsExample();
```

### getTriggeredIds

`getTriggeredIds()`.

Read the numeric IDs of currently displayed notifications. Resolves to an array of numbers, or `[]` when none match. See [getScheduled](#getscheduled) for Android state-classification details.

```js
async function getTriggeredIdsExample() {
    try {
        const ids = await LocalNotifications.getTriggeredIds();
        console.log(ids);
    } catch (error) {
        console.error(error);
    }
}

getTriggeredIdsExample();
```

### getType

`getType(id)`.

Read the plugin state of a numeric notification ID. Resolves to `scheduled`, `triggered` (currently displayed), or `unknown` (not found). A missing ID is a normal result, not an error. See [getScheduled](#getscheduled) for Android state-classification details.

```js
async function getTypeExample() {
    try {
        const type = await LocalNotifications.getType(1);
        console.log(type);
    } catch (error) {
        console.error(error);
    }
}

getTypeExample();
```

### isPresent

`isPresent(id)`.

Check whether a numeric notification ID is known as pending or displayed. Resolves to a boolean; missing IDs return `false`. This checks notification state, not app permission or channel settings.

```js
async function isPresentExample() {
    try {
        const result = await LocalNotifications.isPresent(1);
        console.log(result);
    } catch (error) {
        console.error(error);
    }
}

isPresentExample();
```

### isScheduled

`isScheduled(id)`.

Check whether a numeric notification ID is classified as pending. Resolves to a boolean; missing IDs return `false`. This checks notification state, not app permission or channel settings.

```js
async function isScheduledExample() {
    try {
        const result = await LocalNotifications.isScheduled(1);
        console.log(result);
    } catch (error) {
        console.error(error);
    }
}

isScheduledExample();
```

### isTriggered

`isTriggered(id)`.

Check whether a numeric notification ID is currently displayed. Resolves to a boolean; missing IDs return `false`. This checks notification state, not app permission or channel settings.

```js
async function isTriggeredExample() {
    try {
        const result = await LocalNotifications.isTriggered(1);
        console.log(result);
    } catch (error) {
        console.error(error);
    }
}

isTriggeredExample();
```

### hasType

`hasType(id, type)`.

Compare a numeric notification ID's state with `scheduled`, `triggered`, or `unknown`. Resolves to a boolean. Unlike [isPresent](#ispresent), `hasType(id, 'unknown')` returns `true` for a missing ID.

```js
async function hasTypeExample() {
    try {
        const missing = await LocalNotifications.hasType(1, 'unknown');
        console.log('Notification is unknown:', missing);
    } catch (error) {
        console.error(error);
    }
}

hasTypeExample();
```

### addActions

`addActions(actionsGroupId, actions)`.

Register a reusable action group. `actionsGroupId` is a string; `actions` is an array of action definitions. Await registration before scheduling notifications that use the ID as their `actions` property. Action groups are distinct from Android channel groups. See [Actions](#actions) for platform-specific action properties.

Resolves without a result value. Handle button presses with [on](#on).

```js
async function addActionsExample() {
    try {
        await LocalNotifications.addActions('reminder_actions', [
            { id: 'OPEN_REMINDER', title: 'Open reminder' }
        ]);
    } catch (error) {
        console.error(error);
    }
}

addActionsExample();
```

### removeActions

`removeActions(actionsGroupId)`.

Remove a registered action group by its string ID. This does not cancel the notifications that refer to it. Use [cancel](#cancel) separately when those notifications should also be removed.

Resolves without a result value.

```js
async function removeActionsExample() {
    try {
        await LocalNotifications.removeActions('reminder_actions');
    } catch (error) {
        console.error(error);
    }
}

removeActionsExample();
```

### hasActions

`hasActions(actionsGroupId)`.

Check whether an action group with the supplied string ID is registered. Resolves to `true` or `false`; this does not check whether a particular notification currently shows its buttons.

```js
async function hasActionsExample() {
    try {
        const registered = await LocalNotifications.hasActions('reminder_actions');
        console.log('Action group registered:', registered);
    } catch (error) {
        console.error(error);
    }
}

hasActionsExample();
```

### on

`on(event, listener)`.

Register a function for a plugin event. `event` is a string; `listener` receives the event arguments. Register listeners after `deviceready`. This method is synchronous and does not return a Promise. See [Events](#events) for event names and payloads.

```js
const handleClick = (notification, event) => {
    console.log('Notification clicked:', notification.id, event);
};
LocalNotifications.on('click', handleClick);
```

### un

`un(event, listener)`.

Remove a listener using the same event name and function reference passed to [on](#on). An event with no listeners is ignored. This method is synchronous and does not return a Promise.

```js
const handleClick = (notification) => console.log(notification.id);
LocalNotifications.on('click', handleClick);
LocalNotifications.un('click', handleClick);
```

### fireEvent

`fireEvent(event, ...args)`.

Invoke registered JavaScript listeners synchronously with the supplied arguments. This does not post a system notification or trigger native notification actions. It is useful for testing event handlers. See [Fire Manually](#fire-manually).

Returns no value and does not return a Promise.

```js
LocalNotifications.fireEvent('click', { id: 1, data: { appointmentId: 42 } }, { foreground: true });
```

### fireQueuedEvents

`fireQueuedEvents()`.

Ask the native plugin to deliver queued events after listeners have been registered. Normally the plugin calls this automatically at `deviceready`. Manual use requires the setup in [Launch Details](#launch-details), including `window.skipLocalNotificationReady` before initialization.

Returns no value and does not return a Promise. Event listeners receive the queued events; this call does not wait for their delivery.

```js
LocalNotifications.fireQueuedEvents();
```

### getKey

`getKey(object, value)`.

JavaScript utility used by the plugin to find the first object key whose value strictly equals `value`. It does not access notifications or native settings. Applications normally do not need it.

Returns a string, or `undefined` if no value matches. This method is synchronous.

```js
const name = LocalNotifications.getKey({ normal: 3, high: 4 }, 4);
console.log(name); // 'high'
```

### schedule

Schedule one notification object or an array of notification objects. See [Quick Start](#basics) and [Notification Examples](#notification-examples) for complete examples.

`schedule(options, args)`. The `args` object is optional. A missing channel is created automatically using the supplied channel properties or the default channel settings.

The Promise resolves with the permission status after native scheduling completes. A `true` result means app-level permission is granted. It can also be returned when all requested timestamps were skipped as expired. A `false` result means app-level notification permission was denied. Native errors and invalid option values reject the Promise. On Android, unknown string values for [`androidChannelImportance`](#property-androidchannelimportance) reject with `TypeError` before a native request is sent. For immediate delivery and past timestamps, see [Triggers](#triggers).

See [Notification Records](#notification-records) for an example of the saved options returned by query methods.

### canScheduleExactAlarms
<img src="images/android-icon.svg" width="16" alt="Android"> Android only

Checks whether Android currently allows exact alarms. Without this permission, the plugin uses inexact scheduling; delivery may be delayed, depending on system and power-saving conditions.
- On Android 11 and older, the Promise always resolves to `true`.
- On Android 12 and newer, check the returned status rather than assuming a default. Android 14 denies this permission by default for most new installations targeting API 33 or newer; see [exact alarm permission](#exact-alarms-user-grants-permission).


`canScheduleExactAlarms()`. Resolves to a boolean. This is separate from notification permission.

```js
async function canScheduleExactAlarmsExample() {
    try {
        const allowed = await LocalNotifications.canScheduleExactAlarms();
        console.log('Exact alarms allowed:', allowed);
    } catch (error) {
        console.error(error);
    }
}

canScheduleExactAlarmsExample();
```

### createChannel
<img src="images/android-icon.svg" width="16" alt="Android"> Android only

Creates an Android notification channel if it does not already exist. Reusing its ID does not reset its sound, vibration, or importance. See [Android channels](#android-channels).
If a notification does not specify an [androidChannelId](#property-androidchannelid), the [default channel](#default-channel) is used.

To post a notification to this channel, pass its [androidChannelId](#property-androidchannelid) to [`schedule()`](#schedule).

Channel configuration example:

```js
async function createChannelExample() {
    try {
        await LocalNotifications.createChannel({
            androidChannelId: "my_channel_01", // string, to separate something in the id, use "_" instead of "-"
            androidChannelName: "My Channel Name", // string, defaults to "Default Channel"
            androidChannelDescription: "Description of channel", // string (optional)
            androidChannelImportance: "IMPORTANCE_DEFAULT", // string (optional)
            androidChannelEnableLights: true, // boolean (optional), default is false
            androidChannelEnableVibration: true, // boolean (optional), default is false
            sound: 'www/audio/ring.mp3', // string (optional)
            androidChannelSoundUsage: 5 // int (optional), default is USAGE_NOTIFICATION
        });
        console.log('Channel creation completed.');
    } catch (error) {
        console.error(error);
    }
}

createChannelExample();
```

Await the returned Promise when the next operation depends on channel creation having completed. You do not need a separate [`createChannel()`](#createchannel) call when scheduling: [`schedule()`](#schedule) creates the selected channel automatically if needed, as shown in the [combined platform example](#one-notification-with-platform-specific-options).

Property documentation:
- [androidChannelId](#property-androidchannelid)
- [androidChannelImportance](#property-androidchannelimportance)
- [androidChannelEnableLights](#property-androidchannelenablelights)
- [androidChannelEnableVibration](#property-androidchannelenablevibration)
- [sound](#property-sound)
- [androidChannelSoundUsage](#property-androidchannelsoundusage)

### createChannelGroup

Android 8 and newer. Creates a notification channel group or updates its name and description. Existing channels and the user's blocked setting are preserved.

`createChannelGroup({ id, name, description })`.

- `id` and `name` must be non-empty strings.
- `description` is a string or `null`; it is supported on Android 9 and newer. Omitting it clears the description when updating a group.
- The Promise resolves to `true` on Android 8 and newer, or `false` on Android 7 and iOS.

See [Channel Groups](#channel-groups) for a complete example. Native failures reject the Promise.





```js
async function createChannelGroupExample() {
    try {
        const supported = await LocalNotifications.createChannelGroup({ id: 'household', name: 'Household' });
        console.log('Channel groups supported:', supported);
    } catch (error) {
        console.error(error);
    }
}

createChannelGroupExample();
```

### getChannelGroup

Android 8 and newer. Reads a group's current settings without creating or changing it.

```js
async function getChannelGroupExample() {
    try {
        const group = await LocalNotifications.getChannelGroup('household');
        if (group === null) return;
        console.log('Group:', group.name);
        console.log('Blocked:', group.blocked);
        console.log('Channel IDs:', group.channelIds);
    } catch (error) {
        console.error(error);
    }
}

getChannelGroupExample();
```

`getChannelGroup(groupId)`. `groupId` must be a non-empty string. The Promise resolves to `null` for a missing or deleted group, on Android 7, or on iOS. Otherwise the Promise resolves to:

| Field | Type | Meaning |
| :---- | :--- | :------ |
| `id` | string | Group ID. |
| `name` | string | Current user-visible name. |
| `description` | string or null | Group description; `null` on Android 8. |
| `blocked` | boolean | Whether the user has blocked the group. Supported on Android 9 and newer; otherwise `false`. |
| `channelIds` | string[] | IDs of the group's current, non-deleted channels. |

Native failures reject the Promise. Group blocking is separate from app permission and individual channel blocking; [getChannel](#getchannel) provides their combined status in `enabled` as well as the individual fields.


### deleteChannelGroup

Android 8 and newer. **Deletes the group and all channels belonging to it.** This can remove their posted notifications. Pending notification schedules are not canceled; cancel or update them separately when removing a group your reminders use.

```js
async function deleteChannelGroupExample() {
    try {
        const supported = await LocalNotifications.deleteChannelGroup('household');
        if (supported) console.log('Group and its channels deleted.');
    } catch (error) {
        console.error(error);
    }
}

deleteChannelGroupExample();
```

`deleteChannelGroup(groupId)`. `groupId` must be a non-empty string. Deleting an unknown group has no effect. The Promise resolves to `true` on Android 8 and newer, or `false` on Android 7 and iOS. Native failures reject the Promise.


### getChannel

Android 8 and newer. Reads the current system settings of a notification channel, including changes made by the user. This method does not create, restore, or modify a channel.

```js
async function getChannelExample() {
    try {
        const channel = await LocalNotifications.getChannel('appointment_reminders');
        if (channel === null) {
            // The channel does not exist yet, was deleted, or channels are unsupported.
            // schedule() can create it when needed. This does not mean permission was denied.
            return;
        }

        if (!channel.enabled) {
            console.log('Notifications are disabled for the app, channel, or channel group.');
        } else {
            console.log('Channel importance:', channel.importance);
            console.log('Configured sound:', channel.sound);
        }
    } catch (error) {
        console.error(error);
    }
}

getChannelExample();
```

`getChannel(channelId)`. `channelId` must be a non-empty string. Native failures reject the Promise.

The Promise resolves to `null` when the channel does not exist (including a deleted channel), on Android 7, or on iOS. When channels are supported, a missing channel is different from an existing blocked channel. In particular, the default channel may not exist until a notification first creates it.

For an existing channel, the Promise resolves to:

| Field | Type | Meaning |
| :---- | :--- | :------ |
| `id` | string | Channel ID. |
| `name` | string | Current user-visible channel name. |
| `description` | string or null | Channel description. |
| `importance` | number | Current Android importance: `0` = none, `1` = minimum, `2` = low, `3` = default, `4` = high, `5` = maximum. |
| `enabled` | boolean | Combined status: `appNotificationsEnabled && !blocked && !groupBlocked`. `true` means none of these three settings blocks notifications; it does not guarantee sound or delivery. |
| `blocked` | boolean | `true` when the channel importance is `IMPORTANCE_NONE` (`0`). This field does not include app-level or group-level blocking. |
| `appNotificationsEnabled` | boolean | Current app-level notification status, also checked by [`hasPermission()`](#haspermission). |
| `groupId` | string or null | Channel group ID, if assigned. |
| `groupBlocked` | boolean | Whether the channel's group is blocked. Group blocking is available on Android 9 and newer; otherwise `false`. |
| [`sound`](#property-sound) | string or null | Configured Android sound URI, or `null` if no sound is configured. This is a system URI, not the original plugin resource path. |
| `vibration` | boolean | Whether vibration is enabled for the channel. |
| `lights` | boolean | Whether notification lights are enabled for the channel. Device support varies. |
| `showBadge` | boolean | Whether the channel allows notification badges. Launcher support varies. |

These settings describe notification configuration, not a delivery guarantee. An unblocked channel may still be silent or delayed because of its importance, Do Not Disturb, device capabilities, or power-saving settings. Use [openNotificationSettings](#opennotificationsettings) to help the user review settings; the query does not bypass their choices.

See [Android Channels](#android-channels), [NotificationChannel](https://developer.android.com/reference/android/app/NotificationChannel), and [NotificationManager.getNotificationChannel](https://developer.android.com/reference/android/app/NotificationManager#getNotificationChannel(java.lang.String)).



### deleteChannel
<img src="images/android-icon.svg" width="16" alt="Android"> Android only

Deletes an Android notification channel by ID.

Example:

```js
async function deleteChannelExample() {
    try {
        await LocalNotifications.deleteChannel('my_channel_id');
        console.log('Channel deletion completed.');
    } catch (error) {
        console.error(error);
    }
}

deleteChannelExample();
```

Deleting a channel also removes its associated notifications. If you create a new channel with the same id, the deleted channel will be un-deleted with all of the same settings it had before it was deleted, see [NotificationManagerCompat.deleteNotificationChannel](https://developer.android.com/reference/androidx/core/app/NotificationManagerCompat#deleteNotificationChannel(java.lang.String))

### getDefaults

Returns the default values of all properties on each platform.

Example:

```js
LocalNotifications.getDefaults();
```

### getUnusedAppRestrictionsStatus

Returns the status of unused app restrictions also called [app hibernation](#app-hibernation--app-unused), which was introduced in Android 11 and is backported to Android 6 through the Google Play Store. From Android 6 to 11, only permissions gets revoked, what does not affect notifications, because notifications needs requesting permissions only since Android 13. But because since Android 12 also notifications get canceled, the status is relevant for Android 12 and later. When unused app restrictions are active, it will return `API_30_BACKPORT` (on Android 6 to 10), `API_30` on Android 11 or `API_31`on Android 12 and later. If it is disabled, `DISABLED` will be returned.

Sample:

```js
async function getUnusedAppRestrictionsStatusExample() {
    try {
        const status = await LocalNotifications.getUnusedAppRestrictionsStatus();
        const statusCodes = LocalNotifications.androidUnusedAppRestrictionsStatusCodes;
        if (status === statusCodes.API_31) {
            console.log('App hibernation is enabled.');
        }
    } catch (error) {
        console.error(error);
    }
}

getUnusedAppRestrictionsStatusExample();
```

Possible status codes:

| Name                    | Value     | Description             |
| :---------------------- | :-------- | ----------------------- |
| ERROR                   | 0         | The status of Unused App Restrictions could not be retrieved from this app e.g. if the user is in locked device boot mode. Check the logs for the reason. |
| FEATURE_NOT_AVAILABLE   | 1         | There are no available Unused App Restrictions for this app. This would happen on devices older then Android 6, but this plugin supports minimum Android 7. |
| DISABLED                | 2         | Any available Unused App Restrictions on the device are disabled for this app. In other words, this app is exempt from having its permissions automatically removed or being hibernated. |
| API_30_BACKPORT         | 3         | Unused App Restrictions introduced by Android API 30 (Android 11), and since made available on earlier (API 23-29 = Android 6 to 10) devices are enabled for this app: permission auto-reset. Note: This value is only used on API 29 (Android 10) or earlier devices. |
| API_30                  | 4         | Unused App Restrictions introduced by Android API 30 (Android 11) are enabled for this app: permission auto-reset. Note: This value is only used on API 30 (Android 11) or later devices. |
| API_31                  | 5         | Unused App Restrictions introduced by Android API 31 (Android 12) are enabled for this app: permission auto-reset and app hibernation. Note: This value is only used on API 31 (Android 12) or later devices. |

### hasPermission
Checks if the app has permissions to post notifications.

```js
async function hasPermissionExample() {
    try {
        const granted = await LocalNotifications.hasPermission();
        console.log('App notification permission:', granted);
    } catch (error) {
        console.error(error);
    }
}

hasPermissionExample();
```

### iOSClearBadge
Clears the badge.


`iOSClearBadge()`. iOS only. Resolves without a result value after clearing the badge; native failures reject the Promise.

```js
async function iOSClearBadgeExample() {
    try {
        await LocalNotifications.iOSClearBadge();
    } catch (error) {
        console.error(error);
    }
}

iOSClearBadgeExample();
```

### openAlarmSettings
<img src="images/android-icon.svg" width="16" alt="Android"> Android only. Since Android 12 (SDK 31).

Opens the `Alarms & reminders` setting as an Activity when running on Android 12 (SDK 31) or later, where the user can enable exact alarms.

<img width="240" src="images/android-alarms-and-reminders-setting.png"  alt="Android exact-alarm permission setting" />

This is only available, if [SCHEDULE_EXACT_ALARM](#exact-alarms-user-grants-permission) is declared as permission in the `AndroidManifest.xml`.

This method will not wait for the user to be returned back to the app. For this, the `resume`-event can be used. The Promise resolves after opening the settings; it does not wait for the user to return.
- If the user grants permission, already inexact scheduled notifications will be rescheduled as exact alarms.
- If exact alarms were already granted and the user revokes it, the app will be killed and all scheduled notifications will be canceled. The app have to schedule the notifications as inexact alarms again, when the app is opened the next time, see https://developer.android.com/develop/background-work/services/alarms/schedule#using-schedule-exact-permission.
- On Android older than 12, the Promise resolves without opening settings.


`openAlarmSettings()`. Opening settings does not imply permission was granted; recheck on `resume`.

```js
async function openAlarmSettingsExample() {
    try {
        await LocalNotifications.openAlarmSettings();
    } catch (error) {
        console.error(error);
    }
}

openAlarmSettingsExample();
```

### openManageUnusedAppRestrictions

Opens the unused app restriction settings directly in your app. The Promise resolves when the user returns to your app.

Sample:

```js
async function openManageUnusedAppRestrictionsExample() {
    try {
        await LocalNotifications.openManageUnusedAppRestrictions();
        // User has returned from the settings
    } catch (error) {
        console.error(error);
    }
}

openManageUnusedAppRestrictionsExample();
```

After awaiting this method, check the current status with [getUnusedAppRestrictionsStatus](#getunusedapprestrictionsstatus).

### openNotificationSettings
Opens the notifications settings of the app on Android 8 and newer. This method will not wait for the user to be returned back to the app. For this, the `resume`-event can be used.
- On Android, the Promise resolves after opening the settings.
- On Android older then 8, it opens the app details.
- On iOS it's not possible to open the notification settings, it will open the app settings.


`openNotificationSettings()`. Resolves after the request to open settings completes; it does not wait for the user to return or change a setting.

```js
async function openNotificationSettingsExample() {
    try {
        await LocalNotifications.openNotificationSettings();
    } catch (error) {
        console.error(error);
    }
}

openNotificationSettingsExample();
```

### requestPermission
Request permission to post notifications. This is called automatically by the plugin when scheduling notifications, but you can also request it manually before scheduling notifications:

```js
async function requestPermissionExample() {
    try {
        const granted = await LocalNotifications.requestPermission();
        console.log('App notification permission:', granted);
    } catch (error) {
        console.error(error);
    }
}

requestPermissionExample();
```

The system may show a permission dialog, depending on the platform and the user's previous choice. The Promise resolves to `true` when permission is granted, or `false` when it is denied. Native errors reject the Promise.

| Android | iOS |
| :------ | :-- |
| <img width="240" src="images/android-request-permission.png" alt="Android notification permission dialog"> | <img width="240" src="images/ios-request-permission.png" alt="iOS notification permission dialog"> |

The user can still allow/deny the permission through the system settings.

To check if permissions are granted, without calling this method, use [hasPermission](#haspermission).

### setDefaults

Changes property defaults for subsequent notifications. Existing notifications and Android channel settings are not changed.

Example:

```js
LocalNotifications.setDefaults({
    androidChannelId: "my_channel_01",
    title: "My default Title"
});
```

## Notification Records

Methods such as [`getAll()`](#getall), [`getScheduled()`](#getscheduled), and [`getTriggered()`](#gettriggered) return arrays of notification records. [`get(id)`](#get) returns a single record when the ID is found.

After running [One Notification With Platform-Specific Options](#one-notification-with-platform-specific-options), `await LocalNotifications.getScheduled()` returns the following array if that reminder is the only one pending. This excerpt shows fields shared by both platforms:

```json
[
    {
        "id": 15,
        "title": "Appointment reminder",
        "text": "Your appointment starts in 30 minutes.",
        "trigger": { "in": 30, "unit": "minute", "type": "calendar" },
        "sound": "default",
        "launch": true,
        "badgeNumber": 1,
        "data": "{\"appointmentId\":\"appointment-42\"}",
        "meta": {
            "plugin": "cordova-plugin-local-notifications-continued",
            "version": "1.2.7"
        }
    }
]
```

The returned object also includes the options and defaults for the platform that ran the example. For instance, `androidChannelId` is `"appointment_reminders"` on Android and `iOSForeground` is `true` on iOS. The query returns `data` as a JSON string. Use `JSON.parse()` to read the original object.

The JavaScript implementation of [`schedule()`](#schedule) adds `meta.plugin` and `meta.version` as default options. Android updates `meta.version` when it loads a saved record, including during restoration after an [app update](#app-update). On iOS, an existing request keeps its stored version, for example `"1.2.4"`, after an app update. Scheduling it again with the updated plugin writes the new version. Treat this field as notification metadata. To check the installed version, use your app's plugin configuration or build information.

<a id="properties-1"></a>
## Property Reference

Pass notification properties to [`schedule()`](#schedule) or [`update()`](#methods). Use [setDefaults](#setdefaults) to change defaults for subsequent calls.

| Options | Where to look |
| :------ | :------------ |
| Shared by Android and iOS | [Common properties](#common-properties) |
| Android only | [Android properties](#android-properties) |
| iOS only | [iOS properties](#ios-properties) |
| Detailed behavior and examples | [Available properties](#available-properties) |
| Migration from older versions | [Changed properties](#changed-properties) |

For complete usage examples, see [Notification examples](#notification-examples).

### Changed Properties
Use this section when migrating code or examples written for older plugin versions.

#### Changes Since Version `1.1.0`

The following properties were renamed. Old names are still accepted with a deprecation warning, but may be removed in a future version. Use the new names in new code.

| Old Property            | New Property                |
| :---------------------- | :-------------------------- |
| autoClear               | androidAutoCancel           |
| badge                   | badgeNumber                 |
| channelDescription      | androidChannelDescription   |
| channelId               | androidChannelId            |
| channelImportance       | androidChannelImportance    |
| channelName             | androidChannelName          |
| clock                   | Use for `clock: boolean` = `androidShowWhen: boolean` and for `clock: 'chronometer'` = `androidUsesChronometer: true` |
| color                   | androidColor                |
| defaults                | androidDefaults             |
| description             | androidChannelDescription   |
| foreground              | iOSForeground               |
| group                   | androidGroup                |
| groupSummary            | androidGroupSummary         |
| icon                    | androidLargeIcon            |
| iconType                | androidLargeIconType        |
| importance              | androidChannelImportance    |
| lockscreen              | androidLockscreen           |
| mediaSession            | *Property was removed*      |
| onlyAlertOnce           | androidOnlyAlertOnce        |
| prio                    | Use [`androidChannelImportance`](#property-androidchannelimportance), [`androidAlarmType`](#property-androidalarmtype) and [`androidAllowWhileIdle`](#property-androidallowwhileidle) instead. |
| priority                | Use [`androidChannelImportance`](#property-androidchannelimportance), [`androidAlarmType`](#property-androidalarmtype) and [`androidAllowWhileIdle`](#property-androidallowwhileidle) instead. |
| progressBar             | androidProgressBar          |
| smallIcon               | androidSmallIcon            |
| sticky                  | androidOngoing              |
| soundUsage              | androidChannelSoundUsage    |
| ongoing                 | androidOngoing              |
| summary                 | androidSummary              |
| text as Array           | androidMessages             |
| timeoutAfter            | androidTimeoutAfter         |
| titleCount              | androidTitleCount           |
| wakeup                  | androidWakeUpScreen         |

##### Changes on androidProgressBar
The default value changed from:

```json
{enabled: false, value:0, maxValue:100, indeterminate:false}
```

to

`null`

The property `androidProgressBar.enabled` is not supported anymore.
Just set `androidProgressBar: null` to disable the progressbar.

##### Changes on Sound
The property [`sound`](#property-sound) takes no longer additionally a boolean, now only a string, which points to a sound file.
- The value `sound: true` is replaced with `sound: 'default'`
- The value `sound: false` is replaced with `sound: null`

### Changes Since Version `1.1.1`

The following properties were renamed. Old names are still accepted with a deprecation warning, but may be removed in a future version. Use the new names in new code.

| Old Property            | New Property                  | Reason                  |
| :---------------------- | :---------------------------- | ----------------------- |
| vibrate                 | androidChannelEnableVibration | The vibration cannot be controlled on iOS. So this is a Android only property and can only be set on a channel. See [androidChannelEnableVibration](#property-androidchannelenablevibration)|

### Common Properties

These properties can be used on all platforms, but some may behave differently on each platform.

| Property               | Default           | Comment                   |
| :----------------------| :-----------------|:--------------------------|
| [actions](#actions)    | `[]`              | Actions of a notification |
| [attachments](#property-attachments) | `[]`              | Files to attach to the notification. See the platform-specific formats and examples below. |
| [badgeNumber](#property-badgenumber) | Android: `1`, iOS: `-1` | Sets the badge for the application. The behaviour differs on Android and iOS.  |
| data                   | `null`            | Custom data for the notification. Can be used, when the notification is send back to the app, e.g. by clicking on it. |
| [id](#property-id)     | `1`               | ID of a notification as number. |
| launch                 | `true`            | If a click on the notification should launch the app. |
| [priority](#property-priority) | `0` (=PRIORITY_DEFAULT) | Deprecated. Use [androidChannelImportance](#property-androidchannelimportance), [androidAlarmType](#property-androidalarmtype) and [androidAllowWhileIdle](#property-androidallowwhileidle) |
| silent                | `false`            | iOS: Don't show a notification, make no sound, no vibration, when app is in foreground. Android: Don't show a notification (Does not create a Builder. Must be tested if that works) |
| text                  | `""`               | Text of the notification. Android features: 1. If the text contains line breaks (`\n`) the notification style [NotificationCompat.InboxStyle](https://developer.android.com/reference/androidx/core/app/NotificationCompat.InboxStyle) will be used. 2. If the text is longer then 44 chars, the notifications style [NotificationCompat.BigTextStyle](https://developer.android.com/reference/androidx/core/app/NotificationCompat.BigTextStyle) will be used. |
| [sound](#property-sound) | `default`          | Sets the sound of a notification. On iOS it also turns on/off the vibration. |
| title                 | `""` (Sets the app name)               | Title of the notification. Has to be a String. If it is empty, the app name will be used. |
| [trigger](#triggers)  | `{at: new Date(), type : "calendar"}`| Notifications may trigger depend on time or location (iOS only) |

### Android Properties

These properties are only available on Android. On Android 8 and newer, `androidChannel*` settings configure the channel when it is first created; they do not override an existing channel. See [Android channels](#android-channels).

| Property               | Default           | Comment                   |
| :----------------------| :-----------------|:--------------------------|
| [androidAlarmType](#property-androidalarmtype) | `RTC_WAKEUP` |              |
| [androidAllowWhileIdle](#property-androidallowwhileidle) | `false` | Alarm will be allowed to execute even when the system is in low-power idle (a.k.a. doze) modes. |
| androidAutoCancel      | `true`            | Automatically dismiss the notification when the user taps it. |
| androidChannelDescription | `null`            | Sets the `description` of a [notification channel](#notification-channels). |
| [androidChannelEnableLights](#property-androidchannelenablelights) | `false` | Can be `true` or `false` and sets whether notifications posted to a [notification channel](#android-channels) should display notification lights, on devices that support that feature. |
| [androidChannelEnableVibration](#property-androidchannelenablevibration) | `false`            | Enables the vibration of a channel. |
| [androidChannelGroupId](#channel-groups) | `null` | Assign the channel to an existing channel group. Android 8 and newer. Create the group first with [`createChannelGroup()`](#createchannelgroup). This is separate from [`androidGroup`](#grouping), which groups posted notifications. |
| [androidChannelId](#property-androidchannelid) | `default_channel` | Specifies the channel id to be posted on. |
| androidChannelImportance | `IMPORTANCE_DEFAULT` | Sets the [importance](#property-androidchannelimportance) of a [notification channel](#notification-channels) |
| androidChannelName     | `Default channel` | Sets the user-visible name of the notification channel. See [Android Notification Channels](#notification-channels) for more information. |
| androidChannelSoundUsage | `5` (=USAGE_NOTIFICATION) | Sets the [androidChannelSoundUsage](#property-androidchannelsoundusage) of a [notification channel](#notification-channels). |
| [androidColor](#property-androidcolor) | `null`            | The notification background color for the small icon in the notification style. |
| [androidGroup](#grouping) | `null`            | Set this notification to be part of a group of notifications sharing the same key. Grouped notifications may display in a cluster or stack on devices which support such rendering. To make this notification the summary for its group, also call setGroupSummary(boolean). A sort order can be specified for group members by using setSortKey(String) (not implemented yet). Calls [Notification.Builder#setGroup(java.lang.String)](https://developer.android.com/reference/android/app/Notification.Builder#setGroup(java.lang.String)) |
| [androidGroupSummary](#grouping) | `false`        | Set this notification to be the group summary for a group of notifications. Grouped notifications may display in a cluster or stack on devices which support such rendering. Requires a group key also be set using setGroup(String). The group summary may be suppressed if too few notifications are included in the group. Calls [Notification.Builder#setGroupSummary(boolean)](https://developer.android.com/reference/android/app/Notification.Builder#setGroupSummary(boolean)) |
| [androidLargeIcon](#property-androidlargeicon) | `null` | Add a large icon to the notification content view. |
| androidLargeIconType   | `square`          | Can be `square` or `circle` |
| androidLockscreen      | `true`            | If the entire notification should be shown on all lockscreens and while screen sharing. If the value is `true`, [Notification#VISIBILITY_PUBLIC](https://developer.android.com/reference/android/app/Notification#VISIBILITY_PUBLIC) will be set, otherwise [Notification#VISIBILITY_SECRET](https://developer.android.com/reference/android/app/Notification#VISIBILITY_SECRET). Sets [Notification#visibility](https://developer.android.com/reference/android/app/Notification#visibility). |
| androidMessages        | `null`            | Array of messages to [summarize](#summarizing) notifications. [NotificationCompat.MessagingStyle](https://developer.android.com/reference/androidx/core/app/NotificationCompat.MessagingStyle) will be used. |
| androidOngoing         | `false`           | Set whether this is an ongoing notification. Ongoing notifications cannot be dismissed by the user on locked devices, or by notification listeners, and some notifications (call, device management, media) cannot be dismissed on unlocked devices. |
| androidOnlyAlertOnce   | `false`           | Set this flag if you would only like the sound, vibrate and ticker to be played if the notification is not already showing (see [documentation](https://developer.android.com/reference/android/app/Notification.Builder#setOnlyAlertOnce(boolean))). |
| androidProgressBar     | `null`  | See [documentation](#progress) |
| androidShowWhen        | `true`            | If the Notification should show the when date. Before Version 1.1.0 called `clock`. |
| [androidSmallIcon](#property-androidsmallicon) | `res://ic_popup_reminder` (=Bell icon) | Set the small icon resource, which will be used to represent the notification in the status bar. |
| [androidSummary](#property-androidsummary) | `null`             |  |
| androidTimeoutAfter    | `0`               | Specifies a duration in milliseconds after which this notification should be canceled, if it is not already canceled. `0` means no automatic cancellation.  |
| androidTitleCount      | `%n%`              | Additional text added to the title for displaying the number of messages if there is more than one. Only used, if using MessagingStyle. Use `%n%` in the string for specifying the location of the number. |
| androidUsesChronometer | `false`           | Show the Notification#when field as a stopwatch. Instead of presenting when as a timestamp, the notification will show an automatically updating display of the minutes and seconds since when. Useful when showing an elapsed time (like an ongoing phone call). Was former handeld by `clock: 'chronometer'` |
| androidWakeUpScreen    | `true`            | If the screen should go on, when a notification arrives |
| androidDefaults        | `0`               | Android 7 only. Sets the default notification options that will be used only on Android 7. Bitwise-or of: DEFAULT_SOUND, DEFAULT_VIBRATE, DEFAULT_LIGHTS. |
| led                    | `false`           | Android 7 only. Can be a Hex-String like `#FF00FF` or `{color: '#FF00FF', on: 500, off: 500}` and sets the led of a notification. Replaced by [androidChannelEnableLights](#property-androidchannelenablelights). |

### iOS Properties

These properties are only available on iOS.

| Property                                 | Default value         | Comment                   |
| :--------------------------------------- | :-------------------- | :------------------------ |
| [iOSForeground](#property-iosforeground) | `true`                | Displays a notification banner, when app is in foreground. |

#### iOS Limitations

- iOS does not support notification progress bars.
- Vibration cannot be turned off separately from sound. Set `sound: null` to disable both.

### Default Values

Read the current defaults synchronously with [getDefaults](#getdefaults). Change defaults for subsequent notifications with [setDefaults](#setdefaults). This does not modify existing notifications or reset existing Android channel settings.

### Available Properties

#### Property `androidAllowWhileIdle`
Default: `false`

Alarm will be allowed to execute even when the system is in low-power idle (a.k.a. doze) modes.

This type of alarm must only be used for situations where it is actually required that the alarm go off while in idle -- a reasonable example would be for a calendar notification that should make a sound so the user is aware of it. When the alarm is dispatched, the app will also be added to the system's temporary power exemption list for approximately 10 seconds to allow that application to acquire further wake locks in which to complete its work.

This executes [AlarmManager.setAndAllowWhileIdle](https://developer.android.com/reference/android/app/AlarmManager#setAndAllowWhileIdle(int,%20long,%20android.app.PendingIntent)) or [AlarmManager.setExactAndAllowWhileIdle](https://developer.android.com/reference/android/app/AlarmManager#setExactAndAllowWhileIdle(int,%20long,%20android.app.PendingIntent)) depending on [canScheduleExactAlarms](#canscheduleexactalarms).

#### Property `androidAlarmType`
Default: `RTC_WAKEUP`

If the alarm should be scheduled on a specific time or in relevance to the time, when the device was booted and if the alarm should wakeup the device cpu (not the screen). See also the Android documentation [Choose an alarm type](https://developer.android.com/develop/background-work/services/alarms/schedule#type).

| Value            | Support | Description |
|:-----------------|:--------|:------------|
| [RTC_WAKEUP](https://developer.android.com/reference/android/app/AlarmManager#RTC_WAKEUP) | x | Alarm time in `System.currentTimeMillis()` (wall clock time in UTC), which will wake up the device (the CPU not the screen) when it goes off. |
| [RTC](https://developer.android.com/reference/android/app/AlarmManager#RTC) | x | Alarm time in `System.currentTimeMillis()` (wall clock time in UTC). This alarm does not wake the device up; if it goes off while the device is asleep, it will not be delivered until the next time the device wakes up. |
| [ELAPSED_REALTIME_WAKEUP](https://developer.android.com/reference/android/app/AlarmManager#ELAPSED_REALTIME_WAKEUP) | - | Alarm time in `SystemClock.elapsedRealtime()` (time since boot, including sleep), which will wake up the device (the CPU, not the screen) when it goes off. |
| [ELAPSED_REALTIME](https://developer.android.com/reference/android/app/AlarmManager#ELAPSED_REALTIME) | - | Alarm time in `SystemClock.elapsedRealtime()` (time since boot, including sleep). This alarm does not wake the device up; if it goes off while the device is asleep, it will not be delivered until the next time the device wakes up. |

#### Property `androidChannelEnableLights`
Default: `false`

Can be `true` or `false` and sets whether notifications posted to a [notification channel](#notification-channels) should display notification lights, on devices that support that feature.

Android documentation: https://developer.android.com/reference/android/app/NotificationChannel#enableLights(boolean)

#### Property `androidChannelEnableVibration`
Default: `false`

Sets the vibration of a [notification channel](#notification-channels) by setting [NotificationChannel#enableVibration(boolean)](https://developer.android.com/reference/android/app/NotificationChannel#enableVibration(boolean)). On Android 7 this sets the vibration of a notification directly.

#### Property `androidChannelId`
Default: `default_channel`

Sets the `channelId` for the notification to be posted on. Use [Snake Case](https://en.wikipedia.org/wiki/Snake_case) for the id, which means, the id should be written in lowercase and words should be separated by underscores (`_`) and not hyphens (`-`) or whitespaces.

#### Property `androidChannelImportance`
Default: `"IMPORTANCE_DEFAULT"`

On Android, an unknown importance name raises a `TypeError` (a rejected Promise when using the Promise API). Supported names are listed below.

| Value            | Description |
|:-----------------|:------------|
| [IMPORTANCE_NONE](https://developer.android.com/reference/androidx/core/app/NotificationManagerCompat#IMPORTANCE_NONE()) | A notification with no importance: shows nowhere, is blocked. |
| [IMPORTANCE_MIN](https://developer.android.com/reference/androidx/core/app/NotificationManagerCompat#IMPORTANCE_MIN()) | Min notification importance: only shows in the shade, below the fold. |
| [IMPORTANCE_LOW](https://developer.android.com/reference/androidx/core/app/NotificationManagerCompat#IMPORTANCE_LOW()) | Low notification importance: shows everywhere, but is not intrusive. |
| [IMPORTANCE_DEFAULT](https://developer.android.com/reference/androidx/core/app/NotificationManagerCompat#IMPORTANCE_DEFAULT()) | Default notification importance: shows everywhere, allowed to makes noise, but does not visually intrude. |
| [IMPORTANCE_HIGH](https://developer.android.com/reference/androidx/core/app/NotificationManagerCompat#IMPORTANCE_HIGH()) | Higher notification importance: shows everywhere, allowed to makes noise and peek. |
| [IMPORTANCE_MAX](https://developer.android.com/reference/androidx/core/app/NotificationManagerCompat#IMPORTANCE_MAX()) | Reserved for system use on modern Android. Use `IMPORTANCE_HIGH` for application notifications requiring a heads-up banner. |

Channel importance controls visual and audible interruption. [`androidChannelSoundUsage`](#property-androidchannelsoundusage) describes the audio usage, such as notification or alarm audio; it does not increase channel importance. Select the intended channel through [`androidChannelId`](#property-androidchannelid). Existing channel settings are not overwritten by later scheduling calls.

See the [Android documentation](https://developer.android.com/develop/ui/views/notifications#importance) about this property.

See also [NotificationChannel#NotificationChannel(java.lang.String,%20java.lang.CharSequence,%20int)](https://developer.android.com/reference/android/app/NotificationChannel#NotificationChannel(java.lang.String,%20java.lang.CharSequence,%20int))

#### Property `androidChannelSoundUsage`
Default: `5` (=`USAGE_NOTIFICATION`)

The property can have one of the following values:

| Property value   | Android variable | Description |
|:-----------------|:-----------------|:------------|
| 0                | [USAGE_UNKNOWN](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_UNKNOWN) | Usage value to use when the usage is unknown. |
| 1                | [USAGE_MEDIA](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_MEDIA) | Usage value to use when the usage is media, such as music, or movie soundtracks. |
| 2                | [USAGE_VOICE_COMMUNICATION](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_VOICE_COMMUNICATION)| Usage value to use when the usage is voice communications, such as telephony or VoIP. |
| 3                | [USAGE_VOICE_COMMUNICATION_SIGNALLING](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_VOICE_COMMUNICATION_SIGNALLING) | Usage value to use when the usage is in-call signalling, such as with a "busy" beep, or DTMF tones. |
| 4                | [USAGE_ALARM](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_ALARM) | Usage value to use when the usage is an alarm (e.g. wake-up alarm). |
| 5                | [USAGE_NOTIFICATION](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_NOTIFICATION) | Usage value to use when the usage is notification. See other notification usages for more specialized uses. |
| 6                | [USAGE_NOTIFICATION_RINGTONE](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_NOTIFICATION_RINGTONE) | Usage value to use when the usage is telephony ringtone. |
| 7                | [USAGE_NOTIFICATION_COMMUNICATION_REQUEST](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_NOTIFICATION_COMMUNICATION_REQUEST) | This constant was deprecated in API level 33. Use USAGE_NOTIFICATION which is handled the same way as this usage by the audio framework. Usage value to use when the usage is a request to enter/end a communication, such as a VoIP communication or video-conference. |
| 8                | [USAGE_NOTIFICATION_COMMUNICATION_INSTANT](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_NOTIFICATION_COMMUNICATION_INSTANT) | This constant was deprecated in API level 33. Use USAGE_NOTIFICATION which is handled the same way as this usage by the audio framework. Usage value to use when the usage is notification for an "instant" communication such as a chat, or SMS. |
| 9                | [USAGE_NOTIFICATION_COMMUNICATION_DELAYED](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_NOTIFICATION_COMMUNICATION_DELAYED) | This constant was deprecated in API level 33. Use USAGE_NOTIFICATION which is handled the same way as this usage by the audio framework. Usage value to use when the usage is notification for a non-immediate type of communication such as e-mail. |
| 10               | [USAGE_NOTIFICATION_EVENT](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_NOTIFICATION_EVENT) | Usage value to use when the usage is to attract the user's attention, such as a reminder or low battery warning. |
| 11               | [USAGE_ASSISTANCE_ACCESSIBILITY](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_ASSISTANCE_ACCESSIBILITY) | Usage value to use when the usage is for accessibility, such as with a screen reader. |
| 12               | [USAGE_ASSISTANCE_NAVIGATION_GUIDANCE](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_ASSISTANCE_NAVIGATION_GUIDANCE) | Usage value to use when the usage is driving or navigation directions. |
| 13               | [USAGE_ASSISTANCE_SONIFICATION](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_ASSISTANCE_SONIFICATION)  | Usage value to use when the usage is driving or navigation directions. |
| 14               | [USAGE_GAME](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_GAME) | Usage value to use when the usage is media, such as music, or movie soundtracks. |
| 16               | [USAGE_ASSISTANT](https://developer.android.com/reference/android/media/AudioAttributes#USAGE_ASSISTANT)  | Usage value to use for audio responses to user queries, audio instructions or help utterances. |

See [Android Documentation](https://developer.android.com/reference/android/media/AudioAttributes.Builder#setUsage(int))

#### Property `androidColor`
Default: `null`

The notification background color for the small icon. The color will only be applied on the notification style and not on the status bar.
Set as Hex-String like `#FF0000`. Calls [Notification.Builder#setColor](https://developer.android.com/reference/android/app/Notification.Builder#setColor(int)), which sets [Notification#color](https://developer.android.com/reference/android/app/Notification#color).

#### Property `androidLargeIcon`
Default: `null`

Add a large icon to the notification content view. In the platform template, this image will be shown either on the right of the notification, with an aspect ratio of up to 16:9, or (when the notification is grouped) on the left in place of the small icon. Calls [Notification.Builder#setLargeIcon(android.graphics.Bitmap)](https://developer.android.com/reference/android/app/Notification.Builder#setLargeIcon(android.graphics.Bitmap)).

Examples:
- `res://myLargeIcon.png` - Resource from the app bundle, see [documentation](#resource-pattern-res)
- `www/myLargeIcon.png` - `www` folder, see [documentation](#resource-pattern-file)
- `shared://myLargeIcon.png` - Shared folder, see [documentation](#resource-pattern-shared), Android only

#### Property `androidSmallIcon`
Default: `res://ic_popup_reminder` (=Bell icon)

Sets the small icon resource, which will be used to represent the notification in the status bar. Since Android 8, the icon must be a monochrome icon, which can only use a white color on a transparent background. The icon will be colored by the system in respective circumstances. You can also use a vector drawable, but only for a `res:\\` paths. You can get vector drawables on [Google Fonts Icons](https://fonts.google.com/icons) as example or for using it. Just select the download for Android. To know, what vector drawables are, see the Android documentation [Vector drawables overview](https://developer.android.com/develop/ui/views/graphics/vector-drawable-resources).

The platform template for the expanded view will draw this icon in the left, unless a large icon has also been specified, in which case the small icon will be moved to the right-hand side. Calls [Notification.Builder#setSmallIcon(int)](https://developer.android.com/reference/android/app/Notification.Builder#setSmallIcon(int)).

Example: `res://myIcon.png` - Resource from the app bundle, see [documentation](#resource-pattern-res)

Only `res://` paths are allowed.

#### Property `androidSummary`
Default: `null`

Used in the following cases:

1. For [NotificationCompat.InboxStyle#setSummaryText(java.lang.CharSequence)](https://developer.android.com/reference/androidx/core/app/NotificationCompat.InboxStyle#setSummaryText(java.lang.CharSequence)), when using [NotificationCompat.InboxStyle](https://developer.android.com/reference/androidx/core/app/NotificationCompat.InboxStyle), which happens, when the `text` property has line breaks.
2. For [NotificationCompat.BigPictureStyle#setSummaryText(java.lang.CharSequence)](https://developer.android.com/reference/androidx/core/app/NotificationCompat.BigPictureStyle#setSummaryText(java.lang.CharSequence)), when [NotificationCompat.BigPictureStyle](https://developer.android.com/reference/androidx/core/app/NotificationCompat.BigPictureStyle) is used, which happens, when [`attachments`](#property-attachments) are used. If [`androidSummary`](#property-androidsummary) is not set, `text` will be used.
3. For [NotificationCompat.BigTextStyle#setSummaryText(java.lang.CharSequence)](https://developer.android.com/reference/androidx/core/app/NotificationCompat.BigTextStyle#setSummaryText(java.lang.CharSequence)), when [NotificationCompat.BigTextStyle](https://developer.android.com/reference/androidx/core/app/NotificationCompat.BigTextStyle) is used, which happens, if the `text` property is longer then 44 characters.

#### Property `attachments`
Default: `[]`

Files to attach to the notification. See the platform-specific formats and examples below.

##### Android
Only the first entry will be used as a [bigPicture](https://developer.android.com/reference/androidx/core/app/NotificationCompat.BigPictureStyle#bigPicture(android.graphics.Bitmap)) of [NotificationCompat.BigPictureStyle](https://developer.android.com/reference/androidx/core/app/NotificationCompat.BigPictureStyle).

Supported resource patterns:
- [res://](#resource-pattern-res)
- [shared://](#resource-pattern-shared)
- [www](#resource-pattern-www)

Example folded and unfolded:

<img width="320" src="images/android-attachments-image-folded.png" alt="Android attachments image folded">

<img width="320" src="images/android-attachments-image-unfolded.png" alt="Android attachments image unfolded">

The notification will be automatically unfolded in the notification center if your app presents only one notification. On the lockscreen the notification is always folded.

##### iOS
The visual and audio attachments to display alongside the notification’s main content, see documentation of [UNMutableNotificationContent.attachments](https://developer.apple.com/documentation/usernotifications/unmutablenotificationcontent/attachments).

Supported resource patterns:
- `file:///` - Absolute file path
- [res://](#resource-pattern-res) - App resource
- [www](#resource-pattern-www)
- `base64://` - Base64 string

If you attach an image, the image will shown as a small image to the right in the notification and will be expanded when you press long on the notification.

Example folded and unfolded:

<img width="320" src="images/ios-attachments-image-folded.png" alt="Ios attachments image folded">

<img width="320" src="images/ios-attachments-image-unfolded.png" alt="Ios attachments image unfolded">

##### Code Example

```js
async function codeExampleExample() {
    try {
        await LocalNotifications.schedule({
            id: 1,
            title: 'Get a fan!',
            text: 'RB Leipzig is looking for a new fan! Click here to apply!',
            attachments: ['www/img/rb-leipzig.png']
        });
    } catch (error) {
        console.error(error);
    }
}

codeExampleExample();
```

#### Property `badgeNumber`
Default:
- Android: `1` - Each notification increments the badge count by 1
- iOS: `-1` - Does not set any badge

Set the badge count. The behavior differs on Android and iOS.

##### Android
Sets the number of items a notification represents. If the value is `1`, each notification increments the badge of the application by one. If 3 notifications are posted, the badge count will be `3`.

On newer Android versions, the badge count will be presented as a dot and shows the number, if you long press on the app icon.

For using the badge, see the Android documentation [Modify a notification badge](https://developer.android.com/develop/ui/views/notifications/badges).

Calls [NotificationCompat.Builder#setNumber(int)](https://developer.android.com/reference/androidx/core/app/NotificationCompat.Builder#setNumber(int)).

##### iOS
A notification does not increment the badge, it sets the badge count directly. If 3 notifications are posted with the value of `1`, the badge count will be `1` and not `3`.

Specials of this value:
- `-1`: The badge  will not be changed.
- `0`: The badge will be cleared.

Sets [UNMutableNotificationContent#badge](https://developer.apple.com/documentation/usernotifications/unmutablenotificationcontent/badge).

###### Clearing the Badge
You can clear the badge with the function [iOSClearBadge](#iosclearbadge).

The badge will also be cleared, if you call [`clearAll`](#methods) or [`cancelAll`](#methods).

#### Property `id`
Default: `1`

A numeric identifier for a notification. Use a unique ID for each notification you want to keep. Reusing an ID replaces the previous notification with that ID. Use the same ID with [`update()`](#methods), [`clear()`](#methods), or [`cancel()`](#methods) to operate on that notification.

#### Property `iOSForeground`
Default: `true`

Displays a notification banner when the app is in foreground, otherwise the notification would only make a noise (sound and vibrate), change the badge, but is not shown as a banner. Since iOS 14, the notification is always displayed in the Notification Center, no matter how this option is set to be consistent with Android. Renamed from `foreground` to [`iOSForeground`](#property-iosforeground) and changed to `true` by default in Version `1.1.0`.

A banner still requires the user's notification settings to allow it. [`silent`](#common-properties) suppresses foreground presentation, including sound. A successful permission check does not guarantee banners or audible alerts.

When combining this plugin with a push-notification plugin, both must preserve the `UNUserNotificationCenter` delegate chain. This plugin handles its own local notifications and forwards other notifications to the previously registered delegate. A plugin that subsequently replaces the delegate without forwarding notifications can prevent this plugin from receiving them. Avoid installing multiple local-notification plugins together: they may use the same JavaScript namespace and native notification delegate.

#### Property `priority`
Default: `0` (=PRIORITY_DEFAULT)

Deprecated since Android 8.

Replaced by [androidChannelImportance](#property-androidchannelimportance), which sets also the [priority](https://developer.android.com/reference/android/app/Notification#priority) value for notifications on Android 7.

This property had aditional functionality for the plugin, which is replaced by [androidAlarmType](#property-androidalarmtype) and [androidAllowWhileIdle](#property-androidallowwhileidle).

##### Old Use Case
When the value was [PRIORITY_MIN](https://developer.android.com/reference/android/app/Notification#PRIORITY_MIN)(=-2), the alarm was scheduled with [RTC](https://developer.android.com/reference/android/app/AlarmManager#RTC).
This can now be achieved by setting [androidAlarmType](#property-androidalarmtype) to `RTC` and [androidAllowWhileIdle](#property-androidallowwhileidle) to false.

When the value was [PRIORITY_DEFAULT](https://developer.android.com/reference/android/app/Notification#PRIORITY_DEFAULT)(=0), which was set as the default for this plugin, the alarm was scheduled with [RTC_WAKEUP](https://developer.android.com/reference/android/app/AlarmManager#RTC_WAKEUP). This can now be set by [androidAlarmType](#property-androidalarmtype).

When the value was [PRIORITY_MAX](https://developer.android.com/reference/android/app/Notification#PRIORITY_MAX)(=2), the alarm was scheduled by [AlarmManager.setAndAllowWhileIdle](https://developer.android.com/reference/android/app/AlarmManager#setAndAllowWhileIdle(int,%20long,%20android.app.PendingIntent)) or [AlarmManager.setExactAndAllowWhileIdle](https://developer.android.com/reference/android/app/AlarmManager#setExactAndAllowWhileIdle(int,%20long,%20android.app.PendingIntent)). This can now be set by [androidAllowWhileIdle](#property-androidallowwhileidle).

#### Property `sound`
Default: `default`

The value `default` sets the system default sound for a notification. The value `null` will disable the sound.
On Android it sets the sound of a notification channel. On iOS it enables/disables also the vibration.

Example:
- `res://mySound.wav` - Resource from the app bundle, see [documentation](#resource-pattern-res)
- `shared://mySound.wav` - Shared folder, see [documentation](#resource-pattern-shared), Android only
- `www/mySound.wav` - [Documentation](#resource-pattern-file)

##### Android
Before Android 8 it sets the sound of a notification. Since Android 8 it sets the sound of a [notification channel](#notification-channels).

##### iOS
Enables/disables also the vibration. If no sound is set, no vibration will occur.

For a custom sound, `res://reminder.wav` resolves to `reminder.wav` in the app bundle. A file under `www/audio/` is not automatically a root-bundle resource. Package it explicitly in `config.xml`, rebuild the native app, and use `sound: 'res://reminder.wav'`:

```xml
<platform name="ios">
    <resource-file src="www/audio/reminder.wav" target="reminder.wav" />
</platform>
```

The Android [custom sound example](#android-channel-with-a-custom-sound) uses an MP3 file. For an iOS sound, choose one of the supported formats below and check its encoding and length; using the same path string on both platforms does not guarantee that the file is packaged or supported on both.

You can package the audio data in an `aiff`, `wav`, or `caf` file. Sound files must be less than 30 seconds in length.
If the sound file is longer than 30 seconds, the system plays the default sound instead. See [UNNotificationSound - Prepare Sound Resources](https://developer.apple.com/documentation/usernotifications/unnotificationsound?language=objc#Prepare-Sound-Resources).

The system looks in the following folders for the file:
- The `/Library/Sounds` directory of the app’s container directory.
- The `/Library/Sounds` directory of one of the app’s shared group container directories.
- The main bundle of the current executable.

See documentation [UNNotificationSound#soundNamed](https://developer.apple.com/documentation/usernotifications/unnotificationsound/init(named:)?language=objc#Discussion).

### Resource Resolving

For properties that accept a file or resource, use one of the patterns below. Supported patterns vary by property and platform; check the property description before choosing a path.

#### Resource Pattern `file://`
Example: `file://myImage.png`

Looks for a file in the `www` folder. `file://myImage.png` is equivalent to `www/myImage.png`.

#### Resource Pattern `www/`
Example: `www/myImage.png`

Looks for a file in the `www` folder.

#### Resource Pattern `res://`
Example: `res://myImage.png`

Defines a resource for Android or iOS. In Android it looks in the app's `res` folder, in iOS it looks for a file in the root of the app package.

##### Android
Gets a resource from the `res` directory of your app or the system resources. Normally, when getting a resource file on Android, the resource name should not contain the file extension like `res://myImage`, but, to be compatible with iOS, you can also include the extension like `res://myImage.png`. An explanation what the `res`directory is, can be read in the Android documentation [Providing Resources](https://developer.android.com/guide/topics/resources/providing-resources).

The property, which you use, defines, in which subfolder of `res` the resource should be:
- For a graphic: `drawable` and `mipmap`
- For a sound: `raw`

The plugin first looks in your app package. If the resource is not found, it checks the [system resources](https://developer.android.com/reference/android/content/res/Resources#getSystem()).

If you want to use a system resource, you have to use a valid resource identifier, which you can look for in [Android Code Search](https://cs.android.com/android/platform/superproject/main/+/main:frameworks/base/core/res/res/). An example would be [ic_popup_reminder](https://cs.android.com/android/platform/superproject/main/+/main:frameworks/base/core/res/res/drawable-mdpi/ic_popup_reminder.png), which you would set with `res://ic_popup_reminder`.

To make files available in the `res` directory, you can use the [resource-file](https://cordova.apache.org/docs/en/12.x/config_ref/#resource-file) tag in `config.xml` like:

```xml
<platform name="android">
    <resource-file src="res/drawable/myImage.png" target="app/src/main/res/drawable/myImage.png" />
    <resource-file src="res/raw/mySound.wav" target="app/src/main/res/raw/mySound.wav" />
</platform>
```

The directory structure for this example would be:
```
|- res
   |- drawable
       |- myImage.png
   |- raw
       |- mySound.wav
|- config.xml
|- plugins
|- platforms
...
```

##### iOS
Looks for a file in the root of the app package.

For e.g.:
`res://AppIcon60x60@3x.png` would point to `YourApp.ipa/AppIcon60x60@3x.png` on a release build or `YourApp.app/AppIcon60x60@3x.png` on a debug build. The app container is a zip file. On a mac, you can right click on your app container and choose `Show package contents`.

To copy files to the app bundle, use the [resource-file](https://cordova.apache.org/docs/en/12.x/config_ref/#resource-file) tag in your `config.xml` like:

```xml
<platform name="ios">
    <resource-file src="res/myAudio.wav" target="myAudio.wav" />
</platform>
```

The directory structure for the example would be:
```
|- res
   |- myAudio.wav
|- config.xml
|- plugins
|- platforms
...
```

#### Resource Pattern `shared://`
Example: `shared://myImage.png`

Android only.

##### Android

A shared file in `[Installed-App-Path]/files/shared_files`. This is necessary to get useable Uris for asset files, which are the files of the `www` directory. You can also use the `shared_files` directory, to store files created on runtime. To access the directory, you can use [cordova.file.dataDirectory](https://github.com/apache/cordova-plugin-file#where-to-store-files) of the plugin [cordova-plugin-file](https://github.com/apache/cordova-plugin-file) and write to the folder `shared_files`. The folder `shared_files` will be created on plugin initialization.

## Upgrade Notice

### Version 1.2.5

- Asynchronous methods support Promises. Use `await` with `try` / `catch`, or `.then()` / `.catch()`, to handle completion and failures.
- Existing callback-based calls remain supported, including the optional error callbacks added in 1.2.5. Callback-based operation methods are planned for removal in a future version; no removal version has been set. Migrate to Promises. Event listeners such as `on()` and `un()` are unaffected.
- Permission denial (`false`) and missing channels (`null`) remain normal results. Native errors reject the Promise.
- The global `LocalNotifications` name is an alias of `cordova.plugins.notification.local`. Existing apps do not need to change their namespace. See [Methods](#methods).


### Version 0.9.0-beta.3 (13.02.2018)

- Last version which supports `cordova-android` older than `13.0.0` and supports minimum `cordova-android` version `6.0.0` which is Android version `4.1`
- Last version which supports the Windows platform

### Version 1.0.0 (17.08.2024)

- Removed Windows platform
- Support for Android 12-14 and uses AndroidX
- Raised minimum `cordova-android`version from `6.0.0` to `13.0.0`, which raised the minimum Android version from `4.1` `SDK 16` to `7.0` `SDK 24`
- Raised minimum `cordova-ios` version from `4.3.0` to `7.0.0`
- Raised minimum Cordova version from `3.6.0` to `12.0.0`
- Raised minimum `cordova-plugin-device` version from `2.0.0` to `3.0.0`

### Updates in Version 1.1.0 (23.12.2024)

- Proper handling of Android channels
- Properties were renamed for the Android platform, see [Changed properties](#changes-since-version-110).

#### Android

The [Default channel](#default-channel) id was changed from `default-channel-id` to `default_channel`. If you upgrade to this version and schedule notifications, there will be two channels from then on, the old one and the new one. You can remove the old one with [deleteChannel](#deletechannel).

#### iOS

[iOSForeground](#property-iosforeground) is `true` by default

### Updates in Version 1.1.1

#### Android

The property `vibrate` was renamed to [androidChannelEnableVibration](#property-androidchannelenablevibration).

#### iOS

A notification will be always showed in the notification center like on Android. Happens also if [iOSForeground](#property-iosforeground) is `false`.

### Updates in Version 1.1.4

#### Android

Notifications with an old `trigger.at` date will be shown when you schedule them. Before they were ignored.

### Updates in Version 1.1.8

- Added a grace period for overdue timestamps. See [Triggers](#triggers) for current scheduling behavior.
- If no [id](#property-id) of a notification is set, it will default to `1` instead of `0`.

## License

This software is released under the [Apache 2.0 License](http://opensource.org/licenses/Apache-2.0).

Made with :yum: from Leipzig

Continued by Manuel Beck since 2024

© 2013-2023 appPlant GmbH (Company no longer exists)

© 2024-2026 [Manuel Beck](https://manuelbeck.software)
