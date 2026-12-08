/* База данных ООО «МирИгрушек» (MS SQL Server) */
USE master;
GO
IF DB_ID(N'ToyWorld') IS NOT NULL
BEGIN
    ALTER DATABASE ToyWorld SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ToyWorld;
END
GO
CREATE DATABASE ToyWorld;
GO
USE ToyWorld;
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
    (1, 1, N'Ворсин Петр Евгеньевич', N'94d5ous@gmail.com', N'uzWC67'),
    (2, 1, N'Старикова Елена Павловна', N'uth4iz@mail.com', N'2L6KZG'),
    (3, 1, N'Одинцов Серафим Артёмович', N'yzls62@outlook.com', N'JlFRCZ'),
    (4, 2, N'Михайлюк Анна Вячеславовна', N'1diph5e@tutanota.com', N'8ntwUp'),
    (5, 2, N'Ситдикова Елена Анатольевна', N'tjde7c@yahoo.com', N'YOyhfR'),
    (6, 2, N'Никифорова Весения Николаевна', N'wpmrc3do@tutanota.com', N'RSbvHv'),
    (7, 3, N'Степанов Михаил Артёмович', N'5d4zbu@tutanota.com', N'rwVDh9'),
    (8, 3, N'Ворсин Петр Евгеньевич', N'ptec8ym@yahoo.com', N'LdNyos'),
    (9, 3, N'Старикова Елена Павловна', N'1qz4kw@mail.com', N'gynQMT'),
    (10, 3, N'Сазонов Руслан Германович', N'4np6se@mail.com', N'AtnDjr');
SET IDENTITY_INSERT Users OFF;
GO

SET IDENTITY_INSERT Categories ON;
INSERT INTO Categories (CategoryId, CategoryName) VALUES
    (1, N'Игровой набор'),
    (2, N'Конструктор'),
    (3, N'Детский музыкальный инструмент'),
    (4, N'Машинка');
SET IDENTITY_INSERT Categories OFF;
GO

SET IDENTITY_INSERT Manufacturers ON;
INSERT INTO Manufacturers (ManufacturerId, ManufacturerName) VALUES
    (1, N'ABSпластик'),
    (2, N'BambiniFelici'),
    (3, N'Junion');
SET IDENTITY_INSERT Manufacturers OFF;
GO

SET IDENTITY_INSERT Suppliers ON;
INSERT INTO Suppliers (SupplierId, SupplierName) VALUES
    (1, N'Pikeshop'),
    (2, N'Playbig'),
    (3, N'Knauf'),
    (4, N'CHILITOY'),
    (5, N'Vinylon');
SET IDENTITY_INSERT Suppliers OFF;
GO

SET IDENTITY_INSERT Units ON;
INSERT INTO Units (UnitId, UnitName) VALUES
    (1, N'шт.');
SET IDENTITY_INSERT Units OFF;
GO

