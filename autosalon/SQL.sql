
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

/*1. СОЗДАНИЕ БАЗЫ ДАННЫХ*/

IF DB_ID(N'AutoSalonDB') IS NULL
BEGIN
    CREATE DATABASE AutoSalonDB;
END;
GO

USE AutoSalonDB;
GO

/* 2. СОЗДАНИЕ ОСНОВНЫХ ТАБЛИЦ*/


/* 1. CUSTOMERS — КЛИЕНТЫ */

CREATE TABLE dbo.Customers
(
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    MiddleName NVARCHAR(50) NULL,
    Phone NVARCHAR(20) NOT NULL UNIQUE,
    Email NVARCHAR(100) NULL UNIQUE,
    RegistrationDate DATE NOT NULL
        DEFAULT CAST(GETDATE() AS DATE),

    CONSTRAINT CK_Customers_Email
        CHECK (Email IS NULL OR Email LIKE '%_@_%._%')
);
GO


/* 2. EMPLOYEES — СОТРУДНИКИ */

CREATE TABLE dbo.Employees
(
    EmployeeID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    MiddleName NVARCHAR(50) NULL,
    Position NVARCHAR(60) NOT NULL,
    Phone NVARCHAR(20) NOT NULL UNIQUE,
    Salary DECIMAL(12,2) NOT NULL,

    CONSTRAINT CK_Employees_Salary
        CHECK (Salary >= 0)
);
GO


/* 3. BRANDS — МАРКИ АВТОМОБИЛЕЙ */

CREATE TABLE dbo.Brands
(
    BrandID INT IDENTITY(1,1) PRIMARY KEY,
    BrandName NVARCHAR(60) NOT NULL UNIQUE,
    Country NVARCHAR(60) NOT NULL
);
GO


/* 4. CARMODELS — МОДЕЛИ АВТОМОБИЛЕЙ */

CREATE TABLE dbo.CarModels
(
    ModelID INT IDENTITY(1,1) PRIMARY KEY,
    BrandID INT NOT NULL,
    ModelName NVARCHAR(60) NOT NULL,
    BodyType NVARCHAR(40) NOT NULL,

    CONSTRAINT FK_CarModels_Brands
        FOREIGN KEY (BrandID)
        REFERENCES dbo.Brands(BrandID),

    CONSTRAINT UQ_CarModels
        UNIQUE (BrandID, ModelName)
);
GO


/* 5. CARS — АВТОМОБИЛИ */

CREATE TABLE dbo.Cars
(
    CarID INT IDENTITY(1,1) PRIMARY KEY,
    ModelID INT NOT NULL,
    VIN NVARCHAR(17) NOT NULL UNIQUE,
    ManufactureYear SMALLINT NOT NULL,
    Color NVARCHAR(30) NOT NULL,
    Mileage INT NOT NULL DEFAULT 0,
    Price DECIMAL(12,2) NOT NULL,
    CarStatus NVARCHAR(20) NOT NULL DEFAULT N'В наличии',

    CONSTRAINT FK_Cars_CarModels
        FOREIGN KEY (ModelID)
        REFERENCES dbo.CarModels(ModelID),

    CONSTRAINT CK_Cars_Year
        CHECK (ManufactureYear BETWEEN 1980 AND 2100),

    CONSTRAINT CK_Cars_Mileage
        CHECK (Mileage >= 0),

    CONSTRAINT CK_Cars_Price
        CHECK (Price > 0),

    CONSTRAINT CK_Cars_Status
        CHECK (CarStatus IN
            (N'В наличии', N'Продан', N'На обслуживании'))
);
GO


/* 6. SUPPLIERS — ПОСТАВЩИКИ ЗАПЧАСТЕЙ */

CREATE TABLE dbo.Suppliers
(
    SupplierID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20) NOT NULL,
    Email NVARCHAR(100) NULL,
    Address NVARCHAR(200) NOT NULL
);
GO


/* 7. SPAREPARTS — ЗАПАСНЫЕ ЧАСТИ */

