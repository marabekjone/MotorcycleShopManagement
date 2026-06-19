using MotorcycleShopApp.Models;

namespace MotorcycleShopApp.Services;

/// <summary>
/// Registry of all manageable entities with field metadata.
/// </summary>
public static class EntityRegistry
{
    public static IReadOnlyList<EntityDefinition> All { get; } = new List<EntityDefinition>
    {
        new()
        {
            TableName = "roles",
            PrimaryKey = "role_id",
            DisplayName = "Roles",
            Fields = new List<FieldDefinition>
            {
                Field("role_id", "ID", "int", identity: true),
                Field("role_name", "Role Name", "nvarchar", required: true),
                Field("description", "Description", "nvarchar"),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "app_users",
            PrimaryKey = "user_id",
            DisplayName = "Application Users",
            Fields = new List<FieldDefinition>
            {
                Field("user_id", "ID", "int", identity: true),
                Field("username", "Username", "nvarchar", required: true),
                Field("email", "Email", "nvarchar", required: true),
                Field("password_hash", "Password Hash", "nvarchar", required: true),
                Field("role_id", "Role", "int", required: true, fk: ("roles", "role_name")),
                Field("last_login_at", "Last Login", "datetime"),
                Field("failed_login_count", "Failed Logins", "int"),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "categories",
            PrimaryKey = "category_id",
            DisplayName = "Categories",
            Fields = new List<FieldDefinition>
            {
                Field("category_id", "ID", "int", identity: true),
                Field("category_name", "Name", "nvarchar", required: true),
                Field("description", "Description", "nvarchar"),
                Field("parent_category_id", "Parent Category ID", "int", fk: ("categories", "category_name")),
                Field("sort_order", "Sort Order", "int"),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "brands",
            PrimaryKey = "brand_id",
            DisplayName = "Brands",
            Fields = new List<FieldDefinition>
            {
                Field("brand_id", "ID", "int", identity: true),
                Field("brand_name", "Name", "nvarchar", required: true),
                Field("country", "Country", "nvarchar"),
                Field("website_url", "Website", "nvarchar"),
                Field("support_email", "Support Email", "nvarchar"),
                Field("founded_year", "Founded Year", "int"),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "motorcycles",
            PrimaryKey = "motorcycle_id",
            DisplayName = "Motorcycles",
            Fields = new List<FieldDefinition>
            {
                Field("motorcycle_id", "ID", "int", identity: true),
                Field("motorcycle_name", "Name", "nvarchar", required: true),
                Field("sku", "SKU", "nvarchar", required: true),
                Field("category_id", "Category", "int", required: true, fk: ("categories", "category_name")),
                Field("brand_id", "Brand", "int", required: true, fk: ("brands", "brand_name")),
                Field("unit_price", "Price", "decimal", required: true),
                Field("description", "Description", "nvarchar"),
                Field("engine_cc", "Engine CC", "int", required: true),
                Field("model_year", "Model Year", "int", required: true),
                Field("mileage_km", "Mileage (km)", "int"),
                Field("fuel_type", "Fuel Type", "nvarchar", required: true),
                Field("transmission", "Transmission", "nvarchar", required: true),
                Field("vin_number", "VIN", "nvarchar"),
                Field("license_class", "License Class", "nvarchar"),
                Field("color", "Color", "nvarchar"),
                Field("rating_avg", "Rating", "decimal"),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "suppliers",
            PrimaryKey = "supplier_id",
            DisplayName = "Suppliers",
            Fields = Fields("supplier_id", "supplier_name", "contact_person", "phone", "email", "address", "tax_id", "rating")
        },
        new()
        {
            TableName = "supplier_motorcycles",
            PrimaryKey = "supplier_motorcycle_id",
            DisplayName = "Supplier Motorcycles",
            Fields = new List<FieldDefinition>
            {
                Field("supplier_motorcycle_id", "ID", "int", identity: true),
                Field("supplier_id", "Supplier", "int", required: true, fk: ("suppliers", "supplier_name")),
                Field("motorcycle_id", "Motorcycle", "int", required: true, fk: ("motorcycles", "motorcycle_name")),
                Field("supply_price", "Supply Price", "decimal", required: true),
                Field("lead_time_days", "Lead Time (days)", "int"),
                Field("min_order_qty", "Min Order Qty", "int"),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "warehouses",
            PrimaryKey = "warehouse_id",
            DisplayName = "Warehouses",
            Fields = Fields("warehouse_id", "warehouse_name", "city", "address", "capacity_units", "manager_name")
        },
        new()
        {
            TableName = "inventory",
            PrimaryKey = "inventory_id",
            DisplayName = "Inventory",
            Fields = new List<FieldDefinition>
            {
                Field("inventory_id", "ID", "int", identity: true),
                Field("warehouse_id", "Warehouse", "int", required: true, fk: ("warehouses", "warehouse_name")),
                Field("motorcycle_id", "Motorcycle", "int", required: true, fk: ("motorcycles", "motorcycle_name")),
                Field("quantity_on_hand", "Quantity", "int", required: true),
                Field("reorder_level", "Reorder Level", "int"),
                Field("last_restocked_at", "Last Restocked", "datetime"),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "customers",
            PrimaryKey = "customer_id",
            DisplayName = "Customers",
            Fields = new List<FieldDefinition>
            {
                Field("customer_id", "ID", "int", identity: true),
                Field("first_name", "First Name", "nvarchar", required: true),
                Field("last_name", "Last Name", "nvarchar", required: true),
                Field("email", "Email", "nvarchar", required: true),
                Field("phone", "Phone", "nvarchar"),
                Field("address", "Address", "nvarchar"),
                Field("city", "City", "nvarchar"),
                Field("loyalty_points", "Loyalty Points", "int"),
                Field("referral_code", "Referral Code", "nvarchar"),
                Field("license_number", "License Number", "nvarchar"),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "employees",
            PrimaryKey = "employee_id",
            DisplayName = "Employees",
            Fields = new List<FieldDefinition>
            {
                Field("employee_id", "ID", "int", identity: true),
                Field("first_name", "First Name", "nvarchar", required: true),
                Field("last_name", "Last Name", "nvarchar", required: true),
                Field("email", "Email", "nvarchar", required: true),
                Field("phone", "Phone", "nvarchar"),
                Field("job_title", "Job Title", "nvarchar", required: true),
                Field("hire_date", "Hire Date", "date", required: true),
                Field("salary", "Salary", "decimal"),
                Field("department", "Department", "nvarchar"),
                Field("certification", "Certification", "nvarchar"),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "orders",
            PrimaryKey = "order_id",
            DisplayName = "Orders",
            Fields = new List<FieldDefinition>
            {
                Field("order_id", "ID", "int", identity: true),
                Field("customer_id", "Customer", "int", required: true, fk: ("customers", "email")),
                Field("employee_id", "Employee", "int", fk: ("employees", "email")),
                Field("order_date", "Order Date", "datetime"),
                Field("status", "Status", "nvarchar", required: true),
                Field("total_amount", "Total", "decimal"),
                Field("discount_percent", "Discount %", "decimal"),
                Field("notes", "Notes", "nvarchar"),
                Field("delivery_address", "Delivery Address", "nvarchar"),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "order_items",
            PrimaryKey = "order_item_id",
            DisplayName = "Order Items",
            Fields = new List<FieldDefinition>
            {
                Field("order_item_id", "ID", "int", identity: true),
                Field("order_id", "Order", "int", required: true, fk: ("orders", "order_id")),
                Field("motorcycle_id", "Motorcycle", "int", required: true, fk: ("motorcycles", "motorcycle_name")),
                Field("quantity", "Quantity", "int", required: true),
                Field("unit_price", "Unit Price", "decimal", required: true),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "payments",
            PrimaryKey = "payment_id",
            DisplayName = "Payments",
            Fields = new List<FieldDefinition>
            {
                Field("payment_id", "ID", "int", identity: true),
                Field("order_id", "Order", "int", required: true, fk: ("orders", "order_id")),
                Field("payment_date", "Payment Date", "datetime"),
                Field("amount", "Amount", "decimal", required: true),
                Field("payment_method", "Method", "nvarchar", required: true),
                Field("transaction_ref", "Transaction Ref", "nvarchar"),
                Field("status", "Status", "nvarchar"),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "service_appointments",
            PrimaryKey = "appointment_id",
            DisplayName = "Service Appointments",
            Fields = new List<FieldDefinition>
            {
                Field("appointment_id", "ID", "int", identity: true),
                Field("customer_id", "Customer", "int", required: true, fk: ("customers", "email")),
                Field("motorcycle_id", "Motorcycle", "int", fk: ("motorcycles", "motorcycle_name")),
                Field("employee_id", "Mechanic", "int", fk: ("employees", "email")),
                Field("appointment_date", "Appointment Date", "datetime", required: true),
                Field("service_type", "Service Type", "nvarchar", required: true),
                Field("description", "Description", "nvarchar"),
                Field("estimated_cost", "Estimated Cost", "decimal"),
                Field("status", "Status", "nvarchar"),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "motorcycle_reviews",
            PrimaryKey = "review_id",
            DisplayName = "Motorcycle Reviews",
            Fields = new List<FieldDefinition>
            {
                Field("review_id", "ID", "int", identity: true),
                Field("motorcycle_id", "Motorcycle", "int", required: true, fk: ("motorcycles", "motorcycle_name")),
                Field("customer_id", "Customer", "int", required: true, fk: ("customers", "email")),
                Field("rating", "Rating", "int", required: true),
                Field("review_text", "Review", "nvarchar"),
                Field("review_date", "Date", "datetime"),
                Field("is_verified", "Verified", "bit"),
                Field("isactive", "Active", "bit"),
                Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true)
            }
        },
        new()
        {
            TableName = "audit_log",
            PrimaryKey = "audit_id",
            DisplayName = "Audit Log",
            SupportsSoftDelete = false,
            Fields = new List<FieldDefinition>
            {
                Field("audit_id", "ID", "int", identity: true, readOnlyOnUpdate: true),
                Field("table_name", "Table", "nvarchar", required: true, readOnlyOnUpdate: true),
                Field("record_id", "Record ID", "int", required: true, readOnlyOnUpdate: true),
                Field("action_type", "Action", "nvarchar", required: true, readOnlyOnUpdate: true),
                Field("old_values", "Old Values", "nvarchar", readOnlyOnUpdate: true),
                Field("new_values", "New Values", "nvarchar", readOnlyOnUpdate: true),
                Field("changed_by", "Changed By", "nvarchar", readOnlyOnUpdate: true),
                Field("changed_at", "Changed At", "datetime", readOnlyOnUpdate: true)
            }
        }
    };

    private static List<FieldDefinition> Fields(params string[] names)
    {
        var list = new List<FieldDefinition>();
        var id = names[0];
        list.Add(Field(id, "ID", "int", identity: true));

        foreach (var name in names.Skip(1))
        {
            var label = string.Join(" ", name.Split('_').Select(w => char.ToUpper(w[0]) + w[1..]));
            var type = name is "rating" or "supply_price" or "salary" or "capacity_units" or "min_order_qty" or "lead_time_days"
                ? (name.Contains("rating") || name.Contains("price") || name == "salary" ? "decimal" : "int")
                : "nvarchar";
            list.Add(Field(name, label, type, required: name.EndsWith("_name")));
        }

        list.Add(Field("isactive", "Active", "bit"));
        list.Add(Field("isdeleted", "Deleted", "bit", readOnlyOnUpdate: true));
        return list;
    }

    private static FieldDefinition Field(
        string name, string label, string sqlType,
        bool required = false, bool identity = false, bool readOnlyOnUpdate = false,
        (string table, string display)? fk = null) => new()
    {
        Name = name,
        Label = label,
        SqlType = sqlType,
        IsRequired = required,
        IsIdentity = identity,
        IsReadOnlyOnUpdate = readOnlyOnUpdate,
        ForeignKeyTable = fk?.table,
        ForeignKeyDisplay = fk?.display
    };
}
