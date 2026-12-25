@echo off
setlocal EnableExtensions

rem opencode CLI shim (Windows).
rem
rem `deja resume <session-id> --exec` runs `opencode -s <session-id>`, which
rem this shim sends to the OpenCode desktop app as an
rem `opencode://session/<id>` deep link; the app opens or focuses the session's
rem tab itself. Everything else falls back to the normal CLI.

set "SID="
if /I "%~1"=="-s" set "SID=%~2"
if /I "%~1"=="--session" set "SID=%~2"
if defined SID goto :check

set "ARG=%~1"
if /I "%ARG:~0,4%"=="ses_" set "SID=%ARG%"
if /I "%ARG:~0,3%"=="-s=" set "SID=%ARG:~3%"
if /I "%ARG:~0,10%"=="--session=" set "SID=%ARG:~10%"
if defined SID goto :check
goto :tui

:check
if not "%SID:~0,4%"=="ses_" goto :tui

:resume
start "" "opencode://session/%SID%"
exit /b 0

:tui
if exist "%USERPROFILE%\scoop\shims\opencode.exe" (
  "%USERPROFILE%\scoop\shims\opencode.exe" %*
  exit /b %ERRORLEVEL%
)
if exist "%USERPROFILE%\scoop\apps\opencode-desktop\current\resources\opencode-cli.exe" (
  "%USERPROFILE%\scoop\apps\opencode-desktop\current\resources\opencode-cli.exe" %*
  exit /b %ERRORLEVEL%
)
if exist "%ProgramFiles%\OpenCode\resources\opencode-cli.exe" (
  "%ProgramFiles%\OpenCode\resources\opencode-cli.exe" %*
  exit /b %ERRORLEVEL%
)
if exist "%LOCALAPPDATA%\Programs\opencode\resources\opencode-cli.exe" (
  "%LOCALAPPDATA%\Programs\opencode\resources\opencode-cli.exe" %*
  exit /b %ERRORLEVEL%
)
echo opencode: CLI not found >&2
exit /b 127
