Function Invoke-DataRemove {
	param([String]$Name, [String]$repo)
	
	$check = Invoke-DataList -Name $Name -Repo $Repo
	
	if($check -eq "$Name"){
		
		$frepo = get-repo -Name $repo
		
		if($frepo.status -eq "active"){
			
			if($frepo.path -match "https://" -or $frepo.path -match "http://"){
				Write-PWELog -Name ppm -Level ERROR -PSHost -String "Cannot remove data $Name from repo $($frepo.name) because it is a web repo!"
			}else{
				$index = get-yaml -path "$($frepo.Path)/ppm/data/index.yaml"
				
				$index.list = [System.Collections.ArrayList]$index.list
				$index.list.Remove("$check")
			
				set-yaml -yaml $index -path "$($frepo.Path)/ppm/data/index.yaml"

				remove-item -Path "$($frepo.Path)/ppm/data/$($check).yaml"
			}

		}
	}
}