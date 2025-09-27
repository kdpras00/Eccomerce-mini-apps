package routes

import (
	"backend/controllers"

	"github.com/gorilla/mux"
)

func SetupRoutes(router *mux.Router) {
	// Product routes
	router.HandleFunc("/api/products", controllers.GetAllProducts).Methods("GET")
	router.HandleFunc("/api/products/{id}", controllers.GetProductByID).Methods("GET")
	router.HandleFunc("/api/products/category/{category}", controllers.GetProductsByCategory).Methods("GET")
	router.HandleFunc("/api/products/search/{query}", controllers.SearchProducts).Methods("GET")
	router.HandleFunc("/api/products", controllers.CreateProduct).Methods("POST")
	router.HandleFunc("/api/products/{id}", controllers.UpdateProduct).Methods("PUT")
	router.HandleFunc("/api/products/{id}", controllers.DeleteProduct).Methods("DELETE")
}
