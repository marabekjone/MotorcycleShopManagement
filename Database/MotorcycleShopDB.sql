/*
    motorcycle shop management database
    single-file deployment script for sql server
    run as sa or sysadmin
*/

set ansi_nulls on;
set quoted_identifier on;
go

-- ============================================================
-- 1. database creation
-- ============================================================
use master;
go

if db_id('motorcycle_shop_db') is not null
begin
    alter database motorcycle_shop_db set single_user with rollback immediate;
    drop database motorcycle_shop_db;
end
go

create database motorcycle_shop_db;
go

use motorcycle_shop_db;
go

-- ============================================================
-- 2. tables (14 related entities + audit)
-- ============================================================

create table dbo.roles (
    role_id           int identity(1,1) not null,
    role_name         nvarchar(50) not null,
    description       nvarchar(300) null,
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    created_at        datetime2 not null default(sysutcdatetime()),
    constraint pk_roles primary key (role_id),
    constraint uq_roles_name unique (role_name)
);
go

create table dbo.app_users (
    user_id           int identity(1,1) not null,
    username          nvarchar(80) not null,
    email             nvarchar(150) not null,
    password_hash     nvarchar(256) not null,
    role_id           int not null,
    last_login_at     datetime2 null,
    failed_login_count int not null default(0),
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    created_at        datetime2 not null default(sysutcdatetime()),
    constraint pk_app_users primary key (user_id),
    constraint uq_app_users_username unique (username),
    constraint uq_app_users_email unique (email),
    constraint fk_app_users_role foreign key (role_id) references dbo.roles(role_id)
);
go

create table dbo.categories (
    category_id       int identity(1,1) not null,
    category_name     nvarchar(100) not null,
    description       nvarchar(500) null,
    parent_category_id int null,
    sort_order        int not null default(0),
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    created_at        datetime2 not null default(sysutcdatetime()),
    updated_at        datetime2 null,
    constraint pk_categories primary key (category_id),
    constraint fk_categories_parent foreign key (parent_category_id) references dbo.categories(category_id)
);
go

create table dbo.brands (
    brand_id          int identity(1,1) not null,
    brand_name        nvarchar(100) not null,
    country           nvarchar(80) null,
    website_url       nvarchar(255) null,
    support_email     nvarchar(150) null,
    founded_year      int null,
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    created_at        datetime2 not null default(sysutcdatetime()),
    constraint pk_brands primary key (brand_id),
    constraint uq_brands_name unique (brand_name)
);
go

create table dbo.motorcycles (
    motorcycle_id     int identity(1,1) not null,
    motorcycle_name   nvarchar(200) not null,
    sku               nvarchar(50) not null,
    category_id       int not null,
    brand_id          int not null,
    unit_price        decimal(12,2) not null,
    description       nvarchar(max) null,
    engine_cc         int not null,
    model_year        int not null,
    mileage_km        int not null default(0),
    fuel_type         nvarchar(30) not null default('petrol'),
    transmission      nvarchar(30) not null default('manual'),
    vin_number        nvarchar(20) null,
    license_class     nvarchar(10) null,
    color             nvarchar(50) null,
    rating_avg        decimal(3,2) not null default(0),
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    created_at        datetime2 not null default(sysutcdatetime()),
    updated_at        datetime2 null,
    constraint pk_motorcycles primary key (motorcycle_id),
    constraint uq_motorcycles_sku unique (sku),
    constraint fk_motorcycles_category foreign key (category_id) references dbo.categories(category_id),
    constraint fk_motorcycles_brand foreign key (brand_id) references dbo.brands(brand_id),
    constraint ck_motorcycles_price check (unit_price >= 0),
    constraint ck_motorcycles_engine check (engine_cc >= 0),
    constraint ck_motorcycles_year check (model_year between 1990 and 2030),
    constraint ck_motorcycles_mileage check (mileage_km >= 0),
    constraint ck_motorcycles_fuel check (fuel_type in ('petrol','diesel','electric','hybrid')),
    constraint ck_motorcycles_transmission check (transmission in ('manual','automatic','cvt')),
    constraint ck_motorcycles_rating check (rating_avg between 0 and 5)
);
go

create table dbo.suppliers (
    supplier_id       int identity(1,1) not null,
    supplier_name     nvarchar(150) not null,
    contact_person    nvarchar(120) null,
    phone             nvarchar(30) null,
    email             nvarchar(150) null,
    address           nvarchar(300) null,
    tax_id            nvarchar(50) null,
    rating            decimal(3,2) null,
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    created_at        datetime2 not null default(sysutcdatetime()),
    constraint pk_suppliers primary key (supplier_id)
);
go

create table dbo.supplier_motorcycles (
    supplier_motorcycle_id int identity(1,1) not null,
    supplier_id       int not null,
    motorcycle_id     int not null,
    supply_price      decimal(12,2) not null,
    lead_time_days    int not null default(14),
    min_order_qty     int not null default(1),
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    constraint pk_supplier_motorcycles primary key (supplier_motorcycle_id),
    constraint fk_supplier_motorcycles_supplier foreign key (supplier_id) references dbo.suppliers(supplier_id),
    constraint fk_supplier_motorcycles_motorcycle foreign key (motorcycle_id) references dbo.motorcycles(motorcycle_id),
    constraint uq_supplier_motorcycles unique (supplier_id, motorcycle_id)
);
go

create table dbo.warehouses (
    warehouse_id      int identity(1,1) not null,
    warehouse_name    nvarchar(120) not null,
    city              nvarchar(80) not null,
    address           nvarchar(300) null,
    capacity_units    int not null default(500),
    manager_name      nvarchar(120) null,
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    created_at        datetime2 not null default(sysutcdatetime()),
    constraint pk_warehouses primary key (warehouse_id)
);
go

create table dbo.inventory (
    inventory_id      int identity(1,1) not null,
    warehouse_id      int not null,
    motorcycle_id     int not null,
    quantity_on_hand  int not null default(0),
    reorder_level     int not null default(3),
    last_restocked_at datetime2 null,
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    constraint pk_inventory primary key (inventory_id),
    constraint fk_inventory_warehouse foreign key (warehouse_id) references dbo.warehouses(warehouse_id),
    constraint fk_inventory_motorcycle foreign key (motorcycle_id) references dbo.motorcycles(motorcycle_id),
    constraint uq_inventory unique (warehouse_id, motorcycle_id),
    constraint ck_inventory_qty check (quantity_on_hand >= 0)
);
go

