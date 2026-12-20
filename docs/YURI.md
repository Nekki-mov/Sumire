# Yuri

Custom smoked-glass OSD for Sumire.

- Native Ryoku theme palette.
- Volume, microphone and brightness.
- Animated level indicators and custom vector icons.
- No additional background service.
- No modification to the Valentines bundle.

The canonical design lives in components/osd/yuri-osd/Main.qml.

## Recovery

Install Main.qml as Yuri.qml alongside the persistent
OsdDesignLoader.qml overlay in:

    ~/.config/ryoku/user_edits/quickshell/shell/modules/osd/

The loader redirects only the valentines-osd contribution.
Other OSD designs retain their normal behavior.

Review the loader fork after Ryoku updates.
Verify the wallpaper palette changes and multimedia controls.
The component is not published to Ryostore.
