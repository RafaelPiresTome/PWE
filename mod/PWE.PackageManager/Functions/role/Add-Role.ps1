function Add-Role {
	param([String[]]$Name)
	$yaml = get-config
	
	foreach($n in $name){
		if(!$yaml.roles.contains("$n")){
			$yaml.roles += @("$n")
			write-output "role $n added !"
		}
	}
	set-config -yaml $yaml
}