create table dbo.customers (
    customer_id       int identity(1,1) not null,
    first_name        nvarchar(80) not null,
    last_name         nvarchar(80) not null,
    email             nvarchar(150) not null,
    phone             nvarchar(30) null,
    address           nvarchar(300) null,
    city              nvarchar(80) null,
    loyalty_points    int not null default(0),
    referral_code     nvarchar(20) null,
    license_number    nvarchar(30) null,
    registration_date datetime2 not null default(sysutcdatetime()),
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    constraint pk_customers primary key (customer_id),
    constraint uq_customers_email unique (email)
);
go

create table dbo.employees (
    employee_id       int identity(1,1) not null,
    first_name        nvarchar(80) not null,
    last_name         nvarchar(80) not null,
    email             nvarchar(150) not null,
    phone             nvarchar(30) null,
    job_title         nvarchar(100) not null,
    hire_date         date not null,
    salary            decimal(12,2) null,
    department        nvarchar(80) null,
    certification     nvarchar(100) null,
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    constraint pk_employees primary key (employee_id),
    constraint uq_employees_email unique (email)
);
go

create table dbo.orders (
    order_id          int identity(1,1) not null,
    customer_id       int not null,
    employee_id       int null,
    order_date        datetime2 not null default(sysutcdatetime()),
    status            nvarchar(30) not null default('pending'),
    total_amount      decimal(14,2) not null default(0),
    discount_percent  decimal(5,2) not null default(0),
    notes             nvarchar(500) null,
    delivery_address  nvarchar(300) null,
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    constraint pk_orders primary key (order_id),
    constraint fk_orders_customer foreign key (customer_id) references dbo.customers(customer_id),
    constraint fk_orders_employee foreign key (employee_id) references dbo.employees(employee_id),
    constraint ck_orders_status check (status in ('pending','confirmed','paid','shipped','delivered','cancelled')),
    constraint ck_orders_discount check (discount_percent between 0 and 100)
);
go

create table dbo.order_items (
    order_item_id     int identity(1,1) not null,
    order_id          int not null,
    motorcycle_id     int not null,
    quantity          int not null,
    unit_price        decimal(12,2) not null,
    line_total        as (quantity * unit_price) persisted,
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    constraint pk_order_items primary key (order_item_id),
    constraint fk_order_items_order foreign key (order_id) references dbo.orders(order_id),
    constraint fk_order_items_motorcycle foreign key (motorcycle_id) references dbo.motorcycles(motorcycle_id),
    constraint ck_order_items_qty check (quantity > 0)
);
go

create table dbo.payments (
    payment_id        int identity(1,1) not null,
    order_id          int not null,
    payment_date      datetime2 not null default(sysutcdatetime()),
    amount            decimal(14,2) not null,
    payment_method    nvarchar(50) not null,
    transaction_ref   nvarchar(100) null,
    status            nvarchar(30) not null default('completed'),
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    constraint pk_payments primary key (payment_id),
    constraint fk_payments_order foreign key (order_id) references dbo.orders(order_id),
    constraint ck_payments_amount check (amount >= 0)
);
go

create table dbo.service_appointments (
    appointment_id    int identity(1,1) not null,
    customer_id       int not null,
    motorcycle_id     int null,
    employee_id       int null,
    appointment_date  datetime2 not null,
    service_type      nvarchar(80) not null,
    description       nvarchar(500) null,
    estimated_cost    decimal(12,2) null,
    status            nvarchar(30) not null default('scheduled'),
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    created_at        datetime2 not null default(sysutcdatetime()),
    constraint pk_service_appointments primary key (appointment_id),
    constraint fk_service_customer foreign key (customer_id) references dbo.customers(customer_id),
    constraint fk_service_motorcycle foreign key (motorcycle_id) references dbo.motorcycles(motorcycle_id),
    constraint fk_service_employee foreign key (employee_id) references dbo.employees(employee_id),
    constraint ck_service_status check (status in ('scheduled','in_progress','completed','cancelled'))
);
go

create table dbo.motorcycle_reviews (
    review_id         int identity(1,1) not null,
    motorcycle_id     int not null,
    customer_id       int not null,
    rating            int not null,
    review_text       nvarchar(1000) null,
    review_date       datetime2 not null default(sysutcdatetime()),
    is_verified       bit not null default(0),
    isactive          bit not null default(1),
    isdeleted         bit not null default(0),
    constraint pk_motorcycle_reviews primary key (review_id),
    constraint fk_reviews_motorcycle foreign key (motorcycle_id) references dbo.motorcycles(motorcycle_id),
    constraint fk_reviews_customer foreign key (customer_id) references dbo.customers(customer_id),
    constraint ck_reviews_rating check (rating between 1 and 5)
);
go

create table dbo.audit_log (
    audit_id          bigint identity(1,1) not null,
    table_name        nvarchar(128) not null,
    record_id         int not null,
    action_type       nvarchar(20) not null,
    old_values        nvarchar(max) null,
    new_values        nvarchar(max) null,
    changed_by        nvarchar(128) not null default(suser_sname()),
    changed_at        datetime2 not null default(sysutcdatetime()),
    constraint pk_audit_log primary key (audit_id)
);
go

-- ============================================================
-- 3. indexes
-- ============================================================
create index ix_motorcycles_category on dbo.motorcycles(category_id) where isdeleted = 0;
create index ix_motorcycles_brand on dbo.motorcycles(brand_id) where isdeleted = 0;
create index ix_orders_customer on dbo.orders(customer_id);
create index ix_orders_status on dbo.orders(status);
create index ix_order_items_order on dbo.order_items(order_id);
create index ix_inventory_motorcycle on dbo.inventory(motorcycle_id);
create index ix_service_appointments_date on dbo.service_appointments(appointment_date);
go

-- ============================================================
-- 4. views
-- ============================================================
create view dbo.vw_active_motorcycles
as
select
    m.motorcycle_id,
    m.motorcycle_name,
    m.sku,
    c.category_name,
    b.brand_name,
    m.unit_price,
    m.engine_cc,
    m.model_year,
    m.mileage_km,
    m.fuel_type,
    m.transmission,
    m.color,
    m.rating_avg,
    m.created_at
from dbo.motorcycles m
inner join dbo.categories c on c.category_id = m.category_id
inner join dbo.brands b on b.brand_id = m.brand_id
where m.isdeleted = 0 and m.isactive = 1
  and c.isdeleted = 0 and b.isdeleted = 0;
go

