@echo off
setlocal

rem Wraps Invoke-pwe.ps1 so it can be run straight from cmd.exe, Explorer, a
rem scheduled task, or anywhere else that isn't already a PowerShell session
rem - no PowerShell-specific knowledge required from the caller. All the
rem real logic (self-locating the PWE root, resolving the right pwsh,
rem bootstrapping via conf/init.ps1) lives in Invoke-pwe.ps1 itself; this is
rem a thin dispatcher that just finds something able to run that script.
rem
rem Prefers pwsh.exe (PowerShell 7+) if it's on PATH - Invoke-pwe.ps1 will
rem resolve/relaunch into the right pwsh either way, so this just skips a
rem redundant hop when one's already reachable. Falls back to powershell.exe
rem (Windows PowerShell 5.1, always present on Windows), which is why
rem Invoke-pwe.ps1's own pwsh-resolution logic is written to run under 5.1
rem too, not just 7+.
rem
rem Usage (same arguments as Invoke-pwe.ps1 - see its own help for details):
rem   Invoke-pwe.cmd -Command "pwe dag.list"
rem   Invoke-pwe.cmd -Enter
rem   Invoke-pwe.cmd -Connect

set "PWE_CMD_DIR=%~dp0"

where pwsh.exe >nul 2>nul
if %ERRORLEVEL% EQU 0 (
	pwsh.exe -NoProfile -ExecutionPolicy Bypass -File "%PWE_CMD_DIR%Invoke-pwe.ps1" %*
) else (
	powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%PWE_CMD_DIR%Invoke-pwe.ps1" %*
)

exit /b %ERRORLEVEL%