CREATE TABLE dbo.SpareParts
(
    PartID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierID INT NOT NULL,
    PartName NVARCHAR(100) NOT NULL,
    ArticleNumber NVARCHAR(50) NOT NULL UNIQUE,
    PurchasePrice DECIMAL(10,2) NOT NULL,
    SellingPrice DECIMAL(10,2) NOT NULL,
    QuantityInStock INT NOT NULL DEFAULT 0,
    MinimumQuantity INT NOT NULL DEFAULT 5,

    CONSTRAINT FK_SpareParts_Suppliers
        FOREIGN KEY (SupplierID)
        REFERENCES dbo.Suppliers(SupplierID),

    CONSTRAINT CK_SpareParts_PurchasePrice
        CHECK (PurchasePrice >= 0),

    CONSTRAINT CK_SpareParts_SellingPrice
        CHECK (SellingPrice >= PurchasePrice),

    CONSTRAINT CK_SpareParts_Quantity
        CHECK (QuantityInStock >= 0),

    CONSTRAINT CK_SpareParts_MinimumQuantity
        CHECK (MinimumQuantity >= 0)
);
GO


/* 8. PAYMENTMETHODS — СПОСОБЫ ОПЛАТЫ */

CREATE TABLE dbo.PaymentMethods
(
    PaymentMethodID INT IDENTITY(1,1) PRIMARY KEY,
    MethodName NVARCHAR(50) NOT NULL UNIQUE
);
GO


/* 9. SALES — ПРОДАЖИ */

CREATE TABLE dbo.Sales
(
    SaleID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    EmployeeID INT NOT NULL,
    PaymentMethodID INT NOT NULL,
    SaleDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    Discount DECIMAL(5,2) NOT NULL DEFAULT 0,

    CONSTRAINT FK_Sales_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES dbo.Customers(CustomerID),

    CONSTRAINT FK_Sales_Employees
        FOREIGN KEY (EmployeeID)
        REFERENCES dbo.Employees(EmployeeID),

    CONSTRAINT FK_Sales_PaymentMethods
        FOREIGN KEY (PaymentMethodID)
        REFERENCES dbo.PaymentMethods(PaymentMethodID),

    CONSTRAINT CK_Sales_Discount
        CHECK (Discount BETWEEN 0 AND 100)
);
GO


/* 10. SALEITEMS — АВТОМОБИЛИ В ПРОДАЖАХ */

CREATE TABLE dbo.SaleItems
(
    SaleItemID INT IDENTITY(1,1) PRIMARY KEY,
    SaleID INT NOT NULL,
    CarID INT NOT NULL,
    SalePrice DECIMAL(12,2) NOT NULL,

    CONSTRAINT FK_SaleItems_Sales
        FOREIGN KEY (SaleID)
        REFERENCES dbo.Sales(SaleID),

    CONSTRAINT FK_SaleItems_Cars
        FOREIGN KEY (CarID)
        REFERENCES dbo.Cars(CarID),

    CONSTRAINT UQ_SaleItems_Car
        UNIQUE (CarID),

    CONSTRAINT CK_SaleItems_Price
        CHECK (SalePrice > 0)
);
GO


/* 11. SERVICEORDERS — ЗАКАЗЫ НА ОБСЛУЖИВАНИЕ */

CREATE TABLE dbo.ServiceOrders
(
    ServiceOrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    CarID INT NOT NULL,
    EmployeeID INT NOT NULL,
    ServiceDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CompletionDate DATETIME2 NULL,
    StatusID INT NOT NULL,
    Description NVARCHAR(500) NOT NULL,
    LaborCost DECIMAL(10,2) NOT NULL DEFAULT 0,

    CONSTRAINT FK_ServiceOrders_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES dbo.Customers(CustomerID),

    CONSTRAINT FK_ServiceOrders_Cars
        FOREIGN KEY (CarID)
        REFERENCES dbo.Cars(CarID),

    CONSTRAINT FK_ServiceOrders_Employees
        FOREIGN KEY (EmployeeID)
        REFERENCES dbo.Employees(EmployeeID),

    CONSTRAINT CK_ServiceOrders_LaborCost
        CHECK (LaborCost >= 0),

    CONSTRAINT CK_ServiceOrders_Dates
        CHECK (CompletionDate IS NULL OR CompletionDate >= ServiceDate)
);
GO


/* 12. SERVICEORDERPARTS — ЗАПЧАСТИ ДЛЯ РЕМОНТА */