create view dbo.vw_order_summary
as
select
    o.order_id,
    o.order_date,
    o.status,
    o.discount_percent,
    o.notes,
    c.first_name + ' ' + c.last_name as customer_name,
    c.email as customer_email,
    e.first_name + ' ' + e.last_name as employee_name,
    count(oi.order_item_id) as item_count,
    sum(oi.quantity * oi.unit_price) as subtotal,
    o.total_amount,
    isnull(sum(pay.amount), 0) as paid_amount
from dbo.orders o
inner join dbo.customers c on c.customer_id = o.customer_id
left join dbo.employees e on e.employee_id = o.employee_id
left join dbo.order_items oi on oi.order_id = o.order_id and oi.isdeleted = 0
left join dbo.payments pay on pay.order_id = o.order_id and pay.isdeleted = 0 and pay.status = 'completed'
where o.isdeleted = 0
group by
    o.order_id, o.order_date, o.status, o.discount_percent, o.notes,
    c.first_name, c.last_name, c.email,
    e.first_name, e.last_name, o.total_amount;
go

create view dbo.vw_customer_orders
as
select
    c.customer_id,
    c.first_name + ' ' + c.last_name as customer_name,
    c.loyalty_points,
    c.referral_code,
    o.order_id,
    o.order_date,
    o.status,
    o.total_amount
from dbo.customers c
inner join dbo.orders o on o.customer_id = c.customer_id
where c.isdeleted = 0 and o.isdeleted = 0;
go

create view dbo.vw_inventory_status
as
select
    w.warehouse_name,
    w.city,
    m.motorcycle_name,
    m.sku,
    m.engine_cc,
    i.quantity_on_hand,
    i.reorder_level,
    case when i.quantity_on_hand <= i.reorder_level then 'low stock' else 'ok' end as stock_status
from dbo.inventory i
inner join dbo.warehouses w on w.warehouse_id = i.warehouse_id
inner join dbo.motorcycles m on m.motorcycle_id = i.motorcycle_id
where i.isdeleted = 0 and w.isdeleted = 0 and m.isdeleted = 0;
go

create view dbo.vw_service_schedule
as
select
    sa.appointment_id,
    sa.appointment_date,
    sa.service_type,
    sa.status,
    sa.estimated_cost,
    c.first_name + ' ' + c.last_name as customer_name,
    c.phone as customer_phone,
    m.motorcycle_name,
    e.first_name + ' ' + e.last_name as mechanic_name
from dbo.service_appointments sa
inner join dbo.customers c on c.customer_id = sa.customer_id
left join dbo.motorcycles m on m.motorcycle_id = sa.motorcycle_id
left join dbo.employees e on e.employee_id = sa.employee_id
where sa.isdeleted = 0;
go

-- ============================================================
-- 5. audit helper procedure
-- ============================================================
create procedure dbo.sp_write_audit_log
    @table_name nvarchar(128),
    @record_id int,
    @action_type nvarchar(20),
    @old_values nvarchar(max) = null,
    @new_values nvarchar(max) = null
as
begin
    set nocount on;
    insert into dbo.audit_log (table_name, record_id, action_type, old_values, new_values)
    values (@table_name, @record_id, @action_type, @old_values, @new_values);
end
go

-- ============================================================
-- 6. triggers (business rules + audit)
-- ============================================================

create trigger dbo.trg_motorcycles_audit
on dbo.motorcycles
after insert, update, delete
as
begin
    set nocount on;

    if exists (select 1 from inserted) and exists (select 1 from deleted)
    begin
        insert into dbo.audit_log (table_name, record_id, action_type, old_values, new_values)
        select 'motorcycles', i.motorcycle_id, 'update',
            concat('name=', d.motorcycle_name, ';price=', d.unit_price, ';active=', d.isactive),
            concat('name=', i.motorcycle_name, ';price=', i.unit_price, ';active=', i.isactive)
        from inserted i
        inner join deleted d on d.motorcycle_id = i.motorcycle_id;
    end
    else if exists (select 1 from inserted)
    begin
        insert into dbo.audit_log (table_name, record_id, action_type, new_values)
        select 'motorcycles', motorcycle_id, 'insert',
            concat('name=', motorcycle_name, ';price=', unit_price, ';cc=', engine_cc)
        from inserted;
    end
    else
    begin
        insert into dbo.audit_log (table_name, record_id, action_type, old_values)
        select 'motorcycles', motorcycle_id, 'delete',
            concat('name=', motorcycle_name, ';price=', unit_price)
        from deleted;
    end
end
go

create trigger dbo.trg_order_items_validate_stock
on dbo.order_items
after insert, update
as
begin
    set nocount on;

    if exists (
        select 1
        from inserted i
        cross apply (
            select sum(inv.quantity_on_hand) as total_qty
            from dbo.inventory inv
            where inv.motorcycle_id = i.motorcycle_id and inv.isdeleted = 0
        ) stock
        where stock.total_qty < i.quantity
    )
    begin
        raiserror('insufficient stock for one or more motorcycles in the order.', 16, 1);
        rollback transaction;
        return;
    end
end
go

create trigger dbo.trg_orders_validate_status
on dbo.orders
after update
as
begin
    set nocount on;

    if update(status)
    begin
        if exists (
            select 1
            from inserted i
            inner join deleted d on d.order_id = i.order_id
            where d.status = 'delivered' and i.status <> 'delivered'
        )
        begin
            raiserror('delivered orders cannot change status.', 16, 1);
            rollback transaction;
            return;
        end

        if exists (
            select 1
            from inserted i
            inner join deleted d on d.order_id = i.order_id
            where d.status = 'cancelled' and i.status <> 'cancelled'
        )
        begin
            raiserror('cancelled orders cannot change status.', 16, 1);
            rollback transaction;
            return;
        end
    end

    insert into dbo.audit_log (table_name, record_id, action_type, old_values, new_values)
    select 'orders', i.order_id, 'status_change',
        concat('status=', d.status, ';total=', d.total_amount),
        concat('status=', i.status, ';total=', i.total_amount)
    from inserted i
    inner join deleted d on d.order_id = i.order_id
    where i.status <> d.status or i.total_amount <> d.total_amount;
end
go

create trigger dbo.trg_customers_audit
on dbo.customers
after update
as
begin
    set nocount on;

    insert into dbo.audit_log (table_name, record_id, action_type, old_values, new_values)
    select 'customers', i.customer_id, 'update',
        concat('loyalty=', d.loyalty_points, ';email=', d.email),
        concat('loyalty=', i.loyalty_points, ';email=', i.email)
    from inserted i
    inner join deleted d on d.customer_id = i.customer_id
    where i.loyalty_points <> d.loyalty_points or i.email <> d.email;
