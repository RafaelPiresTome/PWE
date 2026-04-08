Function Invoke-SHASign{
	param([string]$path)
	$mypath = resolve-path "$path" | select -expand path
	$name = (get-item $mypath).name
	
	$filehash = get-filehash "$mypath" | select -expand hash
	
	set-content -Path "$($mypath).sha256" -value "$($filehash) $($name)" -force
}