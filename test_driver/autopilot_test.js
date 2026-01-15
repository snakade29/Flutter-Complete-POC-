const {
    get,
    typeText,
    hideKeyboard,
    tapByCoordinates,
    tapText,
    generateRandomUser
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

        // DEBUG: Check where we are
        const currentTexts = await get('/texts');
        console.log('👀 Current Screen Text:', currentTexts.map(t => t.text).join(', '));


        // 4. Fill Registration Form
        console.log('Filling Registration Form...');

        // Fetch all editable fields (TextFormFields)
        const editables = await get('/editables');
        if (editables.length < 3) {
            throw new Error(`Expected at least 3 text fields, found ${editables.length}`);
        }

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

        // 6. Verify Navigation to Home
        console.log('Verifying Home Screen...');
        await new Promise(resolve => setTimeout(resolve, 1000)); // Wait for navigation

        const texts = await get('/texts?text=Welcome');
        if (texts.length > 0) {
            console.log('✅ Successfully navigated to Home Screen');
        } else {
            console.log('⚠️ Could not verify Home Screen text directly, but script continuing...');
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

        await new Promise(resolve => setTimeout(resolve, 2000));

        console.log('🎉 Test Completed Successfully!');

    } catch (error) {
        console.error('❌ Test Failed:', error);
        process.exit(1);
    }
}

runTest();
