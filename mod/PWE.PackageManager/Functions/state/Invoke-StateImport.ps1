function Invoke-StateImport {
	param([String]$path,[String]$repo)
	$hrepo = get-repo -name "$repo"
	
	if($hrepo.path -match "https://" -or $hrepo.path -match "http://"){
		# Relay the state file to that remote pws server's own /api/v2/upload route,
		# which handles kind="state" by running its own local `ppm state.import` (see
		# WEB/root.ps1) - same mechanism as Invoke-MediaImport for kind="media".
		Write-PWELog -Name ppm -Level INFO -PSHost -String "Relaying state $path to remote repo $($hrepo.name) ($($hrepo.path)) ..."
		try{
			Invoke-RestMethod -Uri "$($hrepo.path.TrimEnd('/'))/api/v2/upload" -Method Post -Form @{FileItem=(Get-Item -Path $path); kind="state"} | Out-Null
			Write-PWELog -Name ppm -Level INFO -PSHost -String "State $path relayed to $($hrepo.name) successfully"
		}
		catch{
			Write-PWELog -Name ppm -Level ERROR -PSHost -String "Failed to relay state $path to $($hrepo.name) : $($_.Exception.Message)"
			throw
		}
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