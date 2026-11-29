<p align="center">
  <img src="assets/icon.png" width="128" alt="MacSwitch icon">
</p>

# MacSwitch

Press **fn (🌐) + number** to switch the keyboard layout on macOS.

- `fn + 1` selects the first enabled layout, `fn + 2` the second, and so on up to `fn + 9`.
- A small 🌐 icon in the menu bar shows the key map. You can assign any layout to any key there.
- The menu also has a **Launch at login** switch and **Quit**.
- It uses the layouts you enabled in System Settings → Keyboard → Input Sources.

Requires macOS 13 or later (Apple Silicon and Intel).

<p align="center">
  <img src="assets/light-view.png" width="320" alt="MacSwitch menu with the fn + number key map">
  <img src="assets/dark-view.png" width="320" alt="MacSwitch menu with the fn + number key map">
</p>

## Install

1. Download `MacSwitch.dmg` from the [Releases](../../releases) page and open it.
2. Drag `MacSwitch.app` to the `Applications` folder.
3. Right-click the app and choose **Open**. Confirm the warning. The app is not notarized, so macOS asks once.
   If macOS still refuses, run `xattr -dr com.apple.quarantine /Applications/MacSwitch.app`.
4. Allow **Accessibility** access when macOS asks (System Settings → Privacy & Security → Accessibility).
   If `fn + number` does nothing, also allow **Input Monitoring**.
5. Click the 🌐 icon in the menu bar and turn on **Launch at login**.

After you update the app, macOS may ask for the permission again. Remove the old MacSwitch entry in the Accessibility list and add the app again.

## Layout order

By default `fn + 1` to `fn + 9` follow the order macOS gives. To change a key, open the menu, point at its `fn + N` row, and pick a layout. The choice is saved. **Reset to system order** removes your choices.

The menu reads the enabled layouts each time it opens, so a layout you add in System Settings shows up at once.

## Build from source

Needs Xcode command line tools.

```bash
zsh build.sh            # build/MacSwitch.app (universal)
zsh build.sh --install  # also copy to ~/Applications and start it
zsh build.sh --dmg      # also create dist/MacSwitch.dmg for a release
```

## Release

A push to `main` creates a GitHub release when the version is new.

1. Change the number in `VERSION`.
2. Add a `## [x.y.z] - date` section to `CHANGELOG.md`. The release notes use this section.
3. Push to `main`.

The workflow builds the app and publishes tag `vx.y.z` with `MacSwitch.dmg`. If the tag exists, it does nothing. If the changelog section is missing, it fails.

## How it works

A session event tap (`CGEventTap`) watches for a number key with the fn flag. It selects the layout with `TISSelectInputSource` and swallows the key press, so no digit is typed. Other fn combinations, such as fn + arrow, are not changed.

## License

[MIT](LICENSE)
