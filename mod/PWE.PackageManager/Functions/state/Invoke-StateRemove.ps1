Function Invoke-StateRemove {
	param([String]$Name, [String]$repo)
	
	$check = Invoke-StateList -Name $Name -Repo $Repo
	
	if($check -eq "$Name"){
		
		$frepo = get-repo -Name $repo
		
		if($frepo.status -eq "active"){
			
			Write-PWELog -Name ppm -Level INFO -PSHost -String "Removing state $Name from repo $($frepo.name) !"
			
			if($frepo.path -match "https://" -or $frepo.path -match "http://"){
				Write-PWELog -Name ppm -Level ERROR -PSHost -String "Cannot remove state $Name from repo $($frepo.name) because it is a web repo!"
			}else{
				$index = get-yaml -path "$($frepo.Path)/ppm/state/index.yaml"
				
				$index.list = [System.Collections.ArrayList]$index.list
				$index.list.Remove("$check")
			
				set-yaml -yaml $index -path "$($frepo.Path)/ppm/state/index.yaml"

				remove-item -Path "$($frepo.Path)/ppm/state/$($check).yaml"
			}

		}
	}
}