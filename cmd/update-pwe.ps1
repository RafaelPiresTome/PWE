<#
.SYNOPSIS
Upgrades an already-installed PWE instance (code + conf schema) from this
copy of PWE, without touching its live configuration, database, or catalog.

.DESCRIPTION
Meant for the fleet scenario: this copy of PWE (wherever this script's own
repo root is) is the "new version" - a newer git checkout, a freshly
downloaded release, whatever. -TargetPath points at a separate, already-
installed PWE instance (a different machine's install, or a different local
path) that should be brought up to date with it.

What gets upgraded:
  - mod/   every file/folder present here that's new or changed is copied
           into the target's mod/. Nothing in the target's mod/ that isn't
           present here is ever deleted, unless you pass -Prune - a target
           may have extra modules installed via `ppm package.install` (kind
           module) that this copy of PWE knows nothing about, and destroying
           those would be exactly the kind of thing this script exists to
           avoid.
  - cmd/   same additive-copy treatment.
  - conf/  split three ways:
             - pure scripts (pwe.profile.ps1, init.ps1, resolve-pwsh.ps1,
               elevate.ps1) get the same additive-copy treatment as mod/cmd -
               they're PWE's own code, not user data.
             - secrets (pwe.key, agent.pwd, pwe_dps_agent, pwe_dps_agent.pub)
               are NEVER touched, copied, or even read - regenerating them
               would break decryption of the target's existing secrets and
               its SSH host trust.
             - config data (env.yaml, ppm.yaml, pwe.yaml, projects.yaml,
               psenvs.yaml, ssh.yaml) gets a KEY-LEVEL merge, not a file
               overwrite: a key that's new in this version's copy of the file
               and missing from the target's gets added (using this version's
               value as the default); every key the target already has keeps
               its existing value, unconditionally - that's "the actual used
               configuration" this script exists to protect. Known obsolete
               keys can be dropped the same way (see $script:DeprecatedKeys) -
               there are none yet, but the mechanism is there for a future
               version that needs it (this is the "removing" half of "adding/
               removing some parameters").
             - the one known structural change so far - conf/modprofiles.yaml
               (list: [...]) becoming conf/psenvs.yaml (a bare list) - is
               handled explicitly (Invoke-PSEnvsMigration below), preserving
               every existing entry.

What's NEVER touched, under any flag: store/ (installed-package index, logs,
DAG state, SQLite DBs - the "database"), repo/ (the package catalog), proj/
(installed project instances), conf/ppm.yaml.save, conf/sshd_config.*, and
anything under app/, bin/, tmp/, doc/. This script only ever adds files or
adds config keys unless -Prune is explicitly passed (mod/cmd only, still
never touches conf/ data files, store/, repo/, or proj/).

A full copy of the target's conf/ is backed up (to <target>/tmp/update-pwe-backup-<timestamp>/)
before anything is written, unless -SkipBackup is passed.

.PARAMETER TargetPath
Root of the PWE install to upgrade. Required - there's no safe default for
"which install did you mean."

.PARAMETER Prune
Also delete files under the target's mod/ and cmd/ that don't exist in this
source copy. Off by default (see DESCRIPTION for why). Never applies to
conf/, store/, repo/, or proj/ regardless.

.PARAMETER SkipBackup
Skip the pre-upgrade backup of the target's conf/. Not recommended.

.PARAMETER Admin
Windows only. Re-launches this script elevated first if it isn't already
(via conf/elevate.ps1, shared with cmd/Invoke-pwe.ps1) - useful when the
target install lives somewhere that needs admin rights to write to.

.EXAMPLE
./update-pwe.ps1 -TargetPath "D:\Deployed\PWE" -WhatIf

.EXAMPLE
./update-pwe.ps1 -TargetPath "\\server\share\PWE" -Admin
#>
[CmdletBinding(SupportsShouldProcess)]
param(
	[Parameter(Mandatory)]
	[string]$TargetPath,

	[switch]$Prune,

	[switch]$SkipBackup,

	[switch]$Admin
)

