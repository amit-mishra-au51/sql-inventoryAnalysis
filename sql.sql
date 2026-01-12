create database inventory_analysis

use inventory_analysis


--data import in CSV file

select * from customers
select * from inventory
select * from order_items
select * from orders
select * from products
select * from warehouses


--9. New vs Repeat customers
SELECT 
  CASE WHEN OrderCount = 1 THEN 'New' ELSE 'Repeat' END AS CustomerType,
  COUNT(*) AS Total
FROM (
  SELECT CustomerID, COUNT(*) AS OrderCount
  FROM Orders
  GROUP BY CustomerID
) T
GROUP BY CASE WHEN OrderCount = 1 THEN 'New' ELSE 'Repeat' END;


--------------------------------------------------------------------
SELECT 
    c.customer_id,
    c.customer_name,
    YEAR(o.order_date) AS order_year,
    MONTH(o.order_date) AS order_month,
    CASE 
        WHEN MIN(CONVERT(DATE, o2.order_date)) 
             = MIN(CONVERT(DATE, o.order_date)) 
             THEN 'New Customer'
        ELSE 'Repeat Customer'
    END AS customer_type
FROM customers c
JOIN orders o 
    ON c.customer_id = o.customer_id
JOIN orders o2
    ON c.customer_id = o2.customer_id
GROUP BY c.customer_id, c.customer_name, YEAR(o.order_date), MONTH(o.order_date);



--2. Monthly sales trend for the last 6 months
SELECT FORMAT(OrderDate, 'yyyy-MM') AS Month, SUM(TotalAmount) AS Sales
FROM Orders
WHERE OrderDate >= DATEADD(MONTH, -6, GETDATE())
GROUP BY FORMAT(OrderDate, 'yyyy-MM');

--10. Customers with no orders in last 6 months
SELECT * FROM Customers
WHERE CustomerID NOT IN (
  SELECT CustomerID FROM Orders
  WHERE OrderDate >= DATEADD(MONTH, -6, GETDATE())
);


--14. View: Monthly sales by category
CREATE VIEW MonthlySalesByCategory AS
SELECT 
  FORMAT(O.OrderDate, 'yyyy-MM') AS Month,
  P.Category,
  SUM(OI.Quantity * OI.PricePerUnit) AS Revenue
FROM Orders O
JOIN OrderItems OI ON O.OrderID = OI.OrderID
JOIN Products P ON OI.ProductID = P.ProductID
GROUP BY FORMAT(O.OrderDate, 'yyyy-MM'), P.Category


--



--1. Total sales by country
SELECT Country, SUM(TotalAmount) AS TotalSales
FROM Customers C
JOIN Orders O ON C.CustomerID = O.CustomerID
GROUP BY Country


--2. Monthly sales trend for the last 6 months
SELECT FORMAT(OrderDate, 'yyyy-MM') AS Month, SUM(TotalAmount) AS Sales
FROM Orders
WHERE OrderDate >= DATEADD(MONTH, -6, GETDATE())
GROUP BY FORMAT(OrderDate, 'yyyy-MM')

--3. Top 5 products by revenue
SELECT TOP 5 P.ProductName, SUM(OI.Quantity * OI.PricePerUnit) AS Revenue
FROM OrderItems OI
JOIN Products P ON OI.ProductID = P.ProductID
GROUP BY P.ProductName
ORDER BY Revenue DESC


--4. Average order value per customer segment
SELECT Segment, AVG(TotalAmount) AS AvgOrderValue
FROM Orders O
JOIN Customers C ON O.CustomerID = C.CustomerID
GROUP BY Segment;


--5. Products with stock level below 20
SELECT P.ProductName, I.StockLevel
FROM Inventory I
JOIN Products P ON I.ProductID = P.ProductID
WHERE I.StockLevel < 20;


--6. Days since last inventory update by warehouse
SELECT WarehouseID, MAX(LastUpdated) AS LastUpdate,
       DATEDIFF(DAY, MAX(LastUpdated), GETDATE()) AS DaysSinceUpdate
FROM Inventory
GROUP BY WarehouseID;


--7. Total inventory value by warehouse
SELECT W.WarehouseID, SUM(I.StockLevel * P.UnitPrice) AS InventoryValue
FROM Inventory I
JOIN Products P ON I.ProductID = P.ProductID
JOIN Warehouses W ON I.WarehouseID = W.WarehouseID
GROUP BY W.WarehouseID;


--8. Top 10 customers by lifetime value
SELECT TOP 10 C.FullName, SUM(O.TotalAmount) AS LifetimeValue
FROM Customers C
JOIN Orders O ON C.CustomerID = O.CustomerID
GROUP BY C.FullName
ORDER BY LifetimeValue DESC;

