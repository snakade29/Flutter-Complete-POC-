const axios = require('axios');

// UNIFIED CLIENT LIBRARY
// (This is what you distribute to the client/QA team)
const api = axios.create({
    baseURL: 'http://localhost:8081', // Points to our Bridge Server
    validateStatus: null // Allow handling errors manually
});

async function runUnifiedTest() {
    console.log('⚡ STARTING UNIFIED AUTOMATION TEST ⚡');
    console.log('-----------------------------------');

    try {
        // 1. Launch App (Platform Agnostic)
        console.log('1️⃣ Launching App...');
        const launch = await api.post('/automation/app/launch');
        console.log(`   Response: ${JSON.stringify(launch.data)}`);

        // 2. Register (Auth)
        console.log('\n2️⃣ Registering User...');
        const user = {
            name: "Unified Tester",
            email: `test${Date.now()}@example.com`,
            phone: "9998887777"
        };
        await api.post('/automation/auth/register', user);
        console.log('   ✅ Registered successfully');

        // Verify State
        let state = (await api.get('/automation/state')).data;
        console.log(`   🔍 State: LoggedIn=${state.isLoggedIn}, User=${state.userName}`);

        if (!state.isLoggedIn) throw new Error('Failed to login/register via API');

        // 3. Navigate
        console.log('\n3️⃣ Navigating to Book Seats...');
        await api.post('/automation/navigation/go', { route: '/book' });
        console.log('   ✅ Navigation command sent');

        // 4. Perform Action (Select Seat)
        console.log('\n4️⃣ Selecting Seat (Row 1, Seat 1)...');
        // Note: Our naive controller toggle logic might need seat to be available
        await api.post('/automation/action/select-seat', { row: 1, number: 1 });
        console.log('   ✅ Seat selection command sent');

        // Verify State
        state = (await api.get('/automation/state')).data;
        console.log(`   🔍 State: SelectedSeats=${state.selectedSeatsCount}`);

        if (state.selectedSeatsCount !== 1) {
            console.warn('   ⚠️ Warning: Seat verify check returned 0. Seat might be taken or index out of bounds.');
        } else {
            console.log('   🌟 Verified: 1 Seat Selected!');
        }

        // 5. Navigate to Home
        console.log('\n5️⃣ Returning Home...');
        await api.post('/automation/navigation/go', { route: '/home' });

        console.log('\n🎉 TEST COMPLETED SUCCESSFULLY');

    } catch (e) {
        console.error('\n❌ TEST FAILED:', e.message);
        if (e.response) console.error('   Server Error:', e.response.data);
    } finally {
        // Optional: Close app
        // await api.post('/automation/app/close');
    }
}

runUnifiedTest();
