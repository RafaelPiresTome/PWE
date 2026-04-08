function New-PWEWPF{
    param(
        [String]$Path
    )
    $XAML = [xml](get-content $Path)
    $reader = New-Object System.Xml.XmlNodeReader $XAML
    return ([Windows.Markup.XamlReader]::Load($reader))
}

Export-ModuleMember -Function New-PWEWPF
