/*
  UNIFIED AUTOMATION SERVER (Web Driver)
  
  This server creates a "bridge" between your Test Scripts (API) and the Flutter Web App (Browser).
  It behaves exactly like the Autopilot Mobile driver.
*/

const express = require('express');
const puppeteer = require('puppeteer');
const cors = require('cors');

const app = express();
app.use(express.json());
app.use(cors());

const PORT = 8081; // Running on 8081 to avoid conflict with standard autopilot
let browser;
let page;

// 1. LAUNCH APP
app.post('/automation/app/launch', async (req, res) => {
    try {
        console.log('🚀 Launching Browser...');
        browser = await puppeteer.launch({
            headless: false, // Show browser for demo
            defaultViewport: null,
            args: ['--start-maximized']
        });
        page = await browser.newPage();

        // Point this to your Flutter Web Localhost URL
        // User must run: flutter run -d chrome --web-port 5001 -t lib/main_automation.dart
        await page.goto('http://localhost:5001');

        // Wait for Flutter to load (Wait for __AUTOPILOT__ to be injected)
        await page.waitForFunction(() => window.__AUTOPILOT__ !== undefined, { timeout: 60000 });

        console.log('✅ App Launched & API Ready');
        res.json({ status: 'started', platform: 'web' });
    } catch (e) {
        console.error(e);
        res.status(500).json({ error: e.message });
    }
});

// 2. REGISTER (Login)
app.post('/automation/auth/register', async (req, res) => {
    try {
        const { name, email, phone } = req.body;
        console.log(`👤 Registering: ${name}`);

        await page.evaluate(({ n, e, p }) => {
            window.__AUTOPILOT__.register(n, e, p);
        }, { n: name, e: email, p: phone });

        res.json({ success: true });
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});

// 3. NAVIGATE
app.post('/automation/navigation/go', async (req, res) => {
    try {
        const { route } = req.body;
        console.log(`🧭 Navigating to: ${route}`);

        await page.evaluate((r) => {
            window.__AUTOPILOT__.navigate(r);
        }, route);

        res.json({ success: true });
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});

// 4. GET STATE
app.get('/automation/state', async (req, res) => {
    try {
        const state = await page.evaluate(() => {
            return window.__AUTOPILOT__.getState();
        });
        res.json(state);
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});

// 5. ACTION (Select Seat)
app.post('/automation/action/select-seat', async (req, res) => {
    try {
        const { row, number } = req.body;
        console.log(`💺 Selecting Seat: ${row}-${number}`);

        await page.evaluate(({ r, n }) => {
            window.__AUTOPILOT__.selectSeat(r, n);
        }, { r: row, n: number });

        res.json({ success: true });
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});

// CLOSE
app.post('/automation/app/close', async (req, res) => {
    if (browser) await browser.close();
    res.json({ status: 'closed' });
});

app.listen(PORT, () => {
    console.log(`🤖 Unified Automation Server running on http://localhost:${PORT}`);
});
