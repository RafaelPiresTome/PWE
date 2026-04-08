Function Invoke-PWEConvertPasswordWithKey {
	param(
		[Parameter(Mandatory=$True)]
		[string]$Password
	)
	$key = Get-PWEKeyFile
	return ($password | convertto-securestring -asplaintext -force | convertfrom-securestring -key $key)
}