# Legacy plugin (OpenCode Desktop 2.3–2.5)

OpenCode Desktop 2.6+ no longer loads legacy Electron `.cjs` GUI plugins and
supports `opencode://session/<id>` deep links natively. On those versions, use
the shims in `shims/` and ignore this directory.

Before native deep links existed, the desktop app needed this GUI plugin plus a
request file:

1. Copy this directory to
   `~/.config/opencode/plugin/opencode-deja-resume/` (or install the 0.1.x npm
   package), so it contains `package.json` and `gui-experimental.cjs`.
2. Copy the 0.1.x shim from git history (`git show 781edf2:shims/opencode-linux.sh`,
   or the macOS/Windows equivalent) to `/usr/local/bin/opencode` (or the Windows
   equivalent).
3. Restart the desktop app.

The plugin watches `~/.local/share/opencode/deja-resume.json`, calls
`ctx.tabs.open({ server, id }, { focus: true })`, and deletes the request.

This legacy path was verified with OpenCode Desktop 2.3.0–2.4.2.
