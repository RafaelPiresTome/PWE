function Set-PWEEnvironmentFile {
    $PWEInstallPath = Get-PWEInstallPath
	if(!(test-path $pwe.Env.PWEInstallPath)){$pwe.Env.PWEInstallPath = "$($PWEInstallPath)"}
	if(!(test-path $pwe.Env.AppPath)){$pwe.Env.AppPath = "$($PWEInstallPath)/app"}
    if(!(test-path $pwe.Env.BinPath)){$pwe.Env.BinPath = "$($PWEInstallPath)/bin"}
    if(!(test-path $pwe.Env.CmdPath)){$pwe.Env.CmdPath = "$($PWEInstallPath)/cmd"}
    if(!(test-path $pwe.Env.ConfPath)){$pwe.Env.ConfPath = "$($PWEInstallPath)/conf"}
    if(!(test-path $pwe.Env.DocPath)){$pwe.Env.DocPath = "$($PWEInstallPath)/doc"}
    if(!(test-path $pwe.Env.ModPath)){$pwe.Env.ModPath = "$($PWEInstallPath)/mod"}
    if(!(test-path $pwe.Env.ProjPath)){$pwe.Env.ProjPath = "$($PWEInstallPath)/proj"}
    if(!(test-path $pwe.Env.RepoPath)){$pwe.Env.RepoPath = "$($PWEInstallPath)/repo"}
    if(!(test-path $pwe.Env.TmpPath)){$pwe.Env.TmpPath = "$($PWEInstallPath)/tmp"}
    if(!(test-path $pwe.Env.StorePath)){$pwe.Env.StorePath = "$($PWEInstallPath)/store"}
    $pwe.Env.pwshPath = "$PSHOME"
    set-yaml -yaml $pwe.env -path "$($PWEInstallPath)/conf/env.yaml"
}

Export-ModuleMember -Function Set-PWEEnvironmentFile