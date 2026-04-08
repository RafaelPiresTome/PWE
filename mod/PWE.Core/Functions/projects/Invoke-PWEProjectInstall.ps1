Function Invoke-PWEProjectInstall {
	param([String]$Name)
	if((get-childitem "$($pwe.env.projpath)").name.contains("$Name")){
		$ppm = get-yaml -path "$($pwe.env.projpath)/$($Name)/$($Name).ppm.yaml"
		
		$fullpath = if($IsWindows){"$($pwe.env.projpath)/$($Name)/$($ppm.script.windows.install)"}elseif($IsLinux){"$($pwe.env.projpath)/$($Name)/$($ppm.script.linux.install)"}
		
		write-output "Installing project $Name ..."
		. $fullpath
	}else{
		write-output "Project $Name doesn't exist ..."
	}
}