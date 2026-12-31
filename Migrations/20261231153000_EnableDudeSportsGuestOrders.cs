using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using onlineStore.Data;

#nullable disable
namespace onlineStore.Migrations;

[DbContext(typeof(AppDbContext))]
[Migration("20261231153000_EnableDudeSportsGuestOrders")]
public class EnableDudeSportsGuestOrders : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.Sql("""
            UPDATE [Stores]
            SET [IsCatalog] = 0,
                [RequireCustomerLoginForCheckout] = 0,
                [WhatsAppNumber] = '0594671562'
            WHERE [Slug] = 'dude-sports' AND [IsDeleted] = 0;
            """);
    }

    protected override void Down(MigrationBuilder migrationBuilder)
    {
        // Keep live store settings and orders intact if migrations are rolled back.
    }
}
