# ZoneAuraZ

ZoneAuraZ is a Garmin Connect IQ Data Field for activity data screens. 
Based on your current heart rate zones you will be given an aura representing your current power level.

Samples can be found on this path: `%USERPROFILE%\AppData\Roaming\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-9.3.0-2026-10-20-95888f262\samples`.

For Monkey C and Connect IQ API details, use the [Garmin Connect IQ documentation](https://developer.garmin.com/connect-iq/) and verify API-level requirements.

## Agent Instructions

### UI Layer

- `source/ZoneAuraZApp.mc` provides the app entry point. `source/ZoneAuraZView.mc` implements the `WatchUi.DataField`, determines the heart-rate zone, and draws its matching bundled image.


### Logical Layer
- Use the UserProfile heart-rate-zone APIs to get zone thresholds for the current sport and compare them with the current heart rate.
- For backward compatibility, feature-detect newer APIs with Monkey C's `has` operator and fall back to older APIs. This is Garmin's documented pattern for API availability checks; see [Monkey C: Functions](https://developer.garmin.com/connect-iq/monkey-c/functions/).

### Build, Test, and Simulator Workflow

The following are Visual Studio Code UI shortcuts that require the Monkey C extension. For command-line workflows, use the [official Garmin Connect IQ documentation](https://developer.garmin.com/connect-iq/).

1. **Build:** Run the desired model from Monkey C's Quick Tasks. This builds the app and compiles the tests, but does not execute the tests.
2. **Test:** Run Monkey C's **Run Tests** task and select a model. It builds the tests fresh (overwriting the previous test build) and runs them. Read the results in the **Debug Console**.
3. **Start a simulator:** First build for the desired model using Monkey C's Quick Tasks, then choose **Run Without Debugging**. This starts the simulator for the last-built model.
