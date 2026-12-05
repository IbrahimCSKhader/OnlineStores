using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace onlineStore.Migrations;

public partial class ConfigureStoreInventoryDeduction : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<bool>(
            name: "InventoryReserved",
            table: "Orders",
            type: "bit",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "DeductInventoryOnOrderCreation",
            table: "Stores",
            type: "bit",
            nullable: false,
            defaultValue: false);

        migrationBuilder.Sql("UPDATE [Orders] SET [InventoryReserved] = 1 WHERE [Status] NOT IN (0, 5);");
        migrationBuilder.Sql("UPDATE [Stores] SET [DeductInventoryOnOrderCreation] = 1 WHERE [Slug] = 'velmora-kids' AND [IsDeleted] = 0;");
    }

    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropColumn(name: "InventoryReserved", table: "Orders");
        migrationBuilder.DropColumn(name: "DeductInventoryOnOrderCreation", table: "Stores");
    }
}
