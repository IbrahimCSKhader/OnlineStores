$ErrorActionPreference='Stop'
# Scope every write to the requested owner/store. Re-runs preserve existing data.
$factory=Get-Content "$PSScriptRoot/../Data/AppDbContextFactory.cs" -Raw
$db=[System.Data.SqlClient.SqlConnection]::new([regex]::Match($factory,'"(Server=[^"]+)"').Groups[1].Value)
$db.Open();$tx=$db.BeginTransaction()
try {
 $c=$db.CreateCommand();$c.Transaction=$tx
 $c.CommandText=@"
SET XACT_ABORT ON;
DECLARE @owner uniqueidentifier, @store uniqueidentifier, @role uniqueidentifier;
IF (SELECT COUNT(*) FROM Users WHERE NormalizedEmail=@email)>1 THROW 50001,'Ambiguous owner',1;
SELECT @owner=Id FROM Users WHERE NormalizedEmail=@email AND IsDeleted=0;
IF @owner IS NULL AND EXISTS(SELECT 1 FROM Users WHERE NormalizedEmail=@email) THROW 50002,'Deleted owner requires review',1;
SELECT @role=Id FROM Roles WHERE Name='StoreOwner';
IF @role IS NULL THROW 50003,'Owner role missing',1;
IF @owner IS NULL
BEGIN
 SET @owner=NEWID();
 INSERT Users(Id,FirstName,LastName,IsActive,CreatedAt,IsDeleted,UserName,NormalizedUserName,Email,NormalizedEmail,EmailConfirmed,SecurityStamp,ConcurrencyStamp,PhoneNumber,PhoneNumberConfirmed,TwoFactorEnabled,LockoutEnabled,AccessFailedCount)
 VALUES(@owner,N'أبو أحمد',N'بيلسان ديزاين – أبو أحمد',1,SYSUTCDATETIME(),0,@address,@email,@address,@email,1,CONVERT(nvarchar(36),NEWID()),CONVERT(nvarchar(36),NEWID()),'0526004456',0,0,1,0);
END;
IF EXISTS(SELECT 1 FROM Stores WHERE Slug='bilsan-design' AND (OwnerId<>@owner OR IsDeleted=1)) THROW 50004,'Store slug already assigned',1;
UPDATE Users SET EmailConfirmed=1,UpdatedAt=SYSUTCDATETIME() WHERE Id=@owner;
IF NOT EXISTS(SELECT 1 FROM UserRoles WHERE UserId=@owner AND RoleId=@role) INSERT UserRoles(UserId,RoleId) VALUES(@owner,@role);
SELECT @store=Id FROM Stores WHERE Slug='bilsan-design' AND OwnerId=@owner AND IsDeleted=0;
IF @store IS NULL
BEGIN
 SET @store=NEWID();
 INSERT Stores(Id,Name,Slug,Description,LogoUrl,CoverImageUrl,BusinessType,IsActive,CreatedAt,IsDeleted,OwnerId,ThemeTemplate,WhatsAppNumber,VisitCount,StoreStory,Language,IsCatalog,RequireCustomerLoginForCheckout,EnableLanguageSwitching,EnableCustomerRegistrationPrompt)
 VALUES(@store,N'بيلسان ديزاين – أبو أحمد','bilsan-design',N'كل ما يلزم بيتك من أدوات منزلية وأواني فاخرة وتحف ومفروشات. منتجات Food Appeal وتوصيل متوفر.',
 '/wwwroot/store-branding/bilsan/logo.jpg','/wwwroot/store-branding/bilsan/cover.png',N'أدوات منزلية وأواني ومفروشات',1,SYSUTCDATETIME(),0,@owner,'Y','972539274443',0,
 N'بيلسان ديزاين – أبو أحمد: كل ما يلزم بيتك من أدوات منزلية وأواني فاخرة، ومنتجات Food Appeal. اكتشفوا تشكيلتنا من التحف والطاولات والخزائن والمفروشات وتجهيزات العرائس. التوصيل متوفر. للاستفسار اتصلوا على 0526004456 أو راسلونا عبر واتساب 0539274443.', 'A',0,0,0,0);
 -- No payment or automatic renewal is implied by provisioning this store.
 INSERT StoreSubscriptions(Id,StoreId,SubscriptionPlanId,StartDate,Status,PaidAmount,Currency,IsAutoRenew,CreatedAt,IsDeleted)
 SELECT NEWID(),@store,Id,SYSUTCDATETIME(),1,0,Currency,0,SYSUTCDATETIME(),0 FROM SubscriptionPlans WHERE Code='FREE';
 INSERT Categories(Id,Name,Slug,Description,DisplayOrder,IsActive,StoreId,CreatedAt,IsDeleted)
 VALUES(NEWID(),N'أواني وأدوات المطبخ','bilsan-kitchen',N'كل ما يلزم مطبخك',0,1,@store,SYSUTCDATETIME(),0),
 (NEWID(),N'أطقم سفرة وضيافة','bilsan-tableware',N'تفاصيل جميلة لضيافتك',1,1,@store,SYSUTCDATETIME(),0),
 (NEWID(),N'تحف وديكور','bilsan-decor',N'لمسات تزيّن بيتك',2,1,@store,SYSUTCDATETIME(),0),
 (NEWID(),N'مفروشات وأغطية','bilsan-bedding',N'راحة وأناقة للبيت',3,1,@store,SYSUTCDATETIME(),0),
 (NEWID(),N'طاولات وخزائن','bilsan-furniture',N'تفاصيل عملية لكل زاوية',4,1,@store,SYSUTCDATETIME(),0),
 (NEWID(),N'تجهيزات العرائس','bilsan-bridal',N'لبيت جديد مليء بالتفاصيل',5,1,@store,SYSUTCDATETIME(),0);
 INSERT StoreContactAccounts(Id,StoreId,Platform,Username,Label,SortOrder,CreatedAt,IsDeleted)
 VALUES(NEWID(),@store,'WhatsApp','972539274443',N'تواصلوا معنا',0,SYSUTCDATETIME(),0),
 (NEWID(),@store,'Instagram','bilsan_design.abuahmad','بيلسان ديزاين – أبو أحمد',1,SYSUTCDATETIME(),0);
END;
SELECT s.Id,s.Slug,s.Name,u.Email,u.EmailConfirmed FROM Stores s JOIN Users u ON u.Id=s.OwnerId WHERE s.Id=@store;
"@
 [void]$c.Parameters.AddWithValue('@email','BILSANDESIGN25@GMAIL.COM')
 [void]$c.Parameters.AddWithValue('@address','bilsandesign25@gmail.com')
 $dt=[System.Data.DataTable]::new();$dt.Load($c.ExecuteReader())
 $tx.Commit();$dt|Select-Object Id,Slug,Name,Email,EmailConfirmed|ConvertTo-Json -Compress
} catch { $tx.Rollback();throw } finally {$db.Dispose()}


