# coffee_app (Flutter)

Minimal Flutter mobile client for the existing Node/Express/MongoDB backend.

## What this app includes
- `ApiService` using the `http` package and JSON
- Secure JWT storage using `flutter_secure_storage`
- `LoginScreen`
- `ProductListScreen`

## Base URL (Android emulator)
This project uses:
- `http://10.0.2.2:5175`

Update it in `lib/services/api_service.dart` if your API runs elsewhere.

### Running on a real Android phone (USB)
If your phone is connected by cable (USB debugging enabled), run:
- `adb reverse tcp:5175 tcp:5175`

Then run the app with:
- `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:5175`

### Running on a real Android phone (Wi-Fi)
Use your computer's LAN IP (example):
- `flutter run --dart-define=API_BASE_URL=http://192.168.1.20:5175`

Make sure your phone and PC are on the same network and that Windows Firewall allows inbound connections to port 5175.

## Backend endpoints expected
- Login: `POST /auth/login` with JSON `{ "email": "...", "password": "..." }`
	- Response must include a JSON `token` field.
- Products: `GET /products` (or a different route via `PRODUCTS_PATH`)
	- Response can be either:
		- `[ { ...product... } ]`
		- `{ "products": [ { ...product... } ] }`

If your backend uses a different products route, run with:
- `flutter run --dart-define=PRODUCTS_PATH=/your-products-route`

If you see `Request failed (404)` after login, it usually means the backend does not expose the products route your app is calling.

## Run
- `flutter run`

No secrets are hardcoded and the app does not connect directly to MongoDB.
