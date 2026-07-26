function Invoke-DataImport {
	param([String]$path,[String]$repo)
	$hrepo = get-repo -name "$repo"
	
	if($hrepo.path -match "https://" -or $hrepo.path -match "http://"){
		# Relay the data file to that remote pws server's own /api/v2/upload route,
		# which handles kind="data" by running its own local `ppm data.import` (see
		# WEB/root.ps1) - same mechanism as Invoke-MediaImport for kind="media".
		Write-PWELog -Name ppm -Level INFO -PSHost -String "Relaying data $path to remote repo $($hrepo.name) ($($hrepo.path)) ..."
		try{
			Invoke-RestMethod -Uri "$($hrepo.path.TrimEnd('/'))/api/v2/upload" -Method Post -Form @{FileItem=(Get-Item -Path $path); kind="data"} | Out-Null
			Write-PWELog -Name ppm -Level INFO -PSHost -String "Data $path relayed to $($hrepo.name) successfully"
		}
		catch{
			Write-PWELog -Name ppm -Level ERROR -PSHost -String "Failed to relay data $path to $($hrepo.name) : $($_.Exception.Message)"
			throw
		}
	}
	else{
		$index = get-yaml -path "$($hrepo.path)/ppm/data/index.yaml"
		
		$name = (get-childitem "$path").Name.replace(".yaml","")
		
		Copy-item -Path "$path" -Destination "$($hrepo.path)/ppm/data/" -Force
		
		$index.list += @("$name")
		
		set-yaml -yaml $index -path "$($hrepo.path)/ppm/data/index.yaml"
	}
}