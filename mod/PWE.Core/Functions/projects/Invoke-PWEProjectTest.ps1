Function Invoke-PWEProjectTest {
	param([String]$Name)
	if((get-childitem "$($pwe.env.projpath)").name.contains("$Name")){
		$ppm = get-yaml -path "$($pwe.env.projpath)/$($Name)/$($Name).ppm.yaml"
		
		$fullpath = if($IsWindows){"$($pwe.env.projpath)/$($Name)/$($ppm.script.windows.test)"}elseif($IsLinux){"$($pwe.env.projpath)/$($Name)/$($ppm.script.linux.test)"}
		
		write-output "Testing project $Name ..."
		. $fullpath
	}else{
		write-output "Project $Name doesn't exist ..."
	}
}