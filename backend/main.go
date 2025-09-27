package main

import (
	"fmt"
	"log"
	"net/http"

	"backend/config"
	"backend/routes"

	"github.com/gorilla/mux"
)

func main() {
	// Connect to the database
	config.ConnectDB()

	// Create a new router
	router := mux.NewRouter()

	// Setup routes
	routes.SetupRoutes(router)

	// Add CORS middleware
	headers := []string{"Content-Type", "Accept", "Authorization"}
	router.Use(corsMiddleware(headers))

	// Start the server
	fmt.Println("Server starting on port 8080...")
	log.Fatal(http.ListenAndServe(":8080", router))
}

// CORS middleware to handle cross-origin requests
func corsMiddleware(allowedHeaders []string) mux.MiddlewareFunc {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			// Set CORS headers
			w.Header().Set("Access-Control-Allow-Origin", "*")
			w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
			w.Header().Set("Access-Control-Allow-Headers", "Content-Type, Authorization")

			// Handle preflight requests
			if r.Method == "OPTIONS" {
				w.WriteHeader(http.StatusOK)
				return
			}

			// Pass control to the next handler
			next.ServeHTTP(w, r)
		})
	}
}
