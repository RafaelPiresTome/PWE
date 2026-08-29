function Remove-PWEProject {
	param([String]$Name)
	
	if((test-path "$($pwe.env.projpath)/$Name")){
		remove-item -Path "$($pwe.env.projpath)/$Name" -recurse
		# @(...) before the ArrayList cast matters: with exactly one project registered,
		# get-yaml returns that project's bare hashtable instead of a 1-element array, and
		# casting a hashtable straight to ArrayList enumerates its KEYS as DictionaryEntry
		# objects (so $yaml[$i].id is always $null) - the removal below would silently
		# never match, and projects.yaml would never actually get rewritten.
		$yaml = [System.Collections.ArrayList]@(get-yaml -path "$($pwe.env.confpath)/projects.yaml")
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