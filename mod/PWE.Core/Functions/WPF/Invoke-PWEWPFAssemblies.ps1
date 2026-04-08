function Invoke-PWEWPFAssemblies{
    param([String]$ProjectName)
    $Projects = get-yaml -Path "$($pwe.env.confpath)/projects.yaml"
    $Project = $projects.Project | where-object {$_.id -eq "$ProjectName"}
    if($Project.Type -eq "WPF"){
        foreach($elem in $Project.Load.WindowsAssemblies){
            [Void][System.Reflection.Assembly]::LoadWithPartialName("$($elem)")
        }
        foreach($elem in $Project.Load.DLL){
            [Void][System.Reflection.Assembly]::LoadFrom("$($pwe.env.BinPath)\$($elem)")
        }
    }
}

Export-ModuleMember -Function Invoke-PWEWPFAssemblies
