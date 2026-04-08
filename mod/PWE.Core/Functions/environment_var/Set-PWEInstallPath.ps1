function Set-PWEInstallPath {
    param([String]$Path)
	Set-Env -Name "PWEInstallPath" -Value "$($Path)" -Scope Machine
}

Export-ModuleMember -Function Set-PWEInstallPath