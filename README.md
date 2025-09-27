🛍️ Mini E-Commerce App






A feature-rich e-commerce mobile app built with Flutter on the frontend and Go + MySQL on the backend.
Designed to deliver a smooth shopping experience — from browsing products to order tracking. 🚀

✨ Features
🧩 Core Functionality

🛍️ Browse products in a responsive grid layout

🛒 Add/remove items from shopping cart

💳 Complete checkout process

📜 View order history

🌟 Enhanced Features

🔍 Product Search – Quickly find items

❤️ Wishlist – Save favorite products

👤 User Profile – Manage account & order history

⭐ Product Ratings – See reviews & scores

📝 Detailed Descriptions – Rich product details

📦 Order Tracking – Keep track of past purchases

⚙️ Backend Integration

🌐 Go REST API with Gorilla Mux

🗄️ MySQL Database for persistence

🔗 Seamless API Communication with Flutter

📱 Screens

🏠 Home Screen

Featured products (fetched from backend)

Promotional banner

Quick add-to-cart

📂 Categories Screen

Browse by category

Icon-based navigation

👤 Profile Screen

User info & settings

Expandable order history

🛒 Cart Screen

Review cart items

Update / remove items

Checkout process

🛠️ Technical Overview
🔖 Models

Product → id, name, price, image, description, rating

CartItem → product + quantity

FavoriteItem → wishlist data

Order → order details with items & totals

UserProfile → user info

🧱 Widgets

Custom product cards ⭐

Search delegate 🔍

Expandable order items 📦

Profile header 👤

🖥️ Backend (Go)

RESTful API with CRUD endpoints

Configurable .env for environment variables

MySQL schema for products & orders

🚀 Getting Started
🔧 Flutter App
# Install dependencies
flutter pub get

# Run the app
flutter run

🔧 Go Backend
# Install dependencies
go mod tidy

# Run server
go run main.go


💡 The backend will start on http://localhost:8080
 and the Flutter app connects automatically.

📂 Project Structure
.
├── lib/                 # Flutter frontend
│   ├── main.dart        # Entry point
│   ├── services/        # API integration
│   └── ui/              # Widgets & screens
├── backend/             # Go backend
│   ├── config/          # DB config
│   ├── controllers/     # API logic
│   ├── models/          # Data models
│   ├── routes/          # API routes
│   ├── main.go          # Main server
│   ├── schema.sql       # Database schema
│   └── .env             # Environment variables

📸 Screenshots

(Add screenshots/gif previews of your app here)

🔮 Future Enhancements

🔐 User authentication (JWT / OAuth)

💳 Payment gateway integration

🔔 Push notifications

🧾 Advanced filtering & sorting

👨‍💼 Admin panel for product management

🛠️ Order & user management backend

👉 Feel free to fork & ⭐ star this repo if you find it useful!