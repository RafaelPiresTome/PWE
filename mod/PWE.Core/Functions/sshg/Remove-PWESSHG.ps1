Function Remove-PWESSHG {
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)
	
	$yaml = get-yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"
	
	$yaml.groups = [System.Collections.ArrayList]$yaml.groups
	
	foreach($group in $yaml.groups){
		if($group.Name -eq $Name){
			$yaml.groups.Remove($group)
		}
	}
	
	set-yaml -yaml $yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"

}

Export-ModuleMember -Function Remove-PWESSHG