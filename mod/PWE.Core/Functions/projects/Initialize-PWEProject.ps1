Function Initialize-PWEProject {
	param([String]$Name)
	
	foreach($prj in $pwe.prj){
		if(($prj.id -match $Name) -and (Test-Path "$($pwe.Env.ProjPath)/$($prj.id)")){
			if($prj.load.script -ne $null){ 
				if(test-path "$($prj.load.script)" ){
					. "$($prj.load.script)"
				}else{
					. "$($pwe.Env.ProjPath)/$($prj.id)/$($prj.load.script)"
				}
			}
			if($prj.load.windowsassemblies -ne $null){ 
				foreach($asm in $prj.load.windowsassemblies){
					[reflection.assembly]::loadwithpartialname("$asm") | Out-Null
				}
			}
			if($prj.load.modules -ne $null){ 
				foreach($mod in $prj.load.modules){
					import-Module $mod -Force
				}
			}
		}
		elseif(($prj.id -match $Name) -and (Test-Path "$($pwe.Env.ProjPath)/$($prj.id)_InWork")){
			if($prj.load.script -ne $null){ 
				if(test-path "$($prj.load.script)" ){
					. "$($prj.load.script)"
				}else{
					. "$($pwe.Env.ProjPath)/$($prj.id)_InWork/$($prj.load.script)"
				}
			}
			if($prj.load.windowsassemblies -ne $null){ 
				foreach($asm in $prj.load.windowsassemblies){
					[reflection.assembly]::loadwithpartialname("$asm") | Out-Null
				}
			}
			if($prj.load.modules -ne $null){ 
				foreach($mod in $prj.load.modules){
					import-Module $mod -Force
				}
			}
		}
	}
	if($c -eq 0){write-host "Project $Name was not found ..."}
}

Export-ModuleMember -Function Initialize-PWEProject