SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET NOCOUNT ON;
GO
-- =============================================================================
-- SchemaForge Studio — Khulisa Commerce
-- Sample data for local development and demos
--
-- Run after 02–08 against a freshly created KhulisaCommerce database:
--   sqlcmd -S localhost -U sa -P <pwd> -C -I -d KhulisaCommerce -i backend/sql/seed/13_sample_data.sql
--
-- All names, emails and phone numbers are fictitious.
-- Order dates are relative to "now" so monthly analytics always have data.
-- =============================================================================

IF EXISTS (SELECT 1 FROM dbo.Customer)
BEGIN
    PRINT 'Sample data already present — skipping.';
    SET NOEXEC ON;
END
GO

BEGIN TRANSACTION;

-- ── Geography ───────────────────────────────────────────────────────────────
INSERT INTO dbo.Country (CountryCode, CountryName, CurrencyCode)
VALUES ('ZA', N'South Africa', 'ZAR');

INSERT INTO dbo.Province (CountryID, ProvinceCode, ProvinceName)
SELECT c.CountryID, v.Code, v.Name
FROM dbo.Country c
CROSS JOIN (VALUES ('GP', N'Gauteng'), ('WC', N'Western Cape'), ('KZN', N'KwaZulu-Natal'), ('EC', N'Eastern Cape')) v(Code, Name)
WHERE c.CountryCode = 'ZA';

INSERT INTO dbo.City (ProvinceID, CityName, PostalCode)
SELECT p.ProvinceID, v.City, v.Postal
FROM (VALUES
    ('GP',  N'Johannesburg',   '2001'),
    ('GP',  N'Pretoria',       '0002'),
    ('WC',  N'Cape Town',      '8001'),
    ('WC',  N'Stellenbosch',   '7600'),
    ('KZN', N'Durban',         '4001'),
    ('EC',  N'Gqeberha',       '6001')
) v(Prov, City, Postal)
JOIN dbo.Province p ON p.ProvinceCode = v.Prov;

-- ── Customers & addresses ──────────────────────────────────────────────────
INSERT INTO dbo.Customer (FirstName, LastName, Email, PhoneNumber, DateOfBirth, LoyaltyPoints)
VALUES
    (N'Thandiwe', N'Nkosi',     N'thandiwe.nkosi@example.com',   '0821110001', '1990-04-12', 120),
    (N'Pieter',   N'van Wyk',   N'pieter.vanwyk@example.com',    '0821110002', '1985-09-30',  45),
    (N'Ayesha',   N'Patel',     N'ayesha.patel@example.com',     '0821110003', '1993-01-18', 310),
    (N'Sipho',    N'Dlamini',   N'sipho.dlamini@example.com',    '0821110004', '1988-07-07',   0),
    (N'Lerato',   N'Mokoena',   N'lerato.mokoena@example.com',   '0821110005', '1996-11-23',  80),
    (N'James',    N'Botha',     N'james.botha@example.com',      '0821110006', '1979-03-02', 200),
    (N'Nomvula',  N'Zulu',      N'nomvula.zulu@example.com',     '0821110007', '2000-12-14',  15),
    (N'Kagiso',   N'Molefe',    N'kagiso.molefe@example.com',    '0821110008', '1991-06-05',  95);

INSERT INTO dbo.Address (CustomerID, CityID, AddressLine1, AddressType, IsDefault)
SELECT cu.CustomerID, ci.CityID, v.Line1, 'BOTH', 1
FROM (VALUES
    (N'thandiwe.nkosi@example.com', N'Johannesburg', N'12 Jan Smuts Ave, Rosebank'),
    (N'pieter.vanwyk@example.com',  N'Stellenbosch', N'4 Dorp St'),
    (N'ayesha.patel@example.com',   N'Durban',       N'88 Florida Rd, Morningside'),
    (N'sipho.dlamini@example.com',  N'Pretoria',     N'21 Church St, Hatfield'),
    (N'lerato.mokoena@example.com', N'Johannesburg', N'7 Vilakazi St, Soweto'),
    (N'james.botha@example.com',    N'Cape Town',    N'150 Long St'),
    (N'nomvula.zulu@example.com',   N'Durban',       N'3 Marine Pde'),
    (N'kagiso.molefe@example.com',  N'Gqeberha',     N'19 Main Rd, Walmer')
) v(Email, City, Line1)
JOIN dbo.Customer cu ON cu.Email = v.Email
JOIN dbo.City     ci ON ci.CityName = v.City;

