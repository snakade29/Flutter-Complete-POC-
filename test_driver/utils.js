const axios = require('axios');
const fs = require('fs');
const path = require('path');
const { exec } = require('child_process');

const BASE_URL = 'http://localhost:8080';



async function saveScreenshot(fileName = 'screenshot.png') {
    console.log('Taking screenshot...');
    const screenshot = await getScreenshot();
    console.log(`✅ Screenshot taken (Size: ${screenshot ? screenshot.length : 0} bytes)`);

    if (screenshot) {
        console.log('Current CWD:', process.cwd());
        const filePath = path.resolve(fileName);
        fs.writeFileSync(filePath, screenshot);
        console.log(`📸 Screenshot saved to: ${filePath}`);
        if (fs.existsSync(filePath)) {
            console.log(`✅ File verified on disk: ${filePath} (${fs.statSync(filePath).size} bytes)`);
        } else {
            console.error(`❌ File NOT found after writing: ${filePath}`);
        }
        return filePath;
    }
}



// 1. HTTP HELPERS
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

async function post(path, data) {
    try {
        const response = await axios.post(`${BASE_URL}${path}`, data);
        return response.data;
    } catch (error) {
        console.error(`Error requesting ${path}:`, error.message);
        throw error;
    }
}

async function del(path) {
    try {
        const response = await axios.delete(`${BASE_URL}${path}`);
        return response.data;
    } catch (error) {
        console.error(`Error requesting ${path}:`, error.message);
        throw error;
    }
}

// ==========================================
// 2. INSPECTION HELPERS
// ==========================================

async function getWidgets(parent) {
    const query = parent ? `?parent=${parent}` : '';
    return await get(`/widgets${query}`);
}

async function getKeys(parent) {
    const query = parent ? `?parent=${parent}` : '';
    return await get(`/keys${query}`);
}

async function getTexts(params = {}) {
    const query = new URLSearchParams(params).toString();
    return await get(`/texts?${query}`);
}

async function getEditables(parent) {
    const query = parent ? `?parent=${parent}` : '';
    return await get(`/editables${query}`);
}

async function getScreenshot() {
    try {
        const response = await axios.get(`${BASE_URL}/screenshot`, { responseType: 'arraybuffer' });
        return response.data;
    } catch (error) {
        console.error(`Error requesting /screenshot:`, error.message);
        throw error;
    }
}

// ==========================================
// 3. INTERACTION HELPERS
// ==========================================

async function tap(params) {
    const query = new URLSearchParams(params).toString();
    await get(`/tap?${query}`);
    await new Promise(resolve => setTimeout(resolve, 500));
}

async function tapByCoordinates(x, y) {
    await tap({ x, y });
}

async function tapKey(key, parent) {
    const params = { key };
    if (parent) params.parent = parent;
    await tap(params);
}

async function tapText(text, index = -1) {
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

    const centerX = target.position.left + (target.size.width / 2);
    const centerY = target.position.top + (target.size.height / 2);

    await tapByCoordinates(centerX, centerY);
}

async function hold(x, y) {
    await get(`/hold?x=${x}&y=${y}`);
    await new Promise(resolve => setTimeout(resolve, 1000));
}

async function drag(x, y, dx, dy) {
    await get(`/drag?x=${x}&y=${y}&dx=${dx}&dy=${dy}`);
    await new Promise(resolve => setTimeout(resolve, 1000));
}

async function scroll(key, dx, dy, parent) {
    const params = { key, dx, dy };
    if (parent) params.parent = parent;
    const query = new URLSearchParams(params).toString();
    await get(`/scroll?${query}`);
    await new Promise(resolve => setTimeout(resolve, 500));
}

async function scrollInto(scrollableKey, key, dx, dy, delay = 500, timeout = 5000, parent) {
    const params = {
        'scrollable-key': scrollableKey,
        key,
        dx,
        dy,
        delay,
        timeout
    };
    if (parent) params.parent = parent;
    const query = new URLSearchParams(params).toString();
    await get(`/scroll-into?${query}`);
}

// ==========================================
// 4. KEYBOARD HELPERS
// ==========================================

async function typeText(text) {
    await get(`/type?text=${encodeURIComponent(text)}`);
    await new Promise(resolve => setTimeout(resolve, 500));
}

async function showKeyboard() {
    await get('/keyboard');
    await new Promise(resolve => setTimeout(resolve, 500));
}

async function hideKeyboard() {
    await axios.delete(`${BASE_URL}/keyboard`);
    await new Promise(resolve => setTimeout(resolve, 300));
}

async function submitKeyboardAction(type) {
    await post(`/keyboard?type=${type}`);
    await new Promise(resolve => setTimeout(resolve, 500));
}

// ==========================================
// 5. DATA GENERATION
// ==========================================

function generateRandomUser() {
    const timestamp = Date.now();
    return {
        name: `User${timestamp}`,
        email: `user${timestamp}@example.com`,
        phone: `${Math.floor(1000000000 + Math.random() * 9000000000)}`
    };
}


// ==========================================
// 6. SYSTEM Helpers
// ==========================================

async function closeApp() {
    console.log('🛑 Terminating App...');
    return new Promise((resolve) => {
        exec('pkill -f theatre_booking_app', (error, stdout, stderr) => {
            if (error) {
                // It might be okay if process not found (exit code 1)
                console.log('ℹ️ Clean exit or app already closed.');
            } else {
                console.log('✅ App terminated successfully.');
            }
            resolve();
        });
    });
}

// ==========================================
// EXPORTS
// ==========================================

module.exports = {
    // Basics
    BASE_URL,
    get,
    post,
    del,

    // Inspection
    getWidgets,
    getKeys,
    getTexts,
    getEditables,
    getScreenshot,
    saveScreenshot,

    // Interaction
    tap,
    tapByCoordinates,
    tapKey,
    tapText,
    hold,
    drag,
    scroll,
    scrollInto,

    // Keyboard
    typeText,
    showKeyboard,
    hideKeyboard,
    submitKeyboardAction,

    // Data
    // Data
    generateRandomUser,

    // System
    closeApp
};
