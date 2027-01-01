# GitVeins

<p align="center">
  <img src="https://github.com/GitTimeline/GitVeins/blob/main/Icon%20&%20License/icon.ico?raw=true" width="128" alt="GitVeins logo">
</p>

<h1 align="center">GitVeins</h1>

<p align="center">
  Turn your Git history into an animated graph you can watch and share.<br>
  Commits appear in order, branches grow and merge, and the replay exports to video.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0078D4" alt="Windows 10 and 11">
  <img src="https://img.shields.io/badge/.NET-10-512BD4" alt=".NET 10">
  <img src="https://img.shields.io/badge/UI-WinUI%203-424A7A" alt="WinUI 3">
  <a href="Icon%20%26%20License/LICENSE"><img src="https://img.shields.io/badge/license-MIT-green" alt="MIT license"></a>
</p>

<p align="center">
  <a href="https://github.com/GitTimeline/GitVeins">Repository</a> ·
  <a href="CONTRIBUTING.md">Contributing</a> ·
  <a href="AGENTS.md">AGENTS.md</a>
</p>

## Contents

[What is GitVeins?](#what-is-gitveins) · [Features](#features) · [How to](#how-to) · [Requirements](#requirements) · [Quick start](#quick-start) · [Loading a history](#loading-a-history) · [Controls](#controls) · [Video rendering](#video-rendering) · [Large histories](#large-histories) · [Building and installers](#building-and-installers) · [Project layout](#project-layout) · [Data and privacy](#data-and-privacy) · [Troubleshooting](#troubleshooting) · [FAQ](#faq) · [Contributing](#contributing) · [License](#license)

## What is GitVeins?

GitVeins is a free, MIT-licensed Git history visualizer, commit graph animator and repository timeline video maker in one. It replays a repository's history as an animated graph: commits appear in order, branches grow and merge, and you can export the replay as a video.

It is a single web page (`src/web/index.html`) that also ships as a Windows app (C#, WinUI 3, WebView2). Open the page in Edge or Chrome to try it with demo data, or build the Windows app to open real repositories and export video.

## Screenshots

![GitVeins Git timeline visualizer, screenshot 1](https://github.com/GitTimeline/asssests/blob/main/Screenshot%202027-01-01%20042647.png?raw=true)


![GitVeins repository timeline, screenshot 3](https://github.com/GitTimeline/asssests/blob/main/Screenshot%202027-01-01%20042937.png?raw=true)


![GitVeins branch and commit visualization, screenshot 5](https://github.com/GitTimeline/asssests/blob/main/Screenshot%202027-01-01%20055542.png?raw=true)

![GitVeins animated commit graph, screenshot 6](https://github.com/GitTimeline/asssests/blob/main/Screenshot%202027-01-01%20055609.png?raw=true)


![GitVeins commit timeline view, screenshot 8](https://github.com/GitTimeline/asssests/blob/main/Screenshot%202027-01-01%20055651.png?raw=true)


![GitVeins Git visualization, screenshot 10](https://github.com/GitTimeline/asssests/blob/main/Screenshot%202027-01-01%20055720.png?raw=true)

### Views

Eight ways to look at your history. Each one changes how commits and branches are placed on screen.

| View | What you see | Good for |
|---|---|---|
| Day clusters (default) | Commits grouped around a marker for each day | Activity over time, videos |
| Left to right | Classic graph with one row per branch | Reading branches and merges |
| Right to left | The timeline mirrored | A different direction of flow |
| Bottom to top | History grows upward | Tall screens |
| Top to bottom | History grows downward | Tall screens |
| Spiral | Commits wound into a spiral | Showcases |
| 3D tower | A rotating tower | Intros and demos |
| 3D tunnel | Flight through the history | Intros and demos |

The 3D views show a window of recent commits around the current position, so they stay smooth even on big repositories.

### Themes

27 themes in four families. Change theme from the **Edit** panel with the `<` `>` buttons or the theme menu. The default is Classic Dark, and your choice is remembered between sessions.

| Family | Themes |
|---|---|
| Light | Classic, Sakura, Desert, Solarized Light, Lavender, Mint, Paper, Arctic |
| Dark | Classic Dark, Dracula, Nord, Monokai, Solarized Dark, Gruvbox, Tokyo Night, Catppuccin, Rose Pine, Coffee, Midnight |
| Colorful and tech | Blueprint, Terminal, Ocean, Forest, Sunset, Cyberpunk, Matrix |
| Accessibility | High Contrast |

### Commit node styles (28)

Card, Glass, Outline, Pill, Orb, Hexagon, Terminal, Sticky note, Resolve style, Unreal style, Blender style, Bubble, Soft raised, Neon frame (default), Gradient, Side stripe, Brackets, Underline, Ticket, Tag, Speech bubble, App window, Folder, Microchip, Photo frame, Octagon, Diamond, Ring.

### Day node styles (21)

Capsule, Circle, Square, Rounded square, Hexagon, Diamond, Octagon, Star badge, Sun, Calendar page (default), Ticket, Ring, Outline, Neon, Gradient, Speech bubble, Shield, Flag, Cloud, Stacked cards, Terminal. Choosing one switches to Day clusters.

### Lines

Lines connect commits and branches. Pick a shape and an animation.

- **Shapes (12):** Circuit, Curve, Straight, Rounded elbow, Loose spline (default), Step first, Step last, Angled, Arc, Hanging cable, Wavy, Zigzag.
- **Animations:** Grow, Flowing dashes, Particles, Comet (default), Neon pulse, Electric, Beads, Moving arrows, None.

### Appear effects (24)

Control how each commit enters the screen: Quick fade, None, Slow fade (default), From top, From bottom, From left, From right, From front, From back, Top and bottom, Mixed directions, Smooth along link, Break and shake, Pop, Bounce drop, Flip sideways, Flip over, Spin in, Swing, Elastic, Glitch, Wipe, Unfold, Shatter assemble.

**Appear time** sets how long an effect takes, **Appear at** where on screen it starts, and **Fade distance** how far a node travels while fading in.

### Playback and exploration

- Speed from 1 to 100 commits per second, with the remaining time shown in the top bar.
- A live commit feed with commit number, branch, author and message. Its height is adjustable.
- Click a commit for author, date, branch, hash and full loaded message. GitHub loads add an **Open on GitHub** link.
- Search by message, author or hash.
- **Smooth view** keeps motion even across busy and quiet days.
- Color by branch or day, author, month, or random.
- Appearance controls: size, corners, shadow, message and author toggles, background video, GIF or photo with blur, opacity and fit.
- Tools: Save PNG, full screen and video render.

Settings are remembered between sessions.

## How to

### Visualize your own repository

1. Start GitVeins and press **Open repository**.
2. Pick the project folder.
3. Wait for the percentage to finish. Playback starts by itself.

### Visualize a GitHub repository

1. Type `owner/repo` or paste the link.
2. Press **Load**. A `.history` file is also downloaded for later.

### Change the look

1. Press **Edit**.
2. Choose a theme, then View, Node, Line, Animation and Color by. The `<` `>` buttons step through each list.
3. Adjust Size, Corners and Shadow, and turn Message or Author on or off.
4. Press **Pin panel to the side** to keep the panel open while you try things (wide screens).

### Add a background

In **Edit**, choose **Background video, GIF or photo**, then set Blur, Opacity and Fit (Fill or Show all). The background is not saved between sessions.

### Find a commit

Press `/`, type part of a message, author or hash, and press `Enter`. Press `Enter` again for the next match. Indexed `.history` files are searched in full.

### Jump to a point in history

Drag the position slider, or enter a number in **Start from commit #**.

### Make a video

1. Set up the view, style, theme and speed.
2. Press **Render**, choose resolution and frame rate.
3. Set a one minute length limit for a test, check it, then render in full.

Video length is roughly the number of commits divided by the speed. For example, 6,000 commits at 10 per second is about 10 minutes.

### Save a picture or go full screen

Use **Save PNG** or **Full screen** in the **Edit** panel.

## Requirements

**To run the app:** Windows 10 (1809 or later) or Windows 11, x64. Git is needed only for **Open repository**. The installers take care of WebView2.

**To build:** .NET 10 SDK, and Inno Setup 6 or later for installers.

## Quick start

```bat
git clone https://github.com/GitTimeline/GitVeins.git
cd GitVeins
build.cmd
```

This builds `build\standalone\GitVeins.exe` and starts it.

To try the interface without building, open `src/web/index.html` in Edge or Chrome. It starts with demo data.

## Loading a history

### Open repository (Windows app)

Choose a repository folder. GitVeins runs Git, shows the progress, saves a `.history` file to `Downloads\TimelineVisualizer` and loads it.

### GitHub

Enter `owner/repo` or a repository link and press **Load**. Without sign-in, GitHub allows 60 requests per hour with up to 100 commits each, so large repositories load only partly and are marked incomplete.

### History file

Run this inside any repository, then use **Open history file**:

```bash
git log --all --topo-order --reverse --date=iso-strict --decorate=short --pretty=format:"%x1e%h%x1f%p%x1f%an%x1f%ad%x1f%B%x1f%D" --output=repo.history
```

On Windows, the **Guide** also offers a `.bat` file that does this for you.

Each record starts with byte `0x1E`. Its fields are separated by `0x1F`: short hash, parent hashes, author, date, message, ref names. JSON files saved by the GitHub loader also open.

## Controls

| Action | Input |
|---|---|
| Play or pause | `Space` |
| Step one commit | `←` `→` |
| Follow the replay again | `F` |
| Search | `/`, type, then `Enter` |
| Close a popup or the panel | `Esc` |
| Pan | Drag |
| Zoom | Mouse wheel or pinch |
| Rotate 3D views | Drag (hold `Shift` to pan) |

The bottom bar has play, restart, follow, the position slider, speed (1 to 100 commits per second) and the feed height. **Start from commit #** jumps into an indexed history.

## Video rendering

Press **Render**, choose 1080p, 2K or 4K and 24, 30 or 60 fps, optionally limit the length, then pick where to save.

- Frames are drawn one by one, so a slow PC takes longer without dropping frames. This is not screen recording.
- The video starts at commit 1 and uses your current view, style, theme, speed and feed.
- Output is `.mkv` (H.264, or VP9 as a fallback) with no audio.
- Keep the app open. Closing it or a crash loses the video, while **Cancel** saves the part already rendered.
- Long renders need a lot of disk space. Render one minute first to check the size.

## Large histories

A text `.history` file is indexed once per load in a background worker. GitVeins then lays out one block of 20,000 commits at a time, prepares the next block in advance and switches to it during playback.

Current limits:
- Branch rows, day totals and links are calculated per block.
- At most 20 branch heads are shown per block, and messages are cut to 500 characters.
- The index is not saved, and the app reads the whole file into memory.
- GitHub and JSON loads are not indexed.

## Building and installers

| Script | Result |
|---|---|
| `build.cmd` | Standalone build in `build\standalone\`, then runs it |
| `build-release.cmd` | Installers in `release\` |

- `GitVeins-Setup.exe` is small. It uses the WebView2 in Windows and can install it if missing. The build script downloads Microsoft's bootstrapper for this.
- `GitVeins-Standalone-Setup.exe` carries its own WebView2 and works offline. It is built only when the x64 **Fixed Version** `.cab` from [Microsoft](https://developer.microsoft.com/microsoft-edge/webview2/) is next to `build-release.cmd`.

The bundled runtime does not update itself, so rebuild with a newer `.cab` regularly. If `build.cmd` bundles it, share the whole `build\standalone` folder, not only the exe.

## Project layout

```
GitVeins/
├─ src/
│  ├─ web/index.html        the whole user interface
│  ├─ MainWindow.xaml(.cs)  window, WebView2 setup, Git bridge
│  ├─ App.xaml(.cs)         startup and crash reporting
│  └─ TimelineVisualizer.csproj
├─ Icon & License/          icon.ico and LICENSE
├─ build.cmd, build-release.cmd, add-webview2.cmd
├─ installer.iss            Inno Setup script
└─ task.md                  earlier plan for a native Win2D version
```

The internal project name is still `TimelineVisualizer`; the product name is GitVeins.

## Data and privacy

- History files contain commit messages and author names. Do not share files made from private repositories.
- Local files are processed on your PC. The GitHub loader sends requests to `api.github.com`.
- Histories: `Downloads\TimelineVisualizer`. Settings and browser profile: `%LOCALAPPDATA%\TimelineVisualizer`.

## Troubleshooting

| Problem | What to do |
|---|---|
| "Git was not found" | Install Git for Windows and restart the app |
| "Could not start WebView2" | Install the WebView2 Runtime or use the standalone installer |
| Loading stays at 0% | Git is still sorting a large history |
| Slow playback | Use Straight lines, Animation: None and Shadow: 0 |
| App crashes | Read `%TEMP%\TimelineVisualizer-crash.txt` |

## FAQ

**What is GitVeins?** A free, MIT-licensed tool that animates Git commit history and branches.

**Can I turn my Git history into a video?** Yes. **Render** exports 1080p, 2K or 4K video of the replay.

**Does it work with private repositories?** Yes. Use **Open repository** or a history file; both are processed on your PC.

**Does it work on macOS or Linux?** The web page can be opened in a browser there. The packaged app is Windows only, and video export needs Edge or Chrome.

**Can it handle very large repositories?** Text histories are indexed and shown in blocks. See [Large histories](#large-histories) for the limits.

**How do I change the look quickly?** Open **Edit**, then step through theme, view, node, line, animation and color with the `<` `>` buttons. Pin the panel to keep it open while you try things.

**What background can I use?** A video, GIF or photo, with blur, opacity and fit (Fill or Show all). The background resets between sessions.

**Can I search the whole history?** Yes. Indexed `.history` files are searched in full. Press `Enter` again for the next match.

**How long will my video be?** Roughly the number of commits divided by the speed. For example, 6,000 commits at 10 per second is about 10 minutes.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). AI coding agents should also read [AGENTS.md](AGENTS.md).

## License

MIT. Copyright (c) 2026-present GitTimeline, InterCentury and TokyoNet. See [LICENSE](Icon%20%26%20License/LICENSE).
