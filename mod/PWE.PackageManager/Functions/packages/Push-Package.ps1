function push-package {
	param([String]$path,[String]$repo)
	$mypath = ""
	if(($null -eq $path) -or ($path -eq "")){
		$mypath = (get-location).Path
	}else{
		$mypath = $path
	}
	$name = $mypath.replace("\","/").split("/")[-1]
	$pkgname = (get-childitem "$mypath" | where-object {$_.Name -match ".tgz"} | where-object {$_.Name -match "$name"})[0].Name.replace(".tgz","")
	$pkgpath = (get-childitem "$mypath" | where-object {$_.Name -match ".tgz"} | where-object {$_.Name -match "$name"})[0].FullName
	$conf = get-config
	$hrepo = get-repo -name "$repo"
	if($hrepo.path -match "https://" -or $hrepo.path -match "http://"){
		# Relay the .tgz to that remote pws server's own /api/v2/upload route, which
		# handles kind="package" by running its own local `ppm package.push` (see
		# WEB/root.ps1) - same mechanism as Invoke-MediaImport for kind="media".
		Write-PWELog -Name ppm -Level INFO -PSHost -String "Relaying package $pkgpath to remote repo $($hrepo.name) ($($hrepo.path)) ..."
		try{
			Invoke-RestMethod -Uri "$($hrepo.path.TrimEnd('/'))/api/v2/upload" -Method Post -Form @{FileItem=(Get-Item -Path $pkgpath); kind="package"} | Out-Null
			Write-PWELog -Name ppm -Level INFO -PSHost -String "Package $pkgpath relayed to $($hrepo.name) successfully"
		}
		catch{
			Write-PWELog -Name ppm -Level ERROR -PSHost -String "Failed to relay package $pkgpath to $($hrepo.name) : $($_.Exception.Message)"
			throw
		}
	}
	else{
		
		Copy-item -Path "$pkgpath" -Destination "$($hrepo.path)/ppm/pkg" -Force
		$data = get-packagedata -path "$pkgpath"
		$hash = (get-filehash "$pkgpath").hash
		add-packagetorepoindex -repo $repo -data $data -hash $hash
		Write-PWELog -Name ppm -Level INFO -PSHost -String "Pushing package $($data.name) to repo $($hrepo.name) from path $mypath "
	}
}