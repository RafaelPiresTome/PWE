function Invoke-DataImport {
	param([String]$path,[String]$repo)
	$hrepo = get-repo -name "$repo"
	
	if($hrepo.path -match "https://" -or $hrepo.path -match "http://"){
		
		write-output "cannot push to server ! "
		write-output "Connect to $($pwe.env.url) and upload the wanted package to the wanted repository"
	
	}
	else{
		$index = get-yaml -path "$($hrepo.path)/ppm/data/index.yaml"
		
		$name = (get-childitem "$path").Name.replace(".yaml","")
		
		Copy-item -Path "$path" -Destination "$($hrepo.path)/ppm/data/" -Force
		
		$index.list += @("$name")
		
		set-yaml -yaml $index -path "$($hrepo.path)/ppm/data/index.yaml"
	}
}