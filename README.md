# Tilt

Menu bar app that frosts or dims the screen as you tilt the MacBook lid down. It reads the hinge sensor, so there is no camera and no permission prompt.

## Install

1. Download `Tilt.zip` from the latest release, unzip it and move `Tilt.app` to Applications. It needs macOS 14 or later on an Apple silicon MacBook with a readable hinge sensor; so far it has only been tried on a 14-inch M3 Pro MacBook Pro.
2. The app isn't notarized, so macOS blocks the first launch. Go to System Settings > Privacy & Security and choose **Open Anyway**.

## Use

The screen starts to frost 15° above your chosen angle and is fully hidden at that angle (60° by default). Drag the handle in the panel to change it. ⌃⌥⌘T turns Tilt on or off.

Tilt hides the screen; it doesn't lock it. Clicks and typing still go through.

## Develop

- `./build.sh` builds `Tilt.app`; `swift test` runs the tests.
- `Tilt.app/Contents/MacOS/Tilt -simulateAngle 60` stands in for the sensor.
- The sensor report and the variable blur (`CGSSetWindowBackgroundBlurRadius`) are undocumented by Apple, so a macOS update could break either, and the App Store would likely reject it.
