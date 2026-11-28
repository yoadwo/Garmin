# ZoneAuraZ

ZoneAuraZ is a Garmin Connect IQ Data Field for activity data screens. 
Based on your current heart rate zones you will be given an aura representing your current power level.

Samples can be found on this path: `%USERPROFILE%\AppData\Roaming\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-9.3.0-2026-10-20-95888f262\samples`.

For Monkey C and Connect IQ API details, use the [Garmin Connect IQ documentation](https://developer.garmin.com/connect-iq/) and verify API-level requirements.

## Agent Instructions

### UI Layer

- `source/ZoneAuraZApp.mc` provides the app entry point. `source/ZoneAuraZView.mc` implements the `WatchUi.DataField`, determines the heart-rate zone, and draws its matching bundled image.


### Logical Layer
- The manifest minimum API is `5.2.2`. A `WatchUi.DataField` receives `Activity.Info` in `compute()`; use `info.currentHeartRate` as the current reading. Garmin does not document a direct current-zone property on `Activity.Info`.
- To derive the active zone, use `Toybox.UserProfile.getCurrentSport2()` and pass its `Activity.Sport` result to `getHeartRateZones2(sport)`. `getCurrentSport2()` also returns the activity sub-sport. The threshold array is `[min zone 1, max zone 1, max zone 2, max zone 3, max zone 4, max zone 5]`; compare the current heart rate with its upper bounds to select zone 1-5. `getHeartRateZones2()` can return `null` on error and may return default-sport zones when no sport-specific zones are configured, so handle missing readings/thresholds and do not assume the returned values are a direct active-zone number.

### Build, Test, and Simulator Workflow

The following are Visual Studio Code UI shortcuts that require the Monkey C extension. For command-line workflows, use the [official Garmin Connect IQ documentation](https://developer.garmin.com/connect-iq/).

1. **Build:** Run the desired model from Monkey C's Quick Tasks. This builds the app and compiles the tests, but does not execute the tests.
2. **Test:** Run Monkey C's **Run Tests** task and select a model. It builds the tests fresh (overwriting the previous test build) and runs them. Read the results in the **Debug Console**.
3. **Start a simulator:** First build for the desired model using Monkey C's Quick Tasks, then choose **Run Without Debugging**. This starts the simulator for the last-built model.
