using onlineStore.Models;

namespace onlineStore.Tests;

public class StoreThemeTemplatesTests
{
    public static TheoryData<string> SupportedTemplates => new()
    {
        StoreThemeTemplates.Default,
        StoreThemeTemplates.L,
        StoreThemeTemplates.F,
        StoreThemeTemplates.P,
        StoreThemeTemplates.B,
        StoreThemeTemplates.Blue,
        StoreThemeTemplates.Brown,
        StoreThemeTemplates.Purple,
        StoreThemeTemplates.Gold,
        StoreThemeTemplates.DeepGreen,
        StoreThemeTemplates.Red,
        StoreThemeTemplates.ElectroPulse,
        StoreThemeTemplates.AppNavbar,
        StoreThemeTemplates.CategoryGrid,
        StoreThemeTemplates.Library,
        StoreThemeTemplates.Alaa,
        StoreThemeTemplates.DudeSports,
        StoreThemeTemplates.MawjaSweets,
    };

    [Theory]
    [MemberData(nameof(SupportedTemplates))]
    public void NormalizeForResponse_PreservesSupportedTemplate(string template)
    {
        Assert.Equal(template, StoreThemeTemplates.NormalizeForResponse(template));
    }

    [Fact]
    public void ElectroPulse_CanBeSavedThroughStoreValidation()
    {
        Assert.True(StoreThemeTemplates.IsValid(" t "));
        Assert.Equal(StoreThemeTemplates.ElectroPulse, StoreThemeTemplates.NormalizeOrThrow(" t "));
    }

    [Fact]
    public void DudeSports_CanBeSavedThroughStoreValidation()
    {
        Assert.Equal(StoreThemeTemplates.DudeSports, StoreThemeTemplates.NormalizeOrThrow(" s "));
    }

    [Fact]
    public void MawjaSweets_CanBeSavedThroughStoreValidation()
    {
        Assert.Equal(StoreThemeTemplates.MawjaSweets, StoreThemeTemplates.NormalizeOrThrow(" m "));
    }

    [Fact]
    public void CategoryGrid_CanBeSavedThroughStoreValidation()
    {
        Assert.Equal(StoreThemeTemplates.CategoryGrid, StoreThemeTemplates.NormalizeOrThrow(" c "));
    }

    [Fact]
    public void AppNavbar_CanBeSavedThroughStoreValidation()
    {
        Assert.Equal(StoreThemeTemplates.AppNavbar, StoreThemeTemplates.NormalizeOrThrow(" o "));
    }

    [Fact]
    public void NormalizeForResponse_NormalizesPersistedValue()
    {
        Assert.Equal(StoreThemeTemplates.Red, StoreThemeTemplates.NormalizeForResponse(" r "));
    }

    [Fact]
    public void NormalizeForResponse_UsesDefaultForMissingValue()
    {
        Assert.Equal(StoreThemeTemplates.Default, StoreThemeTemplates.NormalizeForResponse(null));
        Assert.Equal(StoreThemeTemplates.Default, StoreThemeTemplates.NormalizeForResponse("  "));
    }
}
