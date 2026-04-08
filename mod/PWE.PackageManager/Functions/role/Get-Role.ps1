function Get-Role {
	param([string]$Name)
	
	$yaml = get-config
	
	return $yaml.roles | where {$_ -match "$Name"}	
}