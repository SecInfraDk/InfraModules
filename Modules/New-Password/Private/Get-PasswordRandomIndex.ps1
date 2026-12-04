function Get-PasswordRandomIndex {
    param(
        [System.Security.Cryptography.RandomNumberGenerator]$Generator,
        [byte[]]$Buffer,
        [ValidateRange(1, 256)][int]$Maximum
    )

    # Reject the incomplete final interval to avoid bias when reducing a byte.
    $limit = 256 - (256 % $Maximum)
    do {
        $Generator.GetBytes($Buffer)
        $sample = [int]$Buffer[0]
    } while ($sample -ge $limit)

    return ($sample % $Maximum)
}