end
go

create trigger dbo.trg_service_appointments_validate
on dbo.service_appointments
after insert, update
as
begin
    set nocount on;

    if exists (
        select 1 from inserted
        where appointment_date < sysutcdatetime() and status = 'scheduled'
    )
    begin
        raiserror('cannot schedule service appointments in the past.', 16, 1);
        rollback transaction;
        return;
    end

    insert into dbo.audit_log (table_name, record_id, action_type, new_values)
    select 'service_appointments', appointment_id, 'schedule',
        concat('type=', service_type, ';date=', convert(nvarchar(30), appointment_date, 120))
    from inserted;
end
go

-- ============================================================
-- 7. stored procedures with transactions and try/catch
-- ============================================================

create procedure dbo.sp_create_order_with_items
    @customer_id int,
    @employee_id int = null,
    @discount_percent decimal(5,2) = 0,
    @notes nvarchar(500) = null,
    @delivery_address nvarchar(300) = null,
    @items_json nvarchar(max),
    @new_order_id int output
as
begin
    set nocount on;
    set xact_abort on;

    begin try
        begin transaction;

        if not exists (select 1 from dbo.customers where customer_id = @customer_id and isdeleted = 0)
            throw 50001, 'customer not found or inactive.', 1;

        if @discount_percent < 0 or @discount_percent > 100
            throw 50002, 'invalid discount percent.', 1;

        insert into dbo.orders (customer_id, employee_id, discount_percent, notes, delivery_address, status, total_amount)
        values (@customer_id, @employee_id, @discount_percent, @notes, @delivery_address, 'pending', 0);

        set @new_order_id = scope_identity();

        declare @items table (
            motorcycle_id int not null,
            quantity int not null,
            unit_price decimal(12,2) not null
        );

        insert into @items (motorcycle_id, quantity, unit_price)
        select
            cast(json_value(value, '$.motorcycle_id') as int),
            cast(json_value(value, '$.quantity') as int),
            cast(json_value(value, '$.unit_price') as decimal(12,2))
        from openjson(@items_json);

        if not exists (select 1 from @items)
            throw 50003, 'order must contain at least one item.', 1;

        insert into dbo.order_items (order_id, motorcycle_id, quantity, unit_price)
        select @new_order_id, motorcycle_id, quantity, unit_price
        from @items;

        declare @subtotal decimal(14,2);
        select @subtotal = sum(quantity * unit_price) from @items;

        update dbo.orders
        set total_amount = @subtotal * (1 - @discount_percent / 100.0),
            status = 'confirmed'
        where order_id = @new_order_id;

        commit transaction;
    end try
    begin catch
        if @@trancount > 0
            rollback transaction;

        declare @errmsg nvarchar(4000) = error_message();
        raiserror(@errmsg, 16, 1);
    end catch
end
go

create procedure dbo.sp_process_payment
    @order_id int,
    @amount decimal(14,2),
    @payment_method nvarchar(50),
    @transaction_ref nvarchar(100) = null,
    @payment_id int output
as
begin
    set nocount on;
    set xact_abort on;

    begin try
        begin transaction;

        declare @order_total decimal(14,2);
        declare @paid_so_far decimal(14,2);
        declare @status nvarchar(30);

        select @order_total = total_amount, @status = status
        from dbo.orders
        where order_id = @order_id and isdeleted = 0;

        if @order_total is null
            throw 50010, 'order not found.', 1;

        if @status = 'cancelled'
            throw 50011, 'cannot pay cancelled order.', 1;

        select @paid_so_far = isnull(sum(amount), 0)
        from dbo.payments
        where order_id = @order_id and isdeleted = 0 and status = 'completed';

        if @paid_so_far + @amount > @order_total
            throw 50012, 'payment exceeds order total.', 1;

        insert into dbo.payments (order_id, amount, payment_method, transaction_ref, status)
        values (@order_id, @amount, @payment_method, @transaction_ref, 'completed');

        set @payment_id = scope_identity();

        if (@paid_so_far + @amount) >= @order_total
        begin
            update dbo.orders set status = 'paid' where order_id = @order_id;

            update dbo.customers
            set loyalty_points = loyalty_points + cast(@order_total / 100 as int)
            where customer_id = (select customer_id from dbo.orders where order_id = @order_id);
        end

        commit transaction;
    end try
    begin catch
        if @@trancount > 0
            rollback transaction;

        declare @errmsg2 nvarchar(4000) = error_message();
        raiserror(@errmsg2, 16, 1);
    end catch
end
go

create procedure dbo.sp_adjust_inventory
    @warehouse_id int,
    @motorcycle_id int,
    @quantity_change int,
    @reason nvarchar(200) = null
as
begin
    set nocount on;
    set xact_abort on;

    begin try
        begin transaction;

        if @quantity_change = 0
            throw 50020, 'quantity change cannot be zero.', 1;

        if not exists (
            select 1 from dbo.inventory
            where warehouse_id = @warehouse_id and motorcycle_id = @motorcycle_id and isdeleted = 0
        )
        begin
            if @quantity_change < 0
                throw 50021, 'inventory record not found for negative adjustment.', 1;

            insert into dbo.inventory (warehouse_id, motorcycle_id, quantity_on_hand, last_restocked_at)
            values (@warehouse_id, @motorcycle_id, @quantity_change, sysutcdatetime());
        end
        else
        begin
            update dbo.inventory
            set quantity_on_hand = quantity_on_hand + @quantity_change,
                last_restocked_at = case when @quantity_change > 0 then sysutcdatetime() else last_restocked_at end
            where warehouse_id = @warehouse_id and motorcycle_id = @motorcycle_id and isdeleted = 0;

            if exists (
                select 1 from dbo.inventory
                where warehouse_id = @warehouse_id and motorcycle_id = @motorcycle_id and quantity_on_hand < 0
            )
                throw 50022, 'inventory cannot be negative.', 1;
        end

        insert into dbo.audit_log (table_name, record_id, action_type, new_values)
        values ('inventory', @motorcycle_id, 'adjust',
            concat('warehouse=', @warehouse_id, ';change=', @quantity_change, ';reason=', isnull(@reason, '')));

        commit transaction;
    end try
    begin catch
        if @@trancount > 0
            rollback transaction;

        declare @errmsg3 nvarchar(4000) = error_message();
        raiserror(@errmsg3, 16, 1);
    end catch
