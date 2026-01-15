const axios = require('axios');

const BASE_URL = 'http://localhost:8080';

// ==========================================
// API HELPERS
// ==========================================

async function get(path) {
    try {
        const response = await axios.get(`${BASE_URL}${path}`);
        return response.data;
    } catch (error) {
        console.error(`Error requesting ${path}:`, error.message);
        throw error;
    }
}

async function tap(params) {
    const query = new URLSearchParams(params).toString();
    await get(`/tap?${query}`);
    // Wait for animation/interaction
    await new Promise(resolve => setTimeout(resolve, 500));
}

async function typeText(text) {
    await get(`/type?text=${encodeURIComponent(text)}`);
    // Wait for typing
    await new Promise(resolve => setTimeout(resolve, 500));
}

async function hideKeyboard() {
    await axios.delete(`${BASE_URL}/keyboard`);
    await new Promise(resolve => setTimeout(resolve, 300));
}

async function tapByCoordinates(x, y) {
    await tap({ x, y });
}

async function tapText(text, index = -1) {
    // index -1 means last occurrence (common for buttons at bottom)
    const texts = await get(`/texts?text=${encodeURIComponent(text)}`);
    if (!texts || texts.length === 0) {
        throw new Error(`Text '${text}' not found`);
    }

    let target;
    if (index === -1) {
        target = texts[texts.length - 1];
    } else {
        target = texts[index];
    }

    if (!target) throw new Error(`Text '${text}' at index ${index} not found`);

    console.log(`Tapping '${text}' at (${target.position.left}, ${target.position.top})`);

    // Tap the center of the element for better reliability
    const centerX = target.position.left + (target.size.width / 2);
    const centerY = target.position.top + (target.size.height / 2);

    await tapByCoordinates(centerX, centerY);
}

// ==========================================
// DATA GENERATION
// ==========================================

function generateRandomUser() {
    const timestamp = Date.now();
    return {
        name: `User${timestamp}`,
        email: `user${timestamp}@example.com`,
        phone: `${Math.floor(1000000000 + Math.random() * 9000000000)}` // 10 digits
    };
}

module.exports = {
    get,
    tap,
    typeText,
    hideKeyboard,
    tapByCoordinates,
    tapText,
    generateRandomUser,
    BASE_URL
};
