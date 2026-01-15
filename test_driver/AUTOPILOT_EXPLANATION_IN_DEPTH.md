# Autopilot Automation - In-Depth Explanation

This guide explains how to write automation tests using the **Autopilot** library for Flutter. It breaks down the `test_driver/autopilot_test.js` script line-by-line to help you understand the concepts and write your own tests.

---

## 📚 Basics: How it Works

1.  **The App acts as a Server:**
    When you run your Flutter app with `lib/main_test.dart`, it starts a tiny web server on `localhost:8080`.
2.  **The Script acts as a Client:**
    Your Node.js script sends HTTP commands (like "Tap this", "Type that") to the app.
3.  **Black Box Testing:**
    The script doesn't know about your Flutter code (variables, functions). It only "sees" what is on the screen (Text, Buttons, Fields).

---

## 📝 Script Breakdown (`autopilot_test.js`)

### 1. Setup and Dependencies

```javascript
/* 1 */ const axios = require('axios');
/* 2 */ const expect = require('expect');
/* 3 */ 
/* 4 */ const BASE_URL = 'http://localhost:8080';
```

-   **Lines 1-2:** We import `axios` (to send HTTP requests) and `expect` (for assertions, though we mostly use console logs in this simple script).
-   **Line 4:** We define the URL where the Flutter app is listening. This is the "remote control" address.

### 2. Helper Functions

Writing raw HTTP requests every time is tedious. We wrap them in simple functions.

#### The `get` Helper
```javascript
/* 7 */ async function get(path) {
/* 8 */     try {
/* 9 */         const response = await axios.get(`${BASE_URL}${path}`);
/* 10 */        return response.data;
/* 11 */    } // ... error handling
/* 15 */ }
```
-   **Purpose:** Simplify sending a command to the app.
-   **How it works:** You call `get('/texts')`, and it calls `http://localhost:8080/texts` and returns the JSON result.

#### The `tap` Helper
```javascript
/* 18 */ async function tap(params) {
/* 19 */     const query = new URLSearchParams(params).toString();
/* 20 */     await get(`/tap?${query}`);
/* 22 */     await new Promise(resolve => setTimeout(resolve, 500));
/* 23 */ }
```
-   **Purpose:** Click on something on the screen.
-   **Parameters:** You can pass `{ text: 'Login' }` or `{ x: 100, y: 200 }`.
-   **Line 19:** Converts the object `{ text: 'Login' }` into a query string `text=Login`.
-   **Line 22:** **Crucial Wait:** After tapping, the app usually animates (a button press effect or screen transition). We pause for 500ms to let the app catch up.

#### The `typeText` Helper
```javascript
/* 26 */ async function typeText(text) {
/* 27 */     await get(`/type?text=${encodeURIComponent(text)}`);
/* 29 */     await new Promise(resolve => setTimeout(resolve, 500));
/* 30 */ }
```
-   **Purpose:** Type into a text field.
-   **Important:** This types into the **currently focused** field. You MUST tap a field first to focus it before calling this.

---

### 3. The Main Test Logic (`runTest`)

This is where the actual testing happens.

#### Step 1: Verify Launch
```javascript
/* 38 */ const widgets = await get('/widgets');
/* 39 */ if (!widgets || widgets.length === 0) { ... }
```
-   We ask for *all* widgets. If the list is empty, the app isn't running or connected properly.

#### Step 2: Navigate to Registration
```javascript
/* 47 */ await tap({ text: 'Register' });
/* 51 */ await new Promise(resolve => setTimeout(resolve, 2000));
```
-   **Line 47:** We tell Autopilot: "Find the text 'Register' anywhere on screen and tap it."
-   **Line 51:** We wait 2 seconds because navigating to a new screen takes time.

#### Step 3: Fill the Form (The Tricky Part)

**Issue:** Tapping the *label* "Full Name" often doesn't focus the *input field* next to it.
**Solution:** We use coordinates of the input fields directly.

```javascript
/* 57 */ const editables = await get('/editables');
```
-   **We ask the app:** "Where are all the text input fields?"
-   It returns a list like: `[ { position: { left: 96, top: 312 } }, ... ]`

