function Set-PWEProjectProfile {
    param([String]$ProjectName)
    # @(...) matters: with exactly one project registered, get-yaml returns its bare
    # hashtable instead of a 1-element array, breaking the Where-Object filter below.
    $Projects = @(get-yaml -path "$($pwe.env.confpath)/projects.yaml")
    $Project = $projects | where-object {$_.id -eq "$ProjectName"}
    if($Project.Load.Module -ne $null){
        foreach($elem in $Project.Load.Module){
            Import-Module "$elem"
        }
    }
    if($Project.Load.Script -ne $null){
        foreach($elem in $Project.Load.Script){
            . "$($pwe.env.projpath)/$ProjectName/$elem"
        }
    }
    New-Variable -Name "$($ProjectName)_cfg" -Value ($pwe.prj | where-object {$_.id -eq "$ProjectName"}) -Scope Global
    New-Item "env:\PWE_PROJECT_NAME" -Value "$ProjectName"
}

Export-ModuleMember -Function Set-PWEProjectProfile