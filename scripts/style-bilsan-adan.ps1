$ErrorActionPreference = 'Stop'
# Updates only bilsan-design appearance; preserves its carousel and all catalog data.
$factory = Get-Content "$PSScriptRoot/../Data/AppDbContextFactory.cs" -Raw
$connection = [regex]::Match($factory, '"(Server=[^"]+)"').Groups[1].Value
if (-not $connection) { throw 'Database connection was not found.' }
$db = [System.Data.SqlClient.SqlConnection]::new($connection)
$db.Open()
$tx = $db.BeginTransaction()
try {
    $command = $db.CreateCommand()
    $command.Transaction = $tx
    $command.CommandText = "SELECT s.Id,a.OverridesJson FROM Stores s JOIN StoreAppearance a ON a.StoreId=s.Id WHERE s.Slug='bilsan-design' AND s.IsDeleted=0"
    $table = [System.Data.DataTable]::new()
    $table.Load($command.ExecuteReader())
    if ($table.Rows.Count -ne 1) { throw 'Expected exactly one active Bilsan store with appearance settings.' }
    $storeId = [guid]$table.Rows[0].Id
    $appearance = [string]$table.Rows[0].OverridesJson | ConvertFrom-Json -AsHashtable
    if (-not $appearance.Light) { $appearance.Light = @{} }
    foreach ($entry in @{
        primary='#70442F'; secondary='#D5A6A8'; background='#FFFDFC'; surface='#FFFFFF'
        textPrimary='#3C302D'; textSecondary='#765F58'; headerBackground='#FFFDFB'
        headerText='#3C302D'; buttonBackground='#70442F'; buttonText='#FFFFFF'
        productCardBackground='#FFFFFF'; productTitleColor='#3C302D'; priceColor='#70442F'
        showStoreStatistics='false'
    }.GetEnumerator()) { $appearance.Light[$entry.Key] = $entry.Value }
    $json = $appearance | ConvertTo-Json -Depth 30 -Compress
    if ($json.Length -gt 16000) { throw 'Appearance settings exceed the database limit.' }
    $command.Parameters.Clear()
    $command.CommandText = 'UPDATE StoreAppearance SET OverridesJson=@json WHERE StoreId=@store; SELECT @@ROWCOUNT'
    [void]$command.Parameters.AddWithValue('@json', $json)
    [void]$command.Parameters.AddWithValue('@store', $storeId)
    if ($command.ExecuteScalar() -ne 1) { throw 'Bilsan appearance update failed.' }
    $tx.Commit()
    "Updated appearance for bilsan-design ($storeId); carousel settings preserved."
} catch {
    $tx.Rollback()
    throw
} finally {
    $db.Dispose()
}
