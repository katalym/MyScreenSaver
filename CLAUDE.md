# MyScreenSaver

Delphi 13 (VCL, Win64) screensaver (`.scr`) and standalone photo/video viewer. No database, INI config in `%APPDATA%\MyScreenSaver\`.
**Start every session by reading [HandOff_MyScreenSaver.md](HandOff_MyScreenSaver.md)**: it holds the full project knowledge (units, features, caches, build, version rules, lessons, open items). Keep it up to date when the project changes. User docs: `README.md` (Russian and English parts): **keep it up to date with the app functionality** — whenever a change touches what the user sees or does (hotkeys, mouse, menus, dialogs, settings, caches / files in `%APPDATA%\MyScreenSaver`, behavior, version), update both language parts of `README.md` in the same round, together with the handoff.

## Rules
- Language of chat, handoffs and documents: English (Russian only when the user asks).
- Everything lives in the project root: no src/bin/dcu subfolders (user requirement).
- Build with `build.bat` (msbuild Release/Win64). It prints "Built" even if the exe is locked by a running instance: check `Get-Process MyScreenSaver`, ask the user to close it, never kill it. No PowerShell inside `build.bat`.
- **NEVER change the version number on your own, not even for a bug fix.** Bump it only when the user explicitly asks; you may SUGGEST a bump at the end of the work, nothing more. The version is set BY HAND in `MyScreenSaverVersion.rc` (4 places: FILEVERSION, PRODUCTVERSION, FileVersion, ProductVersion). No automation. brcc32 garbles strings with an even number of characters: use `"3.0.0.10\0"` form for those.
- Line endings: `.bat` always CRLF; `.pas` files are mixed (SettingsForm, Rules = CRLF; Config, Viewer, dproj = LF): detect first, preserve. Never use `sed -i` on pas/bat/dproj. All `.pas` have a UTF-8 BOM (Cyrillic strings need it).
- Git: commit only after the user approves the message; never push. `.gitignore` excludes binaries and `.dcu`.
- Never run automated UI tests that press E-mail/Share buttons (opens the user's mail client); SendKeys goes to the foreground window: stop if `AppActivate` fails. Ask the user to verify visually.
- `MyScreenSaver\` subfolder = a copy of the `%APPDATA%\MyScreenSaver` data (ini + caches) from another machine, kept for diagnosis only; it is untracked, do not commit it.

## Known pitfalls
- Video goes through Windows Media Player (`WMPLib`). While a video starts, the screen is black (photo fades out, video hidden until size check). A file WMP cannot play may raise no error and no "ended" event: `StartVideo` therefore arms a 6 s watchdog (`VideoStartTimeoutMs`) that is replaced by the 6 h safety timer only when state 3 (playing) arrives.
- Even random order (`TRandomRule`, level in `shown.cache`) only picks files whose shown count is <= the level. A video that is skipped (too large, unplayable, start timeout) or a missing file must be counted with `MarkShown` (`MarkVideoSkipped`), otherwise it stays at count 0 forever and, once all photos were shown, ONLY such files are picked: black screen, next/previous do not help (diagnosed 2026-12-07 from the other machine's caches: 208 of the last 212 history entries were videos; 149 videos + 1 photo had no counter).
- In Delphi 13 `TBitBtn` is not a `TButton`; use `Sender as TComponent`.