end
go

create procedure dbo.sp_soft_delete_entity
    @table_name nvarchar(128),
    @record_id int
as
begin
    set nocount on;
    set xact_abort on;

    begin try
        begin transaction;

        if @table_name = 'motorcycles'
            update dbo.motorcycles set isdeleted = 1, isactive = 0, updated_at = sysutcdatetime() where motorcycle_id = @record_id;
        else if @table_name = 'customers'
            update dbo.customers set isdeleted = 1, isactive = 0 where customer_id = @record_id;
        else if @table_name = 'suppliers'
            update dbo.suppliers set isdeleted = 1, isactive = 0 where supplier_id = @record_id;
        else if @table_name = 'orders'
            update dbo.orders set isdeleted = 1, isactive = 0, status = 'cancelled' where order_id = @record_id;
        else
            throw 50030, 'unsupported table for soft delete.', 1;

        if @@rowcount = 0
            throw 50031, 'record not found.', 1;

        exec dbo.sp_write_audit_log @table_name, @record_id, 'soft_delete', null,
            concat('record_id=', @record_id, ' marked deleted');

        commit transaction;
    end try
    begin catch
        if @@trancount > 0
            rollback transaction;

        declare @errmsg4 nvarchar(4000) = error_message();
        raiserror(@errmsg4, 16, 1);
    end catch
end
go

-- ============================================================
-- 8. database roles and permissions (grant/revoke)
-- ============================================================

create role db_role_admin;
create role db_role_manager;
create role db_role_sales;
create role db_role_guest;
go

grant select, insert, update, delete on schema::dbo to db_role_admin;
grant execute on schema::dbo to db_role_admin;
go

grant select on schema::dbo to db_role_manager;
grant insert, update on dbo.motorcycles to db_role_manager;
grant insert, update on dbo.inventory to db_role_manager;
grant insert, update on dbo.orders to db_role_manager;
grant insert, update on dbo.order_items to db_role_manager;
grant insert, update on dbo.payments to db_role_manager;
grant insert, update on dbo.supplier_motorcycles to db_role_manager;
grant insert, update on dbo.service_appointments to db_role_manager;
grant select on dbo.audit_log to db_role_manager;
grant execute on dbo.sp_create_order_with_items to db_role_manager;
grant execute on dbo.sp_process_payment to db_role_manager;
grant execute on dbo.sp_adjust_inventory to db_role_manager;
grant execute on dbo.sp_soft_delete_entity to db_role_manager;
go

grant select on dbo.vw_active_motorcycles to db_role_sales;
grant select on dbo.vw_order_summary to db_role_sales;
grant select on dbo.vw_customer_orders to db_role_sales;
grant select on dbo.vw_service_schedule to db_role_sales;
grant select on dbo.customers to db_role_sales;
grant select on dbo.orders to db_role_sales;
grant select on dbo.order_items to db_role_sales;
grant select on dbo.motorcycles to db_role_sales;
grant insert, update on dbo.customers to db_role_sales;
grant insert, update on dbo.orders to db_role_sales;
grant insert, update on dbo.order_items to db_role_sales;
grant insert on dbo.payments to db_role_sales;
grant insert on dbo.motorcycle_reviews to db_role_sales;
grant insert, update on dbo.service_appointments to db_role_sales;
grant execute on dbo.sp_create_order_with_items to db_role_sales;
grant execute on dbo.sp_process_payment to db_role_sales;
revoke delete on dbo.orders from db_role_sales;
revoke delete on dbo.customers from db_role_sales;
go

grant select on dbo.vw_active_motorcycles to db_role_guest;
grant select on dbo.vw_inventory_status to db_role_guest;
grant select on dbo.brands to db_role_guest;
grant select on dbo.categories to db_role_guest;
grant select on dbo.motorcycle_reviews to db_role_guest;
revoke insert, update, delete on schema::dbo from db_role_guest;
go

if not exists (select 1 from sys.database_principals where name = 'ms_app_admin')
    create user ms_app_admin without login;
if not exists (select 1 from sys.database_principals where name = 'ms_app_manager')
    create user ms_app_manager without login;
if not exists (select 1 from sys.database_principals where name = 'ms_app_sales')
    create user ms_app_sales without login;
if not exists (select 1 from sys.database_principals where name = 'ms_app_guest')
    create user ms_app_guest without login;
go

alter role db_role_admin add member ms_app_admin;
alter role db_role_manager add member ms_app_manager;
alter role db_role_sales add member ms_app_sales;
alter role db_role_guest add member ms_app_guest;
go

-- ============================================================
-- 9. test data (20-30+ records in main tables)
-- ============================================================

set identity_insert dbo.roles on;
insert into dbo.roles (role_id, role_name, description) values
(1, 'administrator', 'full system access'),
(2, 'manager', 'operational management access'),
(3, 'sales', 'customer-facing sales access'),
(4, 'guest', 'read-only catalog access');
set identity_insert dbo.roles off;
go

insert into dbo.app_users (username, email, password_hash, role_id) values
('admin', 'admin@motorcycle-shop.local', 'hash_admin_demo', 1),
('manager', 'manager@motorcycle-shop.local', 'hash_manager_demo', 2),
('sales1', 'sales1@motorcycle-shop.local', 'hash_sales_demo', 3),
('sales2', 'sales2@motorcycle-shop.local', 'hash_sales2_demo', 3),
('guest', 'guest@motorcycle-shop.local', 'hash_guest_demo', 4);
go

set identity_insert dbo.categories on;
insert into dbo.categories (category_id, category_name, description, parent_category_id, sort_order) values
(1, 'sport bikes', 'high performance sport motorcycles', null, 1),
(2, 'cruisers', 'comfortable cruising motorcycles', null, 2),
(3, 'touring', 'long distance touring bikes', null, 3),
(4, 'off-road', 'dirt and enduro motorcycles', null, 4),
(5, 'scooters', 'urban scooters and mopeds', null, 5),
(6, 'electric', 'electric motorcycles', null, 6),
(7, 'naked bikes', 'street naked motorcycles', null, 7),
(8, 'adventure', 'adventure and dual-sport', null, 8),
(9, 'supersport', 'track-oriented sport bikes', 1, 9),
(10, 'classic cruisers', 'retro style cruisers', 2, 10);
set identity_insert dbo.categories off;
go

