Function Disable-PWEPSEnv{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)

	$confpath = "$($pwe.env.confpath)/psenvs.yaml"
	if(!(Test-Path $confpath)){ return }

	$list = @(Get-PWEPSEnvList)
	$existing = $list | where-object { $_.Name -eq $Name }
	if($null -ne $existing){
		$existing.Enabled = $false
		set-yaml -yaml $list -path $confpath
		# Keep the current session's $env:PSModulePath in sync too - see
		# Add-PWEPSEnv.ps1's comment for why.
		Sync-PWEPSEnvModulePath -Path $existing.Path -Enabled $false
		# Keep the current session's $pwe.psenvs in sync with what's now on
		# disk - see Add-PWEPSEnv.ps1's comment for why.
		if($global:pwe){ $global:pwe.psenvs = @(Get-PWEPSEnvList) }
	}
}
