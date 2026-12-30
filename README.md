<img src="preview.png" alt="A selected region of a website with an arrow drawn on it, the editing toolbar above, and the capture history open in the bar" width="800">

# Snipdeck

A capture panel for Omarchy that uses the installed Omasnap. With a delay set, the panel hides and waits before the selection starts. For scrolling captures, open the editor from the preview. With editing first turned off, Omasnap's own save and copy settings apply.

| Shortcut | Action |
|---|---|
| 1–5 | Smart, region, window, screen or scroll |
| T | Switch between no delay and a 3, 5 or 10 second delay |
| E | Turn editing first on or off |
| Space | Capture |
| Ctrl+V | Edit an image from the clipboard |
| ? | Show or hide the shortcuts |
| Q | Quit |

## Install

The app and the bar widget are installed separately. Start with the app, which needs Qt 6 and CMake:

```bash
git clone https://github.com/jonaprieto/omarchy-snipdeck.git ~/Work/snipdeck
cd ~/Work/snipdeck
bin/test
cmake --install build --prefix ~/.local
```

Then add the widget:

```bash
omarchy plugin add https://github.com/jonaprieto/omarchy-snipdeck.git --enable
```

## Omarchy bar

Left click the `jonaprieto.snipdeck` widget to open the history, or right click it to open the capture panel. The history lists the PNG files saved in `~/Pictures/Screenshots` or in `OMASNAP_SCREENSHOT_DIR`. Scroll to see more. Click a thumbnail to open it in the default viewer, edit it with Omasnap, or copy it with wl-copy. Captures that were only copied to the clipboard do not appear in the history.

The icons on each row edit, copy, open or move the screenshot to the trash. Confirm with the second trash button, or cancel with ×. To get a screenshot back, open the trash in your file manager. Moving to the trash needs `gio`.

## Editing and sharing

Turn on "Edit immediately" in the bar card, or press E in the panel. It is on by default and is saved in `~/.config/snipdeck-edit-first`. The commands `snipdeck --quick smart` and `snipdeck --quick fullscreen` follow this setting. They are used for Print Screen, Super+Ctrl+Alt+C and the MacMode shortcuts ⌘⇧3 and ⌘⇧4. Shortcuts that only copy skip the editor. Scrolling captures are edited from the preview.

Drag a thumbnail from the history into any app that accepts PNG files. This shares the whole saved file. Click it to open it.

## Math and blur

![The Snipdeck editor with a formula and a blurred area](editor.png)

Press **J** or choose **∑**, click on the capture, type an expression such as
`x_{1,2} = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}` and press **Enter**.
Double-click it to edit it before exporting. A subset of LaTeX is supported:
fractions, roots, powers, subscripts and common symbols. Press **T** to go back
to plain text.

Press **U** or choose the drop, then drag a rectangle to blur it. To hide
private data, use the shield, **D**. A blur can leave details visible.

Snipdeck 0.4 needs its own editor: Omasnap 1.27.0 with the changes in
`omasnap.patch`. It is installed as `snipdeck-editor`, and Omarchy's own package
stays as it is:

```bash
git clone https://github.com/omacom/omasnap.git ~/Work/snipdeck-omasnap &&
cd ~/Work/snipdeck-omasnap &&
git checkout --detach b894dc8f794310247bad223a2f3f36aabf18a65a &&
git apply ~/Work/snipdeck/omasnap.patch &&
bin/build &&
install -Dm755 build/omasnap ~/.local/bin/snipdeck-editor
```

To share, drag a screenshot's thumbnail or time from the history. The card closes when you let go. In the floating preview, drag the image to share it, or hold Shift while dragging to move the window. In the editor, press P to pin the image and drag it. The target must accept files or images.

## Remove

```bash
omarchy plugin remove jonaprieto.snipdeck
rm ~/.local/bin/snipdeck ~/.local/share/applications/snipdeck.desktop ~/.local/share/icons/hicolor/scalable/apps/snipdeck.svg
rm -r ~/.local/share/licenses/snipdeck
```

If you built the editor, also delete `~/.local/bin/snipdeck-editor`. Your screenshots stay where they are, and the editing setting stays in `~/.config/snipdeck-edit-first`.

## License

[MIT](LICENSE), the same as Omarchy.
