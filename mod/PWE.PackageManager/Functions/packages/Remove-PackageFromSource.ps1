Function remove-packageFromSource {
	param([string]$Name,[string]$Version,[string]$repo)
	$myversion = ""
	if(($null -eq $version) -and ($version -ne "")){
		$myversion = "latest"
	}
	else{
		$myversion = "$version"
	}
	$pkgdata = Get-PackageFromSource -Name $Name -Version $MyVersion -repo $repo
	$hrepo = get-repo -name $repo
	if($null -ne $pkgdata){
		Write-PWELog -Name ppm -Level INFO -PSHost -String "Removing package $($pkgdata.Name) with version $($pkgdata.Version) from repo $($hrepo.name)"
		remove-item "$($hrepo.path)/ppm/pkg/$($pkgdata.Name).$($pkgdata.Version).tgz" -force
	}
	Sync-repo -Name $repo
}