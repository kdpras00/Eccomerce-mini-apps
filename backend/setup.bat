@echo off
echo Setting up Go backend environment...

echo 1. Installing Go dependencies...
go mod tidy
if %errorlevel% neq 0 (
    echo Error: Failed to install Go dependencies
    pause
    exit /b %errorlevel%
)

echo 2. Checking if .env file exists...
if not exist .env (
    echo 3. Creating .env file with default values...
    echo DB_USER=root> .env
    echo DB_PASSWORD=your_password>> .env
    echo DB_ADDRESS=127.0.0.1:3306>> .env
    echo DB_NAME=ecommerce_db>> .env
    echo .env file created. Please update it with your MySQL credentials.
) else (
    echo 3. .env file already exists
)

echo Setup completed successfully!
echo.
echo Next steps:
echo 1. Make sure MySQL is installed and running
echo 2. Create the database using setup_db.sql
echo 3. Update the .env file with your MySQL credentials
echo 4. Run 'go run main.go' to start the server
pause