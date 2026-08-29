# Resolves the pwsh executable PWE should run under - dot-sourceable from a
# cold shell with no PWE module loaded yet (only uses built-in cmdlets), so
# it's safe to use from cmd/Invoke-pwe.ps1, conf/init.ps1, and
# cmd/Install-PWE.ps1 alike. This is what makes conf/env.yaml's PwshExe
# variable (an explicit full path to a pwsh binary - e.g. a portable
# PowerShell Core build anywhere on disk) actually take effect everywhere
# PWE spawns a pwsh process, not just at the original entry point: every
# consumer calls Resolve-PWEPwshExecutable instead of re-implementing its
# own search, so "which pwsh does PWE actually run under" is answered
# exactly once, the same way, everywhere.
#
# Resolution order:
#   1. conf/env.yaml's PwshExe - an explicit full path to the binary to use.
#      Empty/unset by default (falls through to the rest of this list).
#   2. A bundled portable runtime at app/pwsh/ - reserved for a future
#      fully-offline distribution, not shipped by default.
#   3. conf/env.yaml's pwshPath (a directory) + the platform's exe name -
#      the pre-existing convention this repo already used.
#   4. Whatever "pwsh" resolves to on PATH.
#   5. $PSHOME + the platform's exe name - the pwsh actually running this
#      very process, as a last resort so this never returns nothing.
function Resolve-PWEPwshExecutable {
	param([Parameter(Mandatory)][string]$PWEInstallPath)

	# $IsWindows doesn't exist under Windows PowerShell 5.1 (only PS6+), and
	# every caller of this function may still be running under 5.1 (before
	# it has picked/relaunched into a real pwsh) - 5.1 only ever exists on
	# Windows, so treat "not PS6+" as Windows too.
	$onWindows = if ($PSVersionTable.PSVersion.Major -ge 6) { $IsWindows } else { $true }
	$exeName = if ($onWindows) { "pwsh.exe" } else { "pwsh" }

	$envYamlPath = Join-Path $PWEInstallPath "conf/env.yaml"
	$envYamlLines = if (Test-Path $envYamlPath) { Get-Content -Path $envYamlPath } else { @() }

	function Get-PWEEnvYamlRawValue {
		param([string]$Key)
		$line = $envYamlLines | Where-Object { $_ -match "^$Key`:\s*(.+)$" }
		if ($line) { return (($line -replace "^$Key`:\s*", "").Trim()) }
		return $null
	}

	$explicit = Get-PWEEnvYamlRawValue -Key "PwshExe"
	if ($explicit -and (Test-Path $explicit)) {
		return $explicit
	}

	$bundled = Join-Path $PWEInstallPath "app/pwsh/$exeName"
	if (Test-Path $bundled) {
		return $bundled
	}

	$pwshPathDir = Get-PWEEnvYamlRawValue -Key "pwshPath"
	if ($pwshPathDir) {
		$configured = Join-Path $pwshPathDir $exeName
		if (Test-Path $configured) {
			return $configured
		}
	}

	$onPath = Get-Command pwsh -ErrorAction SilentlyContinue
	if ($onPath) {
		return $onPath.Source
	}

	return (Join-Path $PSHOME $exeName)
}
