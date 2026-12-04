$ErrorActionPreference='Stop'
$catalog=Get-Content "$PSScriptRoot/bilsan-catalog.json" -Raw|ConvertFrom-Json
$factory=Get-Content "$PSScriptRoot/../Data/AppDbContextFactory.cs" -Raw
$db=[System.Data.SqlClient.SqlConnection]::new([regex]::Match($factory,'"(Server=[^"]+)"').Groups[1].Value)
$db.Open();$tx=$db.BeginTransaction()
function Run($sql,$values=@{}) {
 $c=$db.CreateCommand();$c.Transaction=$tx;$c.CommandText=$sql
 foreach($v in $values.GetEnumerator()){[void]$c.Parameters.AddWithValue('@'+$v.Key,$v.Value)}
 return $c.ExecuteScalar()
}
try {
 $store=Run "SELECT s.Id FROM Stores s JOIN Users u ON s.OwnerId=u.Id WHERE s.Slug='bilsan-design' AND u.NormalizedEmail='BILSANDESIGN25@GMAIL.COM' AND s.IsDeleted=0"
 if(!$store){throw 'Expected Bilsan owner/store not found'}
 $section=Run "SELECT Id FROM Sections WHERE StoreId=@store AND Slug='bilsan-first-collection' AND IsDeleted=0" @{store=$store}
 if(!$section){$section=[guid]::NewGuid();[void](Run "INSERT Sections(Id,Name,Slug,DisplayOrder,IsActive,StoreId,CreatedAt,IsDeleted) VALUES(@id,N'مختارات بيلسان','bilsan-first-collection',0,1,@store,SYSUTCDATETIME(),0)" @{id=$section;store=$store})}
 foreach($p in $catalog){
  $category=Run 'SELECT Id FROM Categories WHERE StoreId=@store AND Slug=@slug AND IsDeleted=0' @{store=$store;slug=$p.category}
  if(!$category){throw "Missing category $($p.category)"}
  $slug='bilsan-'+$p.key
  $id=Run 'SELECT Id FROM Products WHERE StoreId=@store AND Slug=@slug AND IsDeleted=0' @{store=$store;slug=$slug}
  if($id){continue}
  $id=[guid]::NewGuid()
  [void](Run @"
INSERT Products(Id,Name,Slug,SKU,Description,ShortDescription,Price,PriceOnRequest,StockQuantity,TrackInventory,Status,IsFeatured,StoreId,CategoryId,SectionId,ThumbnailUrl,CreatedAt,IsDeleted,VisitCount,WholesalePrice)
VALUES(@id,@name,@slug,@sku,@description,N'من تشكيلة بيلسان — السعر والتوفر عند الاستفسار',0,1,0,0,1,0,@store,@category,@section,@image,SYSUTCDATETIME(),0,0,0)
"@ @{id=$id;name=$p.name;slug=$slug;sku=('BILSAN-'+$p.key).ToUpperInvariant();description=$p.description;store=$store;category=$category;section=$section;image=$p.images[0]})
  for($i=0;$i -lt $p.images.Count;$i++){
   [void](Run 'INSERT ProductImages(Id,ProductId,Url,AltText,DisplayOrder,IsPrimary,CreatedAt,IsDeleted) VALUES(NEWID(),@product,@url,@alt,@sort,@primary,SYSUTCDATETIME(),0)' @{product=$id;url=$p.images[$i];alt=$p.name;sort=$i;primary=($i -eq 0)})
  }
 }
 $count=Run 'SELECT COUNT(*) FROM Products WHERE StoreId=@store AND IsDeleted=0' @{store=$store}
 $tx.Commit();"Bilsan catalog contains $count products. Existing products were preserved."
} catch {$tx.Rollback();throw}finally{$db.Dispose()}