# conf/ data files where a per-install VALUE must never be overwritten - only
# missing top-level KEYS get added, using this source's value as the default.
$script:MergeYamlFiles = @("env.yaml", "ppm.yaml", "pwe.yaml", "projects.yaml", "psenvs.yaml", "ssh.yaml")

# Keys known to be obsolete as of this version, safe to drop from a target's
# config during an upgrade if still present. Empty for now - the mechanism
# exists for a future version that needs it (this repo's own migration so far,
# modprofiles.yaml -> psenvs.yaml, is a whole-file rename, not a dropped key,
# and is handled separately by Invoke-PSEnvsMigration).
$script:DeprecatedKeys = @{
	# "env.yaml" = @("SomeOldKey")
}

# conf/ files that are pure PWE code (no user data) - same additive-copy
# treatment as mod/ and cmd/, not the key-level YAML merge.
$script:ConfScriptFiles = @("pwe.profile.ps1", "init.ps1", "resolve-pwsh.ps1", "elevate.ps1")

# conf/ files NEVER touched, read, or copied - secrets and machine-specific
# SSH/OS config, not part of PWE's own schema.
$script:ConfExcluded = @("pwe.key", "agent.pwd", "pwe_dps_agent", "pwe_dps_agent.pub", "ppm.yaml.save", "sshd_config.lin", "sshd_config.win")

function Test-PWEFilesIdentical {
	# File-size check first (near-free, catches most differences instantly),
	# only hashing when sizes match - much faster than a byte-array
	# Compare-Object across this repo's larger vendored files (Pode.Web's
	# bundled JS/font assets are hundreds of KB to a few MB each).
	param([Parameter(Mandatory)][string]$PathA, [Parameter(Mandatory)][string]$PathB)
	$infoA = Get-Item -LiteralPath $PathA
	$infoB = Get-Item -LiteralPath $PathB
	if ($infoA.Length -ne $infoB.Length) { return $false }
	return (Get-FileHash -LiteralPath $PathA -Algorithm SHA256).Hash -eq (Get-FileHash -LiteralPath $PathB -Algorithm SHA256).Hash
}

function Test-PWEInstallLayout {
	param([Parameter(Mandatory)][string]$Path)
	return (Test-Path (Join-Path $Path "conf/env.yaml")) -and (Test-Path (Join-Path $Path "mod/PWE.Core"))
}

