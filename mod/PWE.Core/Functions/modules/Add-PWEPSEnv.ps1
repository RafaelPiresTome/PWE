Function Add-PWEPSEnv{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name,
		[Parameter(Mandatory=$True)]
		[String]$Path
	)

	$confpath = "$($pwe.env.confpath)/psenvs.yaml"
	if(!(Test-Path $confpath)){
		set-yaml -yaml @() -path $confpath
	}

	$list = @(Get-PWEPSEnvList)

	$existing = $list | where-object { $_.Name -eq $Name }
	$oldPath = $null
	if($null -ne $existing){
		$oldPath = $existing.Path
		$existing.Path = $Path
		$isEnabled = [bool]$existing.Enabled
	}
	else{
		$list += @([PSCustomObject]@{Name=$Name; Path=$Path; Enabled=$true})
		$isEnabled = $true
	}

	set-yaml -yaml $list -path $confpath

	# Keep the current session's $env:PSModulePath in sync too - without this,
	# the path only actually becomes importable after the next bootstrap
	# (the only other thing that re-reads conf/psenvs.yaml), even though
	# `pwe psenv.list` already shows the psenv as registered/enabled.
	if($oldPath -and ($oldPath -ne $Path)){
		Sync-PWEPSEnvModulePath -Path $oldPath -Enabled $false
	}
	Sync-PWEPSEnvModulePath -Path $Path -Enabled $isEnabled

	# Keep the current session's $pwe.psenvs in sync with what's now on disk -
	# without this, a psenv added/removed/enabled/disabled mid-session would
	# only be reflected after the next bootstrap, which reads like the command
	# silently didn't do anything.
	if($global:pwe){ $global:pwe.psenvs = @(Get-PWEPSEnvList) }
}
