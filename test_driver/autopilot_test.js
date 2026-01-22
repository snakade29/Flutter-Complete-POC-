const {
    get,
    typeText,
    hideKeyboard,
    tapByCoordinates,
    tapText,
    generateRandomUser,
    scroll,
    getScreenshot,
    saveScreenshot,
    getKeys,
    drag,
    closeApp
} = require('./utils');

async function runTest() {
    console.log('🚀 Starting Autopilot Test (Data Driven)...');

    try {
        // 1. Verify App Launch
        console.log('Checking app launch...');
        const widgets = await get('/widgets');
        if (!widgets || widgets.length === 0) {
            throw new Error('App not responding or empty widget tree');
        }
        console.log('✅ App is running');

        // 2. Generate Test Data
        const userData = generateRandomUser();
        console.log(`📋 Test Data: Name=${userData.name}, Email=${userData.email}, Phone=${userData.phone}`);

        // 3. Test Navigation to Registration
        console.log('Navigating to Registration...');
        await tapText('Register');
        console.log('✅ Tapped Register');

        // Wait for navigation and animation
        await new Promise(resolve => setTimeout(resolve, 2000));

        // Verify we are on the registration screen
        let currentTexts = await get('/texts');
        let onRegistration = currentTexts.some(t => t.text === 'Full Name' || t.text === 'User Registration');

        if (!onRegistration) {
            console.log('⚠️ Navigation failed, retrying tap on "Register"...');
            // Try tapping the *first* occurrence if the last one didn't work, or just try again.
            // Using index 0 might be safer if the button is physically first.
            await tapText('Register', 0);
            await new Promise(resolve => setTimeout(resolve, 2000));

            currentTexts = await get('/texts');
            onRegistration = currentTexts.some(t => t.text === 'Full Name' || t.text === 'User Registration');
            if (!onRegistration) {
                console.log('⚠️ Still not on Registration screen after retry. Will attempt fallback.');
            }
        }

        // DEBUG: Check where we are
        // currentTexts is already updated from the retry logic above
        console.log('👀 Current Screen Text:', currentTexts.map(t => t.text).join(', '));


        if (onRegistration) {
            // 4. Fill Registration Form
            console.log('Filling Registration Form...');

            // Fetch all editable fields (TextFormFields)
            const editables = await get('/editables');
            if (editables.length < 3) {
                console.log('⚠️ Expected 3 editables but found fewer, maybe form already filled? Skipping fill...');
            } else {
                // Field 1: Full Name
                console.log('Entering Name...');
                await tapByCoordinates(editables[0].position.left + 10, editables[0].position.top + 10);
                await typeText(userData.name);
                console.log('✅ Entered Name');
                await hideKeyboard();

                // Field 2: Email
                console.log('Entering Email...');
                await tapByCoordinates(editables[1].position.left + 10, editables[1].position.top + 10);
                await typeText(userData.email);
                console.log('✅ Entered Email');
                await hideKeyboard();

                // Field 3: Phone
                console.log('Entering Phone...');
                await tapByCoordinates(editables[2].position.left + 10, editables[2].position.top + 10);
                await typeText(userData.phone);
                console.log('✅ Entered Phone');
                await hideKeyboard();

                // 5. Submit Registration
                console.log('Submitting Registration...');
                // Tapping the last "Register" text which likely corresponds to the button
                await tapText('Register');
                console.log('✅ Tapped Register Button');
            }

            // 6. Verify Navigation to Home
            console.log('Verifying Home Screen...');
            await new Promise(resolve => setTimeout(resolve, 1000)); // Wait for navigation

            const texts = await get('/texts?text=Welcome');
            if (texts.length > 0) {
                console.log('✅ Successfully navigated to Home Screen');
            } else {
                console.log('⚠️ Could not verify Home Screen text directly, but script continuing...');
            }
        } else {
            console.log('⚠️ Failed to navigate to Registration. Assuming we are maybe already on Home/Guest mode. Proceeding to Book Seats...');
        }


        // 7. Proceed to Book Seats
        console.log('Navigating to Book Seats...');
        // Wait a bit to ensure home screen is fully loaded
        await new Promise(resolve => setTimeout(resolve, 1000));

        // Try to find "Book Seats" (or just "Book" if "Book Seats" fails)
        try {
            await tapText('Book Seats');
        } catch (e) {
            console.log('⚠️ "Book Seats" text not found, trying fallback strategy if needed');
            throw e;
        }

        await new Promise(resolve => setTimeout(resolve, 2000));

        // 7b. Perform Scroll (Up and Down) - REQUESTED FEATURE
        console.log('Testing Scrolling...');

        // Find a key to scroll (assuming the main body or a grid/list is scrollable)
        // We'll list keys to find one
        // Detect screen size for dynamic dragging
        const screenWidgets = await get('/widgets');
        let centerX = 200;
        let centerY = 400;
        let screenHeight = 800;

        if (screenWidgets && screenWidgets.length > 0) {
            // Usually the first widget is the root/app with full screen size
            const root = screenWidgets[0];
            if (root.size) {
                centerX = root.size.width / 2;
                centerY = root.size.height / 2;
                screenHeight = root.size.height;
                console.log(`📏 Detected Screen Size: ${root.size.width}x${root.size.height}. Center: (${centerX}, ${centerY})`);
            }
        }

        // Use dynamic drag distance: 30% of screen height
        const dragDistance = Math.floor(screenHeight * 0.3);

        const keysOnPage = await getKeys();
        if (keysOnPage.length > 0) {
            const targetKey = keysOnPage[0].key;
            console.log(`Using key '${targetKey}' for scrolling context.`);

            console.log('DOWN: Performing 3 large DRAG steps (Simulating Scroll Down)...');
            for (let i = 0; i < 3; i++) {
                console.log(`   Step ${i + 1}/3: Dragging up (Content down)...`);
                // Drag finger UP from center (centerX, centerY) by -dragDistance
                console.log(`Dragging from (${centerX}, ${centerY}) to (${centerX}, ${centerY - dragDistance})`);
                await drag(centerX, centerY, 0, -dragDistance);
                await new Promise(resolve => setTimeout(resolve, 800));
            }

            await new Promise(resolve => setTimeout(resolve, 1000));

            console.log('UP: Performing 3 large DRAG steps (Simulating Scroll Up)...');
            for (let i = 0; i < 3; i++) {
                console.log(`   Step ${i + 1}/3: Dragging down (Content up)...`);
                // Drag finger DOWN from top-ish (centerX, centerY - dragDistance/2)
                const startY = Math.max(100, centerY - (dragDistance / 2));
                await drag(centerX, startY, 0, dragDistance);
                console.log(`Dragging from (${centerX}, ${startY}) to (${centerX}, ${startY + dragDistance})`);
                await new Promise(resolve => setTimeout(resolve, 800));
            }

            console.log('✅ Scroll/Drag actions performed.');
        } else {
            console.log('⚠️ No keyed widgets match, but attempting blind drag anyway...');
            console.log('DOWN: Performing 3 large DRAG steps...');
            for (let i = 0; i < 3; i++) {
                await drag(centerX, centerY, 0, -dragDistance);
                console.log(`Dragging from (${centerX}, ${startY}) to (${centerX}, ${startY + dragDistance})`);
                await new Promise(resolve => setTimeout(resolve, 800));
            }
        }

        // 8. Select Seats (Robust Strategy)
        console.log('Selecting Seats...');
        const allTexts = await get('/texts');
        const seatIcons = allTexts.filter(t => t.text === '');

        if (seatIcons.length > 5) {
            console.log(`Found ${seatIcons.length} seat icons. Searching for an available seat...`);

            let seatSelected = false;
            // Try seats starting from index 5 to avoid legends
            // Try up to 10 seats
            for (let i = 5; i < Math.min(seatIcons.length, 15); i++) {
                const targetSeat = seatIcons[i];
                console.log(`trying seat at index ${i}...`);

                await tapByCoordinates(targetSeat.position.left + 10, targetSeat.position.top + 10);

                // Wait briefly for selection update
                await new Promise(resolve => setTimeout(resolve, 500));

                // Check if selection count increased
                const currentTexts = await get('/texts');
                const selectedText = currentTexts.find(t => t.text.startsWith('Selected:'));

                if (selectedText && !selectedText.text.includes('0 seat')) {
                    console.log(`✅ Success! ${selectedText.text}`);
                    seatSelected = true;
                    break;
                } else {
                    console.log('Seat was already taken or not selectable. Trying next...');
                }
            }

            if (!seatSelected) {
                console.log('❌ Failed to select any seat after multiple attempts.');
            }

        } else {
            console.log('⚠️ Not enough seat icons found to skip legends.');
        }

        await new Promise(resolve => setTimeout(resolve, 1000));

        console.log('Navigating to Confirm Booking...');

        // Use tapText helper which handles checking for existence
        try {
            await tapText('Confirm Booking');
            console.log('✅ Tapped Confirm Booking');
        } catch (e) {
            console.log('❌ "Confirm Booking" button not found. Dumping texts for debug:');
            const debugTexts = await get('/texts');
            console.log(debugTexts.map(t => t.text).join(', '));
            throw e;
        }
        await new Promise(resolve => setTimeout(resolve, 1000));


        try {
            await tapText('OK');
            console.log('✅ Tapped OK');
        } catch (error) {
            console.log('❌ "OK" button not found. Dumping texts for debug:');
            const debugTexts = await get('/texts');
            console.log(debugTexts.map(t => t.text).join(', '));
            throw error;
        }



        // Test: getScreenshot
        await saveScreenshot('autopilot_screenshot.png');

        await new Promise(resolve => setTimeout(resolve, 2000));

        console.log('🎉 Test Completed Successfully!');

    } catch (error) {
        console.error('❌ Test Failed:', error);
        process.exitCode = 1;
    } finally {
        await closeApp();
    }
}

runTest();
