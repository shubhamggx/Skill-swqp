/// Base URL for the Django backend.
/// On Android emulator use 10.0.2.2 instead of localhost.
/// On physical device, use your machine's local IP (e.g. 192.168.x.x).
const String kBaseUrl = 'http://127.0.0.1:8000/api';

/// App-wide design tokens
const String kAppName = 'Skill Swap';

/// Secure storage keys
const String kAccessTokenKey = 'access_token';
const String kRefreshTokenKey = 'refresh_token';
const String kUserIdKey = 'user_id';
