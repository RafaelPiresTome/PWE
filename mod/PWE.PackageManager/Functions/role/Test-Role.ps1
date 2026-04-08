function Test-Role {
	param([string]$Name)
	
	$yaml = get-config
	
	return $yaml.roles.contains("$Name")
}