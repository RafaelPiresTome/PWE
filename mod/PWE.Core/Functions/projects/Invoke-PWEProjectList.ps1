function Invoke-PWEProjectList {
	# @(...) matters: with exactly one project registered, get-yaml returns its bare
	# hashtable instead of a 1-element array, and piping a hashtable enumerates its keys
	# instead of treating it as one item.
	$yaml = @(get-yaml -path "$($pwe.env.confpath)/projects.yaml")
	$result = @($yaml | foreach { [PSCustomObject]$_ })
	return $result
}

Export-ModuleMember -Function Invoke-PWEProjectList