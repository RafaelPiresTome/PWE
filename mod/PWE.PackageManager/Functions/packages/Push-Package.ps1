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
		Write-PWELog -Name ppm -Level INFO -PSHost -String "cannot push to server ! "
		Write-PWELog -Name ppm -Level INFO -PSHost -String "Connect to $($pwe.env.url) and upload the wanted package to the wanted repository"
	}
	else{
		
		Copy-item -Path "$pkgpath" -Destination "$($hrepo.path)/ppm/pkg" -Force
		$data = get-packagedata -path "$pkgpath"
		$hash = (get-filehash "$pkgpath").hash
		add-packagetorepoindex -repo $repo -data $data -hash $hash
		Write-PWELog -Name ppm -Level INFO -PSHost -String "Pushing package $($data.name) to repo $($hrepo.name) from path $mypath "
	}
}