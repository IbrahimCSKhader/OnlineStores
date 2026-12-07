$ErrorActionPreference = 'Stop'
# Creates only Noor's new store. The existing bilsan-design store is never touched.
$factory = Get-Content "$PSScriptRoot/../Data/AppDbContextFactory.cs" -Raw
$connection = [regex]::Match($factory, '"(Server=[^"]+)"').Groups[1].Value
if (-not $connection) { throw 'Database connection was not found.' }
$db = [System.Data.SqlClient.SqlConnection]::new($connection)
$db.Open()
$tx = $db.BeginTransaction()
try {
    $command = $db.CreateCommand()
    $command.Transaction = $tx
    $command.CommandText = @"
SET XACT_ABORT ON;
DECLARE @owner uniqueidentifier, @store uniqueidentifier, @role uniqueidentifier;
IF (SELECT COUNT(*) FROM Users WHERE NormalizedEmail='NOOR@GMAIL.COM') > 1 THROW 51001, 'Ambiguous Noor account', 1;
SELECT @owner=Id FROM Users WHERE NormalizedEmail='NOOR@GMAIL.COM' AND IsDeleted=0;
IF @owner IS NOT NULL AND EXISTS (SELECT 1 FROM Stores WHERE OwnerId=@owner AND Slug<>'noor-home' AND IsDeleted=0)
    THROW 51002, 'Noor email belongs to another store', 1;
IF @owner IS NULL AND EXISTS (SELECT 1 FROM Users WHERE NormalizedEmail='NOOR@GMAIL.COM')
    THROW 51003, 'Deleted Noor account requires review', 1;
IF EXISTS (SELECT 1 FROM Stores WHERE Slug='noor-home' AND (IsDeleted=1 OR OwnerId<>@owner))
    THROW 51004, 'Store slug is already assigned', 1;
SELECT @role=Id FROM Roles WHERE Name='StoreOwner';
IF @role IS NULL THROW 51005, 'StoreOwner role missing', 1;
IF @owner IS NULL
BEGIN
    SET @owner=NEWID();
    INSERT Users(Id,FirstName,LastName,IsActive,CreatedAt,IsDeleted,UserName,NormalizedUserName,Email,NormalizedEmail,EmailConfirmed,SecurityStamp,ConcurrencyStamp,PhoneNumber,PhoneNumberConfirmed,TwoFactorEnabled,LockoutEnabled,AccessFailedCount)
    VALUES(@owner,N'نور',N'غضبان',1,SYSUTCDATETIME(),0,'noor@gmail.com','NOOR@GMAIL.COM','noor@gmail.com','NOOR@GMAIL.COM',1,CONVERT(nvarchar(36),NEWID()),CONVERT(nvarchar(36),NEWID()),'+972524177609',0,0,1,0);
END;
IF NOT EXISTS (SELECT 1 FROM UserRoles WHERE UserId=@owner AND RoleId=@role)
    INSERT UserRoles(UserId,RoleId) VALUES(@owner,@role);
SELECT @store=Id FROM Stores WHERE Slug='noor-home' AND OwnerId=@owner AND IsDeleted=0;
IF @store IS NULL
BEGIN
    SET @store=NEWID();
    INSERT Stores(Id,Name,Slug,Description,LogoUrl,CoverImageUrl,BusinessType,IsActive,CreatedAt,IsDeleted,OwnerId,ThemeTemplate,WhatsAppNumber,VisitCount,StoreStory,Language,IsCatalog,RequireCustomerLoginForCheckout,EnableLanguageSwitching,EnableCustomerRegistrationPrompt)
    VALUES(@store,N'نور للأدوات المنزلية','noor-home',N'أدوات منزلية بتفاصيل أنيقة لبيت أجمل. للاستفسار والتواصل: +972 52-417-7609.',
    '/store-branding/noor/logo.jpg','/store-branding/noor/cover.png',N'أدوات منزلية',1,SYSUTCDATETIME(),0,@owner,'P','972524177609',0,
    N'نور للأدوات المنزلية: مختارات تضيف جمالاً وراحة لكل زاوية في البيت. تواصلوا معنا عبر واتساب أو إنستغرام للاستفسار عن المنتجات والتوفر.', 'A',0,0,0,0);
    INSERT StoreSubscriptions(Id,StoreId,SubscriptionPlanId,StartDate,Status,PaidAmount,Currency,IsAutoRenew,CreatedAt,IsDeleted)
    SELECT NEWID(),@store,Id,SYSUTCDATETIME(),1,0,Currency,0,SYSUTCDATETIME(),0 FROM SubscriptionPlans WHERE Code='FREE';
    INSERT Categories(Id,Name,Slug,Description,DisplayOrder,IsActive,StoreId,CreatedAt,IsDeleted)
    VALUES (NEWID(),N'المطبخ','noor-kitchen',N'أدوات وأفكار للمطبخ',0,1,@store,SYSUTCDATETIME(),0),
           (NEWID(),N'الضيافة والتقديم','noor-serving',N'تفاصيل أنيقة للضيافة',1,1,@store,SYSUTCDATETIME(),0),
           (NEWID(),N'ديكور المنزل','noor-decor',N'لمسات جميلة لكل زاوية',2,1,@store,SYSUTCDATETIME(),0);
    INSERT StoreContactAccounts(Id,StoreId,Platform,Username,Label,SortOrder,CreatedAt,IsDeleted)
    VALUES (NEWID(),@store,'WhatsApp','972524177609',N'تواصلوا معنا',0,SYSUTCDATETIME(),0),
           (NEWID(),@store,'Instagram','noorgadbn',N'إنستغرام نور',1,SYSUTCDATETIME(),0);
END;
IF NOT EXISTS (SELECT 1 FROM StoreAppearance WHERE StoreId=@store)
    INSERT StoreAppearance(StoreId,OverridesJson)
    VALUES(@store,N'{"Light":{"primary":"#B85078","secondary":"#D99EB2","background":"#FFF8FA","surface":"#FFFFFF","textPrimary":"#49303B","textSecondary":"#775D68","headerBackground":"#FFFFFF","headerText":"#49303B","buttonBackground":"#B85078","buttonText":"#FFFFFF","productCardBackground":"#FFFFFF","priceColor":"#B85078"},"Dark":{}}');
SELECT s.Id,s.Slug,s.Name,s.IsActive,s.ThemeTemplate,u.Email,u.EmailConfirmed
FROM Stores s JOIN Users u ON u.Id=s.OwnerId WHERE s.Id=@store;
"@
    $result = [System.Data.DataTable]::new()
    $result.Load($command.ExecuteReader())
    $tx.Commit()
    $result.Rows | ForEach-Object {
        [pscustomobject]@{ Id=$_.Id; Slug=$_.Slug; Name=$_.Name; IsActive=$_.IsActive; ThemeTemplate=$_.ThemeTemplate; Email=$_.Email; EmailConfirmed=$_.EmailConfirmed }
    } | ConvertTo-Json -Compress
} catch {
    $tx.Rollback()
    throw
} finally {
    $db.Dispose()
}