--10. Customers with no orders in last 6 months
SELECT * FROM Customers
WHERE CustomerID NOT IN (
  SELECT CustomerID FROM Orders
  WHERE OrderDate >= DATEADD(MONTH, -6, GETDATE())
);


--11. Average delivery time by state
-- Assuming fixed delivery time of 5 days for Delivered status
SELECT State, COUNT(*) AS DeliveredOrders, 5 AS AvgDeliveryDays
FROM Orders O
JOIN Customers C ON O.CustomerID = C.CustomerID
WHERE OrderStatus = 'Delivered'
GROUP BY State;


12. Percentage of canceled orders
SELECT 
  CAST(SUM(CASE WHEN OrderStatus = 'Canceled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS CancelRate
FROM Orders;


--13. Products out of stock in >3 warehouses
SELECT ProductID
FROM Inventory
WHERE StockLevel < 10
GROUP BY ProductID
HAVING COUNT(DISTINCT WarehouseID) > 3;


--14. View: Monthly sales by category
CREATE VIEW MonthlySalesByCategory AS
SELECT 
  FORMAT(O.OrderDate, 'yyyy-MM') AS Month,
  P.Category,
  SUM(OI.Quantity * OI.PricePerUnit) AS Revenue
FROM Orders O
JOIN order_items OI ON O.OrderID = OI.OrderID
JOIN Products P ON OI.ProductID = P.ProductID
GROUP BY FORMAT(O.OrderDate, 'yyyy-MM'), P.Category;


--15. Stored procedure: Refresh low stock report
CREATE PROCEDURE sp_LowStockReport AS
BEGIN
  SELECT * FROM Inventory WHERE StockLevel < 20;
END;


--16. Rank products by sales per state
SELECT State, ProductID, SUM(Quantity) AS TotalSold,
       RANK() OVER(PARTITION BY State ORDER BY SUM(Quantity) DESC) AS Rank
FROM Orders O
JOIN order_items OI ON O.OrderID = OI.OrderID
JOIN Customers C ON O.CustomerID = C.CustomerID
GROUP BY State, ProductID;


--17. Sales by category
SELECT P.Category, SUM(OI.Quantity * OI.PricePerUnit) AS TotalSales
FROM order_items OI
JOIN Products P ON OI.ProductID = P.ProductID
GROUP BY P.Category;


--18. Orders with more than 3 items
SELECT COUNT(*) FROM (
  SELECT OrderID
  FROM order_items
  GROUP BY OrderID
  HAVING COUNT(*) > 3
) T


--19. Number of customers by country
SELECT Country, COUNT(DISTINCT CustomerID) AS CustomerCount
FROM Customers
GROUP BY Country


--20. Most sold product by quantity
SELECT TOP 1 ProductID, SUM(Quantity) AS TotalQty
FROM order_items
GROUP BY ProductID
ORDER BY TotalQty DESC


--21. Average number of items per order
SELECT AVG(ItemCount) AS AvgItems
FROM (
  SELECT OrderID, COUNT(*) AS ItemCount
  FROM order_items
  GROUP BY OrderID
) T


--22. States with more than 5 warehouses
SELECT State, COUNT(*) AS NumWarehouses
FROM Warehouses
GROUP BY State
HAVING COUNT(*) > 5


--23. Product count per category
SELECT Category, COUNT(*) AS ProductCount
FROM Products
GROUP BY Category


--24. Top 3 brands by total revenue
SELECT TOP 3 Brand, SUM(OI.Quantity * OI.PricePerUnit) AS Revenue
FROM order_items OI
JOIN Products P ON OI.ProductID = P.ProductID
GROUP BY Brand
ORDER BY Revenue DESC

--25. Max, Min, Avg stock level per product
SELECT ProductID, MAX(StockLevel), MIN(StockLevel), AVG(StockLevel)
FROM Inventory
GROUP BY ProductID

--26. Customer with most orders
SELECT TOP 1 CustomerID, COUNT(*) AS OrderCount
FROM Orders
GROUP BY CustomerID
ORDER BY OrderCount DESC


--27. Delivered order percentage
SELECT 
  CAST(SUM(CASE WHEN OrderStatus = 'Delivered' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS DeliveredRate
FROM Orders


--28. Sold products not in inventory
SELECT COUNT(DISTINCT OI.ProductID)
FROM order_items OI
WHERE OI.ProductID NOT IN (SELECT ProductID FROM Inventory)


--29. Customers per product
SELECT ProductID, COUNT(DISTINCT O.CustomerID) AS NumCustomers
FROM order_items OI
JOIN Orders O ON OI.OrderID = O.OrderID
GROUP BY ProductID

--30. Average spend per customer
SELECT AVG(TotalSpent) AS AvgCustomerSpend
FROM (
  SELECT CustomerID, SUM(TotalAmount) AS TotalSpent
  FROM Orders
  GROUP BY CustomerID
) T