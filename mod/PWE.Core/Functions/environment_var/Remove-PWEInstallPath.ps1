function Remove-PWEInstallPath {
	remove-env -Name "PWEInstallPath" -Scope Machine
}

Export-ModuleMember -Function Remove-PWEInstallPath