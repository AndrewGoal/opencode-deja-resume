#!/bin/sh
# opencode CLI shim (macOS).
#
# `deja resume <session-id> --exec` runs `opencode -s <session-id>`, which this
# shim sends to the OpenCode desktop app as an `opencode://session/<id>` deep
# link; the app opens or focuses the session's tab itself. Everything else
# falls back to the bundled TUI CLI.

is_ses_id() {
  case "$1" in
    ses_*) return 0 ;;
    *) return 1 ;;
  esac
}

resume_desktop() {
  sid="$1"
  if /usr/bin/open "opencode://session/$sid" >/dev/null 2>&1; then
    return 0
  fi
  return 1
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

# Fallback: the TUI CLI bundled with the desktop app.
for c in \
  "/Applications/OpenCode.app/Contents/Resources/opencode-cli" \
  "$HOME/Library/Application Support/ai.opencode.desktop/cli/"*/opencode-cli
do
  if [ -x "$c" ]; then
    exec "$c" "$@"
  fi
done

echo "opencode: CLI not found (is the OpenCode desktop app installed?)" >&2
exit 127
