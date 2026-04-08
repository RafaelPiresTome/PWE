function Get-PWEDagHostSize{
	param(
		[Parameter(Mandatory=$True)]
		[string]$Name,
		[Parameter(Mandatory=$True)]
		[string]$HostName
	)
	
	$whitelist = $pwe.dag."$Name" | where-object {$_.HostName -eq $HostName}
	$wjid = $whitelist.jid
	
	$l = @()
	foreach($item in $whitelist){
		$l += @(@{
			jid=$item.jid 
			childs = ($pwe.dag."$Name" | where-object {$_.dependencies.count -ne 0} | where-object {$_.dependencies.contains($item.jid)} | where-object {$_.HostName -eq $HostName} ).jid
		})
	}
	
	# finding tasks with no dependencies in actual hostname
	$no_dep = @()
	foreach($item in $whitelist){
		$s = $true
		foreach($dep in $item.dependencies){
			if($wjid.contains($dep)){
				$s = $s -and $false
			}
			else {
				$s = $s -and $true
			}
		}
		if($s){
			$no_dep += @($item)
		}
	}
	
	
	$sum = 0
	foreach($il in $l){
		if($il.childs.count -gt 1){
			$sum += $il.childs.count - 1
		}
	}
	$sum += $no_dep.jid.count
	
	
	return $sum
	
}