set identity_insert dbo.brands on;
insert into dbo.brands (brand_id, brand_name, country, website_url, support_email, founded_year) values
(1, 'yamaha', 'japan', 'https://yamaha-motor.com', 'support@yamaha.com', 1955),
(2, 'honda', 'japan', 'https://honda.com', 'support@honda.com', 1948),
(3, 'kawasaki', 'japan', 'https://kawasaki.com', 'support@kawasaki.com', 1896),
(4, 'suzuki', 'japan', 'https://suzuki.com', 'support@suzuki.com', 1909),
(5, 'ducati', 'italy', 'https://ducati.com', 'support@ducati.com', 1926),
(6, 'harley-davidson', 'usa', 'https://harley-davidson.com', 'support@harley.com', 1903),
(7, 'ktm', 'austria', 'https://ktm.com', 'support@ktm.com', 1934),
(8, 'bmw motorrad', 'germany', 'https://bmw-motorrad.com', 'support@bmw.com', 1923),
(9, 'triumph', 'uk', 'https://triumphmotorcycles.com', 'support@triumph.com', 1902),
(10, 'zero motorcycles', 'usa', 'https://zeromotorcycles.com', 'support@zero.com', 2006);
set identity_insert dbo.brands off;
go

insert into dbo.motorcycles (motorcycle_name, sku, category_id, brand_id, unit_price, description, engine_cc, model_year, mileage_km, fuel_type, transmission, vin_number, license_class, color, rating_avg) values
('yamaha yzf-r1', 'YAM-R1-2024', 9, 1, 18999.00, 'flagship supersport', 998, 2024, 0, 'petrol', 'manual', 'JYARN01E0RA000001', 'A', 'blue', 4.90),
('honda cbr1000rr-r', 'HON-CBR1K-2024', 9, 2, 21999.00, 'fireblade track weapon', 999, 2024, 0, 'petrol', 'manual', 'JH2SC8010RK000002', 'A', 'red', 4.85),
('kawasaki ninja zx-10r', 'KAW-ZX10-2024', 9, 3, 17999.00, 'worldsbk derived sport bike', 998, 2024, 0, 'petrol', 'manual', 'JKAZX10E0RA000003', 'A', 'green', 4.80),
('suzuki gsx-r750', 'SUZ-GSXR750', 1, 4, 12999.00, 'midweight sport bike', 750, 2023, 1200, 'petrol', 'manual', 'JS1GR7500P0000004', 'A', 'blue', 4.70),
('ducati panigale v4', 'DUC-PV4-2024', 9, 5, 28999.00, 'italian v4 superbike', 1103, 2024, 0, 'petrol', 'manual', 'ZDTPV4E0RA000005', 'A', 'red', 4.95),
('harley-davidson street glide', 'HD-SG-2024', 10, 6, 24999.00, 'touring cruiser', 1868, 2024, 0, 'petrol', 'manual', '1HDKMAF20RB000006', 'A', 'black', 4.60),
('ktm 1290 super duke r', 'KTM-1290SDR', 7, 7, 19999.00, 'beast naked bike', 1301, 2024, 500, 'petrol', 'manual', 'VBK1290E0RA000007', 'A', 'orange', 4.85),
('bmw r 1250 gs', 'BMW-R1250GS', 8, 8, 22999.00, 'adventure touring icon', 1254, 2024, 0, 'petrol', 'manual', 'WB10R1250RA000008', 'A', 'grey', 4.90),
('triumph bonneville t120', 'TRI-T120', 10, 9, 13999.00, 'classic british cruiser', 1200, 2023, 800, 'petrol', 'manual', 'SMTT120E0PA000009', 'A', 'silver', 4.75),
('zero sr/f', 'ZRO-SRF-2024', 6, 10, 21999.00, 'premium electric naked', 0, 2024, 0, 'electric', 'automatic', 'ZEROSRF2024000010', 'A', 'black', 4.65),
('yamaha mt-09', 'YAM-MT09', 7, 1, 10999.00, 'hyper naked triple', 890, 2024, 0, 'petrol', 'manual', 'JYAMT09E0RA000011', 'A1', 'dark grey', 4.70),
('honda africa twin', 'HON-AFTWIN', 8, 2, 15999.00, 'adventure dual sport', 1084, 2024, 0, 'petrol', 'manual', 'JH2AFTW0RA000012', 'A', 'white', 4.80),
('kawasaki vulcan s', 'KAW-VULS', 2, 3, 8999.00, 'entry cruiser', 649, 2023, 2500, 'petrol', 'manual', 'JKAVULS0PA000013', 'A1', 'black', 4.50),
('suzuki hayabusa', 'SUZ-HAYA', 9, 4, 19999.00, 'legendary hyperbike', 1340, 2024, 0, 'petrol', 'manual', 'JS1HAYA0RA000014', 'A', 'silver', 4.85),
('ducati monster', 'DUC-MON', 7, 5, 12999.00, 'naked italian icon', 937, 2024, 0, 'petrol', 'manual', 'ZDUMONE0RA000015', 'A1', 'yellow', 4.70),
('harley-davidson iron 883', 'HD-IRON883', 2, 6, 11999.00, 'compact cruiser', 883, 2023, 1500, 'petrol', 'manual', '1HD4KAM20PB000016', 'A1', 'black', 4.55),
('ktm 390 duke', 'KTM-390D', 7, 7, 5999.00, 'lightweight naked', 373, 2024, 0, 'petrol', 'manual', 'VBK390D0RA000017', 'A1', 'orange', 4.60),
('bmw s 1000 rr', 'BMW-S1000RR', 9, 8, 23999.00, 'premium superbike', 999, 2024, 0, 'petrol', 'manual', 'WB10S1000RA000018', 'A', 'white', 4.90),
('triumph tiger 900', 'TRI-T900', 8, 9, 16999.00, 'mid adventure bike', 888, 2024, 0, 'petrol', 'manual', 'SMTT900E0RA000019', 'A', 'green', 4.75),
('zero dsr/x', 'ZRO-DSRX', 8, 10, 18999.00, 'electric adventure', 0, 2024, 0, 'electric', 'automatic', 'ZERODSRX202400020', 'A', 'sand', 4.55),
('yamaha xsr700', 'YAM-XSR700', 7, 1, 8999.00, 'retro sport naked', 689, 2023, 3200, 'petrol', 'manual', 'JYAXSR700PA000021', 'A1', 'yellow', 4.65),
('honda pcx 160', 'HON-PCX160', 5, 2, 4299.00, 'urban scooter', 157, 2024, 0, 'petrol', 'automatic', 'JH2PCX160RA000022', 'M', 'white', 4.50),
('kawasaki klx230', 'KAW-KLX230', 4, 3, 5499.00, 'beginner off-road', 233, 2024, 0, 'petrol', 'manual', 'JKAKLX230RA000023', 'A1', 'green', 4.40),
('suzuki v-strom 650', 'SUZ-VST650', 8, 4, 9999.00, 'affordable adventure', 645, 2023, 5000, 'petrol', 'manual', 'JS1VST650PA000024', 'A1', 'blue', 4.60),
('ducati multistrada v4', 'DUC-MSV4', 3, 5, 26999.00, 'premium sport tourer', 1158, 2024, 0, 'petrol', 'manual', 'ZDUMSV4E0RA000025', 'A', 'grey', 4.85),
('harley-davidson pan america', 'HD-PANAM', 8, 6, 19999.00, 'adventure harley', 1252, 2024, 0, 'petrol', 'manual', '1HDPANAM0RA000026', 'A', 'orange', 4.55),
('ktm 890 adventure', 'KTM-890ADV', 8, 7, 14999.00, 'mid adventure ktm', 889, 2024, 0, 'petrol', 'manual', 'VBK890ADV0RA000027', 'A', 'white', 4.70),
('bmw f 900 r', 'BMW-F900R', 7, 8, 9999.00, 'roadster naked', 895, 2023, 2100, 'petrol', 'manual', 'WB10F900RP0000028', 'A1', 'black', 4.65),
('triumph speed triple 1200', 'TRI-ST1200', 7, 9, 17999.00, 'power naked triple', 1160, 2024, 0, 'petrol', 'manual', 'SMTST1200RA000029', 'A', 'red', 4.80),
('zero fx', 'ZRO-FX', 4, 10, 12999.00, 'electric off-road', 0, 2024, 0, 'electric', 'automatic', 'ZEROFX2024000030', 'A1', 'white', 4.45);
go