-- ── Vendors, categories, products ─────────────────────────────────────────
INSERT INTO dbo.Vendor (VendorName, TradingName, Email, PhoneNumber, VATNumber, CommissionRate, IsVerified)
VALUES
    (N'Ubuntu Outdoor Gear (Pty) Ltd', N'Ubuntu Outdoor', N'sales@ubuntu-outdoor.example.com', '0110000001', '4000000001', 12.50, 1),
    (N'Cape Kitchen Co',               N'Cape Kitchen',   N'hello@capekitchen.example.com',    '0210000002', '4000000002', 10.00, 1),
    (N'Joburg Tech Supplies',          N'JTS',            N'orders@jts.example.com',           '0110000003', '4000000003',  8.00, 1);

INSERT INTO dbo.Category (ParentCategoryID, CategoryName, CategorySlug, SortOrder)
VALUES (NULL, N'Outdoor', 'outdoor', 1), (NULL, N'Kitchen', 'kitchen', 2), (NULL, N'Electronics', 'electronics', 3);

INSERT INTO dbo.Product (VendorID, CategoryID, ProductName, ProductSlug, Description, BasePrice)
SELECT ve.VendorID, ca.CategoryID, v.Name, v.Slug, v.Descr, v.Price
FROM (VALUES
    (N'Ubuntu Outdoor', 'outdoor',     N'Drakensberg 2-Person Tent',  'drakensberg-2p-tent',   N'Lightweight 3-season tent.',      2499.00),
    (N'Ubuntu Outdoor', 'outdoor',     N'Karoo Hiking Backpack 45L',  'karoo-backpack-45l',    N'Ventilated back panel, rain cover.', 1299.00),
    (N'Cape Kitchen',   'kitchen',     N'Cast Iron Potjie No. 3',     'cast-iron-potjie-3',    N'Traditional three-legged pot.',     649.00),
    (N'Cape Kitchen',   'kitchen',     N'Rooibos Espresso Set',       'rooibos-espresso-set',  N'Stovetop brewer and two cups.',     389.00),
    (N'JTS',            'electronics', N'Solar Power Bank 20000mAh',  'solar-power-bank-20k',  N'Load-shedding ready.',              799.00),
    (N'JTS',            'electronics', N'Wireless Earbuds Pro',       'wireless-earbuds-pro',  N'ANC, 30h battery.',                1499.00)
) v(Trading, CatSlug, Name, Slug, Descr, Price)
JOIN dbo.Vendor   ve ON ve.TradingName  = v.Trading
JOIN dbo.Category ca ON ca.CategorySlug = v.CatSlug;

INSERT INTO dbo.ProductVariant (ProductID, SKU, SizeName, ColourName, PriceAdjustment, WeightKg)
SELECT p.ProductID, v.SKU, v.Size, v.Colour, v.Adj, v.Kg
FROM (VALUES
    ('drakensberg-2p-tent',  'TENT-DRK-2P-GRN', NULL, N'Green',  0.00,  2.100),
    ('drakensberg-2p-tent',  'TENT-DRK-2P-ORG', NULL, N'Orange', 0.00,  2.100),
    ('karoo-backpack-45l',   'PACK-KAR-45-BLK', N'45L', N'Black', 0.00, 1.300),
    ('cast-iron-potjie-3',   'POT-CI-NO3',      N'No. 3', NULL,   0.00, 7.500),
    ('rooibos-espresso-set', 'ESP-RB-SET',      NULL, N'Red',    0.00,  0.900),
    ('solar-power-bank-20k', 'PWR-SOL-20K',     NULL, N'Black',  0.00,  0.450),
    ('wireless-earbuds-pro', 'EAR-WL-PRO-WHT',  NULL, N'White',  0.00,  0.060),
    ('wireless-earbuds-pro', 'EAR-WL-PRO-BLK',  NULL, N'Black', 50.00,  0.060)
) v(Slug, SKU, Size, Colour, Adj, Kg)
JOIN dbo.Product p ON p.ProductSlug = v.Slug;

-- ── Warehouses & stock ────────────────────────────────────────────────────
INSERT INTO dbo.Warehouse (WarehouseName, CityID, AddressLine)
SELECT v.Name, c.CityID, v.Line
FROM (VALUES (N'JHB Central DC', N'Johannesburg', N'1 Industria Rd'),
             (N'Cape Town DC',   N'Cape Town',    N'22 Montague Dr')) v(Name, City, Line)
JOIN dbo.City c ON c.CityName = v.City;

