-- ============================================================
--  LITTLE LEMON DATABASE - COMPLETE SQL IMPLEMENTATION
--  Covers: Schema, Sample Data, All Stored Procedures
-- ============================================================

-- ============================================================
-- SECTION 1: DATABASE & SCHEMA SETUP
-- ============================================================

CREATE DATABASE IF NOT EXISTS LittleLemonDB;
USE LittleLemonDB;

-- Customer Table
CREATE TABLE IF NOT EXISTS Customer (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName  VARCHAR(50)  NOT NULL,
    LastName   VARCHAR(50)  NOT NULL,
    Phone      VARCHAR(20),
    Email      VARCHAR(100) UNIQUE
);

-- Staff Table
CREATE TABLE IF NOT EXISTS Staff (
    StaffID   INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName  VARCHAR(50) NOT NULL,
    Role      VARCHAR(50),
    Salary    DECIMAL(10,2)
);

-- Menu Table
CREATE TABLE IF NOT EXISTS Menu (
    MenuItemID INT AUTO_INCREMENT PRIMARY KEY,
    ItemName   VARCHAR(100) NOT NULL,
    Category   ENUM('Cuisine','Starter','Main','Dessert','Drink'),
    Price      DECIMAL(8,2) NOT NULL
);

-- Booking Table
CREATE TABLE IF NOT EXISTS Booking (
    BookingID   INT AUTO_INCREMENT PRIMARY KEY,
    BookingDate DATE NOT NULL,
    TableNumber INT  NOT NULL,
    CustomerID  INT,
    StaffID     INT,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    FOREIGN KEY (StaffID)    REFERENCES Staff(StaffID)
);

-- Orders Table
CREATE TABLE IF NOT EXISTS Orders (
    OrderID    INT AUTO_INCREMENT PRIMARY KEY,
    OrderDate  DATE           NOT NULL,
    Quantity   INT            NOT NULL,
    TotalCost  DECIMAL(10,2)  NOT NULL,
    CustomerID INT,
    MenuItemID INT,
    StaffID    INT,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    FOREIGN KEY (MenuItemID) REFERENCES Menu(MenuItemID),
    FOREIGN KEY (StaffID)    REFERENCES Staff(StaffID)
);

-- Order Delivery Status Table
CREATE TABLE IF NOT EXISTS OrderDeliveryStatus (
    DeliveryID   INT AUTO_INCREMENT PRIMARY KEY,
    OrderID      INT,
    DeliveryDate DATE,
    Status       ENUM('Pending','Delivered','Cancelled'),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);


-- ============================================================
-- SECTION 2: SAMPLE DATA
-- ============================================================

-- Customers
INSERT INTO Customer (FirstName, LastName, Phone, Email) VALUES
('Anna',    'Iversen',  '123-456-7890', 'anna.iversen@email.com'),
('Joakim',  'Iversen',  '123-456-7891', 'joakim.iversen@email.com'),
('Vanessa', 'McCarthy', '123-456-7892', 'vanessa.mc@email.com'),
('Marcos',  'Romero',   '123-456-7893', 'marcos.r@email.com'),
('Hiroki',  'Yamane',   '123-456-7894', 'hiroki.y@email.com');

-- Staff
INSERT INTO Staff (FirstName, LastName, Role, Salary) VALUES
('Mario',   'Gollini',  'Manager',  70000.00),
('Adrian',  'Gollini',  'Assistant Manager', 65000.00),
('Giorgina','Lobel',    'Receptionist', 35000.00),
('Fatma',   'Mustafa',  'Head Chef', 60000.00),
('Eleanor', 'Batchelder','Server',   30000.00);

-- Menu Items
INSERT INTO Menu (ItemName, Category, Price) VALUES
('Greek salad',      'Starter',  15.00),
('Bean soup',        'Main',     12.00),
('Greek yoghurt',    'Dessert',   6.00),
('Athens White wine','Drink',    10.00),
('Olives',           'Starter',   5.00),
('Flatbread',        'Starter',   8.00),
('Ice cream',        'Dessert',   5.00),
('Corfu Red Wine',   'Drink',    12.00),
('Turkish pizza',    'Cuisine',  20.00),
('Minestrone',       'Main',     13.00);

-- Bookings (Task 1 - required records)
INSERT INTO Booking (BookingID, BookingDate, TableNumber, CustomerID) VALUES
(1, '2022-10-10', 5, 1),
(2, '2022-11-12', 3, 3),
(3, '2022-10-11', 2, 2),
(4, '2022-10-13', 2, 1);

