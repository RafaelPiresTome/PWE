Function Start-PWEProject {
	param([String]$Name)

	# Use the exact pwsh PWE itself was bootstrapped under (conf/init.ps1's
	# $pwe.env.PwshExe, via conf/resolve-pwsh.ps1) rather than bare "pwsh" -
	# so a portable/pinned pwsh (conf/env.yaml's PwshExe) stays in effect for
	# spawned projects too, not just the original session. Falls back to bare
	# "pwsh" only if something bootstrapped $pwe without going through
	# conf/init.ps1.
	$pwshExe = if($pwe.env.PwshExe){ $pwe.env.PwshExe }else{ "pwsh" }

	# Find project and run the main script
	$c=0
	foreach($prj in $pwe.prj){
		if(($prj.id -match $Name) -and (Test-Path "$($pwe.Env.ProjPath)/$($prj.id)")){
			foreach($sl in $prj.mainscript){
				$pwepid = (start-process $pwshExe -argumentlist "-Command `"start-PWELogging; New-Variable -Name `"$($prj.id)_Path`" -Value `"$($pwe.Env.ProjPath)/$($prj.id)`" -Scope Global; New-Variable -Name `"$($prj.id)_Store`" -Value `"$($pwe.Env.StorePath)/pwe/proj/$($prj.id)`" -Scope Global; Set-PWEProjectProfile -ProjectName $($prj.id); . `"$($pwe.Env.ProjPath)/$($prj.id)/$($sl)`"; stop-transcript;`"","-WindowStyle Hidden" -passthru).ID
				[System.Collections.ArrayList]$pwe.run += @(@{project="$($prj.id)"; pid=$pwepid })
			}
			$c+=1
		}
		elseif(($prj.id -match $Name) -and (Test-Path "$($pwe.Env.ProjPath)/$($prj.id)_InWork")){
			foreach($sl in $prj.mainscript){
				$pwepid = (start-process $pwshExe -argumentlist "-Command `"start-PWELogging; New-Variable -Name `"$($prj.id)_Path`" -Value `"$($pwe.Env.ProjPath)/$($prj.id)`" -Scope Global; New-Variable -Name `"$($prj.id)_Store`" -Value `"$($pwe.Env.StorePath)/pwe/proj/$($prj.id)`" -Scope Global; Set-PWEProjectProfile -ProjectName $($prj.id); . `"$($pwe.Env.ProjPath)/$($prj.id)/$($sl)`"; stop-transcript;`"","-WindowStyle Hidden" -passthru).ID
				[System.Collections.ArrayList]$pwe.run += @(@{project="$($prj.id)"; pid=$pwepid })
			}
			$c+=1
		}
	}
	if($c -eq 0){write-host "Project $Name was not found ..."}
}

Export-ModuleMember -Function Start-PWEProject