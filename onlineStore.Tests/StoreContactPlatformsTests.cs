using onlineStore.Models;

namespace onlineStore.Tests;

public class StoreContactPlatformsTests
{
    [Fact]
    public void FacebookProfileLink_KeepsProfileId()
    {
        const string input = "https://www.facebook.com/profile.php?id=61584302967241&mibextid=wwXIfr";
        Assert.Equal("profile.php?id=61584302967241", StoreContactPlatforms.NormalizeUsername("Facebook", input));
        Assert.Equal("https://www.facebook.com/profile.php?id=61584302967241",
            StoreContactPlatforms.BuildUrl("Facebook", input));
    }
}
