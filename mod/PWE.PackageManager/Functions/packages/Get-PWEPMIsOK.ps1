Function Get-PWEPMIsOK{
	param([String]$Name,[String]$Version,[String]$repo,[String]$action)
	$myversion = ""
	if(($null -ne $version) -and ($version -ne "") -and ($version -ne "latest")){
		$myversion = $version
	}
	else{
		$myversion = (get-packagefromsource -name $Name -version "latest" -repo $repo).Version
	}
	$index = get-installed
	$findname = $index | where-object {$_.Name -eq $Name}
	$actualversion = [System.Version]$findname.version
	$findversion = (ppm package.list | where-object {$_.Name -eq $Name} | where-object {$_.version -eq $myversion}).version
	$repofind = get-packagefromsource -name $Name -version $myversion -repo $repo
	$result = $false
	switch($action){
		"package.install" { if(($null -eq $findname) -and ($null -ne $repofind)){$result = $true}else{$result = $false} }
		"package.upgrade" { if(($null -ne $findname) -and ($findversion -gt $actualversion) -and ($null -ne $repofind)){$result = $true}else{$result = $false} }
		"package.uninstall" { if($null -eq $findname){$result = $false}else{$result = $true} }
		"package.test" { if($null -eq $findname){$result = $false}else{$result = $true} }
	}
	return $result
}