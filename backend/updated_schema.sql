-- Setup script for MySQL database with category column
-- Run these commands in your MySQL client

-- 1. Create the database
CREATE DATABASE IF NOT EXISTS ecommerce_db;

-- 2. Use the database
USE ecommerce_db;

-- 3. Create products table with category column
CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    image_url VARCHAR(500),
    description TEXT,
    rating DECIMAL(3, 2) DEFAULT 0.0,
    review_count INT DEFAULT 0,
    category VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 4. Insert sample data with categories
INSERT INTO products (name, price, image_url, description, rating, review_count, category) VALUES
('Gaming Laptop', 15000000.00, 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?q=80&w=871&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'High-performance gaming laptop with the latest graphics card and processor. Perfect for gaming and professional work.', 4.8, 245, 'Electronics'),
('Smartphone', 7500000.00, 'https://images.unsplash.com/photo-1595941069915-4ebc5197c14a?q=80&w=870&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Latest smartphone with advanced camera technology and all-day battery life.', 4.6, 189, 'Electronics'),
('Wireless Headphones', 1250000.00, 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?q=80&w=870&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Premium wireless headphones with noise cancellation and 30-hour battery life.', 4.7, 98, 'Electronics'),
('Smart Watch', 2500000.00, 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?q=80&w=897&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Feature-rich smartwatch with health monitoring and fitness tracking capabilities.', 4.3, 156, 'Electronics'),
('Bluetooth Speaker', 850000.00, 'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?q=80&w=870&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Portable Bluetooth speaker with 360-degree sound and waterproof design.', 4.5, 76, 'Electronics'),
('Tablet', 4500000.00, 'https://images.unsplash.com/photo-1546435770-a3e426bf472b?q=80&w=865&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Lightweight tablet perfect for work and entertainment on the go.', 4.4, 203, 'Electronics'),
('T-Shirt', 150000.00, 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?q=80&w=880&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Comfortable cotton t-shirt available in multiple colors and sizes.', 4.2, 89, 'Clothing'),
('Jeans', 450000.00, 'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?q=80&w=880&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Classic denim jeans with a perfect fit for everyday wear.', 4.5, 142, 'Clothing'),
('Running Shoes', 850000.00, 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?q=80&w=870&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Lightweight running shoes with excellent cushioning and support.', 4.7, 210, 'Clothing'),
('Book: Flutter Development', 350000.00, 'https://images.unsplash.com/photo-1532015234820-66ae258f098e?q=80&w=880&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'Comprehensive guide to Flutter development with real-world examples.', 4.8, 96, 'Books');

-- 5. Create a user for the application (optional but recommended)
-- Replace 'your_password' with a strong password
CREATE USER IF NOT EXISTS 'ecommerce_user'@'localhost' IDENTIFIED BY 'your_password';

-- 6. Grant privileges to the user
GRANT SELECT, INSERT, UPDATE, DELETE ON ecommerce_db.* TO 'ecommerce_user'@'localhost';

-- 7. Flush privileges
FLUSH PRIVILEGES;

-- 8. Test the setup
SELECT COUNT(*) as product_count FROM products;