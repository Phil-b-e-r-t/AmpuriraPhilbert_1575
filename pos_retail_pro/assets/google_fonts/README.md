# Bundled fonts (for fully offline use)

The app uses the Inter font through the `google_fonts` package. When a matching
font file is placed in this folder, the package uses it directly instead of
downloading it, so the font also works on a first launch with no internet.

Download Inter from https://fonts.google.com/specimen/Inter and copy these files
into this folder (exact names):

- `Inter-Regular.ttf`
- `Inter-Medium.ttf`
- `Inter-SemiBold.ttf`
- `Inter-Bold.ttf`

No other change is needed. Without these files the app still works; it just
downloads Inter the first time it is online and caches it on the device.
