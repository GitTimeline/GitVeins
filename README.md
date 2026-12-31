# GitVeins: Git Timeline Visualizer for Windows

Animated git history replay, a C# WinUI 3 window that runs the web app (`src\web\index.html`) in WebView2.

## Requirements
Windows 10 (1809+) or 11 x64, .NET 10 SDK, Git, and Inno Setup 6+ for the installer.

## Build
- `build.cmd` builds a standalone `build\standalone\GitVeins.exe` and runs it. The target PC needs no .NET or Windows App SDK install.
- `build-release.cmd` builds the installer into `release\`.

## Use
The interface is the web page. **Open repository** saves a history file to `Downloads\TimelineVisualizer` and loads it.
WebView2 is covered by the two installers below.

## Icon
Put `icon.ico` in `Icon & License\`. It is picked up on the next build; without it, the build still works.

## License
MIT © GitTimeline, InterCentury, TokyoNet, see `Icon & License\LICENSE`.

## Large histories
A `.history` text file is indexed once per load (commit start positions). Only one window of commits (10,000 to 50,000) is drawn; use **Whole history** to jump and Enter in Search to search all of it.
Limits: branch rows, statistics and links are per window. GitHub and JSON loads are not indexed. The index is not saved.

## Two installers
`build-release.cmd` writes to `release\`:

- `GitVeins-Setup.exe`: small. Uses the WebView2 in Windows, and downloads it during setup if it is missing.
- `GitVeins-Standalone-Setup.exe`: large, carries its own WebView2 and works offline. Built only when the **Fixed Version** x64 `.cab` from https://developer.microsoft.com/microsoft-edge/webview2/ is next to `build-release.cmd`.

The bundled runtime does not update itself, so rebuild with a newer `.cab` from time to time.
`build.cmd` also bundles the runtime when the `.cab` is present; share the whole `build\standalone` folder, not the exe alone.
