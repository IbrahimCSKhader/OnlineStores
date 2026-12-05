using onlineStore.DTOs.Store;
using onlineStore.Utilities;

namespace onlineStore.Tests;

public class DeliveryDiscountPolicyTests
{
    [Fact]
    public void AppliesOnlyAtConfiguredThreshold()
    {
        var rule = new DeliveryDiscountDto { Enabled = true, MinimumOrder = 600m, Percentage = 60m };
        Assert.Equal(20m, DeliveryDiscountPolicy.Apply(50m, 600m, rule));
        Assert.Equal(50m, DeliveryDiscountPolicy.Apply(50m, 599.99m, rule));
        rule.Enabled = false;
        Assert.Equal(50m, DeliveryDiscountPolicy.Apply(50m, 600m, rule));
    }

    [Fact]
    public void FullDiscountAndRoundingAreSupported()
    {
        Assert.Equal(0m, DeliveryDiscountPolicy.Apply(12.35m, 600m, new() { Enabled = true, MinimumOrder = 600m, Percentage = 100m }));
        Assert.Equal(1.67m, DeliveryDiscountPolicy.Apply(3.33m, 600m, new() { Enabled = true, MinimumOrder = 600m, Percentage = 50m }));
    }
}
