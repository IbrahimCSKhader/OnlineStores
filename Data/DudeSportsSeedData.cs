using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using onlineStore.Models;
using onlineStore.Models.Enums;
using onlineStore.Models.Identity;

namespace onlineStore.Data;

public static class DudeSportsSeedData
{
    private const string Slug = "dude-sports";
    private const string Email = "s0595703806t@gmail.com";
    private const string Assets = "/wwwroot/store-branding/dude-sports";

    private static readonly (string Slug, string Name, string Description, string Image, string Category)[] Catalog =
    [
        ("cream-hoodie", "هودي رياضي أوف وايت", "هودي بلون أوف وايت مع جيب أمامي وتفاصيل خياطة داكنة، كما يظهر في الصورة.", "cream-hoodie.jpg", "hoodies"),
        ("camo-hoodie", "هودي أسود ورمادي بنقشة مموهة", "هودي بنقشة مموهة بالأسود والرمادي مع جيب أمامي.", "camo-hoodie.jpg", "hoodies"),
        ("valmint-hoodie", "هودي أبيض وأسود", "هودي أبيض بشريط أسود عريض عند الصدر والأكمام.", "valmint-hoodie.jpg", "hoodies"),
        ("black-white-hoodie", "هودي رياضي أسود وأبيض", "هودي أسود بطباعة بيضاء عريضة وجيب أمامي.", "black-white-hoodie.jpg", "hoodies"),
        ("black-jacket", "جاكيت رياضي أسود بسحّاب", "جاكيت خفيف أسود بغطاء رأس وسحّاب كامل وجيوب أمامية.", "black-jacket.jpg", "jackets"),
    ];

