package controllers

import (
	"encoding/json"
	"net/http"
	"strconv"
	"strings"

	"backend/config"
	"backend/models"

	"github.com/gorilla/mux"
)

// setCorsHeaders sets CORS headers for responses
func setCorsHeaders(w http.ResponseWriter) {
	w.Header().Set("Access-Control-Allow-Origin", "*")
	w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
	w.Header().Set("Access-Control-Allow-Headers", "Content-Type, Authorization")
}

// GetAllProducts handles GET /products
func GetAllProducts(w http.ResponseWriter, r *http.Request) {
	// Set CORS headers
	setCorsHeaders(w)

	products, err := models.GetAllProducts(config.DB)
	if err != nil {
		// If there's a database error, return empty array instead of error
		// This allows the app to work even without database connection
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode([]models.Product{})
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(products)
}

// GetProductByID handles GET /products/{id}
func GetProductByID(w http.ResponseWriter, r *http.Request) {
	// Set CORS headers
	setCorsHeaders(w)

	vars := mux.Vars(r)
	id, err := strconv.Atoi(vars["id"])
	if err != nil {
		http.Error(w, "Invalid product ID", http.StatusBadRequest)
		return
	}

	product, err := models.GetProductByID(config.DB, id)
	if err != nil {
		http.Error(w, "Product not found", http.StatusNotFound)
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(product)
}

// GetProductsByCategory handles GET /products/category/{category}
func GetProductsByCategory(w http.ResponseWriter, r *http.Request) {
	// Set CORS headers
	setCorsHeaders(w)

	vars := mux.Vars(r)
	category := strings.ReplaceAll(vars["category"], "+", " ") // Replace + with spaces

	products, err := models.GetProductsByCategory(config.DB, category)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(products)
}

// SearchProducts handles GET /products/search/{query}
func SearchProducts(w http.ResponseWriter, r *http.Request) {
	// Set CORS headers
	setCorsHeaders(w)

	vars := mux.Vars(r)
	query := vars["query"]

	products, err := models.SearchProducts(config.DB, query)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(products)
}

// CreateProduct handles POST /products
func CreateProduct(w http.ResponseWriter, r *http.Request) {
	// Set CORS headers
	setCorsHeaders(w)

	var product models.Product
	err := json.NewDecoder(r.Body).Decode(&product)
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}

	id, err := models.CreateProduct(config.DB, product)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	product.ID = int(id)
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusCreated)
	json.NewEncoder(w).Encode(product)
}

// UpdateProduct handles PUT /products/{id}
func UpdateProduct(w http.ResponseWriter, r *http.Request) {
	// Set CORS headers
	setCorsHeaders(w)

	vars := mux.Vars(r)
	id, err := strconv.Atoi(vars["id"])
	if err != nil {
		http.Error(w, "Invalid product ID", http.StatusBadRequest)
		return
	}

	var product models.Product
	err = json.NewDecoder(r.Body).Decode(&product)
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}

	product.ID = id
	err = models.UpdateProduct(config.DB, product)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(product)
}

// DeleteProduct handles DELETE /products/{id}
func DeleteProduct(w http.ResponseWriter, r *http.Request) {
	// Set CORS headers
	setCorsHeaders(w)

	vars := mux.Vars(r)
	id, err := strconv.Atoi(vars["id"])
	if err != nil {
		http.Error(w, "Invalid product ID", http.StatusBadRequest)
		return
	}

	err = models.DeleteProduct(config.DB, id)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	w.WriteHeader(http.StatusNoContent)
}
