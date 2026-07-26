function Invoke-MediaImport {
	param(
		[Parameter(Mandatory=$True)]
		[String]$Path,
		[Parameter(Mandatory=$True)]
		[String]$Repo
	)

	$hrepo = get-repo -name "$Repo"

	if($hrepo.path -match "^https?://"){
		# Unlike package/state/data, media import is allowed to target a web repo:
		# relay the file to that remote pws server's own /api/v2/upload route, which
		# handles kind="media" the same way this one does (see WEB/root.ps1).
		Write-PWELog -Name ppm -Level INFO -PSHost -String "Relaying media $Path to remote repo $($hrepo.name) ($($hrepo.path)) ..."
		try{
			Invoke-RestMethod -Uri "$($hrepo.path.TrimEnd('/'))/api/v2/upload" -Method Post -Form @{FileItem=(Get-Item -Path $Path); kind="media"} | Out-Null
			Write-PWELog -Name ppm -Level INFO -PSHost -String "Media $Path relayed to $($hrepo.name) successfully"
		}
		catch{
			Write-PWELog -Name ppm -Level ERROR -PSHost -String "Failed to relay media $Path to $($hrepo.name) : $($_.Exception.Message)"
			throw
		}
	}
	else{
		if(!(Test-Path "$($hrepo.path)/medias")){
			New-Item -Path "$($hrepo.path)/medias" -ItemType Directory | Out-Null
		}
		Copy-Item -Path "$Path" -Destination "$($hrepo.path)/medias/" -Force
		Write-PWELog -Name ppm -Level INFO -PSHost -String "Imported media $Path to repo $($hrepo.name) ($($hrepo.path)/medias)"
	}
}
