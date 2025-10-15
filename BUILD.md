# Frontend Build Instructions

## Environment Configuration

The frontend application uses environment variables for API configuration. The base URL for API requests can be configured at build time.

### Web Deployment

For web deployments, set the API_URL environment variable during the build process:

```bash
flutter build web --dart-define=API_URL=https://your-production-api.com
```

For development with a local backend:
```bash
flutter build web --dart-define=API_URL=http://localhost:3000
```

### Mobile/Desktop Deployment

For mobile and desktop deployments, the API URL is configured in the [api_config.dart](lib/src/config/api_config.dart) file. Modify the baseUrl property as needed for your deployment target.

## Build Commands

### Development

To run the application in development mode:
```bash
flutter run
```

### Production Build

To build for production:
```bash
flutter build web --release --dart-define=API_URL=https://your-production-api.com
```

### Mobile Build

For Android:
```bash
flutter build apk --dart-define=API_URL=https://your-production-api.com
```

For iOS:
```bash
flutter build ios --dart-define=API_URL=https://your-production-api.com
```

## Configuration Files

### API Configuration

The API configuration is managed in [lib/src/config/api_config.dart](lib/src/config/api_config.dart):

- `baseUrl`: The base URL for all API requests
- `timeout`: Default timeout for API requests (30 seconds)
- `maxRetries`: Maximum number of retry attempts for failed requests (3)
- `healthCheckInterval`: Interval for periodic health checks (5 minutes)

### Error Handling

Error handling is implemented in:
- [lib/src/services/api_error_handler.dart](lib/src/services/api_error_handler.dart): Transforms errors to user-friendly messages
- [lib/src/services/api_client.dart](lib/src/services/api_client.dart): Implements retry mechanism and timeout handling

### Connection Management

Connection status is managed by:
- [lib/src/services/connection_status.dart](lib/src/services/connection_status.dart): Monitors backend connectivity

## Testing

To run tests:
```bash
flutter test
```