Function Invoke-PWEProjectUninstall {
	param([String]$Name)
	if((get-childitem "$($pwe.env.projpath)").name.contains("$Name")){
		$ppm = get-yaml -path "$($pwe.env.projpath)/$($Name)/$($Name).ppm.yaml"
		
		$fullpath = if($IsWindows){"$($pwe.env.projpath)/$($Name)/$($ppm.script.windows.uninstall)"}elseif($IsLinux){"$($pwe.env.projpath)/$($Name)/$($ppm.script.linux.uninstall)"}
		
		write-output "Uninstalling project $Name ..."
		. $fullpath
	}else{
		write-output "Project $Name doesn't exist ..."
	}
}