function Invoke-PackageDownload {
	param([String]$name,[String]$Path,[String]$repo)
	$mypath = (get-location).Path
	if(($null -eq $path) -or ($path -eq "")){
		$mypath = (get-location).Path
	}else{
		$mypath = $path
	}
	
	$conf = get-config
	$hrepo = get-repo -name "$repo"
	$package = get-packagefromsource -Name "$Name"
	
	Write-PWELog -Name ppm -Level INFO -PSHost -String "Downloading package $Name from repo $($hrepo.name) to path $mypath !"
	
	if($hrepo.path -match "https://" -or $hrepo.path -match "http://"){
			$tgzpath = "$($pwe.env.tmppath)/$($package.Name).$($package.Version).tgz"
			curl -k "$($hrepo.path)/ppm/pkg/$($package.Name).$($package.Version).tgz" -s -o "$tgzpath"
		}
		else{
			$tgzpath = "$($hrepo.path)/ppm/pkg/$($find.Name).$($find.Version).tgz"
		}
	Copy-item -Path "$($tgzpath)" -Destination "$($mypath)" -Force
}