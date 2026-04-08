function Invoke-StateImport {
	param([String]$path,[String]$repo)
	$hrepo = get-repo -name "$repo"
	
	if($hrepo.path -match "https://" -or $hrepo.path -match "http://"){
		
		Write-PWELog -Name ppm -Level ERROR -PSHost -String "cannot push to server ! "
		Write-PWELog -Name ppm -Level ERROR -PSHost -String "Connect to $($pwe.env.url) and upload the wanted package to the wanted repository"
	
	}
	else{
		Write-PWELog -Name ppm -Level INFO -PSHost -String "Importing state $Path from repo $($hrepo.name) !"
		
		$index = get-yaml -path "$($hrepo.path)/ppm/state/index.yaml"
		
		$name = (get-childitem "$path").Name.replace(".yaml","")
		
		Copy-item -Path "$path" -Destination "$($hrepo.path)/ppm/state/" -Force
		
		$index.list += @("$name")
		
		set-yaml -yaml $index -path "$($hrepo.path)/ppm/state/index.yaml"
	}
}