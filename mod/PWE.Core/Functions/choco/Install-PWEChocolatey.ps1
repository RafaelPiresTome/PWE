function Install-PWEChocolatey{
	$PWEInstallPath = Get-PWEInstallPath
	
	Set-Env -Name "ChocolateyInstall" -Value "$($pwe.Env.AppPath)/chocolatey" -Scope Machine
	
	&"$($pwe.Env.RepoPath)/medias/chocolatey/tools/chocolateyInstall.ps1"
	choco source add -n=pwechoco -s="$($pwe.env.repopath)/choco"
}

Export-ModuleMember -Function Install-PWEChocolatey