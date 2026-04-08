Function Stop-PWEProject {
	param([String]$Name)
	$nb = ($pwe.run | where {$_.project -eq $Name}).count
	for($t=0; $t -lt $nb; $t++){
		for($i=0; $i -lt $pwe.run.count; $i++){
			if($pwe.run[$i].project -eq $Name){
				write-host "stopping $($pwe.run[$i].pid) from $($pwe.run[$i].project) ... "
				stop-process -id $pwe.run[$i].pid -Force
				$pwe.run.removeat($i)
				break
			}
		}
	}
}

Export-ModuleMember -Function Stop-PWEProject