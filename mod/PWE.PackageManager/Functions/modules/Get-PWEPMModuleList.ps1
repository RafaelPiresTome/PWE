Function Get-PWEPMModuleList{
	$installed = get-installed
	return $installed | where-object { $_.kind -eq "module" }
}