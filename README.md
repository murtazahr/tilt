# Tilt: a privacy screen for your MacBook

Tilt is a small Mac app that blurs your screen when you lower the lid. If someone sits down next to you in a café or on a train, tip the lid forward a little and your screen frosts over. Lift it and everything is back.

There is no filter to stick on, and Tilt never uses your camera.

**[Download Tilt for Mac](https://github.com/murtazahr/tilt/releases/latest)**

![A private message on a MacBook screen: clear with the lid up, blurry as the lid tilts, and unreadable at 60 degrees](docs/tilt-macbook-privacy-screen.png)

## What it does

- **Hides your screen as you tilt.** The blur builds up as the lid comes down, so you can stop wherever you like.
- **Works at the angle you pick.** The screen is fully hidden at 60° unless you change it.
- **Frosts or darkens.** Choose frosted glass or a nearly black screen.
- **Switches off quickly.** Press Control + Option + Command + T to turn Tilt on or off.
- **Keeps to itself.** Tilt doesn't use the camera or the internet, and it doesn't record anything.

## Install Tilt

You need a MacBook with an Apple chip (M1 or later) and macOS 14 Sonoma or later. [Not every MacBook will work](#which-macbooks-does-it-work-on).

1. [Download Tilt.zip](https://github.com/murtazahr/tilt/releases/latest) and double-click it to unzip.
2. Drag **Tilt** into your Applications folder and open it.
3. Your Mac will block it the first time, because Tilt hasn't been through Apple's paid app check. Open **System Settings > Privacy & Security**, scroll down and click **Open Anyway**.

Tilt then appears as a small laptop icon at the top of your screen.

## Choose your angle

<img src="docs/tilt-settings.png" width="300" alt="Tilt settings, with a drawing of the laptop lid and a handle for choosing the angle that hides the screen">

Click the laptop icon to open the settings. The white line is your lid, and it moves as you move the real one.

- Drag the round handle to the angle where you want the screen hidden.
- Or tilt the lid to where you want it and click **Use Current Tilt**.
- Click **Preview** to see the effect without moving the lid.

The blur begins 15° before the angle you choose.

## Questions

### Does Tilt lock my MacBook?

No. It hides what's on the screen, but the keyboard and trackpad still work. If you're walking away, lock your Mac with Control + Command + Q.

### Does it use the camera?

No. Your MacBook can already tell how far open its lid is, and that is all Tilt looks at.

### Which MacBooks does it work on?

So far it has only been tried on a 14-inch MacBook Pro with an M3 Pro chip. Some MacBooks don't share their lid angle with apps. On those, Tilt tells you and leaves your screen alone. If you try it on another model, please [open an issue](https://github.com/murtazahr/tilt/issues) and say how it went.

### Will it drain my battery?

It shouldn't make much difference. Tilt used about 1% of one processor core while idle on the MacBook it was tested on.

### Does it work with a second monitor?

Tilt covers only the MacBook's own screen to begin with. Turn on **Cover external displays too** to hide the others as well.

### My screen is blurry and I can't see the settings. What do I do?

Lift the lid, or press Control + Option + Command + T.

### How do I uninstall it?

Turn off **Open at login** if you switched it on, click **Quit** in Tilt's settings, then drag the app from Applications to the Bin.

## Build it yourself

You need Xcode. Download the code, then run this in its folder:

```bash
./build.sh
```

That creates `Tilt.app`. To run the tests, use `swift test`. To try an angle without moving the lid, quit Tilt and run:

```bash
Tilt.app/Contents/MacOS/Tilt -simulateAngle 60
```

Apple doesn't officially support apps reading the lid angle or blurring the screen this way, so a macOS update could stop Tilt working. If that happens, please [open an issue](https://github.com/murtazahr/tilt/issues).

## License

Tilt is free to use, change and share under the [MIT License](LICENSE).
