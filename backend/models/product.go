package models

import (
	"database/sql"
	"errors"
	"time"
)

type Product struct {
	ID          int       `json:"id"`
	Name        string    `json:"name"`
	Price       float64   `json:"price"`
	ImageURL    string    `json:"image_url"`
	Description string    `json:"description"`
	Rating      float64   `json:"rating"`
	ReviewCount int       `json:"review_count"`
	Category    string    `json:"category"`
	CreatedAt   time.Time `json:"created_at"`
	UpdatedAt   time.Time `json:"updated_at"`
}

// GetAllProducts fetches all products from the database
func GetAllProducts(db *sql.DB) ([]Product, error) {
	// Check if database is connected
	if db == nil {
		return nil, errors.New("database connection is not available")
	}

	rows, err := db.Query("SELECT id, name, price, image_url, description, rating, review_count, category, created_at, updated_at FROM products")
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var products []Product
	for rows.Next() {
		var p Product
		err := rows.Scan(&p.ID, &p.Name, &p.Price, &p.ImageURL, &p.Description, &p.Rating, &p.ReviewCount, &p.Category, &p.CreatedAt, &p.UpdatedAt)
		if err != nil {
			return nil, err
		}
		products = append(products, p)
	}

	// Check for errors from iterating over rows
	if err = rows.Err(); err != nil {
		return nil, err
	}

	return products, nil
}

// GetProductByID fetches a single product by ID
func GetProductByID(db *sql.DB, id int) (Product, error) {
	// Check if database is connected
	if db == nil {
		return Product{}, errors.New("database connection is not available")
	}

	var p Product
	row := db.QueryRow("SELECT id, name, price, image_url, description, rating, review_count, category, created_at, updated_at FROM products WHERE id = ?", id)
	err := row.Scan(&p.ID, &p.Name, &p.Price, &p.ImageURL, &p.Description, &p.Rating, &p.ReviewCount, &p.Category, &p.CreatedAt, &p.UpdatedAt)
	return p, err
}

// GetProductsByCategory fetches products by category
func GetProductsByCategory(db *sql.DB, category string) ([]Product, error) {
	// Check if database is connected
	if db == nil {
		return nil, errors.New("database connection is not available")
	}

	rows, err := db.Query("SELECT id, name, price, image_url, description, rating, review_count, category, created_at, updated_at FROM products WHERE category = ?", category)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var products []Product
	for rows.Next() {
		var p Product
		err := rows.Scan(&p.ID, &p.Name, &p.Price, &p.ImageURL, &p.Description, &p.Rating, &p.ReviewCount, &p.Category, &p.CreatedAt, &p.UpdatedAt)
		if err != nil {
			return nil, err
		}
		products = append(products, p)
	}

	// Check for errors from iterating over rows
	if err = rows.Err(); err != nil {
		return nil, err
	}

	return products, nil
}

// SearchProducts searches for products by name or description
func SearchProducts(db *sql.DB, query string) ([]Product, error) {
	// Check if database is connected
	if db == nil {
		return nil, errors.New("database connection is not available")
	}

	searchQuery := "%" + query + "%"
	rows, err := db.Query("SELECT id, name, price, image_url, description, rating, review_count, category, created_at, updated_at FROM products WHERE name LIKE ? OR description LIKE ?", searchQuery, searchQuery)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var products []Product
	for rows.Next() {
		var p Product
		err := rows.Scan(&p.ID, &p.Name, &p.Price, &p.ImageURL, &p.Description, &p.Rating, &p.ReviewCount, &p.Category, &p.CreatedAt, &p.UpdatedAt)
		if err != nil {
			return nil, err
		}
		products = append(products, p)
	}

	// Check for errors from iterating over rows
	if err = rows.Err(); err != nil {
		return nil, err
	}

	return products, nil
}

// CreateProduct inserts a new product into the database
func CreateProduct(db *sql.DB, product Product) (int64, error) {
	// Check if database is connected
	if db == nil {
		return 0, errors.New("database connection is not available")
	}

	result, err := db.Exec(
		"INSERT INTO products (name, price, image_url, description, rating, review_count, category, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
		product.Name, product.Price, product.ImageURL, product.Description, product.Rating, product.ReviewCount, product.Category, time.Now(), time.Now(),
	)
	if err != nil {
		return 0, err
	}

	id, err := result.LastInsertId()
	if err != nil {
		return 0, err
	}

	return id, nil
}

// UpdateProduct updates an existing product in the database
func UpdateProduct(db *sql.DB, product Product) error {
	// Check if database is connected
	if db == nil {
		return errors.New("database connection is not available")
	}

	_, err := db.Exec(
		"UPDATE products SET name = ?, price = ?, image_url = ?, description = ?, rating = ?, review_count = ?, category = ?, updated_at = ? WHERE id = ?",
		product.Name, product.Price, product.ImageURL, product.Description, product.Rating, product.ReviewCount, product.Category, time.Now(), product.ID,
	)
	return err
}

// DeleteProduct removes a product from the database
func DeleteProduct(db *sql.DB, id int) error {
	// Check if database is connected
	if db == nil {
		return errors.New("database connection is not available")
	}

	_, err := db.Exec("DELETE FROM products WHERE id = ?", id)
	return err
}
