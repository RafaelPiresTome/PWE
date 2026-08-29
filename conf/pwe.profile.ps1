# PWE's machine profile script - Install-PWE.ps1 copies this into
# $PROFILE.AllUsersAllHosts, so it runs automatically at the start of every
# new pwsh session on this machine. Delegates to conf/init.ps1 (the shared
# bootstrap core, also used by cmd/Invoke-pwe.ps1/.sh, which works whether
# PWE is installed or run portably) with -TrustEnvPaths, since an installed
# PWE's conf/env.yaml is written to match this exact machine/location.
$installPath = if($env:PWEInstallPath){ $env:PWEInstallPath } else { (Resolve-Path "$PSScriptRoot/..").Path }
. "$PSScriptRoot/init.ps1" -PWEInstallPath $installPath -TrustEnvPaths
