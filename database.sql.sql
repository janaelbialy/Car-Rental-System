-- =============================================
-- 02_Create_Tables.sql
-- Car Rental System 
-- =============================================

CREATE DATABASE IF NOT EXISTS CarRentalSystem;
USE CarRentalSystem;

-- =========================
-- 1. Locations Table
-- =========================
CREATE TABLE locations (
    location_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    address TEXT,
    city VARCHAR(50),
    state VARCHAR(50),
    zip_code VARCHAR(20),
    phone VARCHAR(20),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- 2. Customers Table
-- =========================
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    license_number VARCHAR(50) UNIQUE NOT NULL,
    address TEXT,
    date_of_birth DATE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- 3. Vehicles Table
-- =========================
CREATE TABLE vehicles (
    vehicle_id INT PRIMARY KEY AUTO_INCREMENT,
    make VARCHAR(50) NOT NULL,
    model VARCHAR(50) NOT NULL,
    year INT,
    license_plate VARCHAR(20) UNIQUE NOT NULL,
    vehicle_type ENUM('Sedan','SUV','Truck','Luxury','Van') NOT NULL,
    color VARCHAR(30),
    mileage INT DEFAULT 0,
    daily_rate DECIMAL(10,2) NOT NULL,
    status ENUM('available','rented','maintenance') DEFAULT 'available',
    location_id INT,
    image_url VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (location_id) REFERENCES locations(location_id) ON DELETE SET NULL
);

-- =========================
-- 4. Employees Table
-- =========================
CREATE TABLE employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    role ENUM('Manager','Agent','Mechanic') NOT NULL,
    location_id INT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (location_id) REFERENCES locations(location_id) ON DELETE SET NULL
);

-- =========================
-- 5. Bookings Table
-- =========================
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    vehicle_id INT NOT NULL,
    employee_id INT,
    pickup_location_id INT NOT NULL,
    return_location_id INT NOT NULL,
    booking_reference VARCHAR(20) UNIQUE NOT NULL,
    pickup_date DATETIME NOT NULL,
    return_date DATETIME NOT NULL,
    actual_return_date DATETIME,
    total_cost DECIMAL(10,2) NOT NULL,
    status ENUM('pending','confirmed','cancelled','completed','overdue') DEFAULT 'pending',
    created_by INT,
    closed_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    FOREIGN KEY (pickup_location_id) REFERENCES locations(location_id),
    FOREIGN KEY (return_location_id) REFERENCES locations(location_id),
    FOREIGN KEY (created_by) REFERENCES employees(employee_id),
    FOREIGN KEY (closed_by) REFERENCES employees(employee_id),
    CONSTRAINT chk_return_after_pickup CHECK (return_date > pickup_date)
);

-- =========================
-- 6. Payment Methods
-- =========================
CREATE TABLE payment_methods (
    method_id INT PRIMARY KEY AUTO_INCREMENT,
    method_name VARCHAR(50) NOT NULL UNIQUE
);

-- =========================
-- 7. Payments Table
-- =========================
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL,
    method_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    transaction_id VARCHAR(100),
    payment_status ENUM('pending','paid','refunded','failed') DEFAULT 'pending',
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE,
    FOREIGN KEY (method_id) REFERENCES payment_methods(method_id)
);

-- =========================
-- 8. Vehicle Maintenance
-- =========================
CREATE TABLE vehicle_maintenance (
    maintenance_id INT PRIMARY KEY AUTO_INCREMENT,
    vehicle_id INT NOT NULL,
    description TEXT,
    start_date DATE NOT NULL,
    end_date DATE,
    cost DECIMAL(10,2),
    status ENUM('scheduled','in_progress','completed') DEFAULT 'scheduled',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id) ON DELETE CASCADE
);

-- =========================
-- Indexes for Performance
-- =========================
CREATE INDEX idx_booking_dates ON bookings(pickup_date, return_date);
CREATE INDEX idx_vehicle_status ON vehicles(status);
CREATE INDEX idx_booking_status ON bookings(status);
CREATE INDEX idx_customer_email ON customers(email);
CREATE INDEX idx_license_plate ON vehicles(license_plate);