insert into dbo.suppliers (supplier_name, contact_person, phone, email, address, tax_id, rating) values
('moto import europe', 'hans mueller', '+49-555-0101', 'hans@motoimport.de', 'industriestr. 10, munich', 'DE123456789', 4.80),
('asia moto supply', 'wei chen', '+86-555-0102', 'wei@asiamoto.cn', '88 motor park, shanghai', 'CN987654321', 4.70),
('american bike wholesale', 'john smith', '+1-555-0103', 'john@abw.com', '500 highway rd, dallas', 'US112233445', 4.60),
('italian moto parts', 'marco rossi', '+39-555-0104', 'marco@imp.it', 'via moto 12, bologna', 'IT556677889', 4.85),
('nordic moto logistics', 'erik johansson', '+46-555-0105', 'erik@nml.se', 'harbor 3, stockholm', 'SE998877665', 4.50);
go

insert into dbo.supplier_motorcycles (supplier_id, motorcycle_id, supply_price, lead_time_days, min_order_qty)
select (motorcycle_id % 5) + 1, motorcycle_id, unit_price * 0.70, 10 + (motorcycle_id % 14), 2
from dbo.motorcycles;
go

insert into dbo.warehouses (warehouse_name, city, address, capacity_units, manager_name) values
('central showroom moscow', 'moscow', 'leningradsky pr. 39', 200, 'ivan petrov'),
('spb distribution center', 'saint petersburg', 'moskovsky pr. 100', 150, 'elena smirnova'),
('kazan regional warehouse', 'kazan', 'bauman st. 15', 100, 'dmitry kuznetsov'),
('novosibirsk depot', 'novosibirsk', 'krasniy pr. 50', 120, 'olga volkova');
go

insert into dbo.inventory (warehouse_id, motorcycle_id, quantity_on_hand, reorder_level, last_restocked_at)
select
    ((motorcycle_id - 1) % 4) + 1,
    motorcycle_id,
    3 + (motorcycle_id % 8),
    2 + (motorcycle_id % 3),
    dateadd(day, -(motorcycle_id % 30), sysutcdatetime())
from dbo.motorcycles;
go

insert into dbo.customers (first_name, last_name, email, phone, address, city, loyalty_points, referral_code, license_number) values
('alexey', 'ivanov', 'alexey.ivanov@mail.ru', '+7-900-111-0001', 'tverskaya 10', 'moscow', 120, 'REF-AI01', '77AB123456'),
('maria', 'petrova', 'maria.petrov@gmail.com', '+7-900-111-0002', 'nevsky 25', 'saint petersburg', 340, 'REF-MP02', '78CD234567'),
('sergey', 'sidorov', 'sergey.s@yandex.ru', '+7-900-111-0003', 'pushkin 5', 'kazan', 80, 'REF-SS03', '16EF345678'),
('elena', 'kozlova', 'elena.k@mail.ru', '+7-900-111-0004', 'sadovaya 8', 'moscow', 560, 'REF-EK04', '77GH456789'),
('dmitry', 'volkov', 'd.volkov@gmail.com', '+7-900-111-0005', 'lenina 44', 'novosibirsk', 45, 'REF-DV05', '54IJ567890'),
('anna', 'morozova', 'anna.m@mail.ru', '+7-900-111-0006', 'gorky 12', 'moscow', 210, 'REF-AM06', '77KL678901'),
('pavel', 'orlov', 'pavel.orlov@yandex.ru', '+7-900-111-0007', 'komsomol 3', 'saint petersburg', 95, 'REF-PO07', '78MN789012'),
('olga', 'lebedeva', 'olga.l@gmail.com', '+7-900-111-0008', 'central 19', 'kazan', 430, 'REF-OL08', '16OP890123'),
('nikita', 'sokolov', 'nikita.s@mail.ru', '+7-900-111-0009', 'park 7', 'moscow', 15, 'REF-NS09', '77QR901234'),
('irina', 'popova', 'irina.p@gmail.com', '+7-900-111-0010', 'river 2', 'novosibirsk', 275, 'REF-IP10', '54ST012345'),
('andrey', 'novikov', 'andrey.n@yandex.ru', '+7-900-111-0011', 'sun 11', 'moscow', 190, 'REF-AN11', '77UV123456'),
('tatyana', 'fedorova', 't.fedorova@mail.ru', '+7-900-111-0012', 'lake 6', 'saint petersburg', 620, 'REF-TF12', '78WX234567'),
('mikhail', 'egorov', 'm.egorov@gmail.com', '+7-900-111-0013', 'hill 14', 'kazan', 55, 'REF-ME13', '16YZ345678'),
('svetlana', 'romanova', 'svetlana.r@mail.ru', '+7-900-111-0014', 'forest 9', 'moscow', 310, 'REF-SR14', '77AB456789'),
('artem', 'vasiliev', 'artem.v@yandex.ru', '+7-900-111-0015', 'bridge 4', 'novosibirsk', 140, 'REF-AV15', '54CD567890'),
('yulia', 'pavlova', 'yulia.p@gmail.com', '+7-900-111-0016', 'garden 21', 'moscow', 480, 'REF-YP16', '77EF678901'),
('roman', 'semenov', 'roman.s@mail.ru', '+7-900-111-0017', 'star 33', 'saint petersburg', 70, 'REF-RS17', '78GH789012'),
('ekaterina', 'golubeva', 'ekaterina.g@yandex.ru', '+7-900-111-0018', 'wave 17', 'kazan', 390, 'REF-EG18', '16IJ890123'),
('vladimir', 'borisov', 'v.borisov@gmail.com', '+7-900-111-0019', 'field 2', 'moscow', 25, 'REF-VB19', '77KL901234'),
('natalia', 'komarova', 'natalia.k@mail.ru', '+7-900-111-0020', 'cloud 8', 'novosibirsk', 155, 'REF-NK20', '54MN012345'),
('igor', 'zaitsev', 'igor.z@yandex.ru', '+7-900-111-0021', 'stone 13', 'moscow', 220, 'REF-IZ21', '77OP123456'),
('polina', 'belova', 'polina.b@gmail.com', '+7-900-111-0022', 'meadow 5', 'saint petersburg', 105, 'REF-PB22', '78QR234567'),
('konstantin', 'tarasov', 'k.tarasov@mail.ru', '+7-900-111-0023', 'oak 18', 'kazan', 365, 'REF-KT23', '16ST345678'),
('alina', 'nikolaeva', 'alina.n@yandex.ru', '+7-900-111-0024', 'pine 27', 'moscow', 290, 'REF-AN24', '77UV456789'),
('maxim', 'frolov', 'maxim.f@gmail.com', '+7-900-111-0025', 'birch 1', 'novosibirsk', 175, 'REF-MF25', '54WX567890');
go

