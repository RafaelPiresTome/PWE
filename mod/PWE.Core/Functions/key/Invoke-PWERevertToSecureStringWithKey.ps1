Function Invoke-PWERevertToSecureStringWithKey {
	param(
		[Parameter(Mandatory=$True)]
		[string]$String
	)
	$key = Get-PWEKeyFile
	return ($string | convertto-securestring -key $key)
}