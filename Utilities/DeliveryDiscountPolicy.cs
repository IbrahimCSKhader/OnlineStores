using onlineStore.DTOs.Store;

namespace onlineStore.Utilities;

public static class DeliveryDiscountPolicy
{
    public static decimal Apply(decimal deliveryCost, decimal eligibleOrderTotal, DeliveryDiscountDto? rule)
    {
        if (rule?.Enabled != true || eligibleOrderTotal < rule.MinimumOrder) return deliveryCost;
        return Math.Round(deliveryCost * (1m - rule.Percentage / 100m), 2, MidpointRounding.AwayFromZero);
    }
}