-- =========================
-- Trigger: Auto-update vehicle status
-- =========================
DELIMITER $$
CREATE TRIGGER trg_update_vehicle_status
AFTER UPDATE ON bookings
FOR EACH ROW
BEGIN
    IF NEW.status = 'confirmed' AND OLD.status != 'confirmed' THEN
        UPDATE vehicles SET status = 'rented' WHERE vehicle_id = NEW.vehicle_id;
    ELSEIF NEW.status = 'completed' AND OLD.status != 'completed' THEN
        UPDATE vehicles SET status = 'available' WHERE vehicle_id = NEW.vehicle_id;
    END IF;
END$$
DELIMITER ;

-- =========================
-- Views
-- =========================
CREATE VIEW active_bookings AS
SELECT * FROM bookings WHERE status IN ('pending', 'confirmed');

CREATE VIEW available_vehicles AS
SELECT * FROM vehicles WHERE status = 'available';

-- =============================================
-- 03_Insert_Data.sql - Rich Sample Data
-- =============================================

-- 1. Locations (10 rows)
INSERT INTO locations (name, address, city, state, zip_code, phone) VALUES
('Downtown Branch', '123 Main St', 'New York', 'NY', '10001', '555-0101'),
('Airport Branch', '456 Airport Rd', 'New York', 'NY', '10002', '555-0102'),
('Suburban Branch', '789 Oak Ave', 'Newark', 'NJ', '07101', '555-0103'),
('Brooklyn Branch', '101 Atlantic Ave', 'Brooklyn', 'NY', '11201', '555-0104'),
('Manhattan West', '200 8th Ave', 'New York', 'NY', '10011', '555-0105'),
('Queens Branch', '300 Northern Blvd', 'Queens', 'NY', '11101', '555-0106'),
('Jersey City', '50 Journal Square', 'Jersey City', 'NJ', '07306', '555-0107');

-- 2. Customers (12 rows)
INSERT INTO customers (first_name, last_name, email, phone, license_number, address, date_of_birth) VALUES
('John', 'Doe', 'john.doe@email.com', '555-1001', 'NY123456', '100 Park Ave, NY', '1985-03-15'),
('Jane', 'Smith', 'jane.smith@email.com', '555-1002', 'NY789012', '200 Broadway, NY', '1990-07-22'),
('Mike', 'Johnson', 'mike.j@email.com', '555-1003', 'NY345678', '300 5th Ave, NY', '1988-11-30'),
('Anna', 'Davis', 'anna.d25@email.com', '555-1004', 'NY901240', '400 Madison Ave, NY', '1992-05-10'),
('David', 'Wilson', 'david.w@email.com', '555-1005', 'NY456789', '500 Lexington Ave', '1987-09-12'),
('Emma', 'Brown', 'emma.b@email.com', '555-1006', 'NY112233', '600 3rd Ave', '1995-04-18'),
('James', 'Taylor', 'james.t@email.com', '555-1007', 'NY998877', '700 7th St', '1989-12-05'),
('Olivia', 'Martinez', 'olivia.m@email.com', '555-1008', 'NY554433', '800 8th Ave', '1993-06-25'),
('Liam', 'Anderson', 'liam.a@email.com', '555-1009', 'NY667788', '900 Broadway', '1986-02-14');

-- 3. Employees (8 rows)
INSERT INTO employees (first_name, last_name, email, phone, role, location_id) VALUES
('Sarah', 'Wilson', 'sarah.w@crental.com', '555-2001', 'Manager', 1),
('Tom', 'Brown', 'tom.b@crental.com', '555-2002', 'Agent', 1),
('Lisa', 'Garcia', 'lisa.g@crental.com', '555-2003', 'Mechanic', 2),
('Ahmed', 'Khan', 'ahmed.k@crental.com', '555-2004', 'Agent', 3),
('Maria', 'Rodriguez', 'maria.r@crental.com', '555-2005', 'Manager', 2),
('Robert', 'Lee', 'robert.l@crental.com', '555-2006', 'Agent', 4),
('Sophia', 'Chen', 'sophia.c@crental.com', '555-2007', 'Mechanic', 1);