-- A few variants sit below their reorder point so /api/Inventory/low-stock has rows.
INSERT INTO dbo.StockLevel (WarehouseID, VariantID, QuantityOnHand, ReorderPoint)
SELECT w.WarehouseID, pv.VariantID,
       CASE WHEN pv.SKU IN ('POT-CI-NO3', 'EAR-WL-PRO-BLK') THEN 4
            WHEN w.WarehouseName = N'Cape Town DC' AND pv.SKU = 'TENT-DRK-2P-ORG' THEN 2
            ELSE 60 END,
       10
FROM dbo.Warehouse w
CROSS JOIN dbo.ProductVariant pv;

-- ── Discounts & couriers ──────────────────────────────────────────────────
INSERT INTO dbo.Discount (DiscountCode, DiscountType, DiscountValue, MinOrderValue, MaxUsageCount, UsageCount, ValidFrom, ValidTo)
VALUES ('WELCOME10', 'PERCENTAGE', 10.00, 300.00, 1000, 2, DATEADD(MONTH, -12, SYSUTCDATETIME()), DATEADD(MONTH, 12, SYSUTCDATETIME())),
       ('BRAAI50',   'FIXED_AMOUNT', 50.00, 500.00, 500, 1, DATEADD(MONTH, -12, SYSUTCDATETIME()), NULL);

INSERT INTO dbo.Courier (CourierName, TrackingUrlTemplate)
VALUES (N'The Courier Guy', N'https://track.example.com/tcg/{tracking}'),
       (N'Pargo',           N'https://track.example.com/pargo/{tracking}');

-- ── Orders ────────────────────────────────────────────────────────────────
-- Orders spread over the last ~5 months. Totals are filled in from the lines below.
DECLARE @Orders TABLE (Seq INT PRIMARY KEY, Email NVARCHAR(254), Status VARCHAR(30), DaysAgo INT, DiscountCode VARCHAR(50), Shipping DECIMAL(10,2));
INSERT INTO @Orders VALUES
    ( 1, N'thandiwe.nkosi@example.com', 'DELIVERED',  150, NULL,        99.00),
    ( 2, N'pieter.vanwyk@example.com',  'DELIVERED',  132, 'WELCOME10', 99.00),
    ( 3, N'ayesha.patel@example.com',   'DELIVERED',  118, NULL,         0.00),
    ( 4, N'james.botha@example.com',    'DELIVERED',  101, 'BRAAI50',   99.00),
    ( 5, N'lerato.mokoena@example.com', 'REFUNDED',    88, NULL,        99.00),
    ( 6, N'thandiwe.nkosi@example.com', 'DELIVERED',   74, NULL,         0.00),
    ( 7, N'kagiso.molefe@example.com',  'DELIVERED',   60, 'WELCOME10', 99.00),
    ( 8, N'sipho.dlamini@example.com',  'CANCELLED',   47, NULL,        99.00),
    ( 9, N'ayesha.patel@example.com',   'DELIVERED',   35, NULL,         0.00),
    (10, N'nomvula.zulu@example.com',   'SHIPPED',     12, NULL,        99.00),
    (11, N'james.botha@example.com',    'PROCESSING',   5, NULL,         0.00),
    (12, N'lerato.mokoena@example.com', 'CONFIRMED',    2, NULL,        99.00),
    (13, N'pieter.vanwyk@example.com',  'PENDING',      0, NULL,        99.00);

DECLARE @Lines TABLE (Seq INT, SKU VARCHAR(100), Qty INT);
INSERT INTO @Lines VALUES
    ( 1, 'TENT-DRK-2P-GRN', 1), ( 1, 'PACK-KAR-45-BLK', 1),
    ( 2, 'POT-CI-NO3', 1),      ( 2, 'ESP-RB-SET', 2),
    ( 3, 'EAR-WL-PRO-WHT', 2),
    ( 4, 'POT-CI-NO3', 1),      ( 4, 'PWR-SOL-20K', 1),
    ( 5, 'PWR-SOL-20K', 1),
    ( 6, 'EAR-WL-PRO-BLK', 1),  ( 6, 'ESP-RB-SET', 1),
    ( 7, 'TENT-DRK-2P-ORG', 1),
    ( 8, 'PACK-KAR-45-BLK', 1),
    ( 9, 'PWR-SOL-20K', 3),     ( 9, 'TENT-DRK-2P-GRN', 1),
    (10, 'ESP-RB-SET', 1),      (10, 'POT-CI-NO3', 1),
    (11, 'EAR-WL-PRO-WHT', 1),  (11, 'PACK-KAR-45-BLK', 1),
    (12, 'TENT-DRK-2P-GRN', 1),
    (13, 'PWR-SOL-20K', 2);

