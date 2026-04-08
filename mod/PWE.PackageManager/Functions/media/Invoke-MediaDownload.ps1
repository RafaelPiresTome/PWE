function Invoke-MediaDownload {
	param([String]$name,[String]$Path,[String]$repo)
	$mypath = (get-location).Path
	if(($null -eq $path) -or ($path -eq "")){
		$mypath = (get-location).Path
	}else{
		$mypath = $path
	}
	$hrepo = get-repo -name "$repo"
	$media = get-mediafromsource -Name "$Name" -repo $repo
	$media
	if($hrepo.path -match "https://" -or $hrepo.path -match "http://"){
			$tgzpath = "$($pwe.env.tmppath)/$($media.Name)"
			curl -k "$($hrepo.path)/ppm/medias/$($media.path)"-s -o "$tgzpath"
		}
		else{
			$tgzpath = "$($hrepo.path)/medias/$($media.path)"
		}
	Copy-item -Path "$($tgzpath)" -Destination "$($mypath)" -Force
}