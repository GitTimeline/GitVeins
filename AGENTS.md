# AGENTS.md

Guidance for AI coding agents working on GitVeins, an animated Git history visualizer.

## Map
- `src/web/index.html`: the whole UI (about 1,500 lines of HTML, CSS and plain JavaScript)
- `src/MainWindow.xaml.cs`: WebView2 host, Git export, script bridge, bundled runtime
- `src/App.xaml.cs`: startup and crash log
- `installer.iss`, `*.cmd`: packaging
- `task.md`: an earlier native Win2D plan. It does not describe the current app; do not implement it unless asked.

## Commands
- Build and run: `build.cmd` (Windows, .NET 10 SDK)
- Installers: `build-release.cmd`
- No test suite, linter or package manager. Say what you could not verify.

## How index.html works
It is layered: many `<script>` blocks run in order, and later blocks **wrap or replace** earlier functions and handlers (`node`, `wire`, `layout`, `route`, `frame`, `dayNode`, `$('file').onchange`, `$('q').onkeydown`, `$('seek').oninput` and others).
- Before editing a function, search for every reassignment of its name. The last one wins.
- Do not reorder script blocks. Some move DOM elements created by earlier ones.
- `$('id')` lookups depend on element ids. Keep them stable.

Key state: `C` (commits of the loaded block), `t` (playback position), `win` (`start` and `total` in the whole history), `big` (indexed file, private to its block), `opt` (settings), `cam` (camera).

## Large histories
A worker records the byte offset of each commit. `read()` lays out one block, `prefetch()` prepares the next and `swap()` changes blocks, keeping `OVERLAP` commits in common. User-facing numbers must be global (`win.start + i`), never block numbers. Keep work per frame independent of total history size.

## Rendering
Video export replaces `requestAnimationFrame`, `performance.now` and `devicePixelRatio`, then draws frames itself and writes Matroska. New animations must take time from `performance.now()` or the frame clock. Anything visible outside the canvas must also be composited in `render()`, or it will be missing from videos.

## Contracts: change all sides together
- History format: records start with `%x1e`, fields split by `%x1f`. Used by C#, the parser, the indexer, the Guide command and the embedded `.bat`.
- Bridge: C# adds the **Open repository** button after `#load`, writes to `#msg`, calls `#file.onchange`, and accepts only the `openRepo` message from `https://app.local/`.

## Keep these names
These still use the old names so that upgrades keep user data: `Downloads\TimelineVisualizer`, `%LOCALAPPDATA%\TimelineVisualizer`, installer `AppId=TimelineVisualizer`, and storage keys `commitvisualizer-theme`, `cv-opt2`, `cv-pin`.

## Rules
- Keep every existing view, style and setting.
- Add no runtime dependency or CDN link; the app must work offline.
- Keep the page runnable in a normal browser: guard app-only features.
- Treat repository text (messages, authors, branch names) as untrusted. Use `textContent` or canvas text, not `innerHTML`.
- Never log or upload history contents.
- Keep copyright lines in `Icon & License/LICENSE` and the in-app license.
- Keep edits small and preserve CRLF line endings.