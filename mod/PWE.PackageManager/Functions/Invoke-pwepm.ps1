function invoke-pwepm {
	[CmdletBinding()]
	param(
		[Parameter(Position=0)]
		[ValidateSet(
		"package.new",
		"package.pack",
		"package.list",
		"package.data.check",
		"package.download",
		"package.push",
		"package.remove",
		"package.install",
		"package.uninstall",
		"package.upgrade",
		"package.test",
		"sha256.sign",
		"sha256.check",
		"module.download",
		"module.pwe.move",
		"module.delete",
		"module.list",
		"module.import",
		"module.remove",
		"media.download",
		"media.sync",
		"media.get",
		"media.import",
		"configuration.get",
		"configuration.set",
		"configuration.save",
		"configuration.restore",
		"installed.get",
		"installed.set",
		"installed.test",
		"installed.path",
		"installed.sync",
		"repository.get",
		"repository.list",
		"repository.default.set",
		"repository.default.get",
		"repository.new",
		"repository.remove",
		"repository.sync",
		"repository.enable",
		"repository.disable",
		"state.apply",
		"state.dry",
		"state.status",
		"state.call",
		"state.import",
		"state.remove",
		"state.list",
		"state.show",
		"data.import",
		"data.remove",
		"data.list",
		"data.show",
		"role.add",
		"role.remove",
		"role.get",
		"role.test",
		"main.install"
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
		Show-PWEHelp -DocPath "$($env:PWEInstallPath)/doc/ppm/ppm_main.md" -Alias "ppm" -Command $Command -Filter $Filter
		return
	}

	if ([string]::IsNullOrEmpty($Command)) {
		throw "ppm: a Command is required (e.g. 'ppm package.list'). Use 'ppm -Help' to list available commands."
	}

	Write-PWELog -Name ppm -Level DEBUG -String "ppm $Command $(ConvertTo-PWERedactedString -InputObject $Parameters)"

	try {
	$result = switch($Command){
		"package.new" {Invoke-PackageCreation -Name $Parameters.Name -Path $Parameters.Path -Kind $Parameters.Kind}
		"package.pack" {Invoke-Packaging -path $Parameters.Path}
		"package.list" {Get-PackageFromSource -Name $Parameters.Name -version $Parameters.Version -Kind $Parameters.Kind -repo $Parameters.Repo}
		"package.data.check" {Get-PackageData -path $Parameters.Path}
		"package.download" {Invoke-PackageDownload -Name $Parameters.Name -Path $Parameters.Path -Repo $Parameters.Repo}
		"package.push" {push-package -path $Parameters.Path -repo $Parameters.Repo}
		"package.remove" {remove-PackageFromSource -Name $Parameters.Name -version $Parameters.Version -repo $Parameters.Repo}
		"package.install" {
					if(Get-PWEPMIsOK -Name $Parameters.Name -version $Parameters.Version -repo $Parameters.Repo -action $Command){
						Write-PWELog -Name ppm -Level INFO -PSHost -String "installing package $($Parameters.Name) ... " 
						Write-PWELog -Name ppm -Level INFO -PSHost -String "unpacking package $($Parameters.Name) ... " 
						Invoke-Unpackaging -Name $Parameters.Name -version $Parameters.Version -repo $Parameters.Repo
						Write-PWELog -Name ppm -Level INFO -PSHost -String "installing dependencies for $($Parameters.Name) ..." 
						Invoke-DependenciesInstall -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "import $($Parameters.Name) extensions ... " 
						Add-PackageExtensions -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "add $($Parameters.Name) input ... " 
						Add-PackageInput -Name $Parameters.Name -Var $Parameters.Input
						Write-PWELog -Name ppm -Level INFO -PSHost -String "running install script for $($Parameters.Name) ... " 
						Invoke-PackageInstall -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "running test script for $($Parameters.Name) ... " 
						Invoke-PackageTest -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "remove $($Parameters.Name) input ... " 
						Remove-PackageInput -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "remove $($Parameters.Name) extensions ... " 
						Remove-PackageExtensions -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "indexing package $($Parameters.Name) ... " 
						New-InstalledPackage -Name $Parameters.Name
					}
					else{
						Write-PWELog -Name ppm -Level WARN -PSHost -String "package $($Parameters.Name) not available or already installed" 
					}
				}
		"package.uninstall" {
					if(Get-PWEPMIsOK -Name $Parameters.Name -version $Parameters.Version -repo $Parameters.Repo -action $Command){
						Write-PWELog -Name ppm -Level INFO -PSHost -String "uninstalling package $($Parameters.Name) ... " 
						Write-PWELog -Name ppm -Level INFO -PSHost -String "import $($Parameters.Name) extensions ... " 
						Add-PackageExtensions -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "add $($Parameters.Name) input ... " 
						Add-PackageInput -Name $Parameters.Name -Var $Parameters.Input
						Write-PWELog -Name ppm -Level INFO -PSHost -String "running uninstall script for $($Parameters.Name) ... " 
						Invoke-PackageUninstall -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "remove $($Parameters.Name) input ... " 
						Remove-PackageInput -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "remove $($Parameters.Name) extensions ... " 
						Remove-PackageExtensions -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "removing package $($Parameters.Name) ... " 
						Remove-Package -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "removing package $($Parameters.Name) from indexing ... " 
						Remove-InstalledPackage -Name $Parameters.Name
					}
					else{
						Write-PWELog -Name ppm -Level WARN -PSHost -String "package $($Parameters.Name) not available or already installed" 
					}
				}
		"package.upgrade" {
					if(Get-PWEPMIsOK -Name $Parameters.Name -version $Parameters.Version -repo $Parameters.Repo -action $Command){
						Write-PWELog -Name ppm -Level INFO -PSHost -String "upgrading package $($Parameters.Name) ... " 
						Write-PWELog -Name ppm -Level INFO -PSHost -String "removing previous package ... " 
						Remove-Package -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "remove previous package from indexing ... " 
						Remove-InstalledPackage -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "unpacking new package $($Parameters.Name) ... " 
						Invoke-Unpackaging -Name $Parameters.Name -version $Parameters.Version -repo $Parameters.Repo
						Write-PWELog -Name ppm -Level INFO -PSHost -String "installing dependencies for $($Parameters.Name) ..." 
						Invoke-DependenciesInstall -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "import $($Parameters.Name) extensions ... " 
						Add-PackageExtensions -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "add $($Parameters.Name) input ... " 
						Add-PackageInput -Name $Parameters.Name -Var $Parameters.Input
						Write-PWELog -Name ppm -Level INFO -PSHost -String "running upgrade script for $($Parameters.Name) ... " 
						Invoke-PackageUpgrade -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "running test script for $($Parameters.Name) ... " 
						Invoke-PackageTest -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "remove $($Parameters.Name) input ... " 
						Remove-PackageInput -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "remove $($Parameters.Name) extensions ... " 
						Remove-PackageExtensions -Name $Parameters.Name
						Write-PWELog -Name ppm -Level INFO -PSHost -String "indexing package $($Parameters.Name) ... " 
						New-InstalledPackage -Name $Parameters.Name
					}
					else{
						Write-PWELog -Name ppm -Level WARN -PSHost -String "package $($Parameters.Name) not installed or already upgraded at latest versions" 
					}
					}
		"package.test" {
					if(Get-PWEPMIsOK -Name $Parameters.Name -version $Parameters.Version -repo $Parameters.Repo -action $Command){
						Write-PWELog -Name ppm -Level INFO -PSHost -String "testing package $($Parameters.Name) ... " 
						Write-PWELog -Name ppm -Level INFO -PSHost -String "running test script ... " 
						Invoke-PackageTest -Name $Parameters.Name
					}
					else{
						Write-PWELog -Name ppm -Level WARN -PSHost -String "package $($Parameters.Name) not installed"
					}
				}
		
		# SHA256 Section
		
		"sha256.sign" { Invoke-SHASign -Path $Parameters.Path }
		"sha256.check" { Invoke-SHACheck -Path $Parameters.Path }
		
		# Module Section
		
		"module.download" { Get-ModuleTemplate -path $Parameters.Path }
		"module.pwe.move" { Add-ModuleToPwe -Name $Parameters.Name }
		"module.delete" { remove-ModuleFromPwe -Name $Parameters.Name }
		"module.list" { Get-PWEPMModuleList }
		"module.import" { Import-PWEPMModule -Name $Parameters.Name }
		"module.remove" { Remove-PWEPMModule -Name $Parameters.Name }
		
		# Media Section
		
		"media.download" { Invoke-MediaDownload -name $Parameters.name -path $Parameters.path -repo $Parameters.repo }
		"media.sync" { Sync-PPMMedia -Name $Parameters.Repo }
		"media.get" { Get-MediaFromSource -Name $Parameters.Name -Repo $Parameters.Repo }
		"media.import" { Invoke-MediaImport -Path $Parameters.Path -Repo $Parameters.Repo }
		
		# Configuration Section
		
		"configuration.get" { get-config }
		"configuration.set" { set-config -yaml $Parameters.yaml}
		"configuration.save" { save-config }
		"configuration.restore" { restore-config }
		
		# Installed Section
		
		"installed.get" { get-installed }
		"installed.set" { set-installed -yaml $Parameters.yaml}
		"installed.test" { test-installed -Name $Parameters.Name -Version $Parameters.Version }
		"installed.path" { set-installpath -path $Parameters.Path}
		"installed.sync" { Sync-installed }
		
		# Repository Section
		
		"repository.get" { Get-Repo -Name $Parameters.Name }
		"repository.list" { Get-RepoList }
		"repository.default.set" { Set-DefaultRepo -Name $Parameters.Name }
		"repository.default.get" { Get-DefaultRepo }
		"repository.new" { New-RepoSource -Name $Parameters.Name -Path $Parameters.Path }
		"repository.remove" { Remove-RepoSource -Name $Parameters.Name}
		"repository.sync" { Sync-repo -Name $Parameters.Name }
		"repository.enable" { Enable-repo -Name $Parameters.Name }
		"repository.disable" { Disable-repo -Name $Parameters.Name }
		
		# State Section 
		
		"state.apply" {Invoke-StateApply -Name $Parameters.Name -Data $Parameters.Data -Repo $Parameters.Repo}
		"state.dry" {Invoke-StateDry -Name $Parameters.Name -Data $Parameters.Data -Repo $Parameters.Repo}
		"state.status" {Invoke-StateStatus -Name $Parameters.Name -Data $Parameters.Data -Repo $Parameters.Repo}
		"state.call" {Invoke-StateCall -Host $Parameters.Host -Command $Parameters.Command -Name $Parameters.Name -Data $Parameters.Data -Repo $Parameters.Repo}
		"state.import" {Invoke-StateImport -Path $Parameters.Path -Repo $Parameters.Repo}
		"state.remove" {Invoke-StateRemove -Name $Parameters.Name -Repo $Parameters.Repo}
		"state.list" {Invoke-StateList -Name $Parameters.Name -Repo $Parameters.Repo}
		"state.show" {Invoke-StateShow -Name $Parameters.Name -Repo $Parameters.Repo}
		
		# Data Section 
		
		"data.import" {Invoke-DataImport -Path $Parameters.Path -Repo $Parameters.Repo}
		"data.remove" {Invoke-DataRemove -Name $Parameters.Name -Repo $Parameters.Repo}
		"data.list" {Invoke-DataList -Name $Parameters.Name -Repo $Parameters.Repo}
		"data.show" {Invoke-DataShow -Name $Parameters.Name -Repo $Parameters.Repo}
		
		# Roles Section
		
		"role.add" { Add-Role -Name $Parameters.Name }
		"role.remove" { Remove-Role -Name $Parameters.Name }
		"role.get" { Get-Role -Name $Parameters.Name }
		"role.test" { Test-Role -Name $Parameters.Name }
		
		# Main Section
		
		"main.install" { install-pwepm }

	}
	}
	catch {
		Write-PWELog -Name ppm -Level ERROR -PSHost -String "ppm $Command failed : $($_.Exception.Message)"
		throw
	}

	$result = ConvertTo-PWEHashtable -InputObject $result

	if($null -ne $result){
		$result | Out-PWELog -Name ppm -Level DEBUG
	}

	return $result

	}
}

New-Alias -Name ppm -Value invoke-pwepm
Export-ModuleMember -alias ppm
