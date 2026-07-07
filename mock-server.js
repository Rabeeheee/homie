const express = require('express');
const app = express();
const port = 3000;

// Device State variables
let currentMode = 9; // Default: AI Chat
let currentMood = 1; // Default: Happy
let currentCity = 'Malappuram';
let currentBuzzer = false;
let currentTemp = 28.5;

// Helper maps
const modes = [
    'Emotion', 'Clock', 'Weather', 'World Clock', 'Forecast',
    'Game', 'Focus', 'Web Input', 'Web Alert', 'AI Chat'
];

const moods = [
    'Normal', 'Happy', 'Surprised', 'Sleepy', 'Angry', 'Sad',
    'Excited', 'Love', 'Suspicious', 'Wink', 'Laughing', 'Crying',
    'Shocked', 'Silly', 'Bored', 'Confused', 'Hungry', 'Tongue',
    'Annoyed', 'Determined', 'Smug', 'Worried', 'Yawn', 'Joyful',
    'Ecstatic', 'Devastated', 'Hopeful', 'Nervous', 'Relief',
    'Mischievous', 'Proud', 'Grumpy'
];

function getModeName(index) {
    return (index >= 0 && index < modes.length) ? modes[index] : 'Unknown';
}

function getMoodName(index) {
    return (index >= 0 && index < moods.length) ? moods[index] : 'Normal';
}

// Log incoming requests
app.use((req, res, next) => {
    console.log(`[Mock Server] ${req.method} ${req.url}`);
    next();
});

// GET /status
app.get('/status', (req, res) => {
    res.json({
        mode: currentMode,
        modeName: getModeName(currentMode),
        mood: currentMood,
        moodName: getMoodName(currentMood),
        temp: currentTemp,
        feelsLike: currentTemp + 1.5,
        humidity: 65,
        weatherMain: 'Clear',
        weatherDesc: 'Clear sky',
        city: currentCity,
        memCount: 3,
        ssid: 'MockWiFi',
        ip: '10.111.118.239',
        buzzer: currentBuzzer,
        wifiConnected: true,
        timeSynced: true,
        autoMode: true
    });
});

// GET /mode?value=...
app.get('/mode', (req, res) => {
    const val = parseInt(req.query.value);
    if (!isNaN(val)) {
        currentMode = val;
        console.log(`\x1b[36m[Mock Server Device Update] Mode changed to: ${val} (${getModeName(val)})\x1b[0m`);
    }
    res.send('OK');
});

// GET /mood?value=...
app.get('/mood', (req, res) => {
    const val = parseInt(req.query.value);
    if (!isNaN(val)) {
        currentMood = val;
        console.log(`\x1b[36m[Mock Server Device Update] Mood changed to: ${val} (${getMoodName(val)})\x1b[0m`);
    }
    res.send('OK');
});

// GET /city?name=...
app.get('/city', (req, res) => {
    if (req.query.name) {
        currentCity = req.query.name;
        console.log(`\x1b[36m[Mock Server Device Update] City updated to: ${currentCity}\x1b[0m`);
    }
    res.send('OK');
});

// GET /buzzer
app.get('/buzzer', (req, res) => {
    currentBuzzer = !currentBuzzer;
    console.log(`\x1b[36m[Mock Server Device Update] Buzzer toggled to: ${currentBuzzer ? 'ON' : 'OFF'}\x1b[0m`);
    res.send(`Buzzer ${currentBuzzer ? 'ON' : 'OFF'}`);
});

// Memories endpoint
app.get('/memories', (req, res) => {
    res.json([
        { index: 0, key: 'wifi password', value: 'abc123' },
        { index: 1, key: 'wife birthday', value: 'June 5' }
    ]);
});

// Reminders endpoint
app.get('/reminders', (req, res) => {
    res.json([
        { index: 0, note: 'Drink water', hour: 20, minute: 0, day: 23, month: 6, year: 2026, fired: false, active: true }
    ]);
});

// AI Chat – initial request
app.get('/aichat', (req, res) => {
    res.send('OK');
});

// Poll AI status – simulate thinking then respond
let thinking = false;
let response = '';
let timer = null;

app.get('/aistatus', (req, res) => {
    if (!thinking) {
        thinking = true;
        response = '';
        clearTimeout(timer);
        timer = setTimeout(() => {
            thinking = false;
            response = 'I’m a simulated Homie! 😊';
        }, 2000);
        res.json({ thinking: true, hasResponse: false });
    } else {
        if (response) {
            res.json({
                thinking: false,
                hasResponse: true,
                response: response,
                animType: 'wave',
                provider: 'Mock'
            });
        } else {
            res.json({ thinking: true, hasResponse: false });
        }
    }
});

// Other endpoints – just return 200
app.get('/mobiletime', (req, res) => {
    const { hour, min, sec } = req.query;
    console.log(`\x1b[36m[Mock Server Device Update] Clock synced with phone time: ${hour}:${min}:${sec}\x1b[0m`);
    res.send('Time synced');
});
app.get('/synctimeweather', (req, res) => res.send('Synced'));
app.get('/message', (req, res) => {
    console.log(`\x1b[33m[OLED DISPLAY] Message from ${req.query.sender || 'Unknown'}: ${req.query.msg || ''}\x1b[0m`);
    res.send('OK');
});
app.get('/alert', (req, res) => {
    console.log(`\x1b[31m[OLED ALERT] ${req.query.text || ''}\x1b[0m`);
    res.send('OK');
});
app.get('/savewifi', (req, res) => res.send('Credentials saved'));
app.get('/ping', (req, res) => res.send('pong'));

app.get('/', (req, res) => {
    res.send('Homie Mock Server is running. Try /status, /memories, etc.');
});

app.listen(port, () => {
    console.log(`Mock Homie server running at http://localhost:${port}`);
});