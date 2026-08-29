#!/usr/bin/env sh
# Run pwe from Linux/macOS (or Git Bash/WSL on Windows), whether PWE is
# installed at a fixed location or run portably - copied to a USB key, a
# network share, a different drive/machine, with nothing installed. Thin
# shim that finds a pwsh and hands off to Invoke-pwe.ps1, which does the
# actual bootstrap (via conf/init.ps1) and argument handling - see that
# script for -Command/-Enter/-Connect/-PSEnvs/-Modules documentation.
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
ROOT="${PWEInstallPath:-$(cd "$SCRIPT_DIR/.." && pwd)}"

# Resolve a pwsh to run under: a bundled portable runtime first (reserved
# for a future fully-offline distribution, not shipped by default), then
# whatever "pwsh" resolves to on PATH.
if [ -x "$ROOT/app/pwsh/pwsh" ]; then
	PWSH="$ROOT/app/pwsh/pwsh"
elif command -v pwsh >/dev/null 2>&1; then
	PWSH=$(command -v pwsh)
else
	echo "Invoke-pwe.sh: no pwsh found. Install PowerShell 7+ (https://aka.ms/powershell), or drop a portable copy under '$ROOT/app/pwsh/'." >&2
	exit 1
fi

exec "$PWSH" -NoProfile -File "$SCRIPT_DIR/Invoke-pwe.ps1" "$@"
