New-ItemProperty -Path "HKLM:\SOFTWARE\OpenSSH" `
                  -Name DefaultShell `
                  -Value "C:\PROGRA~1\POWERS~1\7\pwsh.exe" `
                  -PropertyType String `
                  -Force