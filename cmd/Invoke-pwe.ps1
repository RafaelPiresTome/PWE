<#
.SYNOPSIS
Launch pwe from outside an already-bootstrapped shell, always via the pwsh install
PWE is configured for (conf/env.yaml's pwshPath), not whatever "pwsh" resolves to on
PATH. Meant to be called from cmd.exe, an older Windows PowerShell session, a
scheduled task, etc.

.PARAMETER Command
Run a single command line (bootstrapped: pwe/ppm and $pwe are ready), then exit.

.PARAMETER Enter
Drop into an interactive, bootstrapped pwsh session (stays open).

.PARAMETER Connect
Bootstrap, then connect to the PWE agent if one exists on this machine (pwe agent.test),
otherwise print a message pointing at `pwe agent.add` instead of failing.

.PARAMETER Profiles
Names of conf/modprofiles.yaml entries to add to PSModulePath for this session only,
in addition to whichever profiles are already marked Enabled. Doesn't touch
conf/modprofiles.yaml itself - see `pwe modpath.enable` for persisting the change.

.EXAMPLE
Invoke-pwe.ps1 -Command "pwe dag.list"

.EXAMPLE
Invoke-pwe.ps1 -Enter -Profiles "customer-a"

.EXAMPLE
Invoke-pwe.ps1 -Connect
#>
[CmdletBinding(DefaultParameterSetName="Enter")]
param(
	[Parameter(ParameterSetName="Command", Mandatory)]
	[string]$Command,

	[Parameter(ParameterSetName="Enter")]
	[switch]$Enter,

	[Parameter(ParameterSetName="Connect", Mandatory)]
	[switch]$Connect,

	[string[]]$Profiles
)

if(-not $env:PWEInstallPath){
	$env:PWEInstallPath = (Resolve-Path "$PSScriptRoot/..").Path
}

# Minimal, dependency-free read of conf/env.yaml's pwshPath - this script may be
# launched from a shell that isn't PWE's own pwsh (Windows PowerShell 5.1, cmd.exe, a
# scheduled task, ...), so it can't assume powershell-yaml/PWE.Core are loadable yet.
$envYamlLine = Get-Content "$($env:PWEInstallPath)/conf/env.yaml" | Where-Object { $_ -match "^pwshPath:\s*(.+)$" }
if(-not $envYamlLine){
	throw "Invoke-pwe.ps1: couldn't find pwshPath in conf/env.yaml"
}
$pwshPath = ($envYamlLine -replace "^pwshPath:\s*", "").Trim()
$pwshExe = Join-Path $pwshPath "pwsh.exe"
if(-not (Test-Path $pwshExe)){
	throw "Invoke-pwe.ps1: pwsh.exe not found at $pwshExe (check conf/env.yaml's pwshPath)"
}

# Session-only module-path profiles: passed to the child process as an env var so
# conf/pwe.profile.ps1 can pick them up alongside the persisted Enabled ones, without
# any fragile quoting of nested variables inside the bootstrap command line below.
if($Profiles){
	$env:PWE_SESSION_MODPROFILES = ($Profiles -join ",")
}

$bootstrapCmd = ". '$($env:PWEInstallPath)/conf/pwe.profile.ps1';"

switch($PSCmdlet.ParameterSetName){
	"Command" {
		& $pwshExe -NoProfile -Command "$bootstrapCmd $Command"
	}
	"Enter" {
		& $pwshExe -NoProfile -NoExit -Command "$bootstrapCmd"
	}
	"Connect" {
		$connectCmd = "if(Test-PWEAgent){ Connect-PWESSHAgent } else { Write-Host 'No PWE agent configured on this machine - see pwe agent.add.' -ForegroundColor Yellow }"
		& $pwshExe -NoProfile -Command "$bootstrapCmd $connectCmd"
	}
}

exit $LASTEXITCODE
