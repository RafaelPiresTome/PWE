Function Invoke-SHACheck {
	param([string]$path)
	$mypath = resolve-path "$path" | select -expand path
	if(test-path "$mypath.sha256"){
		$filehash = get-filehash "$mypath" | select -expand hash
		$c = get-content "$mypath.sha256"
		if("$mypath" -match $c.split(" ")[1]){
			return $c.split(" ")[0] -eq $filehash
		}
		else{
			write-host "File name is not resolved between the .tgz and the .tgz.sha256"
		}
	}
	else{
		write-host "sha doesn't exist in this path"
	}
	return $false
}