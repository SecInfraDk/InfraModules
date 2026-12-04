function New-Password {
    <#
    .SYNOPSIS
    Generates a random password with exact digit and symbol counts.

    .DESCRIPTION
    Uses a cryptographic random-number generator. Every result contains both
    lowercase and uppercase letters and is returned as a plain string.
    Check any applicable account-specific password policy before use.

    .PARAMETER Length
    Total password length from 10 to 35 characters.

    .PARAMETER Numbers
    Exact number of digits from 0 to 4.

    .PARAMETER SpecialChars
    Exact number of symbols from 0 to 4.

    .EXAMPLE
    $password = New-Password -Length 16 -Numbers 4 -SpecialChars 2

    .NOTES
    
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][ValidateRange(10, 35)][int]$Length,
        [Parameter(Mandatory)][ValidateRange(0, 4)][int]$Numbers,
        [Parameter(Mandatory)][ValidateRange(0, 4)][int]$SpecialChars
    )

    # Password Safe Symbols : #!$%&/()=?
    $Symbols   = (35,33,36,37,38,47,40,41,61,63 | % { [char]$_ }) -join("")

    $LowerCase = (98..122 | % { [char]$_ }) -join("")
    $UpperCase = (65..90  | % { [char]$_ }) -join("")
    $Digits    = (48..57  | % { [char]$_ }) -join("")

    $AllLetters = $LowerCase + $UpperCase
    $Password = [char[]]::new($Length)
    $Buffer = [byte[]]::new(1)
    $Generator = [System.Security.Cryptography.RandomNumberGenerator]::Create()

    try {
        $Password[0] = $LowerCase[(Get-PasswordRandomIndex $Generator $Buffer $LowerCase.Length)]
        $Password[1] = $UpperCase[(Get-PasswordRandomIndex $Generator $Buffer $UpperCase.Length)]
        $Position = 2
        foreach ($Group in @(
            @{ Characters = $AllLetters; Count = $Length - $Numbers - $SpecialChars - 2 }
            @{ Characters = $Digits; Count = $Numbers }
            @{ Characters = $Symbols; Count = $SpecialChars }
        )) {
            for ($Index = 0; $Index -lt $Group.Count; $Index++) {
                $Password[$Position] = $Group.Characters[(Get-PasswordRandomIndex $Generator $Buffer $Group.Characters.Length)]
                $Position++
            }
        }

        # Fisher-Yates uses the same cryptographic source as character selection.
        for ($Index = $Length - 1; $Index -gt 0; $Index--) {
            $Other = Get-PasswordRandomIndex $Generator $Buffer ($Index + 1)
            $Character = $Password[$Index]
            $Password[$Index] = $Password[$Other]
            $Password[$Other] = $Character
        }

        return (-join $Password)
    }
    finally {
        $Generator.Dispose()
    }
}
