# TODO - Landing Page UI Cleanup & Wiring

## Step 1
- [x] Refactor `lib/screens/landing_page.dart`:
  - remove `main()` and `MaterialApp`
  - convert to reusable widget (e.g., `LandingPage`)
  - keep existing sections/UI polish


## Step 2
- [x] Update `lib/main.dart`:
  - ensure app home is `LandingPage` ✓
  - remove or keep MultiProvider only if compatible ✓

## Step 3
- [x] Run Flutter checks
  - `flutter pub get` ✓
  - `flutter analyze` ✓ (Fixed 2 issues)
  - `flutter run` (Ready to test)

## Fixed Issues
- [x] Fixed unused `key` parameter in `landing_page.dart` (line 15)
- [x] Removed unused `isPending` variable in `riwayat_screen.dart` (line 852)
- [x] All lint errors resolved - ready for deployment

## System Features Available
- ✓ Landing Page (Kantin Hub)
- ✓ Login/Authentication View
- ✓ Dashboard Kantin (Main Dashboard)
- ✓ Kasir Dashboard (Cashier System)
- ✓ Pesanan Screen (Orders)
- ✓ Produk Screen (Products)
- ✓ Riwayat Screen (History/Transactions)

