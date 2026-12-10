# Inventory Management System - Setup Guide

## Prerequisites

### For Flutter App (Windows, Android, iOS)
1. **Flutter SDK** (3.0.0 or higher)
   - Download from: https://flutter.dev/docs/get-started/install
   - Verify installation: `flutter doctor`

2. **Platform-specific requirements:**
   - **Windows**: Visual Studio with C++ tools
   - **Android**: Android Studio with Android SDK
   - **iOS**: Xcode (macOS only)

### For Backend API
1. **Node.js** (v14 or higher)
   - Download from: https://nodejs.org/

## Installation Steps

### 1. Flutter App Setup

```bash
# Navigate to project root
cd "E:\Inventory Management"

# Install Flutter dependencies
flutter pub get

# Verify Flutter setup
flutter doctor
```

### 2. Backend API Setup

```bash
# Navigate to backend directory
cd backend

# Install Node.js dependencies
npm install

# Start the server
npm start

# Or for development with auto-reload
npm run dev
```

The API will be available at `http://localhost:3000`

## Running the Application

### Flutter App

**Windows:**
```bash
flutter run -d windows
```

**Android:**
```bash
flutter run -d android
```

**iOS:**
```bash
flutter run -d ios
```

### Backend API

```bash
cd backend
npm start
```

## Default Login Credentials

- **Email**: `admin@inventory.com`
- **Password**: `admin123`

## Features Overview

### Core Features
✅ **Product Management**
- Add, edit, and delete products
- Track stock levels
- Set minimum stock thresholds
- Barcode/QR code support

✅ **Stock Tracking**
- Automatic stock updates on sales/purchases
- Real-time inventory monitoring
- Low stock alerts

✅ **Transaction Management**
- Record sales
- Record purchases
- Stock adjustments
- Transaction history

✅ **User Authentication**
- Secure login/signup
- User session management

### Advanced Features
✅ **Barcode/QR Scanning**
- Scan products using device camera
- Quick product lookup
- Create products from scanned codes

✅ **Sales Forecasting**
- Analyze sales trends
- Project stock days remaining
- Recommended reorder quantities
- Visual charts and graphs

✅ **Supplier Integration**
- Manage supplier information
- Auto-reorder functionality
- Supplier-product linking
- Reorder threshold settings

✅ **Customizable UI**
- Dark/Light theme toggle
- Customizable primary colors
- Modern Material Design 3

✅ **Notifications**
- Low stock alerts
- Auto-reorder notifications
- Real-time updates

## Project Structure

```
inventory_management/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/                   # Data models
│   │   ├── user_model.dart
│   │   ├── product_model.dart
│   │   ├── transaction_model.dart
│   │   └── supplier_model.dart
│   ├── providers/                # State management
│   │   ├── auth_provider.dart
│   │   ├── theme_provider.dart
│   │   └── inventory_provider.dart
│   ├── screens/                  # UI screens
│   │   ├── auth/
│   │   ├── home/
│   │   ├── products/
│   │   ├── transactions/
│   │   ├── suppliers/
│   │   ├── scanner/
│   │   ├── forecasting/
│   │   └── settings/
│   ├── services/                 # Business logic
│   │   ├── database_service.dart
│   │   └── notification_service.dart
│   └── widgets/                  # Reusable widgets
├── backend/                      # Node.js API
│   ├── server.js
│   ├── package.json
│   └── README.md
└── pubspec.yaml                  # Flutter dependencies
```

## Troubleshooting

### Flutter Issues

**Issue**: Packages not found
```bash
flutter clean
flutter pub get
```

**Issue**: Build errors on Windows
- Ensure Visual Studio with C++ tools is installed
- Run `flutter doctor` to check setup

**Issue**: Android build fails
- Ensure Android SDK is properly installed
- Check `ANDROID_HOME` environment variable

### Backend Issues

**Issue**: Port already in use
- Change PORT in `backend/server.js` or use environment variable
- Kill process using port 3000

**Issue**: Database errors
- Delete `backend/inventory.db` to reset database
- Restart the server

## API Endpoints

### Authentication
- `POST /api/auth/login` - User login
- `POST /api/auth/signup` - User registration

### Products
- `GET /api/products` - List all products
- `GET /api/products/:id` - Get product details
- `GET /api/products/barcode/:barcode` - Find by barcode
- `POST /api/products` - Create product
- `PUT /api/products/:id` - Update product
- `DELETE /api/products/:id` - Delete product

### Transactions
- `GET /api/transactions` - List transactions
- `POST /api/transactions` - Create transaction

### Suppliers
- `GET /api/suppliers` - List suppliers
- `POST /api/suppliers` - Create supplier
- `PUT /api/suppliers/:id` - Update supplier
- `DELETE /api/suppliers/:id` - Delete supplier

## Development Tips

1. **Hot Reload**: Press `r` in terminal while Flutter app is running
2. **Hot Restart**: Press `R` in terminal
3. **View Logs**: Check terminal output for debugging
4. **Database**: SQLite database is stored locally on device/server

## Next Steps

1. Customize the app theme in Settings
2. Add your first product
3. Set up suppliers with auto-reorder
4. Configure low stock thresholds
5. Start scanning barcodes!

## Support

For issues or questions, check:
- Flutter documentation: https://flutter.dev/docs
- Project README.md for feature details

