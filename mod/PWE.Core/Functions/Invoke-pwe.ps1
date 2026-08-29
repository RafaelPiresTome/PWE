<#
	.SYNOPSIS
	PWE alias and main function
	
	
	.EXAMPLE
	# Install PWE
	pwe main.install
	# Uninstall PWE
	pwe main.uninstall
	.EXAMPLE
	# Clear PWE's tmp directory
	pwe tmp.clear
	# Get PWE's tmp directory content 
	pwe tmp.get
	.EXAMPLE
	# Apply PWE Profile and save it as main pwsh profile
	pwe profile.apply
	# Show profile file
	pwe profile.cat
	.EXAMPLE
	# Register a psenv - a named, additional module directory (enabled by default),
	# similar in spirit to a Python venv but for $env:PSModulePath
	pwe psenv.add @{Name=[String]$PSEnvName; Path=[String]$ModuleDirectoryPath}
	# Remove one
	pwe psenv.remove @{Name=[String]$PSEnvName}
	# List all registered psenvs and whether they're enabled
	pwe psenv.list
	# Turn a psenv on/off - conf/pwe.profile.ps1 only adds enabled psenvs to PSModulePath
	pwe psenv.enable @{Name=[String]$PSEnvName}
	pwe psenv.disable @{Name=[String]$PSEnvName}
	.EXAMPLE
	# Get main PWE Key
	pwe key.get
	# Create main PWE Key
	pwe key.activate
	# Convert password or string to encrypted string 
	$EncryptedString = pwe key.convert @{Password=[SecureString]$StringToEncrypt}
	# Decrypt encrypted string
	pwe key.revert @{String=[String]$$EncryptedString}
	# Convert encrypted string into secure String
	pwe key.secure @{String=[String]$$EncryptedString}
	# Suppress main PWE Key
	pwe key.deactivate
	.EXAMPLE
	# Install PWS service
	pwe server.install
	# Restart PWS service
	pwe server.restart
	# Stop PWS service
	pwe server.stop
	# Get PWS service status
	pwe server.status
	# Start PWS service
	pwe server.start
	# Uninstall PWS service
	pwe server.uninstall
	.EXAMPLE
	# Install embedded Chocolatey
	pwe choco.install
	# Uninstall embedded Chocolatey
	pwe choco.uninstall
	.EXAMPLE
	pwe service.install @{Name=[String]$ServiceName; Path=[String]$ServiceMainScriptFullPath}
	pwe service.start @{Name=[String]$ServiceName}
	pwe service.restart @{Name=[String]$ServiceName}
	pwe service.stop @{Name=[String]$ServiceName}
	pwe service.status @{Name=[String]$ServiceName}
	pwe service.uninstall @{Name=[String]$ServiceName}
	.EXAMPLE
	pwe project.upload @{Name=[String]$ProjectName}
	pwe project.install @{Name=[String]$ProjectName}
	# Loads a registered project's declared modules/scripts/assemblies into the
	# current session without starting it as its own process (unlike project.start)
	pwe project.init @{Name=[String]$ProjectName}
	pwe project.upgrade @{Name=[String]$ProjectName}
	pwe project.test @{Name=[String]$ProjectName}
	pwe project.list @{Name=[String]$ProjectName}
	pwe project.start @{Name=[String]$ProjectName}
	pwe project.status @{Name=[String]$ProjectName}
	pwe project.stop @{Name=[String]$ProjectName}
	pwe project.restart @{Name=[String]$ProjectName}
	pwe project.uninstall @{Name=[String]$ProjectName}
	pwe project.remove @{Name=[String]$ProjectName}
	.EXAMPLE
	pwe agent.pwd @{Password=[String]$AgentPassword}
	pwe agent.add
	pwe agent.connect
	pwe agent.remove
	.EXAMPLE
	pwe ssh.install
	pwe ssh.register @{HostName=[String]$HostName; $OS=[String]$WindowsOrLinux}
	pwe ssh.registered
	# Creates SID (SessionID) like "$Hostname-$Num"
	pwe ssh.add @{HostName=[String]$HostName; Size=[Int]$Size}
	pwe ssh.connect @{SID=[String]$SessionID}
	pwe ssh.command @{SID=[String]$SessionID; ScriptBlock=[ScriptBlock]$ScriptBlock}
	pwe ssh.copy @{HostName=[String]$HostName; Path=[String]$Path; Destination=[String]$Destination}
	pwe ssh.call @{HostName=[String]$HostName; ScriptBlock=[ScriptBlock]$ScriptBlock}
	pwe ssh.remove @{SID=[String]$SessionID}
	pwe ssh.unregister @{HostName=[String]$HostName}
	pwe ssh.uninstall
	.EXAMPLE
	pwe sshg.add @{Name=[String]$SSHGroupName; Hosts=[String[]]$HostNames}
	pwe sshg.list
	pwe sshg.call @{Name=[String]$SSHGroupName; ScriptBlock=[ScriptBlock]$ScriptBlock}
	pwe sshg.host.add @{Name=[String]$SSHGroupName; HostName=[String]$HostName}
	pwe sshg.host.remove @{Name=[String]$SSHGroupName; HostName=[String]$HostName}
	pwe sshg.remove @{Name=[String]$SSHGroupName}
	.EXAMPLE
	pwe job.start @{SID=[String]$SessionID; JID=[String]$JobName; ScriptBlock=[ScriptBlock]$ScriptBlock}
	pwe job.stop @{JID=[String]$JobName}
	pwe job.LoadBalance @{HostName=[String]$HostName; JID=[String]$JID; ScriptBlock=[ScriptBlock]$ScriptBlock}
	pwe job.get @{JID=[String]$JID}
	pwe job.remove @{JID=[String]$JID}
	.EXAMPLE
	pwe dag.upload @{path=[String]$Path}
	pwe dag.list
	pwe dag.import @{Name=[String]$DAGName}
	pwe dag.init @{Name=[String]$DAGName}
	pwe dag.add @{Name=[String]$DAGName; Hostname=[String]$Hostname}
	pwe dag.start @{Name=[String]$DAGName}
	pwe dag.status @{Name=[String]$DAGName}
	pwe dag.restart @{Name=[String]$DAGName}
	pwe dag.retry @{Name=[String]$DAGName; JID=[String]$JobID; Kind=[String]$RecurseOrNull}
	pwe dag.stop @{Name=[String]$DAGName}
	pwe dag.save @{Name=[String]$DAGName}
	pwe dag.last @{Name=[String]$DAGName}
	pwe dag.remove @{Name=[String]$DAGName}
	.EXAMPLE
	pwe module.upload @{Name=[String]$ModuleName}
	pwe module.remove @{Name=[String]$ModuleName}
	pwe module.help @{Name=[String]$ModuleName; Show=[Bool]$TrueOrFalse}
	.EXAMPLE
	# Shared pwe/ppm command history - see mod/PWE.Utils/Functions/logs.ps1
	# List the last commands run (either alias, most recent first)
	pwe history.list
	pwe history.list @{Last=[Int]$Count}
	pwe history.list @{Alias=[String]"pwe"} # or "ppm"
	# Search past commands by substring
	pwe history.search @{Query=[String]$Text}
	# Rerun entry #N from history.list/history.search's Index column
	pwe history.rerun @{Index=[Int]$N}

