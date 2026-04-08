function Sync-PPMMedia{
	param([String]$Name)
	$repo = get-repo -name $Name
	$medias = "$($repo.path)/medias"
	$medias
	
	$res=  (Get-ChildItem "$medias" -Recurse -File | where {$_.FullName -notmatch "chocolatey" -and $_.Name -notmatch "index.yaml"})
	
	$yaml = @()
	
	$medias_path = $medias.replace("\","/")
	foreach($elem in $res){
		$yaml += @(@{
			name=$elem.Name
			path=$elem.FullName.replace("\","/").replace("$medias_path","")
		})
	}
	$index = "$($medias)/index.yaml"
	
	set-yaml -path $index -yaml $yaml
}