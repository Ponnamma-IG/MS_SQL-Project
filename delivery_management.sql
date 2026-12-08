CREATE DATABASE Mystore;
GO
USE Mystore;
GO

CREATE TABLE DarkStores (
StoreID INT PRIMARY KEY,
    StoreName VARCHAR(50),
    Area VARCHAR(50)
);
   CREATE TABLE Products (
ProductID INT PRIMARY KEY,
ProductName VARCHAR(50),
Price DECIMAL(10,2),
StockQty INT
);

CREATE TABLE Orders (
OrderID INT PRIMARY KEY,
StoreID INT FOREIGN KEY REFERENCES DarkStores(StoreID),
ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
Qty INT,
OrderTime DATETIME,
DeliveredTime DATETIME
);

CREATE TABLE Alerts (
    AlertID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
    Message VARCHAR(100)
);

INSERT INTO DarkStores VALUES (1, 'Banglore_01', 'Indiranagar'), (2, 'Banglore_02', 'Koramangala');
INSERT INTO Products VALUES (101, 'CHOCOLATE', 30.00, 10), (102, 'EGG', 50.00, 20);
INSERT INTO Orders VALUES (1, 1, 101, 2, '2026-12-04 01:00:00', '2026-12-04 01:08:00'), (2, 2, 101, 3, '2026-12-04 01:00:00', '2026-12-04 01:18:00');
GO

SELECT*FROM DarkStores
SELECT*FROM Orders
SELECT*FROM Products

SELECT 
 OrderID,
DATEDIFF(MINUTE, OrderTime, DeliveredTime) AS DeliveryTimeMins,
  CASE 
 WHEN DATEDIFF(MINUTE, OrderTime, DeliveredTime) <= 10 THEN 'Fast Delivery'
 ELSE 'Late Delivery'
 END AS Status
FROM Orders;


GO

SELECT 
 d.StoreName,
 d.Area,
  SUM(o.Qty) AS TotalItemsSold,
    SUM(o.Qty * p.Price) AS TotalRevenue
FROM Orders o
JOIN DarkStores d ON o.StoreID = d.StoreID
JOIN Products p ON o.ProductID = p.ProductID
GROUP BY d.StoreName, d.Area;
GO


CREATE TRIGGER trg_LowStock
ON Products
AFTER UPDATE
AS
BEGIN
 INSERT INTO Alerts (ProductID, Message)
 SELECT ProductID, ProductName + ' is running low on stock!'
 From inserted
 WHERE StockQty < 5;
END;
GO
UPDATE Products SET StockQty = 3 WHERE ProductID = 101;
GO
SELECT * FROM Alerts;
GO


CREATE PROCEDURE usp_PlaceOrder
    @OrderID INT,
    @StoreID INT,
    @ProductID INT,
    @Qty INT
AS
BEGIN
  SET XACT_ABORT ON;
  BEGIN TRAN;
  UPDATE Products SET StockQty = StockQty - @Qty WHERE ProductID = @ProductID;
  INSERT INTO Orders VALUES (@OrderID, @StoreID, @ProductID, @Qty, GETDATE(), NULL);
 COMMIT TRAN;
    END;
GO
EXEC usp_PlaceOrder 4, 1, 101, 1;
GO

EXEC usp_PlaceOrder 3, 1, 101, 1;
GO



SELECT * FROM Products;
SELECT * FROM Orders;
GO