-- Orders (sample for query testing)
INSERT INTO Orders (OrderDate, Quantity, TotalCost, CustomerID, MenuItemID, StaffID) VALUES
('2022-10-10', 2,  86.50, 1, 1, 1),
('2022-10-11', 1,  45.00, 2, 2, 2),
('2022-10-12', 3, 120.75, 3, 9, 4),
('2022-10-13', 2,  65.00, 4, 4, 3),
('2022-10-14', 1,  75.50, 5, 8, 5),
('2022-11-01', 4, 200.00, 1, 9, 1),
('2022-11-02', 2,  95.00, 3, 6, 2);

-- Order Delivery Status
INSERT INTO OrderDeliveryStatus (OrderID, DeliveryDate, Status) VALUES
(1, '2022-10-11', 'Delivered'),
(2, '2022-10-12', 'Delivered'),
(3, '2022-10-13', 'Pending'),
(4, '2022-10-14', 'Cancelled'),
(5, '2022-10-15', 'Delivered');


-- ============================================================
-- SECTION 3: STORED PROCEDURES
-- ============================================================

-- ------------------------------------------------------------
-- PROCEDURE 1: GetMaxQuantity
-- Purpose : Returns the maximum quantity ordered in Orders table
-- Params  : None
-- Usage   : CALL GetMaxQuantity();
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS GetMaxQuantity;

DELIMITER $$
CREATE PROCEDURE GetMaxQuantity()
BEGIN
    SELECT MAX(Quantity) AS 'Max Quantity in Order'
    FROM Orders;
END$$
DELIMITER ;


-- ------------------------------------------------------------
-- PROCEDURE 2: CheckBooking
-- Purpose : Checks if a specific table is already booked on a date
-- Params  : IN BookingDate DATE, IN TableNo INT
-- Usage   : CALL CheckBooking('2022-10-10', 5);
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS CheckBooking;

DELIMITER $$
CREATE PROCEDURE CheckBooking(
    IN check_date     DATE,
    IN check_table    INT
)
BEGIN
    DECLARE booking_count INT DEFAULT 0;

    SELECT COUNT(*) INTO booking_count
    FROM Booking
    WHERE BookingDate = check_date
      AND TableNumber = check_table;

    IF booking_count > 0 THEN
        SELECT CONCAT('Table ', check_table,
                      ' is already booked on ', check_date) AS 'Booking Status';
    ELSE
        SELECT CONCAT('Table ', check_table,
                      ' is available on ', check_date) AS 'Booking Status';
    END IF;
END$$
DELIMITER ;


-- ------------------------------------------------------------
-- PROCEDURE 3: AddValidBooking (ManageBooking)
-- Purpose : Adds a booking using a transaction; rolls back if
--           the table is already taken on that date
-- Params  : IN BookingDate DATE, IN TableNo INT, IN CustID INT
-- Usage   : CALL AddValidBooking('2022-11-15', 3, 2);
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS AddValidBooking;

DELIMITER $$
CREATE PROCEDURE AddValidBooking(
    IN  new_date    DATE,
    IN  new_table   INT,
    IN  cust_id     INT
)
BEGIN
    DECLARE booking_count INT DEFAULT 0;

    START TRANSACTION;

    INSERT INTO Booking (BookingDate, TableNumber, CustomerID)
    VALUES (new_date, new_table, cust_id);

    SELECT COUNT(*) INTO booking_count
    FROM Booking
    WHERE BookingDate  = new_date
      AND TableNumber  = new_table;

    IF booking_count > 1 THEN
        ROLLBACK;
        SELECT CONCAT('Table ', new_table,
                      ' is already booked on ', new_date,
                      ' — booking cancelled.') AS 'Booking Status';
    ELSE
        COMMIT;
        SELECT CONCAT('Table ', new_table,
                      ' successfully booked on ', new_date) AS 'Booking Status';
    END IF;
END$$
DELIMITER ;


-- ------------------------------------------------------------
-- PROCEDURE 4: ManageBooking
-- Purpose : Checks booking status for a given date and table
-- Params  : IN BookingDate DATE, IN TableNo INT
-- Usage   : CALL ManageBooking('2022-10-10', 5);
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS ManageBooking;

