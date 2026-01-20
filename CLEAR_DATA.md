# How to Clear App Data

The Theatre Booking App stores all registration and reservation data in your browser's **Local Storage** (via SharedPreferences).

## Quick Method: Clear via Browser Developer Tools

### Microsoft Edge:
1. Open Edge browser
2. Press **F12** (or right-click → Inspect)
3. Click the **Application** tab
4. In the left sidebar, expand **Local Storage**
5. Click on `http://localhost:XXXXX` (or the URL where the app ran)
6. You'll see keys like:
   - `theatre_seats` (seat reservations)
   - `theatre_users` (user registrations)
   - `theatre_bookings` (booking history)
7. Right-click and select **Clear** to delete all, or delete individual keys

### Alternative: Clear All Site Data
1. In Edge, click the **lock icon** (🔒) or **info icon** (ℹ️) in the address bar
2. Click **Site permissions** or **Cookies and site data**
3. Click **Clear data** or **Delete**

## Programmatic Method

You can also clear data by running this in the browser console (F12 → Console):

```javascript
// Clear all app data
localStorage.removeItem('theatre_seats');
localStorage.removeItem('theatre_users');
localStorage.removeItem('theatre_bookings');

// Or clear everything
localStorage.clear();
```

Then refresh the page.

## Note

- Each browser (Chrome, Edge, Firefox) has separate storage
- Data persists until you clear it manually
- Clearing browser cache/data will also remove app data


---

## 💻 macOS

To clear data for the native macOS app, use the **defaults** command for preferences:

```bash
defaults delete com.example.theatreBookingApp
```

**If that doesn't work (Sandbox Data):**
1. Open **Finder**.
2. Go to `~/Library/Containers` (Press `Cmd + Shift + G` and paste the path).
3. Find the folder `com.example.theatreBookingApp`.
4. Drag it to the **Trash 🗑️**.


---

## 📱 Android

Using ADB (Android Debug Bridge):

```bash
# Clear app data and cache
adb shell pm clear com.example.theatreBookingApp
```

Or manually on device:
1. Long press the App Icon
2. Tap **App Info** (ℹ️)
3. Storage & Cache -> **Clear Storage**

---

## 🍎 iOS

For Simulator:

```bash
# Uninstall the app (clears all data)
xcrun simctl uninstall booted com.example.theatreBookingApp
```

Or manually:
1. Long press the App Icon on Home Screen
2. Tap **Remove App** -> **Delete App**
