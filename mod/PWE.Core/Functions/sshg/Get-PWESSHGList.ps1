Function Get-PWESSHGList {
	
	$yaml = get-yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"
	
	return $yaml.groups | foreach {[PSCustomObject]$_}
}

Export-ModuleMember -Function Get-PWESSHGList