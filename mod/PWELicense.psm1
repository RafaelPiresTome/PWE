$AESKey = New-Object Byte[] 16
[Security.Cryptography.RNGCryptoServiceProvider]::Create().GetBytes($AESKey)
if(!(test-path "$($pwe.env.confpath)/pwe.key")){
	write-output "Creating PWE main key `"$($pwe.env.confpath)/pwe.key`" ..."
	$AESKey | out-file "$($pwe.env.confpath)/pwe.key" -encoding default
}else{
	write-output "PWE main key `"$($pwe.env.confpath)/pwe.key`" already exists ..."
}