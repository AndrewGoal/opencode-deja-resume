#!/bin/sh
# opencode CLI shim (Linux).
#
# `deja resume <session-id> --exec` runs `opencode -s <session-id>`, which this
# shim sends to the OpenCode desktop app as an `opencode://session/<id>` deep
# link; the app opens or focuses the session's tab itself. Everything else
# falls back to the normal CLI.

is_ses_id() {
  case "$1" in
    ses_*) return 0 ;;
    *) return 1 ;;
  esac
}

resume_desktop() {
  sid="$1"
  # The app handles session deep links itself (`opencode://session/<id>` on
  # stable; `opencode-rune://` on dev): it opens or focuses the session tab,
  # both when the app is already running and when the link starts it.
  if command -v opencode-desktop >/dev/null 2>&1; then
    app=opencode-desktop
  elif [ -x /usr/bin/opencode-desktop ]; then
    app=/usr/bin/opencode-desktop
  else
    return 1
  fi
  setsid -f "$app" "opencode://session/$sid" >/dev/null 2>&1
  return 0
}

if [ $# -gt 0 ]; then
  case "$1" in
    -s|--session)
      if [ $# -ge 2 ] && is_ses_id "$2"; then
        resume_desktop "$2" && exit 0
      fi
      ;;
    -s=*|--session=*)
      sid="${1#*=}"
      if is_ses_id "$sid"; then
        resume_desktop "$sid" && exit 0
      fi
      ;;
    ses_*)
      resume_desktop "$1" && exit 0
      ;;
  esac
fi

# Fallback: prefer the CLI bundled with the desktop app (same version as the
# shared background service), then the user's mise-installed CLI.
for c in \
  "/usr/share/opencode/opencode-cli" \
  "$HOME/.local/share/rune-opencode.stable/cli/"*/opencode-cli \
  "$HOME/.local/share/mise/shims/opencode" \
  "/usr/lib/opencode-desktop/opencode-cli"
do
  if [ -x "$c" ]; then
    exec "$c" "$@"
  fi
done

echo "opencode: CLI not found" >&2
exit 127
