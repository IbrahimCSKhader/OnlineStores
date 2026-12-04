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
 VALUES(@owner,N'عفاف',N'VELOURA Luxe',1,SYSUTCDATETIME(),0,@address,@email,@address,@email,1,CONVERT(nvarchar(36),NEWID()),CONVERT(nvarchar(36),NEWID()),'0525236633',0,0,1,0);
END;
IF EXISTS(SELECT 1 FROM Stores WHERE Slug='veloura-luxe' AND (OwnerId<>@owner OR IsDeleted=1)) THROW 50004,'Store slug already assigned',1;
UPDATE Users SET EmailConfirmed=1,UpdatedAt=SYSUTCDATETIME() WHERE Id=@owner;
IF NOT EXISTS(SELECT 1 FROM UserRoles WHERE UserId=@owner AND RoleId=@role) INSERT UserRoles(UserId,RoleId) VALUES(@owner,@role);
SELECT @store=Id FROM Stores WHERE Slug='veloura-luxe' AND OwnerId=@owner AND IsDeleted=0;
IF @store IS NULL
BEGIN
 SET @store=NEWID();
 INSERT Stores(Id,Name,Slug,Description,LogoUrl,CoverImageUrl,BusinessType,IsActive,CreatedAt,IsDeleted,OwnerId,ThemeTemplate,WhatsAppNumber,VisitCount,StoreStory,Language,IsCatalog,RequireCustomerLoginForCheckout,EnableLanguageSwitching,EnableCustomerRegistrationPrompt)
 VALUES(@store,N'VELOURA Luxe','veloura-luxe',N'أزياء بجودة عالية وتفاصيل أنيقة تُشبهكِ. اكتشفي ڤيلورا لوكس، ونسّقي إطلالتكِ بطريقتكِ.',
 '/wwwroot/store-branding/veloura/logo.png','/wwwroot/store-branding/veloura/cover.png',N'أزياء وملابس',1,SYSUTCDATETIME(),0,@owner,'Y','972525236633',0,
 N'في VELOURA Luxe، نؤمن أن الأناقة تبدأ من التفاصيل. نختار الملابس بعناية لنقدّم لكِ جودة عالية وأسلوباً يعبّر عنكِ. للاستفسار عن القطع والمقاسات، يسعدنا مساعدتكِ عبر واتساب: 0525236633.', 'A',0,0,0,0);
 -- No payment or automatic renewal is implied by provisioning this store.
 INSERT StoreSubscriptions(Id,StoreId,SubscriptionPlanId,StartDate,Status,PaidAmount,Currency,IsAutoRenew,CreatedAt,IsDeleted)
 SELECT NEWID(),@store,Id,SYSUTCDATETIME(),1,0,Currency,0,SYSUTCDATETIME(),0 FROM SubscriptionPlans WHERE Code='FREE';
 INSERT Categories(Id,Name,Slug,Description,DisplayOrder,IsActive,StoreId,CreatedAt,IsDeleted)
 VALUES(NEWID(),N'فساتين','veloura-dresses',N'إطلالة تعبّر عنكِ',0,1,@store,SYSUTCDATETIME(),0),
 (NEWID(),N'أطقم','veloura-sets',N'أناقة متناسقة بكل سهولة',1,1,@store,SYSUTCDATETIME(),0),
 (NEWID(),N'قطع يومية','veloura-everyday',N'تفاصيل جميلة لكل يوم',2,1,@store,SYSUTCDATETIME(),0),
 (NEWID(),N'جاكيتات ومعاطف','veloura-outerwear',N'اللمسة الأخيرة لإطلالتكِ',3,1,@store,SYSUTCDATETIME(),0);
 INSERT StoreContactAccounts(Id,StoreId,Platform,Username,Label,SortOrder,CreatedAt,IsDeleted)
 VALUES(NEWID(),@store,'WhatsApp','972525236633',N'تواصلي معنا',0,SYSUTCDATETIME(),0),
 (NEWID(),@store,'Instagram','velouraluxe89','VELOURA Luxe',1,SYSUTCDATETIME(),0);
END;
UPDATE Stores SET LogoUrl='/wwwroot/store-branding/veloura/logo.png',CoverImageUrl='/wwwroot/store-branding/veloura/cover.png' WHERE Id=@store AND LogoUrl='/store-branding/veloura/logo.png';
SELECT s.Id,s.Slug,s.Name,u.Email,u.EmailConfirmed FROM Stores s JOIN Users u ON u.Id=s.OwnerId WHERE s.Id=@store;
"@
 [void]$c.Parameters.AddWithValue('@email','AFAF.89@HOTMAIL.COM')
 [void]$c.Parameters.AddWithValue('@address','afaf.89@hotmail.com')
 $dt=[System.Data.DataTable]::new();$dt.Load($c.ExecuteReader())
 $tx.Commit();$dt|Select-Object Id,Slug,Name,Email,EmailConfirmed|ConvertTo-Json -Compress
} catch { $tx.Rollback();throw } finally {$db.Dispose()}

