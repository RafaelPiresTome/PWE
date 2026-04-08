Function Get-PWEProject {
	param([String]$Name)
	$result = @()
	foreach($elem in $pwe.run){
		if($elem.project -eq $Name){
			$result += [PSCustomObject]@{pid = $elem.pid; status = if($null -eq (get-process -id $elem.pid)){"failed"}else{"started"}  ; process = [PSObject](get-process -id $elem.pid)}
		}
	}
	return $result
}

Export-ModuleMember -Function Get-PWEProject