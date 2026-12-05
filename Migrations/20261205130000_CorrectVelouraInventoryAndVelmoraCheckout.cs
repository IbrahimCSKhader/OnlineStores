using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using onlineStore.Data;

#nullable disable

namespace onlineStore.Migrations;

[DbContext(typeof(AppDbContext))]
[Migration("20261205130000_CorrectVelouraInventoryAndVelmoraCheckout")]
public class CorrectVelouraInventoryAndVelmoraCheckout : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.Sql("""
            UPDATE [Stores]
            SET [IsCatalog] = 0,
                [DeductInventoryOnOrderCreation] = 0
            WHERE [Slug] = 'velmora-kids' AND [IsDeleted] = 0;

            UPDATE [Stores]
            SET [DeductInventoryOnOrderCreation] = 1
            WHERE [Slug] = 'veloura-luxe' AND [IsDeleted] = 0;

            UPDATE p
            SET [TrackInventory] = 1
            FROM [Products] p
            INNER JOIN [Stores] s ON s.[Id] = p.[StoreId]
            WHERE s.[Slug] = 'velmora-kids'
              AND s.[IsDeleted] = 0
              AND p.[IsDeleted] = 0
              AND p.[Status] = 1
              AND p.[TrackInventory] = 0
              AND EXISTS (
                  SELECT 1 FROM [ProductVariants] v
                  WHERE v.[ProductId] = p.[Id]
                    AND v.[IsDeleted] = 0
                    AND v.[IsActive] = 1
                    AND v.[StockQuantity] > 0);
            """);
    }

    protected override void Down(MigrationBuilder migrationBuilder)
    {
        // Store configuration and inventory edits are live business data.
    }
}
