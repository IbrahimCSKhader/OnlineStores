$ErrorActionPreference = 'Stop'
$catalog = @(Get-Content "$PSScriptRoot/noor-instagram-catalog.json" -Raw | ConvertFrom-Json)
if ($catalog.Count -ne 8 -or @($catalog.key | Select-Object -Unique).Count -ne 8) {
    throw 'Expected eight distinct Noor Instagram products.'
}

$assetRoot = Join-Path $PSScriptRoot '../../onlineStoreFrontEnd/onlineStore/public'
foreach ($product in $catalog) {
    if ($product.source -notmatch '^https://www\.instagram\.com/noorgadbn/(p|reel)/[^/]+/$' -or
        $product.image -notmatch '^/store-branding/noor/products/[a-z0-9-]+\.jpg$' -or
        -not (Test-Path -LiteralPath (Join-Path $assetRoot $product.image.TrimStart('/')))) {
        throw "Invalid source or missing local image for $($product.key)."
    }
}

$factory = Get-Content "$PSScriptRoot/../Data/AppDbContextFactory.cs" -Raw
$connection = [regex]::Match($factory, '"(Server=[^"]+)"').Groups[1].Value
if (-not $connection) { throw 'Database connection was not found.' }
$db = [System.Data.SqlClient.SqlConnection]::new($connection)
$db.Open()
$tx = $db.BeginTransaction()
function Run($sql, $values = @{}) {
    $command = $db.CreateCommand()
    $command.Transaction = $tx
    $command.CommandText = $sql
    foreach ($entry in $values.GetEnumerator()) {
        [void]$command.Parameters.AddWithValue('@' + $entry.Key, $entry.Value)
    }
    return $command.ExecuteScalar()
}

try {
    $store = [guid]'2FCE0CFA-9FBD-4818-9C9F-1A366B5A1CC1'
    if (-not (Run "SELECT Id FROM Stores WHERE Id=@store AND Slug=N'noor-home' AND IsDeleted=0 AND IsActive=1" @{store=$store})) {
        throw 'Noor store identity mismatch or inactive store.'
    }
    $section = Run "SELECT Id FROM Sections WHERE StoreId=@store AND Slug=N'noor-instagram-collection' AND IsDeleted=0" @{store=$store}
    if (-not $section) {
        $section = [guid]::NewGuid()
        [void](Run "INSERT Sections(Id,Name,Slug,DisplayOrder,IsActive,StoreId,CreatedAt,IsDeleted) VALUES(@id,N'مختارات نور','noor-instagram-collection',0,1,@store,SYSUTCDATETIME(),0)" @{id=$section;store=$store})
    }
    foreach ($product in $catalog) {
        $category = Run 'SELECT Id FROM Categories WHERE StoreId=@store AND Slug=@slug AND IsDeleted=0 AND IsActive=1' @{store=$store;slug=$product.category}
        if (-not $category) { throw "Missing Noor category $($product.category)." }
        $slug = 'noor-home-' + $product.key
        $sku = 'NOOR-IG-' + $product.key
        $existing = Run 'SELECT Id FROM Products WHERE Slug=@slug OR (StoreId=@store AND SKU=@sku)' @{slug=$slug;store=$store;sku=$sku}
        if ($existing) { continue }

        $id = [guid]::NewGuid()
        [void](Run @'
INSERT Products(Id,Name,Slug,SKU,Description,ShortDescription,Price,PriceOnRequest,StockQuantity,TrackInventory,Status,IsFeatured,StoreId,CategoryId,SectionId,ThumbnailUrl,CreatedAt,IsDeleted,VisitCount,WholesalePrice)
VALUES(@id,@name,@slug,@sku,@description,N'السعر والتوفر عند الاستفسار',0,1,0,0,1,0,@store,@category,@section,@image,SYSUTCDATETIME(),0,0,0)
'@ @{id=$id;name=$product.name;slug=$slug;sku=$sku;description=$product.description;store=$store;category=$category;section=$section;image=$product.image})
        [void](Run 'INSERT ProductImages(Id,ProductId,Url,AltText,DisplayOrder,IsPrimary,CreatedAt,IsDeleted) VALUES(NEWID(),@product,@url,@alt,0,1,SYSUTCDATETIME(),0)' @{product=$id;url=$product.image;alt=$product.name})
    }
    $count = Run "SELECT COUNT(*) FROM Products WHERE StoreId=@store AND Slug LIKE N'noor-home-%' AND IsDeleted=0" @{store=$store}
    $tx.Commit()
    "Noor Instagram catalog contains $count products. Existing products were preserved."
} catch {
    $tx.Rollback()
    throw
} finally {
    $db.Dispose()
}