insert into dbo.employees (first_name, last_name, email, phone, job_title, hire_date, salary, department, certification) values
('admin', 'system', 'admin@motorcycle-shop.local', '+7-900-200-0001', 'system administrator', '2020-01-15', 120000, 'it', 'sql server admin'),
('olga', 'manager', 'manager@motorcycle-shop.local', '+7-900-200-0002', 'store manager', '2021-03-10', 95000, 'management', 'business management'),
('ivan', 'sales', 'sales1@motorcycle-shop.local', '+7-900-200-0003', 'sales consultant', '2022-06-01', 55000, 'sales', 'motorcycle sales cert'),
('kate', 'sales', 'sales2@motorcycle-shop.local', '+7-900-200-0004', 'sales consultant', '2022-08-20', 52000, 'sales', 'motorcycle sales cert'),
('denis', 'mechanic', 'mechanic@motorcycle-shop.local', '+7-900-200-0005', 'head mechanic', '2021-11-05', 65000, 'service', 'master mechanic'),
('sveta', 'support', 'support@motorcycle-shop.local', '+7-900-200-0006', 'customer support', '2023-02-14', 48000, 'support', 'customer service');
go

-- disable stock validation trigger during seed data load
disable trigger dbo.trg_order_items_validate_stock on dbo.order_items;
go

declare @i int = 1;
while @i <= 25
begin
    declare @cust int = ((@i - 1) % 25) + 1;
    declare @emp int = ((@i - 1) % 2) + 3;
    declare @disc decimal(5,2) = case when @i % 5 = 0 then 5.0 else 0 end;
    declare @oid int;

    insert into dbo.orders (customer_id, employee_id, order_date, status, discount_percent, notes, delivery_address, total_amount)
    values (
        @cust, @emp,
        dateadd(day, -@i, sysutcdatetime()),
        case @i % 6 when 0 then 'delivered' when 1 then 'pending' when 2 then 'confirmed' when 3 then 'paid' when 4 then 'shipped' else 'cancelled' end,
        @disc,
        concat('motorcycle order note #', @i),
        concat('delivery address for order ', @i),
        0
    );

    set @oid = scope_identity();

    declare @m1 int = ((@i * 2) % 30) + 1;
    declare @m2 int = ((@i * 3) % 30) + 1;

    insert into dbo.order_items (order_id, motorcycle_id, quantity, unit_price)
    select @oid, motorcycle_id, 1, unit_price
    from dbo.motorcycles where motorcycle_id in (@m1, @m2);

    update o
    set total_amount = sub.total * (1 - o.discount_percent / 100.0)
    from dbo.orders o
    cross apply (
        select sum(quantity * unit_price) as total
        from dbo.order_items where order_id = o.order_id
    ) sub
    where o.order_id = @oid;

    set @i = @i + 1;
end
go

enable trigger dbo.trg_order_items_validate_stock on dbo.order_items;
go

insert into dbo.payments (order_id, amount, payment_method, transaction_ref, status)
select
    order_id,
    total_amount,
    case order_id % 3 when 0 then 'card' when 1 then 'bank transfer' else 'cash' end,
    concat('TXN-', order_id, '-', abs(checksum(newid()))),
    case when status in ('paid','shipped','delivered') then 'completed' else 'pending' end
from dbo.orders
where status <> 'cancelled';
go

insert into dbo.service_appointments (customer_id, motorcycle_id, employee_id, appointment_date, service_type, description, estimated_cost, status)
select
    ((number - 1) % 25) + 1,
    ((number - 1) % 30) + 1,
    5,
    dateadd(day, number, sysutcdatetime()),
    case number % 4 when 0 then 'oil change' when 1 then 'tire replacement' when 2 then 'annual inspection' else 'brake service' end,
    concat('service appointment #', number),
    150.00 + (number * 25),
    'scheduled'
from master.dbo.spt_values
where type = 'p' and number between 1 and 20;
go

insert into dbo.motorcycle_reviews (motorcycle_id, customer_id, rating, review_text, is_verified)
select
    ((number - 1) % 30) + 1,
    ((number - 1) % 25) + 1,
    3 + (number % 3),
    concat('review for motorcycle ', ((number - 1) % 30) + 1, ' from customer ', number),
    case when number % 2 = 0 then 1 else 0 end
from master.dbo.spt_values
where type = 'p' and number between 1 and 30;
go

print 'motorcycle_shop_db deployed successfully.';
go
