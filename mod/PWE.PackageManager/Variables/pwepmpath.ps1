$script:pwepm_path = (Resolve-Path "$PSScriptRoot/../" | select -expand path )

Export-ModuleMember -Variable pwepm_path