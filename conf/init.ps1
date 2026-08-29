<#
.SYNOPSIS
Portable-safe PWE session bootstrap: builds $global:pwe and wires up
PATH/PSModulePath for the current process only, self-locating the PWE
install root instead of assuming $env:PWEInstallPath is already correct.

This is the shared core behind both conf/pwe.profile.ps1 (the "installed"
bootstrap that Install-PWE.ps1 registers as $PROFILE.AllUsersAllHosts, which
passes -TrustEnvPaths since an installed PWE's conf/env.yaml is known to
describe this exact machine/location) and cmd/Invoke-pwe.ps1/.sh (a
standalone launcher that works the same whether PWE is installed at a fixed
location or run portably - e.g. copied to a USB key, a network share, or a
different drive letter/machine, where conf/env.yaml's own path keys can no
longer be trusted verbatim, so it omits -TrustEnvPaths and always derives
them fresh).

Also resolves $pwe.env.PwshExe (via conf/resolve-pwsh.ps1, shared with
cmd/Invoke-pwe.ps1 and cmd/Install-PWE.ps1) - the exact pwsh binary PWE
should use whenever it spawns a nested pwsh process itself (e.g.
Start-PWEProject), so a portable/pinned pwsh (conf/env.yaml's PwshExe)
stays in effect for the whole session, not just the original entry point.

.PARAMETER PWEInstallPath
Root of the PWE install to bootstrap. Defaults to the parent of this
script's own directory ($PSScriptRoot/..) - this is what makes portable use
self-locating: wherever the pwe folder is copied to, this script finds
itself relative to that copy.

.PARAMETER TrustEnvPaths
Use conf/env.yaml's own *Path keys as-is (matches the original, pre-portable
pwe.profile.ps1 behaviour) instead of recomputing them from the resolved
PWEInstallPath. Pass this only from a context where env.yaml is known to
already describe this exact machine/location.
#>
param(
	[string]$PWEInstallPath,
	[switch]$TrustEnvPaths
)

if(-not $PWEInstallPath){
	$PWEInstallPath = (Resolve-Path "$PSScriptRoot/..").Path
}
$env:PWEInstallPath = $PWEInstallPath

if($IsWindows){$separator = ";"}
if($IsLinux -or $IsMacOS){$separator = ":"}

$env:PSModulePath += "$($separator)$($env:PWEInstallPath)/mod"
$env:Path += "$($separator)$($env:PWEInstallPath)/bin$($separator)$($env:PWEInstallPath)/cmd"

# Import powershell-yaml module
Import-Module "powershell-yaml"
Import-Module "PWE.Core"

# Set variables
$global:pwe = [hashtable]::Synchronized(@{})
$envYaml = get-yaml "$($env:PWEInstallPath)/conf/env.yaml"

if(-not $TrustEnvPaths){
	# Portable mode: every *Path key is derived from the resolved root rather
	# than trusted as-is - env.yaml may have been saved on a different
	# machine/drive letter than the one this copy is currently running from.
	$envYaml.PWEInstallPath = $env:PWEInstallPath
	$envYaml.ConfPath  = "$($env:PWEInstallPath)/conf"
	$envYaml.ModPath   = "$($env:PWEInstallPath)/mod"
	$envYaml.CmdPath   = "$($env:PWEInstallPath)/cmd"
	$envYaml.BinPath   = "$($env:PWEInstallPath)/bin"
	$envYaml.AppPath   = "$($env:PWEInstallPath)/app"
	$envYaml.DocPath   = "$($env:PWEInstallPath)/doc"
	$envYaml.TmpPath   = "$($env:PWEInstallPath)/tmp"
	$envYaml.StorePath = "$($env:PWEInstallPath)/store"
	$envYaml.RepoPath  = "$($env:PWEInstallPath)/repo"
	$envYaml.ProjPath  = "$($env:PWEInstallPath)/proj"
}

. "$PSScriptRoot/resolve-pwsh.ps1"
$envYaml.PwshExe = Resolve-PWEPwshExecutable -PWEInstallPath $env:PWEInstallPath

$global:pwe.env = $envYaml
# @(...) matters here: projects.yaml is a bare top-level YAML sequence, and when it
# has exactly one entry, ConvertFrom-Yaml returns that entry's hashtable directly
# instead of a 1-element array - silently breaking every "foreach($prj in $pwe.prj)"
# consumer (Start-PWEProject, Initialize-PWEProject) once there's only one project.
$global:pwe.prj = @(get-yaml "$($env:PWEInstallPath)/conf/projects.yaml")
$global:pwe.info = get-yaml "$($env:PWEInstallPath)/conf/pwe.yaml"

# PSEnvs: named, additional module directories (see `pwe psenv.add/enable/disable`)
# - like a Python venv, but for $env:PSModulePath instead of site-packages. The
# ones marked Enabled get added, on top of the core mod/ directory set above, plus
# whichever names the caller passed down for this session only via
# PWE_SESSION_PSENVS (cmd/Invoke-pwe.ps1's -PSEnvs sets this before dot-sourcing
# this script). Reuses Get-PWEPSEnvList (now that PWE.Core is imported above)
# rather than re-reading conf/psenvs.yaml by hand, since that function already
# handles psenvs.yaml being a bare YAML sequence correctly (get-yaml returns
# $null for an empty list, a bare hashtable - not a 1-element array - for
# exactly one entry).
# @(...) matters here too, at THIS call site specifically - Get-PWEPSEnvList's
# own internal "return @(...)" doesn't protect its caller: PowerShell unrolls
# a function's returned array across the call boundary regardless (0 items ->
# $null, 1 item -> the bare item), so every consumer of Get-PWEPSEnvList has
# to re-wrap, not just the function itself.
$global:pwe.psenvs = @(Get-PWEPSEnvList)
$sessionPSEnvs = @()
if($env:PWE_SESSION_PSENVS){ $sessionPSEnvs = $env:PWE_SESSION_PSENVS -split "," }
foreach($mp in @($pwe.psenvs | where-object { $_.Enabled -or ($sessionPSEnvs -contains $_.Name) })){
	$env:PSModulePath += "$($separator)$($mp.Path)"
}

# Explicit module imports for this session only (cmd/Invoke-pwe.ps1's -Modules,
# relayed the same way as -PSEnvs above via an env var). Unlike a psenv - which
# only makes a directory's modules importable/autoload-triggered on first use -
# this actually Import-Module's them now, so they're ready before the requested
# -Command runs or the -Enter session starts. A failed import warns and is
# skipped rather than aborting the rest of the bootstrap.
if($env:PWE_SESSION_MODULES){
	foreach($m in ($env:PWE_SESSION_MODULES -split ",")){
		if($m){
			try{ Import-Module $m -ErrorAction Stop }
			catch{ Write-Warning "conf/init.ps1: couldn't import module '$m': $($_.Exception.Message)" }
		}
	}
}

# Variables for Windows :
if($IsWindows){
	$env:PATH += "$($separator)$($env:PWEInstallPath)/app/nssm/win64/"
}

# Powershell core is set as the default powershell shell for remote purposes
$PSSessionConfigurationName = 'PowerShell.7'

Set-PWELogPath -Path "$($pwe.env.StorePath)/pwe/log"
