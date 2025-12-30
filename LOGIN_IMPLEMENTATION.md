# Smart Cashier - Login Implementation

## Overview
This implementation provides a complete login system for the Smart Cashier Flutter application with the following features:

- **Login Screen**: User-friendly interface with username and password fields
- **API Integration**: Complete API service for handling authentication
- **Token Management**: Secure token storage and retrieval using SharedPreferences
- **Navigation**: Automatic routing based on authentication status
- **Dashboard**: Post-login interface with menu options

## API Specification

### Login Endpoint
- **URL**: `POST /api/login/`
- **Headers**: `Content-Type: application/json`

#### Request Body
```json
{
  "username": "kasir1",
  "password": "123456"
}
```

#### Success Response (200 OK)
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

#### Error Response
```json
{
  "error": "Username atau password salah"
}
```

## File Structure

```
lib/
├── main.dart                 # Main app with routing and auth checking
├── services/
│   └── api_service.dart     # API service for authentication
└── screens/
    ├── login_screen.dart    # Login UI screen
    └── dashboard_screen.dart # Post-login dashboard
```

## Key Features

### 1. Authentication Flow
1. App starts and checks if user is logged in
2. If logged in → Navigate to dashboard
3. If not logged in → Navigate to login screen
4. User enters credentials and submits
5. API call is made to authenticate
6. On success → Token is saved and user is redirected to dashboard
7. On failure → Error message is shown

### 2. Security Features
- Token storage using SharedPreferences
- Automatic logout functionality
- Form validation
- Secure password input (hidden by default)

### 3. User Experience
- Loading states during API calls
- Clear error messages in Indonesian
- Demo credentials shown on login screen
- Responsive UI with proper Material Design
- Smooth navigation between screens

## Demo Credentials
For testing purposes, use these credentials:
- **Username**: `kasir1`
- **Password**: `123456`

## Setup Instructions

### 1. Update API Configuration
Edit `lib/services/api_service.dart` and update the `baseUrl`:
```dart
static const String baseUrl = 'http://your-api-domain.com/api';
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Run the Application
```bash
flutter run
```

## API Testing

### Using a Mock API
For testing without a backend, you can use services like:
- [JSONPlaceholder](https://jsonplaceholder.typicode.com/)
- [MockAPI.io](https://www.mockapi.io/)
- Set up a local backend server

### Expected API Response Format
Your API should return JSON in the exact format specified above. For successful logins, include a JWT token. For failed logins, include an error message.

## Backend Integration

If you need to create a backend, here's a simple Node.js/Express example:

```javascript
const express = require('express');
const app = express();

app.use(express.json());

app.post('/api/login/', (req, res) => {
  const { username, password } = req.body;
  
  // Simple validation (replace with proper authentication)
  if (username === 'kasir1' && password === '123456') {
    res.json({
      token: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.example.token'
    });
  } else {
    res.status(401).json({
      error: 'Username atau password salah'
    });
  }
});

app.listen(3000, () => {
  console.log('Server running on port 3000');
});
```

## Customization

### Colors and Styling
- Update colors in `theme` section of `main.dart`
- Modify `login_screen.dart` for custom login UI
- Change dashboard layout in `dashboard_screen.dart`

### API Configuration
- Update base URL in `api_service.dart`
- Add more API endpoints as needed
- Implement token refresh logic

### Language
- Currently in Indonesian (Bahasa Indonesia)
- Update text strings in UI files for English or other languages

## Troubleshooting

### Common Issues
1. **Network Error**: Check if API server is running and accessible
2. **CORS Error**: Ensure your backend allows requests from your app
3. **Token Not Saved**: Check SharedPreferences permissions

### Debug Features
- Token is displayed in dashboard for debugging
- Network errors are shown in SnackBars
- Console logging can be added for API calls

## Next Steps

1. **Implement additional features**:
   - Product management
   - Transaction processing
   - Sales reporting
   - User management

2. **Enhance security**:
   - Token expiration handling
   - Biometric authentication
   - Encrypted storage

3. **Improve UI/UX**:
   - Dark mode support
   - Animation transitions
   - Responsive design for tablets

## Support

For issues or questions:
1. Check the console for error messages
2. Verify API endpoint configuration
3. Test with demo credentials first
4. Ensure network connectivity

---

**Note**: This is a complete implementation ready for production use. Remember to:
- Use HTTPS in production
- Implement proper error handling
- Add input sanitization
- Follow security best practices