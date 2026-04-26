-- ============================================================
--  RestaurantAPI  –  SQL Server (SSMS) Script
--  Generated for: ASP.NET Core 8 / EF Core project
--  Author : IT Step Final Project
--  Usage  : Run in SSMS against a SQL Server instance
-- ============================================================

-- ============================================================
-- SECTION 1 : CREATE DATABASE
-- ============================================================
USE master;
GO

IF DB_ID('RestaurantDB') IS NOT NULL
BEGIN
    ALTER DATABASE RestaurantDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE RestaurantDB;
END
GO

CREATE DATABASE RestaurantDB
    COLLATE Latin1_General_CI_AS;
GO

USE RestaurantDB;
GO

PRINT '✅ Database RestaurantDB created.';
GO

-- ============================================================
-- SECTION 2 : CREATE TABLES
-- ============================================================

-- ── Categories ───────────────────────────────────────────────
CREATE TABLE Categories (
    Id          INT            NOT NULL IDENTITY(1,1) PRIMARY KEY,
    Name        NVARCHAR(100)  NOT NULL,
    Description NVARCHAR(500)  NULL,
    ImageUrl    NVARCHAR(MAX)  NULL,
    CreatedAt   DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),
    UpdatedAt   DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

-- ── Users ────────────────────────────────────────────────────
CREATE TABLE Users (
    Id           INT            NOT NULL IDENTITY(1,1) PRIMARY KEY,
    FullName     NVARCHAR(100)  NOT NULL,
    Email        NVARCHAR(200)  NOT NULL,
    PasswordHash NVARCHAR(MAX)  NOT NULL,
    Phone        NVARCHAR(20)   NOT NULL DEFAULT '',
    Role         NVARCHAR(50)   NOT NULL DEFAULT 'Customer',   -- 'Admin' | 'Customer'
    CreatedAt    DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),
    UpdatedAt    DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT UQ_Users_Email UNIQUE (Email)
);
GO

-- ── Dishes ───────────────────────────────────────────────────
CREATE TABLE Dishes (
    Id             INT             NOT NULL IDENTITY(1,1) PRIMARY KEY,
    Name           NVARCHAR(200)   NOT NULL,
    Description    NVARCHAR(1000)  NULL,
    Price          DECIMAL(10,2)   NOT NULL,
    ImageUrl       NVARCHAR(MAX)   NULL,
    SpicinessLevel INT             NOT NULL DEFAULT 0,    -- 0-4
    IsNutty        BIT             NOT NULL DEFAULT 0,
    IsVegetarian   BIT             NOT NULL DEFAULT 0,
    IsAvailable    BIT             NOT NULL DEFAULT 1,
    CategoryId     INT             NOT NULL,
    CreatedAt      DATETIME2       NOT NULL DEFAULT SYSUTCDATETIME(),
    UpdatedAt      DATETIME2       NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT FK_Dishes_Categories FOREIGN KEY (CategoryId)
        REFERENCES Categories (Id)
        ON DELETE RESTRICT,

    CONSTRAINT CK_Dishes_SpicinessLevel CHECK (SpicinessLevel BETWEEN 0 AND 4),
    CONSTRAINT CK_Dishes_Price          CHECK (Price > 0)
);
GO

-- ── Orders ───────────────────────────────────────────────────
-- OrderStatus enum: 0=Pending 1=Confirmed 2=Preparing 3=Ready 4=Delivered 5=Cancelled
CREATE TABLE Orders (
    Id              INT            NOT NULL IDENTITY(1,1) PRIMARY KEY,
    UserId          INT            NOT NULL,
    Status          INT            NOT NULL DEFAULT 0,
    TotalAmount     DECIMAL(10,2)  NOT NULL DEFAULT 0,
    DeliveryAddress NVARCHAR(500)  NULL,
    Notes           NVARCHAR(500)  NULL,
    CreatedAt       DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),
    UpdatedAt       DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT FK_Orders_Users FOREIGN KEY (UserId)
        REFERENCES Users (Id)
        ON DELETE NO ACTION,

    CONSTRAINT CK_Orders_Status CHECK (Status BETWEEN 0 AND 5)
);
GO

-- ── OrderItems ───────────────────────────────────────────────
CREATE TABLE OrderItems (
    Id        INT            NOT NULL IDENTITY(1,1) PRIMARY KEY,
    OrderId   INT            NOT NULL,
    DishId    INT            NOT NULL,
    Quantity  INT            NOT NULL,
    UnitPrice DECIMAL(10,2)  NOT NULL,
    SubTotal  DECIMAL(10,2)  NOT NULL,
    CreatedAt DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),
    UpdatedAt DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderId)
        REFERENCES Orders (Id)
        ON DELETE CASCADE,

    CONSTRAINT FK_OrderItems_Dishes FOREIGN KEY (DishId)
        REFERENCES Dishes (Id)
        ON DELETE NO ACTION,

    CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity BETWEEN 1 AND 100)
);
GO

