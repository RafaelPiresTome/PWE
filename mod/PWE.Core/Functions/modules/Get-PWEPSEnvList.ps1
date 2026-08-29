Function Get-PWEPSEnvList{

	$confpath = "$($pwe.env.confpath)/psenvs.yaml"
	if(!(Test-Path $confpath)){ return @() }

	# @(...) matters here, same reasoning as Invoke-PWEProjectList.ps1: psenvs.yaml
	# is a bare top-level YAML sequence (no wrapping "list:" key), so get-yaml
	# returns $null for an empty list and a bare hashtable (not a 1-element
	# array) for exactly one entry. Wrap first, then filter out the $null case,
	# before ever piping - piping a bare hashtable enumerates its keys instead
	# of treating it as one item.
	$raw = @(get-yaml -path $confpath)
	$raw = @($raw | where-object { $null -ne $_ })

	return @($raw | foreach-object { [PSCustomObject]$_ })
}
