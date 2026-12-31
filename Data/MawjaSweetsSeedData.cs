using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using onlineStore.Models;
using onlineStore.Models.Enums;
using onlineStore.Models.Identity;
using onlineStore.Models.Subscriptions;
using onlineStore.Models.Subscriptions.Enums;
using onlineStore.Services.Email;

namespace onlineStore.Data;

public static class MawjaSweetsSeedData
{
    private const string Email = "gwadg53@gmail.com";
    private const string Slug = "mawja-sweets";
    private const string Assets = "/store-branding/mawja-sweets";
    private static readonly (string Code, string Name, string Category, string Description, bool Featured)[] Catalog =
    [
        ("0076", "حلوى شوكولاتة حمراء", "candy", "قطع حلوى حمراء مغطاة بالشوكولاتة، كما تظهر في الصورة.", true),
        ("0083", "برينجلز الأصلي 149 غ", "chips", "رقائق بطاطا برينجلز بالنكهة الأصلية، عبوة 149 غ.", true),
        ("0084", "برينجلز كريمة حامضة وبصل", "chips", "رقائق بطاطا برينجلز بنكهة الكريمة الحامضة والبصل.", false),
        ("0085", "برينجلز باربكيو", "chips", "رقائق بطاطا برينجلز بنكهة الباربكيو.", false),
        ("0091", "باونتي 24 قطعة", "chocolate", "علبة باونتي بجوز الهند والشوكولاتة، 24 قطعة.", true),
        ("0093", "تورتا رولز ميكس بالبندق", "cakes", "رولز ميكس بالشوكولاتة والبندق.", false),
        ("0095", "تورتا رولز ميكس", "cakes", "رولز ميكس بالشوكولاتة.", false),
        ("0096", "حلوى شوكولاتة صفراء", "candy", "قطع حلوى صفراء مغطاة بالشوكولاتة، كما تظهر في الصورة.", false),
        ("0099", "بريك سوبا ويفر كراميل", "wafers", "ويفر بريك سوبا بالشوكولاتة والكراميل.", false),
        ("0101", "توداي إنفينيتي بالبندق", "cakes", "كيك مغطى بالشوكولاتة ومحشو بكريمة البندق، 12 قطعة.", false),
        ("0103", "ميراي دونات كيك بالشوكولاتة", "cakes", "دونات كيك بالشوكولاتة مع المارشميلو، عبوة 6 قطع.", false),
        ("0104", "توفي في بالبندق 125 غ", "chocolate", "حلوى البندق بالكراميل والنوجا والشوكولاتة، 125 غ.", false),
        ("0106", "علكة فقاعات ملونة", "gum", "علكة فقاعات بألوان متعددة في عبوة شفافة.", true),
        ("0108", "علكة بست واي بالفواكه", "gum", "علكة فقاعات بنكهات الفواكه، عبوة 100 قطعة.", false),
        ("0110", "ماجيستو ويفر بالشوكولاتة", "wafers", "ويفر بالكريمة والشوكولاتة، 24 × 23 غ.", false),
    ];