PRINT '✅ All tables created.';
GO

-- ============================================================
-- SECTION 3 : INDEXES
-- ============================================================
CREATE UNIQUE INDEX IX_Users_Email
    ON Users (Email);

CREATE INDEX IX_Dishes_CategoryId
    ON Dishes (CategoryId);

CREATE INDEX IX_Dishes_IsAvailable
    ON Dishes (IsAvailable);

CREATE INDEX IX_Orders_UserId
    ON Orders (UserId);

CREATE INDEX IX_Orders_Status
    ON Orders (Status);

CREATE INDEX IX_OrderItems_OrderId
    ON OrderItems (OrderId);

CREATE INDEX IX_OrderItems_DishId
    ON OrderItems (DishId);
GO

PRINT '✅ Indexes created.';
GO

-- ============================================================
-- SECTION 4 : SEED DATA
-- ============================================================

-- Disable IDENTITY_INSERT so we can set explicit IDs (matching EF seed)
SET IDENTITY_INSERT Categories ON;
INSERT INTO Categories (Id, Name, Description, CreatedAt, UpdatedAt) VALUES
(1, 'Salads',           'Fresh and healthy salads',  '2025-01-01', '2025-01-01'),
(2, 'Soups',            'Hot and cold soups',        '2025-01-01', '2025-01-01'),
(3, 'Chicken-Dishes',   'Delicious chicken meals',   '2025-01-01', '2025-01-01'),
(4, 'Beef-Dishes',      'Premium beef dishes',       '2025-01-01', '2025-01-01'),
(5, 'Seafood-Dishes',   'Fresh seafood',             '2025-01-01', '2025-01-01'),
(6, 'Vegetable-Dishes', 'Vegetable based meals',     '2025-01-01', '2025-01-01'),
(7, 'Bits&Bites',       'Appetizers and snacks',     '2025-01-01', '2025-01-01'),
(8, 'On-The-Side',      'Side dishes',               '2025-01-01', '2025-01-01');
SET IDENTITY_INSERT Categories OFF;
GO

SET IDENTITY_INSERT Dishes ON;
INSERT INTO Dishes (Id, Name, Description, Price, SpicinessLevel, IsNutty, IsVegetarian, IsAvailable, CategoryId, CreatedAt, UpdatedAt) VALUES
(1,  'Caesar Salad',        'Classic caesar with croutons',    12.50, 0, 0, 1, 1, 1, '2025-01-01', '2025-01-01'),
(2,  'Greek Salad',         'Tomato, cucumber, feta',          11.00, 0, 0, 1, 1, 1, '2025-01-01', '2025-01-01'),
(3,  'Walnut Salad',        'Mixed greens with walnuts',       13.00, 0, 1, 1, 1, 1, '2025-01-01', '2025-01-01'),
(4,  'Tomato Soup',         'Creamy tomato bisque',             8.50, 1, 0, 1, 1, 2, '2025-01-01', '2025-01-01'),
(5,  'Spicy Chicken Soup',  'Hot and spicy chicken broth',      9.50, 3, 0, 0, 1, 2, '2025-01-01', '2025-01-01'),
(6,  'Grilled Chicken',     'Herb marinated grilled chicken',  16.00, 1, 0, 0, 1, 3, '2025-01-01', '2025-01-01'),
(7,  'Spicy Chicken Wings', 'Buffalo style chicken wings',     14.00, 4, 0, 0, 1, 3, '2025-01-01', '2025-01-01'),
(8,  'Ribeye Steak',        '12oz prime ribeye',               28.00, 0, 0, 0, 1, 4, '2025-01-01', '2025-01-01'),
(9,  'Beef Burger',         'Classic smash burger',            15.00, 2, 0, 0, 1, 4, '2025-01-01', '2025-01-01'),
(10, 'Grilled Salmon',      'Atlantic salmon fillet',          22.00, 0, 0, 0, 1, 5, '2025-01-01', '2025-01-01'),
(11, 'Shrimp Pasta',        'Garlic butter shrimp linguine',   19.00, 2, 0, 0, 1, 5, '2025-01-01', '2025-01-01'),
(12, 'Stuffed Peppers',     'Bell peppers with rice and veggies',13.50,1,0, 1, 1, 6, '2025-01-01', '2025-01-01'),
(13, 'Spring Rolls',        'Crispy vegetable spring rolls',    9.00, 1, 0, 1, 1, 7, '2025-01-01', '2025-01-01'),
(14, 'Nachos',              'Loaded nachos with cheese',       10.50, 2, 0, 1, 1, 7, '2025-01-01', '2025-01-01'),
(15, 'French Fries',        'Crispy golden fries',              5.50, 0, 0, 1, 1, 8, '2025-01-01', '2025-01-01'),
(16, 'Garlic Bread',        'Toasted garlic bread slices',      4.50, 0, 0, 1, 1, 8, '2025-01-01', '2025-01-01');
SET IDENTITY_INSERT Dishes OFF;
GO