#>
function invoke-pwe {
	[CmdletBinding()]
	param(
		[Parameter(Position=0)]
		[ValidateSet(
		"main.install",
		"main.uninstall",
		"tmp.get",
		"tmp.clear",
		"profile.apply",
		"profile.cat",
		"psenv.add",
		"psenv.remove",
		"psenv.list",
		"psenv.enable",
		"psenv.disable",
		"key.get",
		"key.activate",
		"key.deactivate",
		"key.convert",
		"key.secure",
		"key.revert",
		"server.install",
		"server.uninstall",
		"server.start",
		"server.stop",
		"server.restart",
		"server.status",
		"server.connect",
		"choco.install",
		"choco.uninstall",
		"service.install",
		"service.uninstall",
		"service.start",
		"service.stop",
		"service.restart",
		"service.status",
		"project.install",
		"project.uninstall",
		"project.test",
		"project.upgrade",
		"project.list",
		"project.upload",
		"project.remove",
		"project.init",
		"project.start",
		"project.stop",
		"project.restart",
		"project.status",
		"agent.add",
		"agent.remove",
		"agent.pwd",
		"agent.connect",
		"agent.test",
		"ssh.install",
		"ssh.uninstall",
		"ssh.apply",
		"ssh.register",
		"ssh.registered",
		"ssh.unregister",
		"ssh.add",
		"ssh.remove",
		"ssh.connect",
		"ssh.command",
		"ssh.call",
		"ssh.copy",
		"sshg.add",
		"sshg.remove",
		"sshg.list",
		"sshg.call",
		"sshg.copy",
		"sshg.host.add",
		"sshg.host.remove",
		"job.start",
		"job.LoadBalance",
		"job.get",
		"job.stop",
		"job.remove",
		"dag.upload",
		"dag.init",
		"dag.add",
		"dag.start",
		"dag.stop",
		"dag.status",
		"dag.restart",
		"dag.retry",
		"dag.save",
		"dag.remove",
		"dag.import",
		"dag.list",
		"dag.get",
		"dag.schedule.add",
		"dag.schedule.remove",
		"dag.schedule.list",
		"module.upload",
		"module.remove",
		"module.help",
		"history.list",
		"history.search",
		"history.rerun"
		)]
		[AllowEmptyString()]
		[string]$Command,
		[Parameter(Position=1, ValueFromPipeline=$true)]
		[PSObject]$Parameters,
		[Parameter()]
		[switch]$Help,
		[Parameter()]
		[string]$Filter
	)

	process {

	if ($Help) {
		Show-PWEHelp -DocPath "$($env:PWEInstallPath)/doc/pwe/pwe_main.md" -Alias "pwe" -Command $Command -Filter $Filter
		return
	}

	Write-PWELog -Name pwe -Level DEBUG -String "pwe $Command $(ConvertTo-PWERedactedString -InputObject $Parameters)"

	# Recorded separately from the DEBUG line above (see Add-PWEHistoryEntry) -
	# skipped for history.* itself so replaying old commands doesn't clutter
	# the history with "pwe history.rerun ..." meta-entries.
	if($Command -notlike "history.*"){
		Add-PWEHistoryEntry -Alias pwe -Line $MyInvocation.Line
	}

	try {
	$result = switch($command){
		
		# main section
		
		"main.install" { Install-PWE }
		"main.uninstall" { Uninstall-PWE }
		
		# tmp section
		"tmp.clear" {clear-server}
		"tmp.get" {get-childitem "$($pwe.env.TmpPath)"}
		
		# profile section
		"profile.apply" {Set-PWEProfile}
		"profile.cat" {get-content "$($env:PWEInstallPath)/conf/pwe.profile.ps1"}

		# PSEnv section (named, additional module directories - like a Python venv but
		# for $env:PSModulePath - see conf/psenvs.yaml)

		"psenv.add" {Add-PWEPSEnv -Name $Parameters.Name -Path $Parameters.Path}
		"psenv.remove" {Remove-PWEPSEnv -Name $Parameters.Name}
		"psenv.list" {Get-PWEPSEnvList}
		"psenv.enable" {Enable-PWEPSEnv -Name $Parameters.Name}
		"psenv.disable" {Disable-PWEPSEnv -Name $Parameters.Name}

		# Key section
		
		"key.get" { Get-PWEKeyFile }
		"key.activate" { Import-Module "$($pwe.env.modpath)/PWELicense.psm1" }
		"key.deactivate" { Remove-Module "PWELicense"}
		"key.convert" { Invoke-PWEConvertPasswordWithKey -Password $Parameters.Password }
		"key.secure" { Invoke-PWERevertToSecureStringWithKey -String $Parameters.String }
		"key.revert" { Invoke-PWERevertWithKey -String $Parameters.String }
		
		# Server section
		
		"server.install" {Install-PWEWebServer}
		"server.uninstall" {Remove-PWEWebServer}
		"server.start" {Start-PWEService -Name "pws"}
		"server.stop" {Stop-PWEService -Name "pws"}
		"server.restart" {Stop-PWEService -Name "pws"; Start-PWEService -Name "pws"}
		"server.status" {Get-PWEService -Name "pws"}
		"server.connect" {Connect-PWEServer}
		
		# Choco section
		
		"choco.install" { Install-PWEChocolatey }
		"choco.uninstall" { Uninstall-PWEChocolatey }
		
		# Service section
		
		"service.install" {Install-PWEService -Name $Parameters.Name -ScriptPath $Parameters.Path}
		"service.uninstall" {Remove-PWEService -Name $Parameters.Name}
		"service.start" {Start-PWEService -Name $Parameters.Name}
		"service.stop" {Stop-PWEService -Name $Parameters.Name}
		"service.restart" {Stop-PWEService -Name $Parameters.Name; Start-PWEService -Name $Parameters.Name}
		"service.status" {Get-PWEService -Name $Parameters.Name}
		
		# Project section
		
		"project.install" {Invoke-PWEProjectInstall -Name $Parameters.Name}
		"project.init" {Initialize-PWEProject -Name $Parameters.Name}
		"project.uninstall" {Invoke-PWEProjectUninstall -Name $Parameters.Name}
		"project.test" {Invoke-PWEProjectTest -Name $Parameters.Name}
		"project.upgrade" {Invoke-PWEProjectUpgrade -Name $Parameters.Name}
		"project.list" {Invoke-PWEProjectList}
		"project.upload" {Invoke-PWEProjectUpload -Name $Parameters.Name}
		"project.remove" {Remove-PWEProject -Name $Parameters.Name}
		"project.start" {Start-PWEProject -Name $Parameters.Name}
		"project.stop" {Stop-PWEProject -Name $Parameters.Name}
		"project.restart" {Stop-PWEProject -Name $Parameters.Name; Start-PWEProject -Name $Parameters.Name}
		"project.status" {Get-PWEProject -Name $Parameters.Name}
		
		#Agent Section
		
		"agent.add" { New-PWEAgent}
		"agent.remove" { Remove-PWEAgent }
		"agent.pwd" { New-PWEAgentPassword -Password $Parameters.Password }
		"agent.connect" {Connect-PWESSHAgent}
		"agent.test" {Test-PWEAgent}
		
		# SSH Section
		
		"ssh.install" { ppm package.install @{name="openssh4pwe"} }
		"ssh.uninstall" { ppm package.uninstall @{name="openssh4pwe"} }
		"ssh.apply" { Set-PWESSHConfigurationFile }
		"ssh.register" {Register-PWESSHHostname -HostName $Parameters.HostName -OS $Parameters.OS}
		"ssh.registered" {Get-PWESSHRegisteredHostnames}
		"ssh.unregister" {Unregister-PWESSHHostname -HostName $Parameters.HostName}
		"ssh.add" {Add-PWESSHSessionFactory -HostName $Parameters.HostName -Size $Parameters.Size}
		"ssh.remove" {Remove-PWESSHSession -SID $Parameters.SID}
		"ssh.connect" {Connect-PWESSHSession -SID $Parameters.SID}
		"ssh.command" {Invoke-PWESSHCommand -SID $Parameters.SID -ScriptBlock $Parameters.ScriptBlock}
		"ssh.call" {Invoke-PWESSHCall -HostName $Parameters.HostName -ScriptBlock $Parameters.ScriptBlock}
		"ssh.copy" {Invoke-PWESCP -HostName $Parameters.HostName -Path $Parameters.Path -Destination $Parameters.Destination}
		
		# SSHG Section
		
		"sshg.add" {New-PWESSHG -Name $Parameters.Name -Hosts $Parameters.Hosts}
		"sshg.remove" {Remove-PWESSHG -Name $Parameters.Name}
		"sshg.list" {Get-PWESSHGList}
		"sshg.call" {Invoke-PWESSHGCall -Name $Parameters.Name -ScriptBlock $Parameters.ScriptBlock}
		"sshg.copy" {Invoke-PWESSHGCopy -Name $Parameters.Name -Path $Parameters.Path -Destination $Parameters.Destination}
		"sshg.host.add" {Add-PWESSHGHost -Name $Parameters.Name -HostName $Parameters.HostName}
		"sshg.host.remove" {Remove-PWESSHGHost -Name $Parameters.Name -HostName $Parameters.HostName}
		
		# Job Section
		
		"job.start" {Invoke-PWESSHJob -SID $Parameters.SID -JID $Parameters.JID -ScriptBlock $Parameters.ScriptBlock}
		"job.LoadBalance" {Invoke-PWESSHJobLoadBalancer -HostName $Parameters.HostName -JID $Parameters.JID -ScriptBlock $Parameters.ScriptBlock}
		"job.get" {Get-PWESSHJob -JID $Parameters.JID}
		"job.stop" {stop-job -Name $Parameters.JID}
		"job.remove" {remove-job -Name $Parameters.JID}
		
		# DAG Section
		
		"dag.upload" {Invoke-PWEDagUpload -path $Parameters.Path}
		"dag.init" {New-PWEDag -name $Parameters.name}
		"dag.add" {Add-PWEDagHost -Name $Parameters.Name -hostname $Parameters.hostname}
		"dag.start" {Invoke-PWEDag -Name $Parameters.Name}
		"dag.stop" {Stop-PWEDag -Name $Parameters.Name}
		"dag.status" {Get-PWEDagStatus -Name $Parameters.Name}
		"dag.restart" {Stop-PWEDag -Name $Parameters.Name; Invoke-PWEDag -Name $Parameters.Name}
		"dag.retry" {Restart-PWEDagTask -Name $Parameters.Name -JID $Parameters.JID -Kind $Parameters.Kind}
		"dag.save" {Save-PWEDag -Name $Parameters.Name}
		"dag.remove" {Remove-PWEDag -Name $Parameters.Name}
		"dag.import" {Import-PWEDag -Name $Parameters.Name}
		"dag.list" {Get-PWEDagList}
		"dag.get" {Get-PWEDag -Name $Parameters.Name}
		"dag.schedule.add" {Add-PWEDagSchedule -Name $Parameters.Name -Cron $Parameters.Cron}
		"dag.schedule.remove" {Remove-PWEDagSchedule -Name $Parameters.Name}
		"dag.schedule.list" {Get-PWEDagScheduleList}

		# Module section
		
		"module.upload" {Invoke-PWEModuleUpload -name $Parameters.Name}
		"module.remove" {Remove-PWEModule -name $Parameters.Name}
		"module.help" {New-ModuleMarkdown -Name $Parameters.Name -Show $Parameters.Show}

		# History section (shared pwe/ppm command history - see mod/PWE.Utils/Functions/logs.ps1)

		"history.list" {Get-PWEHistory -Last $Parameters.Last -Alias $Parameters.Alias}
		"history.search" {Search-PWEHistory -Query $Parameters.Query}
		"history.rerun" {Invoke-PWEHistoryRerun -Index $Parameters.Index}

	}
	}
	catch {
		Write-PWELog -Name pwe -Level ERROR -PSHost -String "pwe $Command failed : $($_.Exception.Message)"
		throw
	}

	$result = ConvertTo-PWEHashtable -InputObject $result

	if(($null -ne $result) -and ($Command -notlike "key.*")){
		$result | Out-PWELog -Name pwe -Level DEBUG
	}

	return $result

	}
}

New-Alias -Name pwe -Value invoke-pwe
Export-ModuleMember -alias pwe
