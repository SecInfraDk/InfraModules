# Load helpers into the module scope and expose only the supported command.
. (Join-Path $PSScriptRoot 'Private/Get-PasswordRandomIndex.ps1')
. (Join-Path $PSScriptRoot 'Public/New-Password.ps1')

Export-ModuleMember -Function 'New-Password'
