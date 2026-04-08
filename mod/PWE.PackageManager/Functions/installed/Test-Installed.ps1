function Test-installed {
	param([String]$Name,[String]$Version)
    	$installed = get-installed
	if($null -ne $version -and $version -ne "" ){
		$find = $Installed | where {$_.Name -eq "$Name"} | where {$_.Version -eq "$Version"}
		return $null -ne $find
	}
	$find = $Installed | where {$_.Name -eq "$Name"}
    	return $null -ne $find
}