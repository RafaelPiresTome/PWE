function Start-PWELogging{
    $PWEInstallPath = Get-PWEInstallPath
	$PWEDate = Get-Date -Format yyyyMMdd
	if(Test-Path "$($pwe.env.TmpPath)\PWE-$($PWEDate).log"){
		Start-Transcript -Append -Path "$($pwe.Env.TmpPath)\PWE-$($PWEDate).log"
	}
	else{
		Start-Transcript -Path "$($pwe.Env.TmpPath)\PWE-$($PWEDate).log"
	}
}

Export-ModuleMember -Function Start-PWELogging