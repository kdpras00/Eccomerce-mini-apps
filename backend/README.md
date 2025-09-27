# Go Backend for Flutter E-Commerce App

This is the Go backend for the Flutter e-commerce application. It provides RESTful APIs for managing products and connects to a MySQL database.

## Prerequisites

1. Go (version 1.16 or higher)
2. MySQL database
3. Git

## Setup Instructions

### 1. Database Setup

#### Option 1: Using MySQL Command Line
1. Make sure MySQL is installed and running on your system
2. Connect to MySQL:
   ```bash
   mysql -u root -p
   ```
3. Run the setup script:
   ```sql
   source setup_db.sql
   ```

#### Option 2: Manual Setup
1. Create a MySQL database:
   ```sql
   CREATE DATABASE ecommerce_db;
   ```
2. Use the database:
   ```sql
   USE ecommerce_db;
   ```
3. Create the products table and insert sample data using the schema in [setup_db.sql](file:///C:/Users/pras/OneDrive/Desktop/my_flutter_app/backend/setup_db.sql)

### 2. Environment Configuration

Update the [.env](file:///C:/Users/pras/OneDrive/Desktop/my_flutter_app/backend/.env) file with your MySQL database credentials:
```
DB_USER=your_mysql_username
DB_PASSWORD=your_mysql_password
DB_ADDRESS=127.0.0.1:3306
DB_NAME=ecommerce_db
```

If you created a dedicated user using the setup script, use:
```
DB_USER=ecommerce_user
DB_PASSWORD=your_password
DB_ADDRESS=127.0.0.1:3306
DB_NAME=ecommerce_db
```

### 3. Install Dependencies

Navigate to the backend directory and install the required Go packages:

On Windows:
```bash
setup.bat
```

On macOS/Linux:
```bash
go mod tidy
```

### 4. Run the Server

Start the Go server:
```bash
go run main.go
```

The server will start on port 8080.

## API Endpoints

- `GET /api/products` - Get all products
- `GET /api/products/{id}` - Get a specific product by ID
- `POST /api/products` - Create a new product
- `PUT /api/products/{id}` - Update an existing product
- `DELETE /api/products/{id}` - Delete a product

## Project Structure

```
backend/
├── config/
│   └── database.go      # Database configuration
├── controllers/
│   └── product_controller.go  # Product API handlers
├── models/
│   └── product.go       # Product model and database operations
├── routes/
│   └── routes.go        # API route definitions
├── .env                 # Environment variables
├── go.mod               # Go module definition
├── go.sum               # Go dependencies checksums
├── main.go              # Main application entry point
├── schema.sql           # Database schema and sample data
├── setup_db.sql         # Complete database setup script
└── setup.bat            # Windows setup script
```

## Dependencies

- [gorilla/mux](https://github.com/gorilla/mux) - HTTP router
- [go-sql-driver/mysql](https://github.com/go-sql-driver/mysql) - MySQL driver
- [joho/godotenv](https://github.com/joho/godotenv) - Environment variable loader

## Troubleshooting

### Database Connection Issues
1. Make sure MySQL is running
2. Verify your credentials in the [.env](file:///C:/Users/pras/OneDrive/Desktop/my_flutter_app/backend/.env) file
3. Check that the database `ecommerce_db` exists
4. Ensure the user has proper permissions

### Port Already in Use
If port 8080 is already in use, you can change it in [main.go](file:///C:/Users/pras/OneDrive/Desktop/my_flutter_app/backend/main.go):
```go
fmt.Println("Server starting on port 8080...")
log.Fatal(http.ListenAndServe(":8080", router))
```

### Testing the API
You can test the API using curl:
```bash
# Get all products
curl http://localhost:8080/api/products

# Get a specific product
curl http://localhost:8080/api/products/1
```