-- 4. Vehicles (15 rows)
INSERT INTO vehicles (make, model, year, license_plate, vehicle_type, color, mileage, daily_rate, status, location_id) VALUES
('Toyota', 'Camry', 2022, 'ABC123', 'Sedan', 'Silver', 15000, 59.99, 'available', 1),
('Honda', 'CR-V', 2023, 'XYZ789', 'SUV', 'Blue', 8000, 79.99, 'available', 1),
('Ford', 'F-150', 2021, 'DEF456', 'Truck', 'Black', 25000, 99.99, 'available', 2),
('BMW', '3 Series', 2023, 'GHI789', 'Luxury', 'White', 5000, 149.99, 'available', 1),
('Nissan', 'Rogue', 2022, 'JKL012', 'SUV', 'Red', 12000, 85.00, 'available', 3),
('Mercedes', 'C-Class', 2024, 'MNO345', 'Luxury', 'Black', 3000, 169.99, 'available', 1),
('Chevrolet', 'Silverado', 2022, 'PQR678', 'Truck', 'Blue', 18000, 110.00, 'maintenance', 2),
('Toyota', 'Corolla', 2023, 'STU901', 'Sedan', 'White', 9000, 55.00, 'available', 4),
('Honda', 'Civic', 2022, 'VWX234', 'Sedan', 'Red', 14000, 62.50, 'available', 1),
('Tesla', 'Model 3', 2024, 'YZA567', 'Luxury', 'Black', 2000, 199.99, 'available', 1);

-- 5. Payment Methods
INSERT INTO payment_methods (method_name) VALUES 
('Cash'), ('Credit Card'), ('Debit Card'), ('Online Transfer'), ('PayPal');

-- 6. Bookings (20+ rows)
INSERT INTO bookings (booking_reference, customer_id, vehicle_id, employee_id, pickup_location_id, 
                      return_location_id, pickup_date, return_date, total_cost, status) VALUES
('BK2024001', 1, 1, 1, 1, 1, '2025-04-01 09:00:00', '2025-04-05 17:00:00', 239.96, 'completed'),
('BK2024002', 2, 2, 2, 2, 1, '2025-04-10 10:00:00', '2025-04-13 16:00:00', 239.97, 'confirmed'),
('BK2024003', 3, 4, 1, 1, 3, '2025-04-15 08:00:00', '2025-04-20 18:00:00', 749.95, 'confirmed'),
('BK2024004', 4, 5, 3, 3, 3, '2025-04-20 09:00:00', '2025-04-22 17:00:00', 170.00, 'pending'),
('BK2024005', 5, 6, 2, 1, 1, '2025-04-25 10:00:00', '2025-04-28 18:00:00', 509.97, 'completed'),
('BK2024006', 6, 3, 4, 2, 2, '2025-05-01 08:00:00', '2025-05-04 17:00:00', 299.97, 'confirmed'),
('BK2024007', 7, 8, 1, 4, 1, '2025-05-05 09:00:00', '2025-05-07 16:00:00', 110.00, 'pending'),
('BK2024008', 8, 9, 5, 1, 2, '2025-05-10 11:00:00', '2025-05-12 15:00:00', 125.00, 'confirmed'),
('BK2024009', 9, 10, 2, 1, 1, '2025-05-15 09:00:00', '2025-05-18 18:00:00', 599.97, 'completed'),
('BK2024010', 1, 7, 3, 2, 3, '2025-05-20 10:00:00', '2025-05-23 17:00:00', 330.00, 'pending');

-- 7. Payments
INSERT INTO payments (booking_id, method_id, amount, payment_status) VALUES
(1, 2, 239.96, 'paid'),
(2, 3, 239.97, 'paid'),
(3, 2, 749.95, 'paid'),
(5, 1, 509.97, 'paid'),
(6, 4, 299.97, 'pending'),
(9, 2, 599.97, 'paid');

-- 8. Vehicle Maintenance
INSERT INTO vehicle_maintenance (vehicle_id, description, start_date, end_date, cost, status) VALUES
(3, 'Oil change and tire rotation', '2025-04-01', '2025-04-02', 250.00, 'completed'),
(7, 'Brake inspection and pad replacement', '2025-04-10', '2025-04-12', 450.00, 'completed'),
(4, 'Full service and detailing', '2025-05-01', NULL, 180.00, 'in_progress');

