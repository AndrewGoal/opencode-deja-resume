# opencode-deja-resume

Open a **specific session tab** in the [OpenCode](https://opencode.ai) desktop app
from a terminal, a script, or [`deja resume`](https://github.com/vshulcz/deja-vu).

OpenCode Desktop supports session deep links natively:

```
opencode://session/<session-id>
```

This project provides a thin CLI shim so that `opencode -s <session-id>`—the
command `deja resume <id> --exec` runs—hands the session to the desktop app
instead of starting the terminal UI. No plugin or request file is needed.

```
deja resume ses_xxx --exec
        │
        ▼
opencode -s ses_xxx          (shim)
        │  opens opencode://session/ses_xxx
        ▼
OpenCode Desktop → opens or focuses the session's tab
```

## Requirements

- OpenCode Desktop with native session deep-link support (`opencode://session/<id>`).
  Verified on Linux with OpenCode Desktop 2.6.7.
- On desktop versions that predate the deep link (the old Electron-based 2.3–2.5
  builds), use the legacy plugin in [`legacy/`](legacy/README.md) instead.

## Install a shim

`deja resume <id> --exec` runs `opencode -s <id>`. The shim must be found
**before** any other `opencode` on `PATH`:

| OS | Copy | To |
| --- | --- | --- |
| macOS | `shims/opencode-macos.sh` | `/usr/local/bin/opencode` |
| Linux | `shims/opencode-linux.sh` | `/usr/local/bin/opencode` |
| Windows | `shims/opencode-windows.cmd` | a directory before your existing `opencode.exe` |

```sh
# macOS
sudo install -m 755 shims/opencode-macos.sh /usr/local/bin/opencode

# Linux
sudo install -m 755 shims/opencode-linux.sh /usr/local/bin/opencode
```

On Linux with mise (or another version manager) activating its own `opencode`
ahead of `/usr/local/bin`, put the shim in a directory you prepend in your
shell rc. mise rebuilds its command wrappers, so a symlink inside its own
directory does not survive:

```sh
mkdir -p ~/.local/share/opencode-shim/bin
ln -sf /usr/local/bin/opencode ~/.local/share/opencode-shim/bin/opencode
echo 'export PATH="$HOME/.local/share/opencode-shim/bin:$PATH"' >> ~/.bashrc
```

Also replace the stale mise shim if mise installed an older `opencode`
binary there:

```sh
ln -sf /usr/local/bin/opencode ~/.local/share/mise/shims/opencode
```

Then open a new terminal or run `source ~/.bashrc`.

On Windows, copy `shims/opencode-windows.cmd` to `%USERPROFILE%\bin\opencode.cmd`
and make sure `%USERPROFILE%\bin` comes before `%USERPROFILE%\scoop\shims`
(or wherever the real `opencode.exe` lives) in the user `PATH`.

The shim preserves the normal CLI: anything that is not a session id goes to
the original `opencode` / `opencode-cli`, so the TUI keeps working.

## Use

```sh
deja resume ses_xxx --exec
# or directly
opencode -s ses_xxx
opencode --session ses_xxx
opencode ses_xxx
```

The desktop app opens (or comes to the front) with that session's tab active.

> `deja resume ses_xxx` without `--exec` only prints the command. That is deja's
> own behavior; add `--exec` to run it.

## How it works

1. The shim sees `-s`, `--session`, `--session=`, or a bare `ses_*` session id.
2. Linux launches `opencode-desktop "opencode://session/<id>"` detached; macOS
   uses `open`; Windows uses the registered `opencode://` protocol handler.
3. The desktop app opens the session from its own server, or the first other
   listed server that has it, and focuses its tab.
4. If the app was not running, the deep link starts it and opens the session.

No plugin, no request file, no network listener, and no patched app files.

## Migrating from the old plugin (0.1.x)

OpenCode Desktop 2.6+ ignores legacy Electron `.cjs` plugins (it logs a warning
on startup). Remove the old install before switching to the deep-link shim:

```sh
opencode plugin remove opencode-deja-resume
# local clone/auto-discovery:
rm -rf ~/.config/opencode/plugin/deja-resume
rm -f ~/.local/share/opencode/deja-resume.json
```

Then install the shim above.

## Compatibility

- Linux: verified with OpenCode Desktop 2.6.7 on Hyprland/Wayland.
- macOS: updated to use the native deep link; not yet verified on 2.6.x.
- Windows: updated to use the registered `opencode://` protocol handler; not yet
  verified on 2.6.x.

## Uninstall

Restore your original `/usr/local/bin/opencode` (or remove the Windows shim).
No plugin cleanup is required if you never installed the legacy plugin.

## Notes

- The old shim fallback used mise first, which could launch an outdated CLI
  beside the desktop app's shared background service. The Linux shim now prefers
  the desktop-bundled CLI before mise.
- The session deep link scheme is `opencode://` on stable builds
  (`opencode-rune://` on dev builds).
- `deja` lives at <https://github.com/vshulcz/deja-vu>.

## License

MIT