-- Admin user  (password hash = BCrypt of "Admin@123")
-- NOTE: BCrypt hashes are salted – the hash below is one valid example.
--       If you need a fresh hash, run the app once (EF seed creates it)
--       or use an online BCrypt generator.
SET IDENTITY_INSERT Users ON;
INSERT INTO Users (Id, FullName, Email, PasswordHash, Phone, Role, CreatedAt, UpdatedAt)
VALUES (1,
        'Admin User',
        'admin@restaurant.com',
        '$2a$11$bHxY5KFv5EEcFJaeTb9eYuJe0Rr3ZgwnHqfh0QYQO1RKs2BhfkCDy',
        '+995555000001',
        'Admin',
        '2025-01-01',
        '2025-01-01');
SET IDENTITY_INSERT Users OFF;
GO

PRINT '✅ Seed data inserted.';
GO

-- ============================================================
-- SECTION 5 : USEFUL QUERIES  (run individually in SSMS)
-- ============================================================

-- ── 5.1  View all dishes with their category ────────────────
SELECT
    d.Id,
    d.Name            AS DishName,
    c.Name            AS Category,
    d.Price,
    d.SpicinessLevel,
    d.IsVegetarian,
    d.IsNutty,
    d.IsAvailable
FROM Dishes d
INNER JOIN Categories c ON c.Id = d.CategoryId
ORDER BY c.Name, d.Name;
GO

-- ── 5.2  View all orders with user info and status label ─────
SELECT
    o.Id              AS OrderId,
    u.FullName,
    u.Email,
    CASE o.Status
        WHEN 0 THEN 'Pending'
        WHEN 1 THEN 'Confirmed'
        WHEN 2 THEN 'Preparing'
        WHEN 3 THEN 'Ready'
        WHEN 4 THEN 'Delivered'
        WHEN 5 THEN 'Cancelled'
    END               AS Status,
    o.TotalAmount,
    o.DeliveryAddress,
    o.CreatedAt
FROM Orders o
INNER JOIN Users u ON u.Id = o.UserId
ORDER BY o.CreatedAt DESC;
GO

-- ── 5.3  Order details – items inside each order ─────────────
SELECT
    oi.OrderId,
    d.Name            AS Dish,
    oi.Quantity,
    oi.UnitPrice,
    oi.SubTotal
FROM OrderItems oi
INNER JOIN Dishes d ON d.Id = oi.DishId
ORDER BY oi.OrderId;
GO

-- ── 5.4  Revenue per category ────────────────────────────────
SELECT
    c.Name                      AS Category,
    COUNT(DISTINCT o.Id)        AS TotalOrders,
    SUM(oi.Quantity)            AS TotalItemsSold,
    SUM(oi.SubTotal)            AS TotalRevenue
FROM OrderItems oi
INNER JOIN Dishes   d ON d.Id = oi.DishId
INNER JOIN Categories c ON c.Id = d.CategoryId
INNER JOIN Orders   o ON o.Id = oi.OrderId
WHERE o.Status != 5                         -- exclude Cancelled
GROUP BY c.Name
ORDER BY TotalRevenue DESC;
GO

-- ── 5.5  Top 5 best-selling dishes ───────────────────────────
SELECT TOP 5
    d.Name,
    SUM(oi.Quantity)  AS TotalSold,
    SUM(oi.SubTotal)  AS Revenue
FROM OrderItems oi
INNER JOIN Dishes d ON d.Id = oi.DishId
GROUP BY d.Name
ORDER BY TotalSold DESC;
GO

-- ── 5.6  Customer order history (replace email as needed) ────
SELECT
    o.Id          AS OrderId,
    o.Status,
    o.TotalAmount,
    o.CreatedAt
FROM Orders o
INNER JOIN Users u ON u.Id = o.UserId
WHERE u.Email = 'customer@example.com'
ORDER BY o.CreatedAt DESC;
GO

-- ── 5.7  Dishes available by category ────────────────────────
SELECT
    c.Name        AS Category,
    COUNT(*)      AS AvailableDishes
FROM Dishes d
INNER JOIN Categories c ON c.Id = d.CategoryId
WHERE d.IsAvailable = 1
GROUP BY c.Name
ORDER BY c.Name;
GO

-- ── 5.8  All users and their order count ─────────────────────
SELECT
    u.Id,
    u.FullName,
    u.Email,
    u.Role,
    COUNT(o.Id)   AS OrderCount
FROM Users u
LEFT JOIN Orders o ON o.UserId = u.Id
GROUP BY u.Id, u.FullName, u.Email, u.Role
ORDER BY OrderCount DESC;
GO

-- ── 5.9  Update order status (example) ──────────────────────
-- UPDATE Orders SET Status = 1, UpdatedAt = SYSUTCDATETIME()
-- WHERE Id = 1;

-- ── 5.10 Delete a test order (cascade removes OrderItems) ────
-- DELETE FROM Orders WHERE Id = 99;

PRINT '✅ Script completed successfully.';
GO
