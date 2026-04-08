# recupere tous les éléements du repertoire enfant "Functions" et execute leurs contenus

Get-ChildItem -Path $PSScriptRoot\Functions | ForEach-Object -Process { . $PSItem.FullName }
