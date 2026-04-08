# Write logic to run your project !
# Example : 
$ProjectName = (Get-Item "env:\PWE_PROJECT_NAME").Value
$ProjectData = (Get-Variable -Name "$($ProjectName)_cfg").Value

if(test-path "temp:\$($ProjectName).info"){
	Remove-Item "temp:\$($ProjectName).info" -Force
}

New-Item "temp:\$($ProjectName).info" -Value "Project $($ProjectData.id) running with PID $PID `n"

$ProjectData | out-string | Add-Content "temp:\$($ProjectName).info"