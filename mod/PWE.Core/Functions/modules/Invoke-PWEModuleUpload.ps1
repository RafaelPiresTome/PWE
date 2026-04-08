Function Invoke-PWEModuleUpload{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)
	
	$search = ppm installed get | select -expand list | where-object {$_.Kind -eq "module" -and $_.Name -eq "$Name"}
	if($null -ne $search){
		Write-output "Uploading module $($Name) to PWE module path "
		copy-item -path "$(ppm configuration get | select -expand install)/$($Name)" -Destination "$($pwe.env.modpath)/" -recurse -force
	}
}