-- =============================================
-- 04_CRUD_Operations.sql
-- =============================================


-- INSERT Examples
-- Add new customer
INSERT INTO customers (first_name, last_name, email, phone, license_number, address, date_of_birth)
VALUES ('New', 'Customer', 'new.customer@email.com', '555-9999', 'NY999999', '999 Test St', '1998-01-01');

-- Add new vehicle
INSERT INTO vehicles (make, model, year, license_plate, vehicle_type, color, daily_rate, location_id)
VALUES ('Hyundai', 'Tucson', 2023, 'NEW456', 'SUV', 'Gray', 95.00, 1);

-- UPDATE Examples
UPDATE vehicles 
SET status = 'rented', mileage = mileage + 450 
WHERE vehicle_id = 1;

UPDATE bookings 
SET status = 'completed', actual_return_date = '2025-04-05 16:30:00', closed_by = 1
WHERE booking_id = 1;

-- DELETE Example (soft delete preferred)
UPDATE customers SET is_active = FALSE WHERE customer_id = 10;

-- SELECT Example
SELECT v.*, l.name AS location_name 
FROM vehicles v 
JOIN locations l ON v.location_id = l.location_id 
WHERE v.status = 'available';

-- =============================================
-- 05_Queries_and_Reports.sql
-- =============================================

-- A. JOIN Queries
-- 1. INNER JOIN: Bookings with customer and vehicle details
SELECT 
    b.booking_reference, 
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    CONCAT(v.make, ' ', v.model) AS vehicle,
    b.pickup_date, b.return_date, b.total_cost
FROM bookings b
INNER JOIN customers c ON b.customer_id = c.customer_id
INNER JOIN vehicles v ON b.vehicle_id = v.vehicle_id
WHERE b.status IN ('confirmed', 'completed');

-- 2. LEFT JOIN: All vehicles with their maintenance records
SELECT 
    v.make, v.model, v.status,
    vm.description, vm.start_date, vm.cost
FROM vehicles v
LEFT JOIN vehicle_maintenance vm ON v.vehicle_id = vm.vehicle_id;

-- B. Aggregate Functions
SELECT 
    COUNT(*) AS total_bookings,
    SUM(total_cost) AS total_revenue,
    AVG(total_cost) AS avg_booking_value
FROM bookings 
WHERE status IN ('confirmed', 'completed');

-- C. GROUP BY with HAVING
SELECT 
    v.vehicle_type,
    COUNT(b.booking_id) AS total_rentals,
    SUM(b.total_cost) AS total_revenue
FROM vehicles v
LEFT JOIN bookings b ON v.vehicle_id = b.vehicle_id
WHERE b.status IN ('confirmed', 'completed')
GROUP BY v.vehicle_type
HAVING total_rentals >= 2
ORDER BY total_revenue DESC;

-- D. Subquery
-- Customers who have rented Luxury vehicles
SELECT CONCAT(first_name, ' ', last_name) AS customer_name
FROM customers
WHERE customer_id IN (
    SELECT DISTINCT customer_id 
    FROM bookings b
    JOIN vehicles v ON b.vehicle_id = v.vehicle_id
    WHERE v.vehicle_type = 'Luxury'
);

-- E. Analytical Reports
-- Monthly Revenue Report
SELECT 
    DATE_FORMAT(pickup_date, '%Y-%m') AS month,
    COUNT(booking_id) AS bookings_count,
    SUM(total_cost) AS revenue
FROM bookings
WHERE status IN ('confirmed', 'completed')
GROUP BY DATE_FORMAT(pickup_date, '%Y-%m')
ORDER BY month DESC;

-- Top Customers
SELECT 
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(b.booking_id) AS rentals,
    SUM(b.total_cost) AS total_spent
FROM customers c
JOIN bookings b ON c.customer_id = b.customer_id
WHERE b.status IN ('confirmed', 'completed')
GROUP BY c.customer_id
ORDER BY total_spent DESC
LIMIT 5;