    // Run explicitly with DUDE_SPORTS_OWNER_PASSWORD set in the process environment.
    // The password is never committed to source control.
    public static async Task SeedAsync(AppDbContext db, UserManager<AppUser> users, RoleManager<AppRole> roles)
    {
        var password = Environment.GetEnvironmentVariable("DUDE_SPORTS_OWNER_PASSWORD");
        if (string.IsNullOrWhiteSpace(password))
            throw new InvalidOperationException("Set DUDE_SPORTS_OWNER_PASSWORD before creating the Dude Sports owner.");
        var owner = await users.FindByEmailAsync(Email);
        if (owner is null)
        {
            owner = new AppUser
            {
                UserName = Email, Email = Email, EmailConfirmed = true,
                FirstName = "Dude", LastName = "Sports", IsActive = true,
            };
            Ensure(await users.CreateAsync(owner, password));
        }
        else if (!owner.IsActive || owner.IsDeleted || await users.IsInRoleAsync(owner, "SuperAdmin"))
            throw new InvalidOperationException("The Dude Sports email belongs to an incompatible account.");
        else if (!await users.CheckPasswordAsync(owner, password))
            throw new InvalidOperationException("The existing Dude Sports account does not match the supplied password.");

        if (!owner.EmailConfirmed)
        {
            owner.EmailConfirmed = true;
            Ensure(await users.UpdateAsync(owner));
        }

        if (!await roles.RoleExistsAsync("StoreOwner"))
            Ensure(await roles.CreateAsync(new AppRole { Name = "StoreOwner" }));
        if (!await users.IsInRoleAsync(owner, "StoreOwner"))
            Ensure(await users.AddToRoleAsync(owner, "StoreOwner"));

        var store = await db.Stores.IgnoreQueryFilters().SingleOrDefaultAsync(s => s.Slug == Slug);
        if (store is null)
        {
            store = new Store { Slug = Slug, OwnerId = owner.Id };
            db.Stores.Add(store);
        }
        else if (store.OwnerId != owner.Id)
            throw new InvalidOperationException("Dude Sports already belongs to another owner.");

        store.Name = "DUDE SPORTS";
        store.Description = "ملابس رياضية وستريت وير بإطلالة جريئة لكل يوم.";
        store.BusinessType = "ملابس رياضية";
        store.StoreStory = "DUDE SPORTS | قطع رياضية يومية بتفاصيل لافتة. اختر إطلالتك وتواصل معنا لمعرفة السعر والمقاسات المتوفرة.";
        if (string.IsNullOrWhiteSpace(store.LogoUrl) || store.LogoUrl.StartsWith(Assets, StringComparison.OrdinalIgnoreCase))
            store.LogoUrl = $"{Assets}/logo.png";
        if (string.IsNullOrWhiteSpace(store.CoverImageUrl) || store.CoverImageUrl.StartsWith(Assets, StringComparison.OrdinalIgnoreCase))
            store.CoverImageUrl = $"{Assets}/cream-hoodie.jpg";
        store.ThemeTemplate = StoreThemeTemplates.DudeSports;
        store.Language = StoreLanguages.Arabic;
        store.IsCatalog = false;
        store.RequireCustomerLoginForCheckout = false;
        store.WhatsAppNumber = "0594671562";
        store.IsActive = true;
        store.IsDeleted = false;

        var contacts = await db.StoreContactAccounts.Where(x => x.StoreId == store.Id).ToListAsync();
        foreach (var (platform, username, order) in new[]
        {
            (StoreContactPlatforms.Instagram, "dudesport26", 0),
            (StoreContactPlatforms.TikTok, "dudesport2", 1),
            (StoreContactPlatforms.Facebook, "profile.php?id=61584302967241", 2),
        })
        {
            var contact = contacts.FirstOrDefault(x => x.Platform == platform);
            if (contact is null)
                db.StoreContactAccounts.Add(new StoreContactAccount { StoreId = store.Id, Platform = platform, Username = username, SortOrder = order });
            else { contact.Username = username; contact.SortOrder = order; }
        }

        await db.SaveChangesAsync();
        var section = await db.Sections.IgnoreQueryFilters().SingleOrDefaultAsync(x => x.StoreId == store.Id && x.Slug == $"{Slug}-apparel");
        if (section is null)
        {
            section = new Section { StoreId = store.Id, Slug = $"{Slug}-apparel", Name = "الملابس الرياضية" };
            db.Sections.Add(section);
        }
        section.IsDeleted = false;
        section.IsActive = true;

        var categories = new Dictionary<string, Category>();
        foreach (var (key, name, image, order) in new[]
        {
            ("hoodies", "هوديز", "cream-hoodie.jpg", 0),
            ("jackets", "جاكيتات", "black-jacket.jpg", 1),
        })
        {
            var category = await db.Categories.IgnoreQueryFilters().SingleOrDefaultAsync(x => x.StoreId == store.Id && x.Slug == $"{Slug}-{key}");
            if (category is null)
            {
                category = new Category { StoreId = store.Id, Slug = $"{Slug}-{key}" };
                db.Categories.Add(category);
            }
            category.Name = name;
            if (string.IsNullOrWhiteSpace(category.ImageUrl) || category.ImageUrl.StartsWith(Assets, StringComparison.OrdinalIgnoreCase))
                category.ImageUrl = $"{Assets}/{image}";
            category.DisplayOrder = order;
            category.IsDeleted = false;
            category.IsActive = true;
            categories[key] = category;
        }

        await db.SaveChangesAsync();
        foreach (var item in Catalog)
        {
            var product = await db.Products.IgnoreQueryFilters().Include(x => x.Images).Include(x => x.Variants)
                .SingleOrDefaultAsync(x => x.StoreId == store.Id && x.Slug == $"{Slug}-{item.Slug}");
            if (product is null)
            {
                product = new Product { StoreId = store.Id, Slug = $"{Slug}-{item.Slug}" };
                db.Products.Add(product);
            }
            var image = $"{Assets}/{item.Image}";
            product.Name = item.Name;
            product.Description = item.Description;
            product.ShortDescription = item.Description;
            if (string.IsNullOrWhiteSpace(product.ThumbnailUrl) || product.ThumbnailUrl.StartsWith(Assets, StringComparison.OrdinalIgnoreCase))
                product.ThumbnailUrl = image;
            product.CategoryId = categories[item.Category].Id;
            product.SectionId = section.Id;
            product.Status = ProductStatus.Active;
            product.IsFeatured = true;
            product.IsDeleted = false;
            product.Price = 0m;
            product.PriceOnRequest = true;
            product.TrackInventory = false;
            if (product.Images.Any(x => x.Url.StartsWith("/uploads/", StringComparison.OrdinalIgnoreCase)))
                db.ProductImages.RemoveRange(product.Images.Where(x => x.Url.StartsWith(Assets, StringComparison.OrdinalIgnoreCase)));
            else if (!product.Images.Any())
                product.Images.Add(new ProductImage { Url = image, AltText = item.Name, IsPrimary = true });
            if (!product.Variants.Any())
                product.Variants.Add(new ProductVariant { Name = "القطعة", IsDefault = true });
        }
        await db.SaveChangesAsync();
    }

    private static void Ensure(IdentityResult result)
    {
        if (!result.Succeeded)
            throw new InvalidOperationException(string.Join(", ", result.Errors.Select(x => x.Description)));
    }
}