    public static async Task SeedAsync(AppDbContext db, UserManager<AppUser> users,
        RoleManager<AppRole> roles, IEmailService emailService)
    {
        var password = Environment.GetEnvironmentVariable("MAWJA_SWEETS_OWNER_PASSWORD");
        if (string.IsNullOrWhiteSpace(password))
            throw new InvalidOperationException("Set MAWJA_SWEETS_OWNER_PASSWORD before seeding Mawja Sweets.");

        var owner = await users.FindByEmailAsync(Email);
        var created = owner is null;
        if (owner is null)
        {
            owner = new AppUser { UserName = Email, Email = Email, FirstName = "محمد", LastName = "عكر",
                EmailConfirmed = true, IsActive = true };
            Ensure(await users.CreateAsync(owner, password));
        }
        else if (!owner.IsActive || owner.IsDeleted || await users.IsInRoleAsync(owner, "SuperAdmin")
                 || !await users.CheckPasswordAsync(owner, password))
            throw new InvalidOperationException("The email belongs to an incompatible account or its password differs.");

        if (!owner.EmailConfirmed)
        {
            owner.EmailConfirmed = true;
            Ensure(await users.UpdateAsync(owner));
        }
        if (!await roles.RoleExistsAsync("StoreOwner"))
            Ensure(await roles.CreateAsync(new AppRole { Name = "StoreOwner" }));
        if (!await users.IsInRoleAsync(owner, "StoreOwner"))
            Ensure(await users.AddToRoleAsync(owner, "StoreOwner"));

        var store = await db.Stores.IgnoreQueryFilters().SingleOrDefaultAsync(x => x.Slug == Slug);
        if (store is null)
        {
            store = new Store { Slug = Slug, OwnerId = owner.Id };
            db.Stores.Add(store);
        }
        else if (store.OwnerId != owner.Id)
            throw new InvalidOperationException("The Mawja Sweets slug belongs to another owner.");

        store.Name = "موجة";
        store.Description = "حلويات، شوكولاتة وسناكات بألوان ونكهات تخلي كل لحظة أحلى.";
        store.BusinessType = "حلويات وسناكات";
        store.StoreStory = "في موجة نختار لك تشكيلة من الحلويات والشوكولاتة والسناكات. تواصل معنا على واتساب لمعرفة الأسعار والتوفر.";
        store.LogoUrl = $"{Assets}/logo.png";
        store.CoverImageUrl = $"{Assets}/cover.png";
        store.WhatsAppNumber = "0522735377";
        store.ThemeTemplate = StoreThemeTemplates.MawjaSweets;
        store.Language = StoreLanguages.Arabic;
        store.IsCatalog = false;
        store.RequireCustomerLoginForCheckout = false;
        store.IsActive = true;
        store.IsDeleted = false;
        await db.SaveChangesAsync();

        if (!await db.StoreSubscriptions.AnyAsync(x => x.StoreId == store.Id && x.Status == SubscriptionStatus.Active))
        {
            var plan = await db.SubscriptionPlans.SingleAsync(x => x.Code == SubscriptionPlanCodes.DefaultStorePlan && x.IsActive);
            db.StoreSubscriptions.Add(new StoreSubscription
            {
                StoreId = store.Id, SubscriptionPlanId = plan.Id, StartDate = DateTime.UtcNow,
                Status = SubscriptionStatus.Active, Currency = plan.Currency, PaidAmount = 0,
            });
            await db.SaveChangesAsync();
        }

        var definitions = new (string Key, string Name, string Image)[]
        {
            ("candy", "حلوى ملونة", "0076"), ("chips", "شيبس", "0083"),
            ("chocolate", "شوكولاتة", "0091"), ("cakes", "كيك", "0093"),
            ("wafers", "ويفر", "0099"), ("gum", "علكة", "0106"),
        };
        var categories = new Dictionary<string, Category>();
        foreach (var (key, name, image) in definitions)
        {
            var slug = $"{Slug}-{key}";
            var category = await db.Categories.IgnoreQueryFilters().SingleOrDefaultAsync(x => x.StoreId == store.Id && x.Slug == slug);
            if (category is null) { category = new Category { StoreId = store.Id, Slug = slug }; db.Categories.Add(category); }
            category.Name = name;
            category.ImageUrl = Image(image);
            category.DisplayOrder = categories.Count;
            category.IsActive = true;
            category.IsDeleted = false;
            categories[key] = category;
        }
        var section = await db.Sections.IgnoreQueryFilters().SingleOrDefaultAsync(x => x.StoreId == store.Id && x.Slug == $"{Slug}-catalog");
        if (section is null) { section = new Section { StoreId = store.Id, Slug = $"{Slug}-catalog" }; db.Sections.Add(section); }
        section.Name = "تشكيلة موجة";
        section.IsActive = true;
        section.IsDeleted = false;
        await db.SaveChangesAsync();

        foreach (var (code, name, category, description, featured) in Catalog)
        {
            var slug = $"{Slug}-{code}";
            var product = await db.Products.IgnoreQueryFilters().Include(x => x.Images).Include(x => x.Variants)
                .SingleOrDefaultAsync(x => x.StoreId == store.Id && x.Slug == slug);
            if (product is null) { product = new Product { StoreId = store.Id, Slug = slug }; db.Products.Add(product); }
            product.Name = name;
            product.Description = description;
            product.ShortDescription = description;
            product.ThumbnailUrl = Image(code);
            product.CategoryId = categories[category].Id;
            product.SectionId = section.Id;
            product.Status = ProductStatus.Active;
            product.IsFeatured = featured;
            product.IsDeleted = false;
            product.Price = 0;
            product.PriceOnRequest = true;
            product.TrackInventory = false;
            if (!product.Images.Any()) product.Images.Add(new ProductImage { Url = Image(code), AltText = name, IsPrimary = true });
            if (code == "0110" && !product.Images.Any(x => x.Url == Image("0112")))
                product.Images.Add(new ProductImage { Url = Image("0112"), AltText = "صورة جانبية لعلبة ماجيستو", DisplayOrder = 1 });
            if (!product.Variants.Any()) product.Variants.Add(new ProductVariant { Name = "القطعة", IsDefault = true });
        }
        await db.SaveChangesAsync();

        // The account is usable immediately; the confirmation email is still sent on first creation.
        if (created)
        {
            var code = await users.GenerateEmailConfirmationTokenAsync(owner);
            var message = EmailTemplateBuilder.BuildEmailVerificationCodeEmail(owner.FirstName, code);
            await emailService.SendEmailAsync(Email, message.Subject, message.HtmlBody);
        }
    }

    private static string Image(string code) => $"{Assets}/products/IMG-20261231-WA{code}.jpg";
    private static void Ensure(IdentityResult result)
    {
        if (!result.Succeeded) throw new InvalidOperationException(string.Join(", ", result.Errors.Select(x => x.Description)));
    }
}