**Filling Field 1 (Name):**
```javascript
/* 65 */ await tap({
/* 66 */     x: editables[0].position.left + 10,
/* 67 */     y: editables[0].position.top + 10
/* 68 */ });
/* 69 */ await typeText('Test User');
/* 71 */ await axios.delete(`${BASE_URL}/keyboard`);
```
-   **Lines 65-68:** Tap slightly inside the *first* field (`editables[0]`) found on screen.
-   **Line 69:** Type the name.
-   **Line 71:** **Hide Keyboard:** This is important! The keyboard might cover the next button. `DELETE /keyboard` tells the app to close it.

**Filling Field 2 (Email) & 3 (Phone):**
-   The code repeats the same logic for `editables[1]` and `editables[2]`.

#### Step 4: Submit
```javascript
/* 109 */ const registerTexts = await get('/texts?text=Register');
/* 110 */ const registerButton = registerTexts[registerTexts.length - 1];
/* 112 */ await tap({
/* 113 */     x: registerButton.position.left + 10,
/* 114 */     y: registerButton.position.top + 10
/* 115 */ });
```
-   **Problem:** The word "Register" appears multiple times (Tab title, Header, Button).
-   **Strategy:** Usually the button is at the bottom, so it's the *last* one in the list.
-   **Line 110:** We get the last occurrence of "Register".
-   **Line 112:** We tap its coordinates.

#### Step 5: Verification
```javascript
/* 124 */ const texts = await get('/texts?text=Welcome');
/* 125 */ if (texts.length > 0) { ... }
```
-   We check if we are back on the home screen by looking for the "Welcome" text which is unique to that screen.

---

## 📍 How to Find Coordinates Manually

Sometimes you can't just say `tap({ text: 'Submit' })` because:
1.  The text isn't unique (e.g. multiple "Register" texts).
2.  The element has no text (e.g. an Icon or Image).
3.  You need to tap a specific part of a widget (like a text field).

In these cases, you need **Coordinates (X, Y)**. Here is how to find them.

### Step 1: Run the Debug Script
While your app is running (with `main_test.dart`), run this command in your terminal:

```bash
node test_driver/debug_screen.js
```

### Step 2: Read the Output
The script prints a JSON list of everything it sees. Look for the object that matches your target.

**Example Output:**
```json
{
  "text": "Register",
  "size": { "height": 50, "width": 100 },
  "position": { 
      "left": 150,  <-- This is X
      "top": 400    <-- This is Y
  }
}
```

### Step 3: Calculate the Tap Point
You usually want to tap the **center** or slightly inside the element.

-   **X (Horizontal):** `position.left` + a small offset (e.g., 10)
-   **Y (Vertical):** `position.top` + a small offset (e.g., 10)

**Why add an offset?**
`position.left` and `position.top` give you the **top-left corner** of the widget. If you tap exactly there, you might miss it by a pixel. Adding `+ 10` ensures you hit *inside* the widget.

### Step 4: Write the Code
Use the values you found in your test script:

```javascript
await tap({ 
    x: 150 + 10, // 160
    y: 400 + 10  // 410
});
```

### 💡 Pro Tip: Finding Editable Fields
For text inputs, use the `/editables` endpoint (already in `debug_screen.js`). It returns a clean list of just the input fields.

```json
[
  { "position": { "left": 20, "top": 100 } },  // First Field (Name?)
  { "position": { "left": 20, "top": 180 } }   // Second Field (Email?)
]
```
Count them from top to bottom:
-   `editables[0]` is the first field.
-   `editables[1]` is the second field.

---

## 🎨 Handling Icons & Dynamic Elements

Sometimes you need to tap an icon (like a "Seat" or "Back Button") that doesn't have English text.

### How to identify them
1.  Run `node test_driver/debug_screen.js` while looking at the screen.
2.  Look for text that looks like random characters (e.g., ``, ``) or has a size/position that matches the icon.
3.  These "random characters" are actually **Icon Fonts** (like Material Icons).

### Example: Selecting a Seat
If the debug output shows:
```json
{ "text": "", "position": { "left": 72, "top": 704 } }
```

You can write logic to find it:

```javascript
// 1. Get all texts
const allTexts = await get('/texts');

// 2. Filter by the icon character (Copy-paste it from debug output!)
// OR filter by position/size if the character changes.
const seatIcons = allTexts.filter(t => t.text === '');

// 3. Tap the first one found
if (seatIcons.length > 0) {
    const seat = seatIcons[0];
    await tapByCoordinates(seat.position.left + 10, seat.position.top + 10);
}
```

This makes your test robust even if the seat's position changes!


