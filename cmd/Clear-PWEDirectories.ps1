param([Switch]$SkipPackages, [Switch]$SkipChoco)
# Uninstalling projects
"Uninstalling all PWE projects ..." | Write-PWELog -name "clear_pwe" -level INFO -PSHost
pwe project.list | foreach { "Uninstalling $_ ..." | Write-PWELog -name "clear_pwe" -level INFO -PSHost;
pwe project.uninstall @{name="$_"} }

# SSHG remove
"Removing all SSH groups ..." | Write-PWELog -name "clear_pwe" -level INFO -PSHost
pwe sshg.list | foreach { "Removing $_ ..." | Write-PWELog -name "clear_pwe" -level INFO -PSHost;
pwe sshg.remove $_ }

# SSH unregister
"Removing all SSH registered hostnames ..." | Write-PWELog -name "clear_pwe" -level INFO -PSHost
pwe ssh.registered | foreach { "Removing $_ ..." | Write-PWELog -name "clear_pwe" -level INFO -PSHost;
pwe ssh.unregister @{hostname="$_"} }

# Uninstalling all packages
if(!$SkipPackages){
	"Uninstalling all PWE packages ..." | Write-PWELog -name "clear_pwe" -level INFO -PSHost
	ppm installed.get | foreach { ppm package.uninstall $_ }
}

# Choco
if(!$SkipChoco){
	"Uninstalling all Chocolatey packages ..." | Write-PWELog -name "clear_pwe" -level INFO -PSHost
	$res = choco list --local-only
	$res = [System.Collections.ArrayList]$res
	$res.remove($res[-1])
	$res.remove($res[0])
	$res | foreach { "Removing $_ ..." | Write-PWELog -name "clear_pwe" -level INFO -PSHost;
		choco uninstall "$_" -y }
}

# Suppressing directories

$list = @(
"$($pwe.env.TmpPath)/*",
"$($pwe.env.StorePath)/pwe/proj/*",
"$($pwe.env.AppPath)/chocolatey/lib-bkp/*",
"$($pwe.env.AppPath)/chocolatey/logs/*"
)
"Clearing all remaining directories ..." | Write-PWELog -name "clear_pwe" -level INFO -PSHost
$list | foreach { "Removing $_ ..." | Write-PWELog -name "clear_pwe" -level INFO -PSHost;
		Remove-Item "$_" -recurse -force }