DELIMITER $$
CREATE PROCEDURE ManageBooking(
    IN manage_date  DATE,
    IN manage_table INT
)
BEGIN
    DECLARE rec_count INT DEFAULT 0;

    SELECT COUNT(*) INTO rec_count
    FROM Booking
    WHERE BookingDate = manage_date
      AND TableNumber = manage_table;

    IF rec_count > 0 THEN
        SELECT CONCAT('Table ', manage_table,
                      ' is booked on ', manage_date) AS 'Booking Status';
    ELSE
        SELECT CONCAT('Table ', manage_table,
                      ' is free on ', manage_date) AS 'Booking Status';
    END IF;
END$$
DELIMITER ;


-- ------------------------------------------------------------
-- PROCEDURE 5: AddBooking
-- Purpose : Adds a new booking record
-- Params  : IN BookingID INT, IN CustID INT,
--           IN BookingDate DATE, IN TableNo INT
-- Usage   : CALL AddBooking(5, 3, '2022-12-01', 4);
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS AddBooking;

DELIMITER $$
CREATE PROCEDURE AddBooking(
    IN new_booking_id  INT,
    IN cust_id         INT,
    IN new_date        DATE,
    IN new_table       INT
)
BEGIN
    INSERT INTO Booking (BookingID, CustomerID, BookingDate, TableNumber)
    VALUES (new_booking_id, cust_id, new_date, new_table);

    SELECT 'New booking added successfully' AS Confirmation;
END$$
DELIMITER ;


-- ------------------------------------------------------------
-- PROCEDURE 6: UpdateBooking
-- Purpose : Updates the date of an existing booking
-- Params  : IN BookingID INT, IN NewDate DATE
-- Usage   : CALL UpdateBooking(1, '2022-12-01');
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS UpdateBooking;

DELIMITER $$
CREATE PROCEDURE UpdateBooking(
    IN upd_booking_id INT,
    IN upd_date       DATE
)
BEGIN
    UPDATE Booking
    SET    BookingDate = upd_date
    WHERE  BookingID   = upd_booking_id;

    SELECT CONCAT('Booking ', upd_booking_id,
                  ' updated to ', upd_date) AS Confirmation;
END$$
DELIMITER ;


-- ------------------------------------------------------------
-- PROCEDURE 7: CancelBooking
-- Purpose : Deletes a booking record by BookingID
-- Params  : IN BookingID INT
-- Usage   : CALL CancelBooking(3);
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS CancelBooking;

DELIMITER $$
CREATE PROCEDURE CancelBooking(
    IN del_booking_id INT
)
BEGIN
    DELETE FROM Booking
    WHERE BookingID = del_booking_id;

    SELECT CONCAT('Booking ', del_booking_id,
                  ' cancelled successfully') AS Confirmation;
END$$
DELIMITER ;


-- ============================================================
-- SECTION 4: VIRTUAL TABLES (VIEWS) FOR SALES REPORTS
-- ============================================================

-- View: Orders with customer details
CREATE OR REPLACE VIEW OrdersView AS
SELECT
    o.OrderID,
    o.OrderDate,
    o.Quantity,
    o.TotalCost,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    m.ItemName,
    m.Category
FROM Orders o
JOIN Customer c ON o.CustomerID = c.CustomerID
JOIN Menu    m ON o.MenuItemID  = m.MenuItemID;

-- View: Customers who spent more than $60 (for promotional campaign)
CREATE OR REPLACE VIEW HighValueCustomers AS
SELECT
    CONCAT(c.FirstName, ' ', c.LastName) AS FullName,
    c.Phone,
    c.Email,
    o.TotalCost
FROM Customer c
JOIN Orders o ON c.CustomerID = o.CustomerID
WHERE o.TotalCost > 60
ORDER BY o.TotalCost DESC;


-- ============================================================
-- SECTION 5: QUICK TEST CALLS
-- ============================================================

-- Test all procedures:
-- CALL GetMaxQuantity();
-- CALL CheckBooking('2022-10-10', 5);
-- CALL ManageBooking('2022-10-10', 5);
-- CALL AddBooking(5, 2, '2022-12-01', 4);
-- CALL UpdateBooking(1, '2022-12-15');
-- CALL CancelBooking(5);
-- CALL AddValidBooking('2022-10-10', 5, 2);  -- should ROLLBACK
-- CALL AddValidBooking('2022-12-20', 6, 3);  -- should COMMIT

-- View test:
-- SELECT * FROM OrdersView;
-- SELECT * FROM HighValueCustomers;
