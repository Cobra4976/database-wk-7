-- QUESTION 1

USE SALESDB;  
-- Switch to the SALESDB database (all operations below happen inside this DB)

CREATE TABLE ProductDetail (
    OrderID INT PRIMARY KEY,          -- Unique identifier for each order
    CustomerName VARCHAR(100),        -- Stores the customer's name
    Products VARCHAR(255)             -- Stores a comma-separated list of products (not normalized yet)
);

-- Insert sample rows into ProductDetail table
INSERT INTO ProductDetail (OrderID, CustomerName, Products) VALUES
(101, 'John Doe', 'Laptop, Mouse'),                -- John Doe ordered Laptop and Mouse
(102, 'Jane Smith', 'Tablet, Keyboard, Mouse'),    -- Jane Smith ordered multiple products
(103, 'Emily Clark', 'Phone');                     -- Emily Clark ordered a Phone

-- Query to split the comma-separated 'Products' column into separate rows (achieving 1NF)
SELECT 
    OrderID,                       -- Show the OrderID
    CustomerName,                  -- Show the CustomerName
    TRIM(product) AS Product       -- Extract each product as a single row, removing extra spaces
FROM ProductDetail
JOIN JSON_TABLE(
    -- Convert the comma-separated Products into JSON format like ["Laptop","Mouse"]
    CONCAT('["', REPLACE(Products, ', ', '","'), '"]'),
    -- Use JSON_TABLE to split JSON array into multiple rows
    '$[*]' COLUMNS (product VARCHAR(100) PATH '$')
) AS t;

-- QUESTION 2

USE SALESDB;  
-- Switch to SALESDB again (not strictly needed if already in SALESDB, but ensures correct DB)

-- Create CustomerOrders table: stores info that depends only on OrderID (no partial dependency)
CREATE TABLE CustomerOrders (
    OrderID INT PRIMARY KEY,        -- Unique order identifier
    CustomerName VARCHAR(100)       -- Customer name (now linked only to OrderID)
);

-- Create OrderProducts table: stores product info that depends on both OrderID and Product
CREATE TABLE OrderProducts (
    OrderID INT,                           -- References which order the product belongs to
    Product VARCHAR(100),                  -- Product name
    Quantity INT,                          -- Quantity of that product in the order
    PRIMARY KEY (OrderID, Product),        -- Composite key ensures uniqueness per order+product
    FOREIGN KEY (OrderID) REFERENCES CustomerOrders(OrderID) -- Enforces relationship with CustomerOrders
);

-- Insert unique orders into CustomerOrders (no redundancy of customer names per product)
INSERT INTO CustomerOrders (OrderID, CustomerName) VALUES
(101, 'John Doe'),
(102, 'Jane Smith'),
(103, 'Emily Clark');

-- Insert detailed product info into OrderProducts
INSERT INTO OrderProducts (OrderID, Product, Quantity) VALUES
(101, 'Laptop', 2),         -- John Doe ordered 2 Laptops
(101, 'Mouse', 1),          -- John Doe ordered 1 Mouse
(102, 'Tablet', 3),         -- Jane Smith ordered 3 Tablets
(102, 'Keyboard', 1),       -- Jane Smith ordered 1 Keyboard
(102, 'Mouse', 2),          -- Jane Smith ordered 2 Mice
(103, 'Phone', 1);          -- Emily Clark ordered 1 Phone
