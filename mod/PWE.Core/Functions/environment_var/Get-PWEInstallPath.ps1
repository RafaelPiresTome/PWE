function Get-PWEInstallPath {
    $res = Get-Env -Name "PWEInstallPath"
    return $res.Value
}

Export-ModuleMember -Function Get-PWEInstallPath