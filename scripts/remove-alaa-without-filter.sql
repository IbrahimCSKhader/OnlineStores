-- Remove the withdrawn Alaa Rob item and every storefront reference to it.
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @store uniqueidentifier = '0d77c4bc-cfd6-45ad-9088-e8cf3e4213cf';
DECLARE @product uniqueidentifier = '8af6254f-eac5-431b-bdc8-95c77ebf69ee';

IF NOT EXISTS (SELECT 1 FROM Stores WHERE Id = @store AND Slug = 'alaa-rob')
    THROW 50001, 'Alaa Rob store was not found.', 1;
IF EXISTS (SELECT 1 FROM Products WHERE Id = @product AND (StoreId <> @store OR Slug <> 'alaa-rob-without-filter'))
    THROW 50002, 'Product identity does not match Alaa Rob.', 1;
IF EXISTS (SELECT 1 FROM OrderItems WHERE ProductId = @product)
    THROW 50003, 'Product has order history and cannot be hard deleted.', 1;

DELETE FROM CartItems WHERE ProductId = @product;
DELETE FROM OfferItems WHERE ProductId = @product;
DELETE FROM Reviews WHERE ProductId = @product;
DELETE FROM StoreFavorites WHERE ProductId = @product;
DELETE FROM ProductVariantAttributeValues WHERE VariantId IN (SELECT Id FROM ProductVariants WHERE ProductId = @product);
DELETE FROM ProductAttributeValues WHERE ProductId = @product;
DELETE FROM ProductImages WHERE ProductId = @product;
DELETE FROM ProductVariants WHERE ProductId = @product;
DELETE FROM StoreTranslations WHERE StoreId = @store AND EntityId = @product;
DELETE FROM Products WHERE Id = @product AND StoreId = @store;

UPDATE Stores
SET Description = N'كتب ونصوص من تأليف الاء روب، تحمل حكايات ومشاعر قريبة من القلب.',
    StoreStory = N'مرحبًا بك في مكتبتي 📚 هنا ستجد كتبًا ونصوصًا من تأليفي الشخصي، تحمل أفكاري وبصمتي. تصفّح الإصدارات واختر الحكاية الأقرب إلى قلبك.'
WHERE Id = @store AND Slug = 'alaa-rob';

COMMIT TRANSACTION;
