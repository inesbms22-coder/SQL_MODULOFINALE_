
-- TOYSGROUP DATABASE
-.

CREATE DATABASE IF NOT EXISTS ToysGroup;
USE ToysGroup;

--
-- TASK 2: DDL - CREAZIONE TABELLE
-- 

CREATE TABLE Category (
    CategoryID   INT          PRIMARY KEY AUTO_INCREMENT,
    CategoryName VARCHAR(100) NOT NULL
);

CREATE TABLE Product (
    ProductID   INT          PRIMARY KEY AUTO_INCREMENT,
    ProductName VARCHAR(100) NOT NULL,
    CategoryID  INT          NOT NULL,
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

CREATE TABLE Region (
    RegionID   INT          PRIMARY KEY AUTO_INCREMENT,
    RegionName VARCHAR(100) NOT NULL
);

CREATE TABLE State (
    StateID    INT          PRIMARY KEY AUTO_INCREMENT,
    StateName  VARCHAR(100) NOT NULL,
    RegionID   INT          NOT NULL,
    FOREIGN KEY (RegionID) REFERENCES Region(RegionID)
);

CREATE TABLE Sales (
    SalesID   INT           PRIMARY KEY AUTO_INCREMENT,
    SalesDate DATE          NOT NULL,
    Price     DECIMAL(18,2) NOT NULL,
    ProductID INT           NOT NULL,
    RegionID  INT           NOT NULL,
    StateID   INT,
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID),
    FOREIGN KEY (RegionID)  REFERENCES Region(RegionID),
    FOREIGN KEY (StateID)   REFERENCES State(StateID)
);

-- 
-- TASK 3: INSERT - POPOLAMENTO TABELLE
-- 

-- 1. CATEGORY
INSERT INTO Category (CategoryName) VALUES ('Bikes');
INSERT INTO Category (CategoryName) VALUES ('Clothing');

-- 2. PRODUCT
INSERT INTO Product (ProductName, CategoryID) VALUES ('Bikes-100', 1);
INSERT INTO Product (ProductName, CategoryID) VALUES ('Bike Glove M', 2);

-- 3. REGION
INSERT INTO Region (RegionName) VALUES ('WestEurope');
INSERT INTO Region (RegionName) VALUES ('SouthEurope');

-- 4. STATE
INSERT INTO State (StateName, RegionID) VALUES ('France', 1);
INSERT INTO State (StateName, RegionID) VALUES ('Italy', 2);

-- 5. SALES 
INSERT INTO Sales (SalesDate, Price, ProductID, RegionID, StateID) VALUES ('2024-05-01', 299.99, 1, 1, 1);
INSERT INTO Sales (SalesDate, Price, ProductID, RegionID, StateID) VALUES ('2026-05-01',  34.99, 2, 2, 2);
INSERT INTO Sales (SalesDate, Price, ProductID, RegionID, StateID) VALUES ('2024-06-04', 199.99, 1, 2, 2);

-- 
-- TASK 4: QUERY
-- 

-- 1. Verifica univocità PK
SELECT CategoryID, COUNT(*) AS conteggio FROM Category GROUP BY CategoryID HAVING COUNT(*) > 1;
SELECT ProductID,  COUNT(*) AS conteggio FROM Product  GROUP BY ProductID  HAVING COUNT(*) > 1;
SELECT RegionID,   COUNT(*) AS conteggio FROM Region   GROUP BY RegionID   HAVING COUNT(*) > 1;
SELECT StateID,    COUNT(*) AS conteggio FROM State    GROUP BY StateID    HAVING COUNT(*) > 1;
SELECT SalesID,    COUNT(*) AS conteggio FROM Sales    GROUP BY SalesID    HAVING COUNT(*) > 1;

-- 2. Elenco transazioni con campo booleano 180 giorni
SELECT 
    s.SalesID      AS CodiceDocumento,
    s.SalesDate    AS Data,
    p.ProductName  AS NomeProdotto,
    c.CategoryName AS Categoria,
    r.RegionName   AS Regione,
    CASE 
        WHEN DATEDIFF(CURDATE(), s.SalesDate) > 180 THEN 'True'
        ELSE 'False'
    END            AS Oltre180Giorni
FROM Sales s
JOIN Product  p ON s.ProductID  = p.ProductID
JOIN Category c ON p.CategoryID = c.CategoryID
JOIN Region   r ON s.RegionID   = r.RegionID;

-- 3. Prodotti con venduto totale maggiore della media nell'ultimo anno
SELECT 
    s.ProductID,
    SUM(s.Price) AS TotaleVenduto
FROM Sales s
WHERE YEAR(s.SalesDate) = (SELECT MAX(YEAR(SalesDate)) FROM Sales)
GROUP BY s.ProductID
HAVING SUM(s.Price) > (
    SELECT AVG(TotalePerProdotto)
    FROM (
        SELECT SUM(Price) AS TotalePerProdotto
        FROM Sales
        WHERE YEAR(SalesDate) = (SELECT MAX(YEAR(SalesDate)) FROM Sales)
        GROUP BY ProductID
    ) AS Subquery
);

-- 4. Fatturato totale per prodotto per anno
SELECT 
    p.ProductID,
    p.ProductName     AS NomeProdotto,
    YEAR(s.SalesDate) AS Anno,
    SUM(s.Price)      AS FatturatoTotale
FROM Sales s
JOIN Product p ON s.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName, YEAR(s.SalesDate)
ORDER BY p.ProductID, Anno;

-- 5. Fatturato totale per stato per anno
SELECT 
    st.StateName      AS Stato,
    YEAR(s.SalesDate) AS Anno,
    SUM(s.Price)      AS FatturatoTotale
FROM Sales s
JOIN State st ON s.StateID = st.StateID
GROUP BY st.StateName, YEAR(s.SalesDate)
ORDER BY Anno ASC, FatturatoTotale DESC;

-- 6. Categoria più richiesta dal mercato
SELECT 
    c.CategoryName   AS Categoria,
    COUNT(s.SalesID) AS NumeroVendite
FROM Sales s
JOIN Product  p ON s.ProductID  = p.ProductID
JOIN Category c ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryName
ORDER BY NumeroVendite DESC
LIMIT 1;

-- 7. Prodotti invenduti - Approccio 1: LEFT JOIN
SELECT p.ProductID, p.ProductName
FROM Product p
LEFT JOIN Sales s ON p.ProductID = s.ProductID
WHERE s.SalesID IS NULL;

-- 7. Prodotti invenduti - Approccio 2: NOT IN
SELECT p.ProductID, p.ProductName
FROM Product p
WHERE p.ProductID NOT IN (
    SELECT DISTINCT ProductID FROM Sales
);

-- 
-- VISTE
-- 

-- Vista prodotti denormalizzata
CREATE VIEW Vista_Prodotti AS
SELECT 
    p.ProductID   AS CodiceProdotto,
    p.ProductName AS NomeProdotto,
    c.CategoryName AS NomeCategoria
FROM Product p
JOIN Category c ON p.CategoryID = c.CategoryID;

SELECT * FROM Vista_Prodotti;

-- Vista informazioni geografiche
CREATE VIEW Vista_Geografica AS
SELECT 
    r.RegionID   AS CodiceRegione,
    r.RegionName AS NomeRegione,
    st.StateID   AS CodiceStato,
    st.StateName AS NomeStato
FROM Region r
JOIN State st ON r.RegionID = st.RegionID;

SELECT * FROM Vista_Geografica;
