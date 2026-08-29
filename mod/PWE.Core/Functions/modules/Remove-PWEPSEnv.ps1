Function Remove-PWEPSEnv{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)

	$confpath = "$($pwe.env.confpath)/psenvs.yaml"
	if(!(Test-Path $confpath)){ return }

	# @(...) must wrap the Get-PWEPSEnvList call BEFORE piping, not after:
	# on an empty list it returns $null (the general call-boundary array
	# unrolling described in conf/init.ps1's comment), and "$null | where-object"
	# runs the filter once with $_ = $null rather than producing zero items -
	# piping the un-wrapped call directly would silently reintroduce a bogus
	# null entry into psenvs.yaml.
	$list = @(Get-PWEPSEnvList)
	$existing = $list | where-object { $_.Name -eq $Name }
	$list = @($list | where-object { $_.Name -ne $Name })

	set-yaml -yaml $list -path $confpath

	# Keep the current session's $env:PSModulePath in sync too - see
	# Add-PWEPSEnv.ps1's comment for why.
	if($null -ne $existing){
		Sync-PWEPSEnvModulePath -Path $existing.Path -Enabled $false
	}

	# Keep the current session's $pwe.psenvs in sync with what's now on disk -
	# see Add-PWEPSEnv.ps1's comment for why.
	if($global:pwe){ $global:pwe.psenvs = @(Get-PWEPSEnvList) }
}
