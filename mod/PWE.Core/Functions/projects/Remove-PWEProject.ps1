function Remove-PWEProject {
	param([String]$Name)
	
	if((test-path "$($pwe.env.projpath)/$Name")){
		remove-item -Path "$($pwe.env.projpath)/$Name" -recurse
		$yaml = [System.Collections.ArrayList](get-yaml -path "$($pwe.env.confpath)/projects.yaml")
		for($i=0; $i -lt $yaml.count; $i++){
			if($yaml[$i].id -eq "$Name"){
				write-output "$Name found in projects.yaml file"
				$yaml.remove($yaml[$i])
				set-yaml -yaml $yaml -path "$($pwe.env.confpath)/projects.yaml"
			}
		}
		write-output "Project $($Name) has been deleted !"
	}else{
		write-output "Project $($Name) not found in pwe proj directory"
	}
}

Export-ModuleMember -Function Remove-PWEProject