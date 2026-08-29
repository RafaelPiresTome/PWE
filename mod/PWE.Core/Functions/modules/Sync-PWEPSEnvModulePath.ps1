Function Sync-PWEPSEnvModulePath{
	<#
	Adds or removes a single psenv path from the CURRENT session's
	$env:PSModulePath immediately, so pwe psenv.add/enable/disable/remove
	take effect right away instead of only on the next bootstrap - the only
	thing that otherwise re-reads conf/psenvs.yaml (see conf/init.ps1). Only
	runs when $global:pwe is set (a real, bootstrapped PWE session) - a bare
	standalone call to Add-PWEPSEnv etc. outside of one only needs to update
	conf/psenvs.yaml itself, there's no live session to keep in sync.
	#>
	param(
		[Parameter(Mandatory=$True)]
		[String]$Path,
		[Parameter(Mandatory=$True)]
		[bool]$Enabled
	)

	if(-not $global:pwe){ return }

	$separator = if($IsWindows){";"}else{":"}
	$entries = @($env:PSModulePath -split [regex]::Escape($separator) | where-object { $_ -and ($_ -ne $Path) })

	if($Enabled){ $entries += $Path }

	$env:PSModulePath = ($entries -join $separator)
}