CREATE TABLE dbo.ServiceOrderParts
(
    ServiceOrderPartID INT IDENTITY(1,1) PRIMARY KEY,
    ServiceOrderID INT NOT NULL,
    PartID INT NOT NULL,
    Quantity INT NOT NULL,
    PartPrice DECIMAL(10,2) NOT NULL,

    CONSTRAINT FK_ServiceOrderParts_ServiceOrders
        FOREIGN KEY (ServiceOrderID)
        REFERENCES dbo.ServiceOrders(ServiceOrderID),

    CONSTRAINT FK_ServiceOrderParts_SpareParts
        FOREIGN KEY (PartID)
        REFERENCES dbo.SpareParts(PartID),

    CONSTRAINT CK_ServiceOrderParts_Quantity
        CHECK (Quantity > 0),

    CONSTRAINT CK_ServiceOrderParts_Price
        CHECK (PartPrice >= 0),

    CONSTRAINT UQ_ServiceOrderParts
        UNIQUE (ServiceOrderID, PartID)
);
GO


/*3. ДОПОЛНИТЕЛЬНЫЙ СПРАВОЧНИК*/


/* 13. SERVICESTATUSES — СТАТУСЫ ЗАКАЗОВ */

CREATE TABLE dbo.ServiceStatuses
(
    StatusID INT IDENTITY(1,1) PRIMARY KEY,
    StatusName NVARCHAR(40) NOT NULL UNIQUE
);
GO

/* Добавляем внешний ключ статуса сервиса */

ALTER TABLE dbo.ServiceOrders
ADD CONSTRAINT FK_ServiceOrders_ServiceStatuses
    FOREIGN KEY (StatusID)
    REFERENCES dbo.ServiceStatuses(StatusID);
GO


/*4. ТАБЛИЦЫ АУДИТА */


/* 14. CUSTOMERSAUDIT — ИСТОРИЯ УДАЛЁННЫХ КЛИЕНТОВ */

