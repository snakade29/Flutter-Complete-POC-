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

