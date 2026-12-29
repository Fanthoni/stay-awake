# Stay Awake

A Mac menu bar app that keeps the display on, the same way `caffeinate -d` does.

Click the cup icon to turn it on or off. Right-click for **Keep Display On**, **Open at Login**, and **Quit**.

## Install

You need macOS 14 or later and Xcode command line tools.

```bash
git clone https://github.com/Fanthoni/stay-awake.git
cd stay-awake
./build.sh
```

Move `Stay Awake.app` to Applications and open it.

## How it works

Stay Awake holds a `PreventUserIdleDisplaySleep` power assertion. macOS releases it automatically if the app quits or crashes. The app does not store passwords or tokens.

## License

[MIT](LICENSE)
