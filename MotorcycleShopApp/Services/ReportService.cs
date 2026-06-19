using MotorcycleShopApp.Helpers;
using Microsoft.Data.SqlClient;
using System.Data;

namespace MotorcycleShopApp.Services;

/// <summary>
/// Analytics and reporting service using views and aggregate queries.
/// </summary>
public class ReportService
{
    private readonly DatabaseHelper _db;

    public ReportService(DatabaseHelper db)
    {
        _db = db;
    }

    public DataTable SalesByCategoryReport()
    {
        const string sql = @"
            select
                c.category_name,
                count(distinct o.order_id) as order_count,
                sum(oi.quantity) as units_sold,
                sum(oi.quantity * oi.unit_price) as gross_revenue
            from dbo.order_items oi
            inner join dbo.orders o on o.order_id = oi.order_id and o.isdeleted = 0
            inner join dbo.motorcycles m on m.motorcycle_id = oi.motorcycle_id and m.isdeleted = 0
            inner join dbo.categories c on c.category_id = m.category_id
            where oi.isdeleted = 0 and o.status <> 'cancelled'
            group by c.category_name
            order by gross_revenue desc";

        return _db.ExecuteReader(sql);
    }

    public DataTable TopCustomersReport(int topN = 10)
    {
        const string sql = @"
            select top (@topN)
                c.customer_id,
                c.first_name + ' ' + c.last_name as customer_name,
                c.loyalty_points,
                count(o.order_id) as order_count,
                sum(o.total_amount) as total_spent
            from dbo.customers c
            inner join dbo.orders o on o.customer_id = c.customer_id and o.isdeleted = 0
            where c.isdeleted = 0 and o.status <> 'cancelled'
            group by c.customer_id, c.first_name, c.last_name, c.loyalty_points
            order by total_spent desc";

        return _db.ExecuteReader(sql, new SqlParameter("@topN", topN));
    }

    public DataTable LowStockReport()
    {
        return _db.ExecuteReader("select * from dbo.vw_inventory_status where stock_status = 'low stock' order by quantity_on_hand");
    }

    public DataTable OrderSummaryReport(string? statusFilter = null)
    {
        var sql = new System.Text.StringBuilder("select * from dbo.vw_order_summary");
        var parameters = new List<SqlParameter>();

        if (!string.IsNullOrWhiteSpace(statusFilter))
        {
            sql.Append(" where status = @status");
            parameters.Add(new SqlParameter("@status", statusFilter));
        }

        sql.Append(" order by order_date desc");
        return _db.ExecuteReader(sql.ToString(), parameters.ToArray());
    }

    public DataTable RevenueByMonthReport()
    {
        const string sql = @"
            select
                format(o.order_date, 'yyyy-MM') as month,
                count(o.order_id) as orders,
                sum(o.total_amount) as revenue,
                avg(o.total_amount) as avg_order_value
            from dbo.orders o
            where o.isdeleted = 0 and o.status in ('paid','shipped','delivered')
            group by format(o.order_date, 'yyyy-MM')
            order by month desc";

        return _db.ExecuteReader(sql);
    }

    public DataTable SalesByBrandReport()
    {
        const string sql = @"
            select
                b.brand_name,
                count(oi.order_item_id) as items_sold,
                sum(oi.quantity * oi.unit_price) as revenue,
                avg(m.engine_cc) as avg_engine_cc
            from dbo.order_items oi
            inner join dbo.motorcycles m on m.motorcycle_id = oi.motorcycle_id
            inner join dbo.brands b on b.brand_id = m.brand_id
            inner join dbo.orders o on o.order_id = oi.order_id and o.isdeleted = 0
            where oi.isdeleted = 0 and o.status <> 'cancelled'
            group by b.brand_name
            order by revenue desc";

        return _db.ExecuteReader(sql);
    }

    public DataTable ServiceScheduleReport()
    {
        return _db.ExecuteReader("select * from dbo.vw_service_schedule order by appointment_date");
    }

    public void RunStoredProcedureDemo()
    {
        Console.WriteLine("\n--- Stored Procedure Demo: sp_create_order_with_items ---");

        var itemsJson = @"[
            {""motorcycle_id"": 1, ""quantity"": 1, ""unit_price"": 18999.00},
            {""motorcycle_id"": 17, ""quantity"": 1, ""unit_price"": 5999.00}
        ]";

        using var connection = _db.CreateConnection();
        using var command = new SqlCommand("dbo.sp_create_order_with_items", connection)
        {
            CommandType = CommandType.StoredProcedure
        };

        command.Parameters.AddWithValue("@customer_id", 1);
        command.Parameters.AddWithValue("@employee_id", 3);
        command.Parameters.AddWithValue("@discount_percent", 5.0m);
        command.Parameters.AddWithValue("@notes", "demo order from console app");
        command.Parameters.AddWithValue("@delivery_address", "demo address 123, moscow");
        command.Parameters.AddWithValue("@items_json", itemsJson);

        var output = new SqlParameter("@new_order_id", SqlDbType.Int) { Direction = ParameterDirection.Output };
        command.Parameters.Add(output);

        connection.Open();
        command.ExecuteNonQuery();

        Console.WriteLine($"  New order created with ID: {output.Value}");
    }
}
