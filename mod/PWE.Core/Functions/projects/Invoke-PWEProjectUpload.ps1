function Invoke-PWEProjectUpload {
	param([String]$Name)
	$result = ppm installed.get | where {$_.kind -eq "project" -and $_.Name -eq "$Name"}
	if($null -ne $result){
		$dest = (ppm configuration.get).install
		copy-item -Path "$dest/ppm/pkg/$Name" -Destination "$($pwe.env.projpath)/" -recurse
		
		if((Test-Path "$($pwe.env.projpath)/$Name/$($Name).proj.yaml")){
			# @(...) matters: with exactly one project already registered, get-yaml returns
			# its bare hashtable instead of a 1-element array, breaking .count/.id below.
			$yaml = @(get-yaml -path "$($pwe.env.confpath)/projects.yaml")
			if($yaml.count -eq 0){
				$add = get-yaml -path "$($pwe.env.projpath)/$Name/$($Name).proj.yaml"
				$yaml += @($add)
				set-yaml -yaml $yaml -path "$($pwe.env.confpath)/projects.yaml"
			}
			elseif($yaml.id.contains("$Name")){
				write-output "projects.yaml file was already set !"
			}
			else{
				$add = get-yaml -path "$($pwe.env.projpath)/$Name/$($Name).proj.yaml"
				$yaml += @($add)
				set-yaml -yaml $yaml -path "$($pwe.env.confpath)/projects.yaml"
			}
			$global:pwe.prj = @(get-yaml "$($env:PWEInstallPath)/conf/projects.yaml")
		}
		else{
			write-output "File $($Name).proj.yaml not found ..."
		}
	}else{
		write-output "Project $($Name) not found in ppm installed packages"
	}
}

Export-ModuleMember -Function Invoke-PWEProjectUpload