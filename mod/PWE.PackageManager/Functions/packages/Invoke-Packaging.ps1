function Invoke-Packaging {
	param($path)
	$mypath = ""
	if(($null -eq $path) -or ($path -eq "")){
		$mypath = (get-location).Path
	}else{
		$mypath = $path
	}
	$loc = (get-location).Path
	cd $mypath
	$pkgname = (get-item $mypath).Name
	$yaml = get-yaml -path (get-item "$($pkgname).ppm.yaml").FullName
	tar --exclude="$($yaml.global.name).tgz" --exclude="$($yaml.global.name).$($yaml.global.version).tgz" -czvf "$($yaml.global.name).tgz" .
	cd $loc
	Set-PackageVersionOnName -Path $mypath
	Write-PWELog -Name ppm -Level INFO -PSHost -String "Creating package $($yaml.global.name).$($yaml.global.version).tgz ..."
}