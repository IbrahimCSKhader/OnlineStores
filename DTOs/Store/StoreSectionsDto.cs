using System.ComponentModel.DataAnnotations;
namespace onlineStore.DTOs.Store;
public class StoreSectionsDto
{
    public bool ShowLocations { get; set; }
    public List<StoreBranchDto> Locations { get; set; } = new();
    public bool ShowCover { get; set; } = true;
    public bool ShowFeaturedProducts { get; set; } = true;
    public List<string> CarouselImages { get; set; } = new();
    public bool CarouselConfigured { get; set; }
    public DeliveryDiscountDto DeliveryDiscount { get; set; } = new();
    public StorePoliciesDto Policies { get; set; } = new();
    public bool PremiumEnabled { get; set; } = true;
    public Guid? PremiumOfferId { get; set; }
    public Dictionary<string, string> OffersHeading { get; set; } = new();
    public Dictionary<Guid, OfferPresentationDto> Offers { get; set; } = new();
}
public class DeliveryDiscountDto
{
    public bool Enabled { get; set; }
    public decimal MinimumOrder { get; set; }
    public decimal Percentage { get; set; }
}
public class StorePoliciesDto
{
    public bool Enabled { get; set; }
    public Dictionary<string, string> Introduction { get; set; } = new();
    public List<StorePolicyItemDto> Items { get; set; } = new();
}
public class StorePolicyItemDto
{
    public string Icon { get; set; } = "info";
    public Dictionary<string, string> Title { get; set; } = new();
    public Dictionary<string, string> Description { get; set; } = new();
    public string? Image { get; set; }
}
public class OfferPresentationDto
{
    public List<string> Images { get; set; } = new();
    public Dictionary<string, string> Title { get; set; } = new();
    public Dictionary<string, string> Badge { get; set; } = new();
    public string? TitleColor { get; set; }
}

public class StoreBranchDto
{
    public string Name { get; set; } = "";
    public string? MapUrl { get; set; }
    public string Address { get; set; } = "";
    public string Phone { get; set; } = "";
    public string WhatsApp { get; set; } = "";
}
