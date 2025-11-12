# Service App - Flutter B2C Application

A B2C mobile application built with Flutter and Dart that connects business owners to customers for appliance repair services. The app provides three distinct dashboards for customers, admins, and servicemen.

## Features

### Customer Dashboard
- Login and authentication
- Select from 5 appliance types:
  - TV
  - Washing Machine
  - Fridge
  - AC
  - Other Electrical Works
- Submit service requests with address and phone number
- View personal service request history

### Admin Dashboard
- View all pending service requests
- Assign servicemen to customer requests
- Monitor request status

### Servicemen Dashboard
- View assigned service requests
- Access customer contact information (name, phone, address)
- Call customer functionality

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── models/
│   ├── user_model.dart               # User data model
│   └── service_request_model.dart    # Service request data model
├── providers/
│   ├── auth_provider.dart            # Authentication state management
│   └── service_provider.dart         # Service requests state management
├── screens/
│   ├── login_screen.dart             # Login screen for all user types
│   ├── customer/
│   │   ├── customer_dashboard.dart   # Customer main dashboard
│   │   ├── create_request_screen.dart # Create service request
│   │   └── my_requests_screen.dart   # View customer's requests
│   ├── admin/
│   │   ├── admin_dashboard.dart      # Admin main dashboard
│   │   └── assign_servicemen_screen.dart # Assign servicemen to requests
│   └── servicemen/
│       └── servicemen_dashboard.dart # Servicemen main dashboard
└── services/
    └── storage_service.dart          # Local storage service
```

## Setup Instructions

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- Android device or emulator

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd app-test
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## Demo Credentials

For testing purposes, use these credentials:

- **Customer:**
  - Email: `customer@test.com`
  - Password: any
  - Role: Customer

- **Admin:**
  - Email: `admin@test.com`
  - Password: any
  - Role: Admin

- **Servicemen:**
  - Email: `servicemen@test.com`
  - Password: any
  - Role: Servicemen

## Workflow

1. **Customer Flow:**
   - Customer logs in
   - Selects an appliance type
   - Enters phone number and address
   - Clicks "Service Now"
   - Request is forwarded to admin dashboard

2. **Admin Flow:**
   - Admin views pending requests
   - Reviews customer details and requirements
   - Assigns appropriate servicemen
   - Request status changes to "Assigned"

3. **Servicemen Flow:**
   - Servicemen receives notification (in app)
   - Views assigned requests with customer details
   - Can call customer directly from the app
   - Accesses customer address and phone number

## Technologies Used

- **Flutter** - UI framework
- **Dart** - Programming language
- **Provider** - State management
- **SharedPreferences** - Local storage
- **Material Design 3** - UI components

## Future Enhancements

- Backend API integration (Firebase/Node.js)
- Push notifications
- Real-time updates
- Payment integration
- Rating and review system
- Service history tracking
- GPS location tracking
- Image upload for appliance issues

## License

This project is created for demonstration purposes.