SET IDENTITY_INSERT Products ON;
INSERT INTO Products (ProductId, Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, Stock, Description, Photo) VALUES
    (1, N'PMEZMH', N'Детский игровой набор машинок Щенячий патруль / Dogs mini . 9 героев + 9 инерфионных машинок', 1, 1414, 1, 1, 1, 22, 50, N'Детский набор машинок с героями мультсериала «Щенячий патруль» подойдет как для мальчиков, так и для девочек. В детский набор входит 9 фигурок щенков спасателей.', N'Images/products/1.jpg'),
    (2, N'BPV4MM', N'Конструктор Гарри Поттер Сова Букля 630 деталей совместим с lego harry potter, лего совместимый)', 1, 771, 2, 1, 2, 15, 26, N'Коллекционная модель Букля состоит из множества потрясающих элементов, а также специального механизма внутри. С его помощью можно плавно поднимать-опускать крылья птицы.', N'Images/products/2.jpg'),
    (3, N'JVL42J', N'Музыкальные инструменты для детей, ксилофон, барабаны, развивающие игрушки, игрушки для детей', 1, 2750, 2, 2, 3, 15, 0, N'Откройте мир музыки для вашего ребенка с этой уникальной игрушкой! Это многофункциональное музыкальное чудо объединяет в себе всё, что нужно для творческого развития.', N'Images/products/3.jpg'),
    (4, N'F895RB', N'Машинка игрушка диско шар светящаяся музыкальная', 1, 368, 3, 1, 4, 6, 7, N'Светящаяся музыкальная машина с диско шаром переливается разными цветами, играет ритмичные мелодии, объезжает препятствия и крутится, поэтому с ней точно не будет скучно.', N'Images/products/4.jpg'),
    (5, N'3XBOTN', N'Игровой набор Hot Wheels Action Loop Cyclone Challenge Track, с машинкой и удобным хранением, HTK16', 1, 3426, 3, 2, 1, 10, 21, N'Игровой набор Hot Wheels Action Loop Cyclone Challenge Track - это уникальная игра, которая позволит вам испытать себя и своих друзей в скорости и ловкости. Этот набор состоит из металлической дорожки с циклоном, которая создает потрясающий эффект и добавляет дополнительную сложность в игру.', N'Images/products/5.jpg'),
    (6, N'3L7RCZ', N'Игровой набор с деревянными машинками Стройплощадка Кран-Паркс, Junion', 1, 7400, 3, 3, 1, 15, 0, N'Игровой набор «Стройплощадка Кран-Паркс Junion» — это большая игрушечная парковка с деревянными машинками и настоящим подъёмным краном, придуманная в Яндексе настоящими родителями.', N'Images/products/6.jpg'),
    (7, N'S72AM3', N'Синтезатор детский с микрофоном 61 клавиша', 1, 1749, 4, 3, 3, 10, 35, N'Откройте для ребенка дверь в мир музыки с детским синтезатором! Этот компактный инструмент с микрофоном станет верным другом для юных музыкантов, помогая им развивать творческий потенциал и получать удовольствие от игры.', N'Images/products/7.jpg'),
    (8, N'2G3280', N'Деревянный игровой набор JUNION Стройплощадка "Кран-Паркс" с подъёмным, строительным краном и машинками, 18 предметов, подвижные элементы', 1, 1624, 5, 3, 1, 9, 20, N'Игровой набор «Стройплощадка Кран-Паркс Junion» — это большая игрушечная парковка с деревянными машинками и настоящим подъёмным краном, придуманная в Яндексе настоящими родителями.', N'Images/products/8.jpg'),
    (9, N'MIO8YV', N'Музыкальная игрушка интерактивная Пульт, детский прорезыватель для малышей', 1, 305, 5, 2, 3, 9, 31, N'Музыкальная игрушка интерактивная Пульт, детский прорезыватель для малышей', N'Images/products/9.jpg'),
    (10, N'UER2QD', N'Большой набор опытов и экспериментов для детей 14 в 1', 1, 2506, 5, 2, 1, 8, 27, N'Большой набор опытов и экспериментов для детей 14 в 1', N'Images/products/10.jpg');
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
    (1, N'Завершен'),
    (2, N'Новый');
SET IDENTITY_INSERT OrderStatuses OFF;
GO

SET IDENTITY_INSERT Orders ON;
INSERT INTO Orders (OrderId, OrderDate, DeliveryDate, PickupPointId, UserId, ReceiveCode, StatusId) VALUES
    (1, N'2025-02-27', N'2025-04-20', 1, 7, 901, 1),
    (2, N'2024-09-28', N'2025-04-21', 11, 8, 902, 1),
    (3, N'2025-03-21', N'2025-04-22', 2, 9, 903, 1),
    (4, N'2025-02-20', N'2025-04-23', 11, 10, 904, 1),
    (5, N'2025-03-17', N'2025-04-24', 2, 7, 905, 1),
    (6, N'2025-03-01', N'2025-04-25', 15, 8, 906, 1),
    (7, N'2025-02-28', N'2025-04-26', 3, 9, 907, 1),
    (8, N'2025-03-31', N'2025-04-27', 19, 10, 908, 2),
    (9, N'2025-04-02', N'2025-04-28', 5, 9, 909, 2),
    (10, N'2025-04-03', N'2025-04-29', 19, 10, 910, 2);
SET IDENTITY_INSERT Orders OFF;
GO

INSERT INTO OrderItems (OrderId, ProductId, Quantity) VALUES
    (1, 1, 2),
    (1, 2, 2),
    (2, 3, 1),
    (2, 4, 1),
    (3, 5, 10),
    (3, 6, 10),
    (4, 7, 5),
    (4, 8, 4),
    (5, 9, 2),
    (5, 10, 2),
    (6, 1, 2),
    (6, 2, 2),
    (7, 3, 1),
    (7, 4, 1),
    (8, 5, 10),
    (8, 6, 10),
    (9, 7, 5),
    (9, 8, 4),
    (10, 9, 2),
    (10, 10, 2);
GO
