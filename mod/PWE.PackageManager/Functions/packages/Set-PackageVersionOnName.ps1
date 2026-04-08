Function Set-PackageVersionOnName {
	param([String]$Path)
	$mypath = ""
	if(($null -eq $path) -or ($path -eq "")){
		$mypath = (get-location).Path
	}else{
		$mypath = $path
	}
	cd $mypath
	$pkgname = (get-item $mypath).Name
	$pkgpath = "$($mypath)/$($pkgname).tgz"
	
	#$pkgpath = (get-childitem "$mypath" | where-object {$_.Name -match ".tgz"})[0].FullName
	
	if(Test-path "$pkgpath"){
		$data = get-packagedata -path "$pkgpath"
		$version = $data.version
		if(($null -eq $version) -or ($version -eq "")){write-host "package has no version ..."}
		else{
			if(test-path "$($mypath)/$($pkgname).$($version).tgz"){
				Remove-Item "$($mypath)/$($pkgname).$($version).tgz" -Force
			}
			Rename-Item -Path "$pkgpath" -NewName "$($pkgname).$($version).tgz" -Force
		}
	}
	else{
		write-host "Package doesn't exist in this path"
	}
}