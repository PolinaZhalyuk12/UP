using System;
using System.Collections.Generic;
using System.Linq;

namespace UP
{
    public partial class Orders
    {
        public string ArticleText
        {
            get
            {
                if (this.OrderItems == null) return string.Empty;
                var parts = this.OrderItems.Select(i => (i.Products != null ? i.Products.Article : "") + ", " + i.Quantity);
                return string.Join(", ", parts);
            }
        }

        public string StatusText => "Статус заказа: " + (this.OrderStatuses != null ? this.OrderStatuses.StatusName : "");

        public string AddressText => "Адрес пункта выдачи: " + (this.PickupPoints != null ? this.PickupPoints.Address : "");

        public string OrderDateText => "Дата заказа: " + this.OrderDate.ToString("dd.MM.yyyy");

        public string DeliveryDateText => this.DeliveryDate.ToString("dd.MM.yyyy");
    }
}
