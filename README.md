# Inventory Management System

A comprehensive cross-platform inventory management application for Windows, Android, and iOS with manual inventory and supply monitoring capabilities.

## Features

### Core Features
- ✅ Add/Edit/Delete product stock
- ✅ Auto-update stock when items are sold/used
- ✅ Low-stock notifications
- ✅ User authentication (Login/Signup)
- ✅ Customizable UI themes

### Advanced Features
- ✅ Barcode/QR code scanning
- ✅ Forecasting using sales/usage trends
- ✅ Supplier integration for auto-reordering

## Platform Support
- Windows (Desktop)
- Android
- iOS

## Setup Instructions

### Flutter App Setup

1. Install Flutter SDK (3.0.0 or higher)
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app:
   ```bash
   flutter run
   ```

### Backend API Setup

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```
2. Install dependencies:
   ```bash
   npm install
   ```
3. Start the server:
   ```bash
   npm start
   ```

The backend API will run on `http://localhost:3000`

## Project Structure

```
inventory_management/
├── lib/
│   ├── main.dart
│   ├── models/
│   ├── providers/
│   ├── screens/
│   ├── services/
│   ├── utils/
│   └── widgets/
├── backend/
│   ├── server.js
│   ├── routes/
│   └── models/
└── pubspec.yaml
```

## Default Credentials

- Email: admin@inventory.com
- Password: admin123

## License

MIT License