CREATE TABLE dbo.CustomersAudit
(
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    DeletedCustomerID INT NOT NULL,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    MiddleName NVARCHAR(50) NULL,
    Phone NVARCHAR(20) NOT NULL,
    Email NVARCHAR(100) NULL,
    RegistrationDate DATE NOT NULL,
    DeletedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO


/* 15. CARSAUDIT — ИСТОРИЯ УДАЛЁННЫХ АВТОМОБИЛЕЙ */

CREATE TABLE dbo.CarsAudit
(
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    DeletedCarID INT NOT NULL,
    ModelID INT NOT NULL,
    VIN NVARCHAR(17) NOT NULL,
    ManufactureYear SMALLINT NOT NULL,
    Color NVARCHAR(30) NOT NULL,
    Mileage INT NOT NULL,
    Price DECIMAL(12,2) NOT NULL,
    CarStatus NVARCHAR(20) NOT NULL,
    DeletedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO


/*5. ТРИГГЕРЫ АУДИТА AFTER DELETE*/


/* Триггер 1. Сохранение удалённых клиентов */

CREATE TRIGGER dbo.TR_Customers_AfterDelete
ON dbo.Customers
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.CustomersAudit
    (
        DeletedCustomerID,
        FirstName,
        LastName,
        MiddleName,
        Phone,
        Email,
        RegistrationDate,
        DeletedAt
    )
    SELECT
        CustomerID,
        FirstName,
        LastName,
        MiddleName,
        Phone,
        Email,
        RegistrationDate,
        SYSDATETIME()
    FROM deleted;
END;
GO


/* Триггер 2. Сохранение удалённых автомобилей */

CREATE TRIGGER dbo.TR_Cars_AfterDelete
ON dbo.Cars
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.CarsAudit
    (
        DeletedCarID,
        ModelID,
        VIN,
        ManufactureYear,
        Color,
        Mileage,
        Price,
        CarStatus,
        DeletedAt
    )
    SELECT
        CarID,
        ModelID,
        VIN,
        ManufactureYear,
        Color,
        Mileage,
        Price,
        CarStatus,
        SYSDATETIME()
    FROM deleted;
END;
GO


/* 6. ИНДЕКСЫ*/

CREATE INDEX IX_Cars_ModelID
ON dbo.Cars(ModelID);

CREATE INDEX IX_Sales_CustomerID
ON dbo.Sales(CustomerID);

CREATE INDEX IX_Sales_SaleDate
ON dbo.Sales(SaleDate);

CREATE INDEX IX_ServiceOrders_CustomerID
ON dbo.ServiceOrders(CustomerID);

CREATE INDEX IX_ServiceOrders_StatusID
ON dbo.ServiceOrders(StatusID);

CREATE INDEX IX_SpareParts_PartName
ON dbo.SpareParts(PartName);

CREATE INDEX IX_ServiceOrderParts_PartID
ON dbo.ServiceOrderParts(PartID);
GO


/* 7. ТЕСТОВЫЕ ДАННЫЕ*/


/* СПОСОБЫ ОПЛАТЫ */

INSERT INTO dbo.PaymentMethods (MethodName)
VALUES
(N'Наличные'),
(N'Банковская карта'),
(N'Банковский перевод'),
(N'Кредит');


/* СТАТУСЫ СЕРВИСА */

INSERT INTO dbo.ServiceStatuses (StatusName)
VALUES
(N'Принят'),
(N'В работе'),
(N'Ожидает запчасти'),
(N'Завершён'),
(N'Отменён');


/* КЛИЕНТЫ — 15 ЗАПИСЕЙ */

INSERT INTO dbo.Customers
(FirstName, LastName, MiddleName, Phone, Email)
VALUES
(N'Иван', N'Петров', N'Сергеевич', N'+79000000001', N'ivan@mail.ru'),
(N'Алексей', N'Смирнов', N'Иванович', N'+79000000002', N'alex@mail.ru'),
(N'Дмитрий', N'Иванов', N'Андреевич', N'+79000000003', N'dima@mail.ru'),
(N'Максим', N'Соколов', NULL, N'+79000000004', N'max@mail.ru'),
(N'Андрей', N'Кузнецов', NULL, N'+79000000005', N'andrey@mail.ru'),
(N'Сергей', N'Попов', NULL, N'+79000000006', N'sergey@mail.ru'),
(N'Павел', N'Васильев', NULL, N'+79000000007', N'pavel@mail.ru'),
(N'Егор', N'Михайлов', NULL, N'+79000000008', N'egor@mail.ru'),
(N'Артём', N'Новиков', NULL, N'+79000000009', N'artem@mail.ru'),
(N'Никита', N'Фёдоров', NULL, N'+79000000010', N'nikita@mail.ru'),
(N'Роман', N'Морозов', NULL, N'+79000000011', N'roman@mail.ru'),
(N'Олег', N'Волков', NULL, N'+79000000012', N'oleg@mail.ru'),
(N'Михаил', N'Алексеев', NULL, N'+79000000013', N'misha@mail.ru'),
(N'Денис', N'Лебедев', NULL, N'+79000000014', N'denis@mail.ru'),
(N'Владимир', N'Семёнов', NULL, N'+79000000015', N'vladimir@mail.ru');


/* СОТРУДНИКИ */

INSERT INTO dbo.Employees
(FirstName, LastName, MiddleName, Position, Phone, Salary)
VALUES
(N'Александр', N'Орлов', NULL, N'Менеджер по продажам', N'+79100000001', 80000),
(N'Илья', N'Козлов', NULL, N'Автомеханик', N'+79100000002', 65000),
(N'Виктор', N'Степанов', NULL, N'Мастер-приёмщик', N'+79100000003', 70000),
(N'Антон', N'Павлов', NULL, N'Менеджер по продажам', N'+79100000004', 75000);


/* МАРКИ */

INSERT INTO dbo.Brands (BrandName, Country)
VALUES
(N'Toyota', N'Япония'),
(N'BMW', N'Германия'),
(N'Hyundai', N'Южная Корея'),
(N'Kia', N'Южная Корея'),
(N'Mercedes-Benz', N'Германия');


/* МОДЕЛИ */

INSERT INTO dbo.CarModels (BrandID, ModelName, BodyType)
VALUES
(1, N'Camry', N'Седан'),
(1, N'RAV4', N'Кроссовер'),
(2, N'X5', N'Кроссовер'),
(3, N'Solaris', N'Седан'),
(4, N'Sportage', N'Кроссовер'),
(5, N'E-Class', N'Седан');


/* АВТОМОБИЛИ */

INSERT INTO dbo.Cars
(ModelID, VIN, ManufactureYear, Color, Mileage, Price, CarStatus)
VALUES
(1, N'JTNB11HK001000001', 2024, N'Белый', 0, 3500000, N'Продан'),
(2, N'JTNB11HK001000002', 2023, N'Чёрный', 5000, 4200000, N'Продан'),
(3, N'WBA11HK0010000003', 2024, N'Серый', 0, 8500000, N'В наличии'),
(4, N'KMH11HK0010000004', 2022, N'Красный', 12000, 1900000, N'На обслуживании'),
(5, N'KNA11HK0010000005', 2024, N'Синий', 0, 3200000, N'В наличии'),
(6, N'WDD11HK0010000006', 2023, N'Чёрный', 8000, 6500000, N'В наличии');


/* ПОСТАВЩИКИ */

INSERT INTO dbo.Suppliers
(SupplierName, Phone, Email, Address)
VALUES
(N'АвтоДеталь', N'+79200000001', N'parts1@mail.ru', N'Москва'),
(N'МирЗапчастей', N'+79200000002', N'parts2@mail.ru', N'Санкт-Петербург'),
(N'АвтоКомплект', N'+79200000003', N'parts3@mail.ru', N'Казань');


/* ЗАПАСНЫЕ ЧАСТИ */

INSERT INTO dbo.SpareParts
(SupplierID, PartName, ArticleNumber, PurchasePrice,
 SellingPrice, QuantityInStock, MinimumQuantity)
VALUES
(1, N'Масляный фильтр', N'OF-001', 500, 750, 30, 5),
(1, N'Воздушный фильтр', N'AF-001', 700, 1000, 20, 5),
(2, N'Тормозные колодки', N'BP-001', 2500, 3500, 15, 5),
(2, N'Свечи зажигания', N'SP-001', 800, 1200, 40, 10),
(3, N'Моторное масло', N'OIL-001', 3000, 4200, 25, 5),
(3, N'Аккумулятор', N'BAT-001', 5000, 6500, 8, 3);


/* ПРОДАЖИ */

INSERT INTO dbo.Sales
(CustomerID, EmployeeID, PaymentMethodID, Discount)
VALUES
(1, 1, 2, 5),
(2, 4, 1, 0);


/* АВТОМОБИЛИ В ПРОДАЖАХ */

INSERT INTO dbo.SaleItems (SaleID, CarID, SalePrice)
VALUES
(1, 1, 3325000),
(2, 2, 4200000);


/* ЗАКАЗЫ НА ОБСЛУЖИВАНИЕ */

INSERT INTO dbo.ServiceOrders
(CustomerID, CarID, EmployeeID, StatusID,
 Description, LaborCost)
VALUES
(3, 4, 2, 2, N'Замена масла и фильтров', 3000),
(1, 1, 3, 4, N'Плановое техническое обслуживание', 5000),
(2, 2, 2, 1, N'Диагностика тормозной системы', 2000);


/* ЗАПЧАСТИ В ЗАКАЗАХ */

INSERT INTO dbo.ServiceOrderParts
(ServiceOrderID, PartID, Quantity, PartPrice)
VALUES
(1, 1, 1, 750),
(1, 2, 1, 1000),
(2, 5, 2, 4200),
(3, 3, 1, 3500);
GO


/*8. АНАЛИТИЧЕСКИЕ ЗАПРОСЫ*/


/* ЗАПРОС 1.
   СПИСОК АВТОМОБИЛЕЙ С МАРКАМИ И МОДЕЛЯМИ */

SELECT
    c.CarID,
    b.BrandName AS Brand,
    m.ModelName AS Model,
    c.ManufactureYear,
    c.Color,
    c.Price,
    c.CarStatus
FROM dbo.Cars c
INNER JOIN dbo.CarModels m ON c.ModelID = m.ModelID
INNER JOIN dbo.Brands b ON m.BrandID = b.BrandID
ORDER BY c.Price DESC;


/* ЗАПРОС 2.
   ИСТОРИЯ ПРОДАЖ С КЛИЕНТАМИ И СОТРУДНИКАМИ */

SELECT
    s.SaleID,
    s.SaleDate,
    cu.FirstName,
    cu.LastName,
    e.FirstName AS EmployeeName,
    pm.MethodName,
    si.SalePrice
FROM dbo.Sales s
INNER JOIN dbo.Customers cu ON s.CustomerID = cu.CustomerID
INNER JOIN dbo.Employees e ON s.EmployeeID = e.EmployeeID
INNER JOIN dbo.PaymentMethods pm
    ON s.PaymentMethodID = pm.PaymentMethodID
INNER JOIN dbo.SaleItems si ON s.SaleID = si.SaleID;


/* ЗАПРОС 3.
   ЗАКАЗЫ СЕРВИСА И ИХ СТАТУСЫ */

SELECT
    so.ServiceOrderID,
    cu.FirstName,
    cu.LastName,
    c.VIN,
    e.LastName AS Employee,
    ss.StatusName,
    so.Description,
    so.ServiceDate,
    so.LaborCost
FROM dbo.ServiceOrders so
INNER JOIN dbo.Customers cu ON so.CustomerID = cu.CustomerID
INNER JOIN dbo.Cars c ON so.CarID = c.CarID
INNER JOIN dbo.Employees e ON so.EmployeeID = e.EmployeeID
INNER JOIN dbo.ServiceStatuses ss ON so.StatusID = ss.StatusID;


/* ЗАПРОС 4.
   КОЛИЧЕСТВО ПРОДАЖ КАЖДОГО СОТРУДНИКА */

SELECT
    e.EmployeeID,
    e.FirstName,
    e.LastName,
    COUNT(s.SaleID) AS SalesCount
FROM dbo.Employees e
LEFT JOIN dbo.Sales s ON e.EmployeeID = s.EmployeeID
GROUP BY e.EmployeeID, e.FirstName, e.LastName
HAVING COUNT(s.SaleID) >= 1;


/* ЗАПРОС 5.
   СУММА ПРОДАЖ ПО КЛИЕНТАМ */

SELECT
    cu.CustomerID,
    cu.FirstName,
    cu.LastName,
    SUM(si.SalePrice) AS TotalPurchases
FROM dbo.Customers cu
INNER JOIN dbo.Sales s ON cu.CustomerID = s.CustomerID
INNER JOIN dbo.SaleItems si ON s.SaleID = si.SaleID
GROUP BY cu.CustomerID, cu.FirstName, cu.LastName;


/* ЗАПРОС 6.
   ПОИСК ЗАПЧАСТЕЙ С НИЗКИМ ОСТАТКОМ */

SELECT
    PartID,
    PartName,
    QuantityInStock,
    MinimumQuantity
FROM dbo.SpareParts
WHERE QuantityInStock <= MinimumQuantity;


/* ЗАПРОС 7.
   ОТЧЁТ ПО СЕРВИСНОМУ ОБСЛУЖИВАНИЮ */

SELECT
    ss.StatusName,
    COUNT(so.ServiceOrderID) AS OrdersCount,
    SUM(so.LaborCost) AS TotalLaborCost
FROM dbo.ServiceStatuses ss
LEFT JOIN dbo.ServiceOrders so ON ss.StatusID = so.StatusID
GROUP BY ss.StatusName;


/* 9. ПРОВЕРКА АУДИТА УДАЛЕНИЯ*/


/* Удаляем двух клиентов, которые не связаны с продажами
   или заказами сервиса */

DELETE FROM dbo.Customers
WHERE CustomerID IN (14, 15);


/* Проверяем историю удалённых клиентов */

SELECT *
FROM dbo.CustomersAudit;


/* Удаляем автомобиль, который не связан с продажами
   и заказами сервиса */

DELETE FROM dbo.Cars
WHERE CarID = 6;


/* Проверяем историю удалённых автомобилей */

SELECT *
FROM dbo.CarsAudit;


/* 10. ПРОВЕРКА КОЛИЧЕСТВА ТАБЛИЦ */

SELECT
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;


/* Общее количество таблиц */

SELECT COUNT(*) AS TotalTables
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';
GO