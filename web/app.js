/**
 * Reality Check App Logic
 */

// State
const state = {
    isSessionActive: false,
    activeNumber: "",
    activeMode: "",
    logs: []
};

// DOM Elements
const elements = {
    app: document.getElementById('app'),
    activeView: document.getElementById('active-view'),
    realityNumber: document.getElementById('reality-number'),
    stopBtn: document.getElementById('stop-btn'),
    userInput: document.getElementById('user-input'),
    setUserModeBtn: document.getElementById('set-user-mode'),
    setRandomModeBtn: document.getElementById('set-random-mode'),
    logsList: document.getElementById('logs-list'),
    navBtns: document.querySelectorAll('.nav-btn'),
    tabContents: document.querySelectorAll('.tab-content')
};

// Storage Keys
const STORAGE_KEYS = {
    IS_ACTIVE: 'rc_is_active',
    ACTIVE_NUMBER: 'rc_active_number',
    ACTIVE_MODE: 'rc_active_mode',
    LOGS: 'rc_logs'
};

// Initialize
function init() {
    loadState();
    setupEventListeners();
    render();
}

// Logic
function startUserMode() {
    const input = elements.userInput.value;
    if (input.length === 4 && !isNaN(input)) {
        startSession(input, 'User');
        elements.userInput.value = '';
    } else {
        alert('Please enter a 4-digit number.');
    }
}

function startRandomMode() {
    const randomNum = Math.floor(Math.random() * 10000).toString().padStart(4, '0');
    startSession(randomNum, 'Random');
}

function startSession(number, mode) {
    state.isSessionActive = true;
    state.activeNumber = number;
    state.activeMode = mode;
    
    // Create new log
    const newLog = {
        id: crypto.randomUUID(),
        number: number,
        mode: mode,
        timestamp: new Date().toISOString()
    };
    
    state.logs.unshift(newLog);
    
    saveState();
    render();
}

function stopSession() {
    state.isSessionActive = false;
    state.activeNumber = "";
    state.activeMode = "";
    
    saveState();
    render();
}

// Persistance
function saveState() {
    localStorage.setItem(STORAGE_KEYS.IS_ACTIVE, state.isSessionActive);
    localStorage.setItem(STORAGE_KEYS.ACTIVE_NUMBER, state.activeNumber);
    localStorage.setItem(STORAGE_KEYS.ACTIVE_MODE, state.activeMode);
    localStorage.setItem(STORAGE_KEYS.LOGS, JSON.stringify(state.logs));
}

function loadState() {
    state.isSessionActive = localStorage.getItem(STORAGE_KEYS.IS_ACTIVE) === 'true';
    state.activeNumber = localStorage.getItem(STORAGE_KEYS.ACTIVE_NUMBER) || "";
    state.activeMode = localStorage.getItem(STORAGE_KEYS.ACTIVE_MODE) || "";
    
    const savedLogs = localStorage.getItem(STORAGE_KEYS.LOGS);
    if (savedLogs) {
        state.logs = JSON.parse(savedLogs);
    }
}

// Rendering & UI
function render() {
    // Session State
    if (state.isSessionActive) {
        elements.activeView.classList.remove('hidden');
        elements.realityNumber.textContent = state.activeNumber;
    } else {
        elements.activeView.classList.add('hidden');
    }
    
    // Logs
    renderLogs();
}

function renderLogs() {
    elements.logsList.innerHTML = '';
    
    state.logs.forEach(log => {
        const date = new Date(log.timestamp);
        const formattedTime = date.toLocaleString('en-US', {
            month: 'short', day: 'numeric',
            hour: '2-digit', minute: '2-digit'
        });
        
        const li = document.createElement('li');
        li.className = 'log-item';
        li.innerHTML = `
            <div class="log-info">
                <span class="log-number">${log.number}</span>
                <span class="log-mode">${log.mode} Mode</span>
            </div>
            <span class="log-time">${formattedTime}</span>
        `;
        elements.logsList.appendChild(li);
    });
}

function setupEventListeners() {
    // Actions
    elements.setUserModeBtn.addEventListener('click', startUserMode);
    elements.setRandomModeBtn.addEventListener('click', startRandomMode);
    elements.stopBtn.addEventListener('click', stopSession);
    
    // Navigation
    elements.navBtns.forEach(btn => {
        btn.addEventListener('click', (e) => {
            const targetId = btn.dataset.target;
            
            // Switch Tabs
            elements.tabContents.forEach(tab => {
                if(tab.id === targetId) {
                    tab.classList.add('active');
                } else {
                    tab.classList.remove('active');
                }
            });
            
            // Switch Nav Active State
            elements.navBtns.forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
        });
    });
}

// Start
document.addEventListener('DOMContentLoaded', init);
