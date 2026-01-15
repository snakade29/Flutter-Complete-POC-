const axios = require('axios');
const expect = require('expect');

const BASE_URL = 'http://localhost:8080';

async function debugScreen() {
    try {
        console.log('Navigating to Register...');
        // We know 'Register' works to get to the screen
        await axios.get(`${BASE_URL}/tap?text=Register`);
        await new Promise(resolve => setTimeout(resolve, 2000)); // Wait for nav

        console.log('Fetching screen texts...');
        const response = await axios.get(`${BASE_URL}/texts`);
        console.log(JSON.stringify(response.data.map(t => t.text), null, 2));

        console.log('Fetching editables...');
        const editables = await axios.get(`${BASE_URL}/editables`);
        console.log(JSON.stringify(editables.data, null, 2));

    } catch (error) {
        console.error(error);
    }
}

debugScreen();
