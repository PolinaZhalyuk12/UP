/* База данных ООО «ВелосипедДрайв» (MS SQL Server) */
USE master;
GO
IF DB_ID(N'BikeDrive') IS NOT NULL
BEGIN
    ALTER DATABASE BikeDrive SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE BikeDrive;
END
GO
CREATE DATABASE BikeDrive;
GO
USE BikeDrive;
GO

CREATE TABLE Roles (
    RoleId   INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Users (
    UserId   INT IDENTITY(1,1) PRIMARY KEY,
    RoleId   INT NOT NULL,
    FullName NVARCHAR(150) NOT NULL,
    Login    NVARCHAR(100) NOT NULL UNIQUE,
    Password NVARCHAR(50)  NOT NULL,
    CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleId) REFERENCES Roles(RoleId)
);

CREATE TABLE Categories (
    CategoryId   INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Manufacturers (
    ManufacturerId   INT IDENTITY(1,1) PRIMARY KEY,
    ManufacturerName NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Suppliers (
    SupplierId   INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Units (
    UnitId   INT IDENTITY(1,1) PRIMARY KEY,
    UnitName NVARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE Products (
    ProductId      INT IDENTITY(1,1) PRIMARY KEY,
    Article        NVARCHAR(20)  NOT NULL UNIQUE,
    ProductName    NVARCHAR(250) NOT NULL,
    UnitId         INT NOT NULL,
    Price          DECIMAL(10,2) NOT NULL,
    SupplierId     INT NOT NULL,
    ManufacturerId INT NOT NULL,
    CategoryId     INT NOT NULL,
    Discount       DECIMAL(5,2)  NOT NULL DEFAULT 0,
    Stock          INT NOT NULL DEFAULT 0,
    Description    NVARCHAR(MAX) NULL,
    Photo          NVARCHAR(260) NULL,
    CONSTRAINT CK_Products_Price    CHECK (Price >= 0),
    CONSTRAINT CK_Products_Stock    CHECK (Stock >= 0),
    CONSTRAINT CK_Products_Discount CHECK (Discount BETWEEN 0 AND 100),
    CONSTRAINT FK_Products_Units         FOREIGN KEY (UnitId)         REFERENCES Units(UnitId),
    CONSTRAINT FK_Products_Suppliers     FOREIGN KEY (SupplierId)     REFERENCES Suppliers(SupplierId),
    CONSTRAINT FK_Products_Manufacturers FOREIGN KEY (ManufacturerId) REFERENCES Manufacturers(ManufacturerId),
    CONSTRAINT FK_Products_Categories    FOREIGN KEY (CategoryId)     REFERENCES Categories(CategoryId)
);

CREATE TABLE PickupPoints (
    PickupPointId INT IDENTITY(1,1) PRIMARY KEY,
    Address       NVARCHAR(200) NOT NULL
);

CREATE TABLE OrderStatuses (
    StatusId   INT IDENTITY(1,1) PRIMARY KEY,
    StatusName NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Orders (
    OrderId       INT IDENTITY(1,1) PRIMARY KEY,
    OrderDate     DATE NOT NULL,
    DeliveryDate  DATE NOT NULL,
    PickupPointId INT NOT NULL,
    UserId        INT NOT NULL,
    ReceiveCode   INT NOT NULL,
    StatusId      INT NOT NULL,
    CONSTRAINT CK_Orders_Dates CHECK (DeliveryDate >= OrderDate),
    CONSTRAINT FK_Orders_PickupPoints  FOREIGN KEY (PickupPointId) REFERENCES PickupPoints(PickupPointId),
    CONSTRAINT FK_Orders_Users         FOREIGN KEY (UserId)        REFERENCES Users(UserId),
    CONSTRAINT FK_Orders_OrderStatuses FOREIGN KEY (StatusId)      REFERENCES OrderStatuses(StatusId)
);

CREATE TABLE OrderItems (
    OrderId   INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity  INT NOT NULL,
    CONSTRAINT PK_OrderItems PRIMARY KEY (OrderId, ProductId),
    CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT FK_OrderItems_Orders   FOREIGN KEY (OrderId)   REFERENCES Orders(OrderId) ON DELETE CASCADE,
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductId) REFERENCES Products(ProductId)
);
GO

SET IDENTITY_INSERT Roles ON;
INSERT INTO Roles (RoleId, RoleName) VALUES
    (1, N'Администратор'),
    (2, N'Менеджер'),
    (3, N'Авторизированный клиент');
SET IDENTITY_INSERT Roles OFF;
GO

SET IDENTITY_INSERT Users ON;
INSERT INTO Users (UserId, RoleId, FullName, Login, Password) VALUES
    (1, 1, N'Никифорова Весения Николаевна', N'94d5ous@gmail.com', N'uzWC67'),
    (2, 1, N'Сазонов Руслан Германович', N'uth4iz@mail.com', N'2L6KZG'),
    (3, 1, N'Одинцов Серафим Артёмович', N'5d4zbu@tutanota.com', N'rwVDh9'),
    (4, 2, N'Ситдикова Елена Анатольевна', N'ptec8ym@yahoo.com', N'LdNyos'),
    (5, 2, N'Ворсин Петр Евгеньевич', N'1qz4kw@mail.com', N'gynQMT'),
    (6, 2, N'Старикова Елена Павловна', N'4np6se@mail.com', N'AtnDjr'),
    (7, 3, N'Никифорова Анна Семеновна', N'yzls62@outlook.com', N'JlFRCZ'),
    (8, 3, N'Стелина Евгения Петровна', N'1diph5e@tutanota.com', N'8ntwUp'),
    (9, 3, N'Михайлюк Анна Вячеславовна', N'tjde7c@yahoo.com', N'YOyhfR'),
    (10, 3, N'Степанов Михаил Артёмович', N'wpmrc3do@tutanota.com', N'RSbvHv');
SET IDENTITY_INSERT Users OFF;
GO

SET IDENTITY_INSERT Categories ON;
INSERT INTO Categories (CategoryId, CategoryName) VALUES
    (1, N'Велосипед взрослый горный'),
    (2, N'Велосипед городской подростковый'),
    (3, N'Велосипед городской взрослый'),
    (4, N'Велосипед детский горный'),
    (5, N'Велосипед детский городской');
SET IDENTITY_INSERT Categories OFF;
GO

SET IDENTITY_INSERT Manufacturers ON;
INSERT INTO Manufacturers (ManufacturerId, ManufacturerName) VALUES
    (1, N'Slash'),
    (2, N'Shimano'),
    (3, N'Skill bike'),
    (4, N'NEXT'),
    (5, N'Aero'),
    (6, N'Fizard'),
    (7, N'kari');
SET IDENTITY_INSERT Manufacturers OFF;
GO

SET IDENTITY_INSERT Suppliers ON;
INSERT INTO Suppliers (SupplierId, SupplierName) VALUES
    (1, N'ВелоСтрана'),
    (2, N'ЯндексМаркет'),
    (3, N'Скилс'),
    (4, N'ПерспективаГрупп'),
    (5, N'kari');
SET IDENTITY_INSERT Suppliers OFF;
GO

SET IDENTITY_INSERT Units ON;
INSERT INTO Units (UnitId, UnitName) VALUES
    (1, N'шт.');
SET IDENTITY_INSERT Units OFF;
GO

SET IDENTITY_INSERT Products ON;
INSERT INTO Products (ProductId, Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, Stock, Description, Photo) VALUES
    (1, N'А112Т4', N'Велосипед взрослый горный Slash Stream 27.5 колеса (2025) 17" Черный (162-172 см)', 1, 19775, 1, 1, 1, 30, 15, N'Горный велосипед Slash Stream 27.5 (2025) – легкий и надежный компаньон для поездок по пересеченной местности. Мощные шатуны интенсивно передают усилия мышц на вал каретки.', N'Images/products/1.jpg'),
    (2, N'G843H5', N'Велосипед взрослый горный Slash Stream 27.5 колеса (2025) 19" Синий (172-182 см)', 1, 19791, 1, 1, 1, 30, 9, N'В комплектацию включены дисковые механические тормоза RPT DSC-310. Особый упор разработчики рамы данной модели сделали на увеличение прочности мест наибольшей нагрузки.', N'Images/products/2.jpg'),
    (3, N'D325D4', N'Велосипед городской подростковый серый', 1, 9919, 2, 2, 2, 5, 12, N'Городской подростковый велосипед - идеальный выбор для активного образа жизни! Откройте для себя комфорт и свободу передвижения с нашим стильным городским велосипедом.', N'Images/products/3.jpg'),
    (4, N'S432T5', N'Велосипед Skill Bike 3051, городской, 21 скорость, сталь, 29" колеса, черно-красный', 1, 16442, 3, 3, 3, 15, 15, N'SKILL BIKE модель 3051 - горный велосипед на спицах, обеспечивающий уверенную и комфортную езду как по городским улицам, так и по горной местности.', N'Images/products/4.jpg'),
    (5, N'F325D4', N'Велосипед Skillbike 3052, горный, складной, рама 17 дюймов, колеса 26 дюймов, 21 скорость', 1, 17985, 3, 3, 1, 18, 50, N'SKILL BIKE модель 3052 - велосипед складной, предназначен для тех, кто ценит комфорт, стиль и максимальную мобильность. Горный велосипед легко помещается в багажник и идеально подходит для активных поездок в городской суете.', N'Images/products/5.jpg'),
    (6, N'G432G6', N'Велосипед Skill Bike 3053, горный, двухподвесный, рама 17 дюймов, колеса 26 дюймов, 21 скорость', 1, 17621, 3, 3, 1, 20, 0, N'SKILL BIKE модель 3053 - горный велосипед на литых дисках, имеет амортизаторы как на переднем, так и на заднем колесе.', N'Images/products/6.jpg'),
    (7, N'H542F5', N'Велосипед MILANO M300, горный, для взрослых, 26", 7 скоростей', 1, 13509, 4, 4, 1, 4, 5, N'Горный велосипед MILANO M300 с диаметром колес 26 дюйма подойдет для подростков и взрослых, без усилий позволит преодолевать любые непроходимые каменистые поверхности и зоны бездорожья.', N'Images/products/7.jpg'),
    (8, N'C346F5', N'Горный велосипед скоростной, колёса 24", рама - 14", черно-красный', 1, 15212, 4, 5, 4, 5, 4, N'Горный велосипед – это надежный и стильный выбор для любителей активного отдыха. Удобное седло из искусственной кожи и наличие подножки добавляют удобства во время поездок.', N'Images/products/8.jpg'),
    (9, N'F256G6', N'26" Велосипед Fizard, 15" алюминий, дисковые тормоза, 21 скорость, серый', 1, 15126, 4, 6, 4, 25, 3, N'Горный велосипед Fizard — надёжный универсальный маунтинбайк для города и бездорожья.', N'Images/products/9.jpg'),
    (10, N'J532V5', N'Велосипед двухколесный детский 14 дюймов, со светящимися колесами, черный', 1, 6417, 5, 7, 5, 8, 6, N'Велосипед двухколесный детский 14 дюймов от Kari - это надежный и безопасный транспорт для вашего ребенка.', NULL);
SET IDENTITY_INSERT Products OFF;
GO

SET IDENTITY_INSERT PickupPoints ON;
INSERT INTO PickupPoints (PickupPointId, Address) VALUES
    (1, N'420151, г. Лесной, ул. Вишневая, 32'),
    (2, N'125061, г. Лесной, ул. Подгорная, 8'),
    (3, N'630370, г. Лесной, ул. Шоссейная, 24'),
    (4, N'400562, г. Лесной, ул. Зеленая, 32'),
    (5, N'614510, г. Лесной, ул. Маяковского, 47'),
    (6, N'410542, г. Лесной, ул. Светлая, 46'),
    (7, N'620839, г. Лесной, ул. Цветочная, 8'),
    (8, N'443890, г. Лесной, ул. Коммунистическая, 1'),
    (9, N'603379, г. Лесной, ул. Спортивная, 46'),
    (10, N'603721, г. Лесной, ул. Гоголя, 41'),
    (11, N'410172, г. Лесной, ул. Северная, 13'),
    (12, N'614611, г. Лесной, ул. Молодежная, 50'),
    (13, N'454311, г. Лесной, ул. Новая, 19'),
    (14, N'660007, г. Лесной, ул. Октябрьская, 19'),
    (15, N'603036, г. Лесной, ул. Садовая, 4'),
    (16, N'394060, г. Лесной, ул. Фрунзе, 43'),
    (17, N'410661, г. Лесной, ул. Школьная, 50'),
    (18, N'625590, г. Лесной, ул. Коммунистическая, 20'),
    (19, N'625683, г. Лесной, ул. 8 Марта'),
    (20, N'450983, г. Лесной, ул. Комсомольская, 26'),
    (21, N'394782, г. Лесной, ул. Чехова, 3'),
    (22, N'603002, г. Лесной, ул. Дзержинского, 28'),
    (23, N'450558, г. Лесной, ул. Набережная, 30'),
    (24, N'344288, г. Лесной, ул. Чехова, 1'),
    (25, N'614164, г. Лесной, ул. Степная, 30'),
    (26, N'394242, г. Лесной, ул. Коммунистическая, 43'),
    (27, N'660540, г. Лесной, ул. Солнечная, 25'),
    (28, N'125837, г. Лесной, ул. Шоссейная, 40'),
    (29, N'125703, г. Лесной, ул. Партизанская, 49'),
    (30, N'625283, г. Лесной, ул. Победы, 46'),
    (31, N'614753, г. Лесной, ул. Полевая, 35'),
    (32, N'426030, г. Лесной, ул. Маяковского, 44'),
    (33, N'450375, г. Лесной, ул. Клубная, 44'),
    (34, N'625560, г. Лесной, ул. Некрасова, 12'),
    (35, N'630201, г. Лесной, ул. Комсомольская, 17'),
    (36, N'190949, г. Лесной, ул. Мичурина, 26');
SET IDENTITY_INSERT PickupPoints OFF;
GO

SET IDENTITY_INSERT OrderStatuses ON;
INSERT INTO OrderStatuses (StatusId, StatusName) VALUES
    (1, N'Новый'),
    (2, N'Завершен');
SET IDENTITY_INSERT OrderStatuses OFF;
GO

SET IDENTITY_INSERT Orders ON;
INSERT INTO Orders (OrderId, OrderDate, DeliveryDate, PickupPointId, UserId, ReceiveCode, StatusId) VALUES
    (1, N'2023-02-27', N'2023-04-20', 1, 10, 901, 1),
    (2, N'2022-09-28', N'2023-04-21', 11, 1, 902, 1),
    (3, N'2023-03-21', N'2023-04-22', 2, 2, 903, 1),
    (4, N'2023-02-20', N'2023-04-23', 11, 3, 904, 2),
    (5, N'2023-03-17', N'2023-04-24', 2, 10, 905, 2),
    (6, N'2023-03-01', N'2023-04-25', 15, 1, 906, 2),
    (7, N'2023-02-28', N'2023-04-26', 3, 2, 907, 2),
    (8, N'2023-03-31', N'2023-04-27', 19, 3, 908, 1),
    (9, N'2023-04-02', N'2023-04-28', 5, 10, 909, 1),
    (10, N'2023-04-03', N'2023-04-29', 19, 10, 910, 1);
SET IDENTITY_INSERT Orders OFF;
GO

INSERT INTO OrderItems (OrderId, ProductId, Quantity) VALUES
    (1, 1, 2),
    (1, 2, 2),
    (2, 2, 1),
    (2, 1, 1),
    (3, 3, 10),
    (3, 4, 10),
    (4, 5, 5),
    (4, 3, 4),
    (5, 6, 20),
    (5, 7, 20),
    (6, 1, 2),
    (6, 2, 2),
    (7, 8, 3),
    (7, 9, 3),
    (8, 5, 1),
    (8, 6, 1),
    (9, 10, 5),
    (9, 9, 1),
    (10, 9, 5),
    (10, 10, 5);
GO
