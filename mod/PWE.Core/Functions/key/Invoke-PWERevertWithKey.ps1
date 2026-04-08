Function Invoke-PWERevertWithKey {
	param(
		[Parameter(Mandatory=$True)]
		[string]$String
	)
	$key = Get-PWEKeyFile
	return ($string | convertto-securestring -key $key | convertfrom-securestring -asplaintext)
}