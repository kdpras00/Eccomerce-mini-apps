package config

import (
	"database/sql"
	"fmt"
	"log"
	"os"

	"github.com/go-sql-driver/mysql"
	"github.com/joho/godotenv"
)

var DB *sql.DB

func ConnectDB() {
	// Load environment variables
	err := godotenv.Load()
	if err != nil {
		log.Println("Warning: Error loading .env file. Using default values or environment variables.")
	}

	// Get environment variables with defaults
	dbUser := getEnv("DB_USER", "root")
	dbPass := getEnv("DB_PASSWORD", "")
	dbAddr := getEnv("DB_ADDRESS", "127.0.0.1:3306")
	dbName := getEnv("DB_NAME", "ecommerce_db")

	// Capture connection properties
	cfg := mysql.Config{
		User:                 dbUser,
		Passwd:               dbPass,
		Net:                  "tcp",
		Addr:                 dbAddr,
		DBName:               dbName,
		AllowNativePasswords: true,
		ParseTime:            true,
	}

	// Get a database handle
	DB, err = sql.Open("mysql", cfg.FormatDSN())
	if err != nil {
		log.Fatal("Error opening database: ", err)
	}

	// Set connection pool settings
	DB.SetMaxOpenConns(25)
	DB.SetMaxIdleConns(25)
	DB.SetConnMaxLifetime(5 * 60) // 5 minutes

	pingErr := DB.Ping()
	if pingErr != nil {
		log.Println("Warning: Could not ping database. Make sure MySQL is running and credentials are correct.")
		log.Println("Database connection will be retried on first request.")
		log.Println("Error details:", pingErr)
		return
	}

	fmt.Println("Connected to MySQL database!")
}

// getEnv retrieves the value of an environment variable or returns a default value
func getEnv(key, defaultValue string) string {
	value := os.Getenv(key)
	if value == "" {
		return defaultValue
	}
	return value
}
