using Microsoft.EntityFrameworkCore;
using onlineStore.Models.Enums;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using onlineStore.Models.Discounts;
namespace onlineStore.Models.Orders
{
    [Index(nameof(StoreCustomerId))]
    [Index(nameof(StoreId))]
    [Index(nameof(Status))]
    [Index(nameof(OrderNumber), IsUnique = true)]
    public class Order : BaseEntity
    {
        [Required, MaxLength(50)]
        public string OrderNumber { get; set; } // e.g. "ORD-20240321-0001"

        [MaxLength(200)]
        public string? Title { get; set; }

        public OrderStatus Status { get; set; } = OrderStatus.Pending;

        // Records whether this order has already reduced inventory, regardless of status.
        public bool InventoryReserved { get; set; }

        [Column(TypeName = "decimal(18,2)")]
        public decimal SubTotal { get; set; }

        [Column(TypeName = "decimal(18,2)")]
        public decimal DiscountAmount { get; set; } = 0;

        [Column(TypeName = "decimal(18,2)")]
        public decimal TotalAmount { get; set; }

        [Column(TypeName = "decimal(18,2)")]
        public decimal? ReceivedAmount { get; set; }

        public int PointsEarned { get; set; }

        [MaxLength(1000)]
        public string? CustomerNotes { get; set; }

        [MaxLength(1000)]
        public string? StoreNotes { get; set; } // ملاحظات صاحب المتجر

        public Guid? DeliveryLocationId { get; set; }
        public StoreDeliveryLocation? DeliveryLocation { get; set; }

        [Required, MaxLength(100)]
        public string DeliveryLocationName { get; set; } = "افتراضي";

        [Column(TypeName = "decimal(18,2)")]
        public decimal DeliveryCost { get; set; }

        // Delivery Info
        [MaxLength(300)]
        public string? DeliveryAddress { get; set; }

        [MaxLength(100)]
        public string? DeliveryCity { get; set; }

        [MaxLength(20)]
        public string? DeliveryPhone { get; set; }

        // Coupon
        public Guid? CouponId { get; set; }
        public Coupon? Coupon { get; set; }

        // FKs
        public Guid? StoreCustomerId { get; set; }
        // Owner-only accounting association; never grants storefront access.
        public Guid? AccountCustomerId { get; set; }
        public StoreCustomer? AccountCustomer { get; set; }
        public bool AccountInitialized { get; set; }
        public ICollection<CustomerPaymentAllocation> PaymentAllocations { get; set; } = new List<CustomerPaymentAllocation>();
        [MaxLength(200)]
        public string? CustomerName { get; set; }
        [MaxLength(256)]
        public string? CustomerEmail { get; set; }
        public StoreCustomer? StoreCustomer { get; set; }

        public Guid StoreId { get; set; }
        public Store Store { get; set; } = null!;

        // Navigation
        public ICollection<OrderItem> Items { get; set; } = new List<OrderItem>();
    }
}