function Copy-PWEDirectoryAdditive {
	<#
	Copies every file under $SourceDir into $TargetDir, creating directories
	as needed, overwriting a target file only when its content actually
	differs (byte-for-byte) from the source's. Never deletes anything in
	$TargetDir unless $Prune is passed, in which case any file under
	$TargetDir with no corresponding file under $SourceDir is removed too.
	Returns a summary object: Added/Updated/Unchanged/Removed counts.
	#>
	param(
		[Parameter(Mandatory)][string]$SourceDir,
		[Parameter(Mandatory)][string]$TargetDir,
		[switch]$Prune
	)

	$added = 0; $updated = 0; $unchanged = 0; $removed = 0

	if (-not (Test-Path -LiteralPath $SourceDir)) {
		return [PSCustomObject]@{ Added = 0; Updated = 0; Unchanged = 0; Removed = 0 }
	}

	# Some vendored packages (AstExtensions, MarkdownToHtml, Pode, Pode.Web,
	# PsHosts, PsMermaidTools, psplaceholders, PSSQLite) carry a NuGet/OPC
	# "[Content_Types].xml" file - the literal square brackets in that name
	# get misread as a wildcard character class by every -Path-family
	# parameter (Test-Path, Copy-Item -Path, Remove-Item, New-Item), making
	# an existing file look "missing" every single run. -LiteralPath
	# everywhere below is required, not just style, to avoid that.
	$sourceFiles = @(Get-ChildItem -LiteralPath $SourceDir -Recurse -File)
	$relPaths = New-Object System.Collections.Generic.HashSet[string]

	foreach ($sf in $sourceFiles) {
		$rel = $sf.FullName.Substring($SourceDir.Length).TrimStart('\', '/')
		[void]$relPaths.Add($rel.ToLowerInvariant())
		$targetFile = Join-Path $TargetDir $rel

		if (-not (Test-Path -LiteralPath $targetFile)) {
			if ($PSCmdlet.ShouldProcess($targetFile, "Add (new file from upgrade)")) {
				$targetParent = Split-Path $targetFile -Parent
				if (-not (Test-Path -LiteralPath $targetParent)) { New-Item -ItemType Directory -Path $targetParent -Force | Out-Null }
				Copy-Item -LiteralPath $sf.FullName -Destination $targetFile -Force
			}
			$added++
			continue
		}

		$same = Test-PWEFilesIdentical -PathA $sf.FullName -PathB $targetFile

		if ($same) {
			$unchanged++
		}
		else {
			if ($PSCmdlet.ShouldProcess($targetFile, "Update (newer version from upgrade)")) {
				Copy-Item -LiteralPath $sf.FullName -Destination $targetFile -Force
			}
			$updated++
		}
	}

	if ($Prune -and (Test-Path -LiteralPath $TargetDir)) {
		$targetFiles = @(Get-ChildItem -LiteralPath $TargetDir -Recurse -File)
		foreach ($tf in $targetFiles) {
			$rel = $tf.FullName.Substring($TargetDir.Length).TrimStart('\', '/')
			if (-not $relPaths.Contains($rel.ToLowerInvariant())) {
				if ($PSCmdlet.ShouldProcess($tf.FullName, "Remove (-Prune: no longer present in the upgrade source)")) {
					Remove-Item -LiteralPath $tf.FullName -Force
				}
				$removed++
			}
		}
	}

	return [PSCustomObject]@{ Added = $added; Updated = $updated; Unchanged = $unchanged; Removed = $removed }
}

function Merge-PWEYamlFile {
	<#
	Adds every top-level key present in $SourceFile but missing from
	$TargetFile (using the source's value as the new key's default), drops
	any key listed in $Deprecated that's still present, and never touches a
	key the target already has. If $TargetFile doesn't exist at all, it's
	adopted wholesale from $SourceFile (a config file this version introduces
	that the target's older install never had). Returns the list of key
	names added/removed, or $null if nothing changed (file left untouched).
	#>
	param(
		[Parameter(Mandatory)][string]$SourceFile,
		[Parameter(Mandatory)][string]$TargetFile,
		[string[]]$Deprecated = @()
	)

	if (-not (Test-Path -LiteralPath $SourceFile)) { return $null }

	if (-not (Test-Path -LiteralPath $TargetFile)) {
		if ($PSCmdlet.ShouldProcess($TargetFile, "Add (new config file introduced by this version)")) {
			$targetParent = Split-Path $TargetFile -Parent
			if (-not (Test-Path -LiteralPath $targetParent)) { New-Item -ItemType Directory -Path $targetParent -Force | Out-Null }
			Copy-Item -LiteralPath $SourceFile -Destination $TargetFile -Force
		}
		return @("(new file)")
	}

	$sourceYaml = ConvertFrom-Yaml (Get-Content -Path $SourceFile -Raw)
	$targetYaml = ConvertFrom-Yaml (Get-Content -Path $TargetFile -Raw)

	# Only object-shaped (hashtable) files get key-level merging - a bare-list
	# file (like psenvs.yaml) has no "keys" to add/remove at this level; its
	# only structural change so far is the whole-file migration handled by
	# Invoke-PSEnvsMigration, not this generic merge.
	if ($null -eq $targetYaml -or $targetYaml -isnot [System.Collections.IDictionary]) {
		return $null
	}
	if ($null -eq $sourceYaml -or $sourceYaml -isnot [System.Collections.IDictionary]) {
		return $null
	}

	$changedKeys = @()

	foreach ($key in $sourceYaml.Keys) {
		if (-not $targetYaml.Contains($key)) {
			$targetYaml[$key] = $sourceYaml[$key]
			$changedKeys += "+$key"
		}
	}
	foreach ($key in $Deprecated) {
		if ($targetYaml.Contains($key)) {
			$targetYaml.Remove($key)
			$changedKeys += "-$key"
		}
	}

	if ($changedKeys.Count -eq 0) { return $null }

	if ($PSCmdlet.ShouldProcess($TargetFile, "Merge config keys: $($changedKeys -join ', ')")) {
		$yamlText = ConvertTo-Yaml $targetYaml
		$yamlText | Out-File -FilePath $TargetFile -Encoding default -Force
	}

	return $changedKeys
}

function Invoke-PSEnvsMigration {
	<#
	One-off, idempotent migration: conf/modprofiles.yaml ({list: [...]}) ->
	conf/psenvs.yaml (a bare top-level sequence), preserving every existing
	entry exactly. No-op if the target has already migrated (no
	modprofiles.yaml left, or psenvs.yaml already exists).
	#>
	param([Parameter(Mandatory)][string]$TargetConfDir)

	$oldFile = Join-Path $TargetConfDir "modprofiles.yaml"
	$newFile = Join-Path $TargetConfDir "psenvs.yaml"

	if (-not (Test-Path $oldFile)) { return $false }
	if (Test-Path $newFile) { return $false }

	$old = ConvertFrom-Yaml (Get-Content -Path $oldFile -Raw)
	$entries = @()
	if ($null -ne $old) {
		if ($old -is [System.Collections.IDictionary] -and $old.Contains("list")) {
			$entries = @($old["list"])
		}
		else {
			$entries = @($old)
		}
	}
	$entries = @($entries | Where-Object { $null -ne $_ })

	if ($PSCmdlet.ShouldProcess($newFile, "Migrate modprofiles.yaml -> psenvs.yaml ($($entries.Count) existing entr$(if($entries.Count -eq 1){'y'}else{'ies'}) preserved)")) {
		$yamlText = ConvertTo-Yaml $entries
		$yamlText | Out-File -FilePath $newFile -Encoding default -Force
		Remove-Item -Path $oldFile -Force
	}

	return $true
}

# --- main ---

$source = (Resolve-Path "$PSScriptRoot/..").Path
$target = $TargetPath

if (-not (Test-Path $target)) {
	throw "update-pwe.ps1: target path '$target' doesn't exist."
}
$target = (Resolve-Path $target).Path

if (-not (Test-PWEInstallLayout -Path $target)) {
	throw "update-pwe.ps1: '$target' doesn't look like a PWE install (expected conf/env.yaml and mod/PWE.Core there)."
}

if ((Test-PWEInstallLayout -Path $source) -eq $false) {
	throw "update-pwe.ps1: this script's own source tree ('$source') doesn't look like a PWE install - are you running it from cmd/ inside a real PWE checkout?"
}

if ($target -eq $source) {
	Write-Host "update-pwe.ps1: target and source are the same path - nothing to upgrade from." -ForegroundColor Yellow
	exit 0
}

if ($Admin) {
	. "$source/conf/elevate.ps1"
	$onWindows = if ($PSVersionTable.PSVersion.Major -ge 6) { $IsWindows } else { $true }
	if (-not $onWindows) {
		Write-Host "update-pwe.ps1: -Admin is Windows-only, ignoring it on this platform." -ForegroundColor Yellow
	}
	elseif (-not (Test-PWEIsElevated)) {
		. "$source/conf/resolve-pwsh.ps1"
		$pwshExe = Resolve-PWEPwshExecutable -PWEInstallPath $source
		$relaunchArgs = @("-NoProfile", "-NoExit", "-File", $PSCommandPath, "-TargetPath", $target)
		if ($Prune) { $relaunchArgs += "-Prune" }
		if ($SkipBackup) { $relaunchArgs += "-SkipBackup" }
		Start-Process -FilePath $pwshExe -Verb RunAs -ArgumentList $relaunchArgs
		exit 0
	}
}

Import-Module "$source/mod/powershell-yaml" -Force

Write-Host "update-pwe.ps1: upgrading '$target' from '$source'" -ForegroundColor Cyan
Write-Host "  (never touched: store/, repo/, proj/, secrets, existing config values)" -ForegroundColor DarkGray

if (-not $SkipBackup) {
	$backupDir = Join-Path $target "tmp/update-pwe-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
	if ($PSCmdlet.ShouldProcess($backupDir, "Back up target conf/ before upgrading")) {
		New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
		Copy-Item -Path (Join-Path $target "conf") -Destination $backupDir -Recurse -Force
		Write-Host "Backed up conf/ to $backupDir"
	}
}

$migrated = Invoke-PSEnvsMigration -TargetConfDir (Join-Path $target "conf")
if ($migrated) { Write-Host "Migrated conf/modprofiles.yaml -> conf/psenvs.yaml" -ForegroundColor Green }

$modResult = Copy-PWEDirectoryAdditive -SourceDir (Join-Path $source "mod") -TargetDir (Join-Path $target "mod") -Prune:$Prune
Write-Host "mod/: $($modResult.Added) added, $($modResult.Updated) updated, $($modResult.Unchanged) unchanged$(if($Prune){", $($modResult.Removed) removed"})"

$cmdResult = Copy-PWEDirectoryAdditive -SourceDir (Join-Path $source "cmd") -TargetDir (Join-Path $target "cmd") -Prune:$Prune
Write-Host "cmd/: $($cmdResult.Added) added, $($cmdResult.Updated) updated, $($cmdResult.Unchanged) unchanged$(if($Prune){", $($cmdResult.Removed) removed"})"

$confScriptResult = [PSCustomObject]@{ Added = 0; Updated = 0; Unchanged = 0 }
foreach ($name in $script:ConfScriptFiles) {
	$sf = Join-Path $source "conf/$name"
	$tf = Join-Path $target "conf/$name"
	if (-not (Test-Path -LiteralPath $sf)) { continue }
	if (-not (Test-Path -LiteralPath $tf)) {
		if ($PSCmdlet.ShouldProcess($tf, "Add (new PWE script from upgrade)")) {
			Copy-Item -LiteralPath $sf -Destination $tf -Force
		}
		$confScriptResult.Added++
		continue
	}
	$same = Test-PWEFilesIdentical -PathA $sf -PathB $tf
	if ($same) { $confScriptResult.Unchanged++ }
	else {
		if ($PSCmdlet.ShouldProcess($tf, "Update (newer version from upgrade)")) {
			Copy-Item -LiteralPath $sf -Destination $tf -Force
		}
		$confScriptResult.Updated++
	}
}
Write-Host "conf/ (scripts): $($confScriptResult.Added) added, $($confScriptResult.Updated) updated, $($confScriptResult.Unchanged) unchanged"

$yamlChanges = @{}
foreach ($name in $script:MergeYamlFiles) {
	$sf = Join-Path $source "conf/$name"
	$tf = Join-Path $target "conf/$name"
	$deprecated = if ($script:DeprecatedKeys.ContainsKey($name)) { $script:DeprecatedKeys[$name] } else { @() }
	$changed = Merge-PWEYamlFile -SourceFile $sf -TargetFile $tf -Deprecated $deprecated
	if ($changed) { $yamlChanges[$name] = $changed }
}
if ($yamlChanges.Count -gt 0) {
	Write-Host "conf/ (config keys merged):"
	foreach ($name in $yamlChanges.Keys) {
		Write-Host "  $name`: $($yamlChanges[$name] -join ', ')"
	}
}
else {
	Write-Host "conf/ (config keys): already up to date, nothing to merge"
}

Write-Host "update-pwe.ps1: done." -ForegroundColor Cyan
