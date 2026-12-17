# NeonCursor V2

macOS menu-bar cursor effects app (Apple Silicon / Swift Package Manager).

## Features
- Independent transparent overlay window per display; rebuilds when launched.
- RGB neon cursor ring.
- Adjustable ring diameter (20–110 px).
- Adjustable trail duration (0.1–2.0 seconds), strength (10–100%), and width (1–30 px).
- Optional RGB click ripple effect.
- Login launch toggle via SMAppService (macOS 13+).
- Preferences saved with UserDefaults.

## Build
```bash
chmod +x build.sh
./build.sh
open NeonCursor.app
```

If macOS asks for permission, review System Settings > Privacy & Security. Global click ripple uses a global mouse event monitor and may require Accessibility/Input Monitoring permissions depending on macOS configuration. The app is unsigned except for local ad-hoc signing. Build and test on the target Mac.
