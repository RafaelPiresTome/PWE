function Get-Yaml {

    param(
        [String]$Path,
        [Object]$Key   # optional: byte[] key, path to a New-PWEKey file, or New-PWEKey char[] output
    )

    if ($Path -match "^https://") {
        $raw = curl -k "$($Path)" -s | out-string
    } else {
        $raw = get-content "$($Path)" -raw
    }

    if ($Key) {
        $keyBytes = ConvertTo-PWEAesKeyBytes -Key $Key
        $raw = Unprotect-PWEText -EncryptedText $raw.Trim() -KeyBytes $keyBytes
    }

    $h = convertfrom-yaml $raw

    return $h

}

function Set-Yaml {

    param(
        [PSObject]$Yaml,
        [String]$Path,
        [Object]$Key   # optional: byte[] key, path to a New-PWEKey file, or New-PWEKey char[] output
    )

    $yamlText = convertto-yaml $Yaml

    if ($Key) {
        $keyBytes = ConvertTo-PWEAesKeyBytes -Key $Key
        $yamlText = Protect-PWEText -Text $yamlText -KeyBytes $keyBytes
    }

    $yamlText | out-file "$Path" -encoding default -Force

}