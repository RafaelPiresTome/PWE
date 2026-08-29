<#
.SYNOPSIS
Launch pwe from outside an already-bootstrapped shell — cmd.exe, an older
Windows PowerShell session, a scheduled task, or simply a PWE install that
hasn't (or can't) register conf/pwe.profile.ps1 as the machine's
$PROFILE.AllUsersAllHosts.

Works the same whether PWE is installed at a fixed, registered location or
run portably — copied to a USB key, a network share, a different drive
letter or machine, with nothing installed. It self-locates the PWE root
from its own position (or honours a pre-set $env:PWEInstallPath, for
advanced/override use) and bootstraps through conf/init.ps1, which derives
every conf/env.yaml *Path key fresh from that resolved root rather than
trusting the file's own (possibly stale, different-machine) absolute paths
— safe in both the installed and portable case, since an installed PWE's
root and its env.yaml-described root are the same place.

It resolves a pwsh to relaunch under via conf/resolve-pwsh.ps1 (shared with
conf/init.ps1 and cmd/Install-PWE.ps1): conf/env.yaml's explicit PwshExe (a
full path - e.g. to a portable PowerShell Core build anywhere on disk) takes
priority if set, then a bundled runtime under app/pwsh/, then conf/env.yaml's
pwshPath directory, then whatever "pwsh" resolves to on PATH — never just
whatever's first on PATH by default, so an install with a specific pinned
pwsh keeps using it.

.PARAMETER Command
Run a single command line (bootstrapped: pwe/ppm and $pwe are ready), then exit.

.PARAMETER Enter
Drop into an interactive, bootstrapped pwsh session (stays open). Default.

.PARAMETER Connect
Bootstrap, then connect to the PWE agent if one exists on this machine (pwe agent.test),
otherwise print a message pointing at `pwe agent.add` instead of failing.

.PARAMETER PSEnvs
Names of conf/psenvs.yaml entries to add to PSModulePath for this session
only, in addition to whichever psenvs are already marked Enabled. Doesn't
touch conf/psenvs.yaml itself - see `pwe psenv.enable` for persisting the
change.

.PARAMETER Modules
Names of modules to explicitly Import-Module after PSEnvs (and the psenvs
already marked Enabled) have been added to PSModulePath, so they're actually
loaded - not just importable/autoload-triggered on first use - before the
requested -Command runs or the -Enter session starts. A module that fails to
import prints a warning and is skipped; it doesn't abort the rest of the
bootstrap or the other requested modules.

.PARAMETER Admin
Windows only. If the current process isn't running elevated, relaunches the
exact same bootstrap+command under a new UAC-elevated pwsh (via conf/elevate.ps1)
instead of running inline, then exits this (non-elevated) process. A no-op
message (not an error) on Linux/macOS, or if already elevated.

.EXAMPLE
Invoke-pwe.ps1 -Command "pwe dag.list"

.EXAMPLE
Invoke-pwe.ps1 -Enter -PSEnvs "customer-a"

.EXAMPLE
Invoke-pwe.ps1 -Enter -PSEnvs "customer-a" -Modules "CustomerA.Tools"

.EXAMPLE
Invoke-pwe.ps1 -Connect

.EXAMPLE
Invoke-pwe.ps1 -Admin -Command "pwe service.install @{name='PWS'; path='...'}"
#>
[CmdletBinding(DefaultParameterSetName="Enter")]
param(
	[Parameter(ParameterSetName="Command", Mandatory)]
	[string]$Command,

	[Parameter(ParameterSetName="Enter")]
	[switch]$Enter,

	[Parameter(ParameterSetName="Connect", Mandatory)]
	[switch]$Connect,

	[string[]]$PSEnvs,

	[string[]]$Modules,

	[switch]$Admin
)

# Self-locating root: honours a pre-set $env:PWEInstallPath (e.g. an advanced
# caller pointing this at a different PWE root on purpose), otherwise derives
# it from this script's own position - this is what makes the same script
# work unchanged whether PWE lives at a fixed installed path or was just
# copied somewhere else wholesale.
$root = if($env:PWEInstallPath){ $env:PWEInstallPath } else { (Resolve-Path "$PSScriptRoot/..").Path }

. "$root/conf/resolve-pwsh.ps1"
$pwshExe = Resolve-PWEPwshExecutable -PWEInstallPath $root
if(-not $pwshExe -or -not (Test-Path $pwshExe)){
	throw "Invoke-pwe.ps1: no pwsh found. Install PowerShell 7+ (https://aka.ms/powershell) and ensure it's on PATH, configure conf/env.yaml's PwshExe/pwshPath, or drop a portable copy under '$root/app/pwsh/'."
}

# Session-only psenvs: passed to the child process as an env var so
# conf/init.ps1 can pick them up alongside the persisted Enabled ones, without
# any fragile quoting of nested variables inside the bootstrap command line below.
if($PSEnvs){
	$env:PWE_SESSION_PSENVS = ($PSEnvs -join ",")
}

# Same env-var relay as PSEnvs above, for the same reason: conf/init.ps1 does the
# actual Import-Module-ing once bootstrapped, so there's no fragile quoting of a
# module-name list inside the bootstrap command line built below.
if($Modules){
	$env:PWE_SESSION_MODULES = ($Modules -join ",")
}

$bootstrapCmd = ". '$root/conf/init.ps1' -PWEInstallPath '$root';"

$pwshArgs = switch($PSCmdlet.ParameterSetName){
	"Command" { @("-NoProfile", "-Command", "$bootstrapCmd $Command") }
	"Enter"   { @("-NoProfile", "-NoExit", "-Command", "$bootstrapCmd") }
	"Connect" {
		$connectCmd = "if(Test-PWEAgent){ Connect-PWESSHAgent } else { Write-Host 'No PWE agent configured on this machine - see pwe agent.add.' -ForegroundColor Yellow }"
		@("-NoProfile", "-Command", "$bootstrapCmd $connectCmd")
	}
}

if($Admin){
	. "$root/conf/elevate.ps1"
	$onWindows = if($PSVersionTable.PSVersion.Major -ge 6){ $IsWindows }else{ $true }
	if(-not $onWindows){
		Write-Host "Invoke-pwe.ps1: -Admin is Windows-only, ignoring it on this platform." -ForegroundColor Yellow
	}
	elseif(-not (Test-PWEIsElevated)){
		Start-Process -FilePath $pwshExe -Verb RunAs -ArgumentList $pwshArgs
		exit 0
	}
	# Already elevated (or -Admin was a no-op on this platform): fall through
	# and run inline exactly like the non-elevated path below.
}

& $pwshExe @pwshArgs
exit $LASTEXITCODE
