using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using onlineStore.Data;

#nullable disable
namespace onlineStore.Migrations;

[DbContext(typeof(AppDbContext))]
[Migration("20261231234000_AddMawjaSweetsTheme")]
public partial class AddMawjaSweetsTheme : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropCheckConstraint("CK_Stores_ThemeTemplate", "Stores");
        migrationBuilder.AddCheckConstraint("CK_Stores_ThemeTemplate", "Stores",
            "[ThemeTemplate] IN ('D', 'L', 'F', 'P', 'B', 'U', 'N', 'V', 'Y', 'E', 'R', 'T', 'O', 'C', 'K', 'A', 'S', 'M')");
    }

    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.Sql("UPDATE [Stores] SET [ThemeTemplate] = 'D' WHERE [ThemeTemplate] = 'M';");
        migrationBuilder.DropCheckConstraint("CK_Stores_ThemeTemplate", "Stores");
        migrationBuilder.AddCheckConstraint("CK_Stores_ThemeTemplate", "Stores",
            "[ThemeTemplate] IN ('D', 'L', 'F', 'P', 'B', 'U', 'N', 'V', 'Y', 'E', 'R', 'T', 'O', 'C', 'K', 'A', 'S')");
    }
}
