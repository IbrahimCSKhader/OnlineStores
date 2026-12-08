-- Reapply Noor's requested delivery prices without changing other stores or locations.
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @StoreId uniqueidentifier = '2FCE0CFA-9FBD-4818-9C9F-1A366B5A1CC1';

IF NOT EXISTS (
    SELECT 1 FROM Stores
    WHERE Id = @StoreId AND Slug = N'noor-home' AND IsDeleted = 0
)
    THROW 51001, 'Noor store identity mismatch', 1;

DECLARE @Requested TABLE (Name nvarchar(100) PRIMARY KEY, Cost decimal(18, 2));
INSERT INTO @Requested (Name, Cost)
VALUES (N'القدس', 56.00), (N'الداخل', 48.00);

UPDATE location
SET location.Cost = requested.Cost,
    location.IsDeleted = 0
FROM StoreDeliveryLocations AS location
JOIN @Requested AS requested ON LTRIM(RTRIM(location.Name)) = requested.Name
WHERE location.StoreId = @StoreId;

INSERT INTO StoreDeliveryLocations (Id, StoreId, Name, Cost, CreatedAt, IsDeleted)
SELECT NEWID(), @StoreId, requested.Name, requested.Cost, SYSUTCDATETIME(), 0
FROM @Requested AS requested
WHERE NOT EXISTS (
    SELECT 1 FROM StoreDeliveryLocations AS location
    WHERE location.StoreId = @StoreId
      AND LTRIM(RTRIM(location.Name)) = requested.Name
);

COMMIT TRANSACTION;
