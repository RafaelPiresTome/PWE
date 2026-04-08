Function Remove-PWEModule{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)
	
	if(Test-Path "$($pwe.env.modpath)/$($Name)"){
		Write-output "Removing module $($Name) from PWE module path "
		if($null -ne (get-module "$Name")){
			Remove-Module "$Name" -Force
		}
		remove-item -path "$($pwe.env.modpath)/$($Name)" -recurse -force
	}
}