Function Remove-Role {
	param([String]$Name)
	
	$yaml = get-config
	
	$yaml.roles = [System.Collections.ArrayList]$yaml.roles
	if($yaml.roles.contains("$Name")){
		$yaml.roles.Remove("$Name")
		write-output "Role $Name removed ..."
	}
	
	set-config -yaml $yaml
}