DECLARE @Map TABLE (Seq INT PRIMARY KEY, OrderID INT);

MERGE dbo.[Order] AS tgt
USING (
    SELECT o.Seq, cu.CustomerID, a.AddressID, d.DiscountID, o.Status, o.Shipping,
           DATEADD(DAY, -o.DaysAgo, SYSUTCDATETIME()) AS PlacedAt
    FROM @Orders o
    JOIN dbo.Customer cu ON cu.Email = o.Email
    JOIN dbo.Address  a  ON a.CustomerID = cu.CustomerID AND a.IsDefault = 1
    LEFT JOIN dbo.Discount d ON d.DiscountCode = o.DiscountCode
) AS src
ON 1 = 0
WHEN NOT MATCHED THEN
    INSERT (CustomerID, ShippingAddressID, DiscountID, OrderStatus, SubtotalAmount, DiscountAmount, ShippingAmount, TotalAmount, PlacedAt, UpdatedAt)
    VALUES (src.CustomerID, src.AddressID, src.DiscountID, src.Status, 0, 0, src.Shipping, 0, src.PlacedAt, src.PlacedAt)
OUTPUT src.Seq, inserted.OrderID INTO @Map (Seq, OrderID);

INSERT INTO dbo.OrderLine (OrderID, VariantID, Quantity, UnitPrice)
SELECT m.OrderID, pv.VariantID, l.Qty, p.BasePrice + pv.PriceAdjustment
FROM @Lines l
JOIN @Map m               ON m.Seq = l.Seq
JOIN dbo.ProductVariant pv ON pv.SKU = l.SKU
JOIN dbo.Product p         ON p.ProductID = pv.ProductID;

-- Subtotal from lines, then discount, then total
UPDATE o
SET SubtotalAmount = s.Subtotal,
    DiscountAmount = CASE d.DiscountType
                        WHEN 'PERCENTAGE'   THEN ROUND(s.Subtotal * d.DiscountValue / 100, 2)
                        WHEN 'FIXED_AMOUNT' THEN d.DiscountValue
                        ELSE 0 END
FROM dbo.[Order] o
JOIN (SELECT OrderID, SUM(LineTotal) AS Subtotal FROM dbo.OrderLine GROUP BY OrderID) s ON s.OrderID = o.OrderID
LEFT JOIN dbo.Discount d ON d.DiscountID = o.DiscountID;

UPDATE dbo.[Order]
SET TotalAmount = SubtotalAmount - DiscountAmount + ShippingAmount;

-- ── Payments & shipments ──────────────────────────────────────────────────
INSERT INTO dbo.Payment (OrderID, PaymentMethod, PaymentStatus, Amount, GatewayRef, PaidAt)
SELECT o.OrderID,
       CASE o.OrderID % 3 WHEN 0 THEN 'CREDIT_CARD' WHEN 1 THEN 'INSTANT_EFT' ELSE 'SNAPSCAN' END,
       CASE o.OrderStatus WHEN 'PENDING' THEN 'PENDING'
                          WHEN 'CANCELLED' THEN 'FAILED'
                          WHEN 'REFUNDED' THEN 'REFUNDED'
                          ELSE 'CAPTURED' END,
       o.TotalAmount,
       CONCAT('GW-', FORMAT(o.OrderID, '000000')),
       CASE WHEN o.OrderStatus IN ('PENDING', 'CANCELLED') THEN NULL ELSE o.PlacedAt END
FROM dbo.[Order] o;

INSERT INTO dbo.Shipment (OrderID, CourierID, TrackingNumber, ShipmentStatus, EstimatedDelivery, ActualDelivery)
SELECT o.OrderID,
       (SELECT MIN(CourierID) FROM dbo.Courier),
       CONCAT('TCG', FORMAT(o.OrderID, '0000000')),
       CASE o.OrderStatus WHEN 'DELIVERED' THEN 'DELIVERED' WHEN 'REFUNDED' THEN 'RETURNED' ELSE 'IN_TRANSIT' END,
       CAST(DATEADD(DAY, 3, o.PlacedAt) AS DATE),
       CASE WHEN o.OrderStatus IN ('DELIVERED', 'REFUNDED') THEN DATEADD(DAY, 3, o.PlacedAt) END
FROM dbo.[Order] o
WHERE o.OrderStatus IN ('SHIPPED', 'DELIVERED', 'REFUNDED');

COMMIT TRANSACTION;

PRINT 'Sample data loaded: 8 customers, 6 products, 8 variants, 13 orders.';
GO

SET NOEXEC OFF;
GO
