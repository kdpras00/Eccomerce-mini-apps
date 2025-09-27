-- Setup script for MySQL database
-- Run these commands in your MySQL client

-- 1. Create the database
CREATE DATABASE IF NOT EXISTS ecommerce_db;

-- 2. Use the database
USE ecommerce_db;

-- 3. Create products table
CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    image_url VARCHAR(500),
    description TEXT,
    rating DECIMAL(3, 2) DEFAULT 0.0,
    review_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 4. Insert sample data
INSERT INTO products (name, price, image_url, description, rating, review_count) VALUES
('Gaming Laptop', 15000000.00, 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?q=80&w=871&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'High-performance gaming laptop with the latest graphics card and processor. Perfect for gaming and professional work.', 4.8, 245),
('Smartphone', 7500000.00, 'https://images.unsplash.com/photo-1595941069915-4ebc5197c14a?q=80&w=870&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Latest smartphone with advanced camera technology and all-day battery life.', 4.6, 189),
('Wireless Headphones', 1250000.00, 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?q=80&w=870&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Premium wireless headphones with noise cancellation and 30-hour battery life.', 4.7, 98),
('Smart Watch', 2500000.00, 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?q=80&w=897&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Feature-rich smartwatch with health monitoring and fitness tracking capabilities.', 4.3, 156),
('Bluetooth Speaker', 850000.00, 'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?q=80&w=870&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Portable Bluetooth speaker with 360-degree sound and waterproof design.', 4.5, 76),
('Tablet', 4500000.00, 'https://images.unsplash.com/photo-1546435770-a3e426bf472b?q=80&w=865&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Lightweight tablet perfect for work and entertainment on the go.', 4.4, 203);

-- 5. Create a user for the application (optional but recommended)
-- Replace 'your_password' with a strong password
CREATE USER IF NOT EXISTS 'ecommerce_user'@'localhost' IDENTIFIED BY 'your_password';

-- 6. Grant privileges to the user
GRANT SELECT, INSERT, UPDATE, DELETE ON ecommerce_db.* TO 'ecommerce_user'@'localhost';

-- 7. Flush privileges
FLUSH PRIVILEGES;

-- 8. Test the setup
SELECT COUNT(*) as product_count FROM products;