// Face / Thewin — Download Hub Engine 🚀
// Handles dynamic downloads, stats tracking in localStorage, search, and tab switching

// Initial simulated download statistics (makes the page feel alive and populated)
const defaultDownloads = {
    "files/clear_fivem_cache.bat": 427,
    "files/game_settings.cfg": 219,
    "files/fps_booster.reg": 582,
    "files/optimize_windows.ps1": 315,
    "files/Run_Optimizer.bat,files/OptimizerGUI_Modern.ps1": 100
};

// Active state values
let currentDownloadFile = "";
let currentDownloadTitle = "";
let currentDownloadDisabled = false;

// Initialize stats and update counters
function initStats() {
    let total = 0;
    Object.keys(defaultDownloads).forEach(file => {
        const storedKey = `downloads_${file}`;
        if (!localStorage.getItem(storedKey)) {
            localStorage.setItem(storedKey, defaultDownloads[file]);
        }
        total += parseInt(localStorage.getItem(storedKey), 10);
    });

    // Update bottom stats UI (ยอดดาวน์โหลดทั้งหมด)
    const statDownloadedEl = document.getElementById("stat-downloaded");
    if (statDownloadedEl) {
        statDownloadedEl.textContent = total.toLocaleString();
    }
}

// Get the current download count for a single file
function getDownloadCount(file) {
    return parseInt(localStorage.getItem(`downloads_${file}`) || 0, 10);
}

// Increment download count and refresh counters
function incrementDownload(file) {
    const storedKey = `downloads_${file}`;
    const count = getDownloadCount(file) + 1;
    localStorage.setItem(storedKey, count);

    // Update the entire statistic counters
    initStats();

    // If the modal is currently open showing details for this specific file, refresh it!
    if (currentDownloadFile === file) {
        const modalDownloadsEl = document.getElementById("modal-downloads");
        if (modalDownloadsEl) {
            modalDownloadsEl.textContent = count.toLocaleString() + " ครั้ง";
        }
    }
}

// Switch active file category tabs
let activeTab = 'js';
function switchTab(name, btn) {
    document.querySelectorAll('.panel').forEach(p => p.classList.remove('active'));
    document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));

    const panel = document.getElementById('panel-' + name);
    if (panel) {
        panel.classList.add('active');
    }

    const colorMap = { js: '', py: 'lav' };
    const c = colorMap[name];
    btn.classList.add('active');
    if (c) {
        btn.classList.add(c);
    }
    activeTab = name;
}

// Filter cards based on user search term
function filterCards() {
    const q = document.getElementById('search').value.toLowerCase();
    document.querySelectorAll('.snippet-card').forEach(card => {
        // Automatically searches card title, description, size, type (bat, reg, etc.)
        const match = card.textContent.toLowerCase().includes(q) ||
            (card.dataset.title && card.dataset.title.toLowerCase().includes(q)) ||
            (card.dataset.lang && card.dataset.lang.toLowerCase().includes(q));
        card.style.display = match ? '' : 'none';
    });
}

// Map file abbreviations to reader-friendly Thai names
const fileTypeNames = {
    "BAT": "Windows Batch Script (.bat)",
    "REG": "Windows Registry Optimizer (.reg)",
    "PS1": "Windows PowerShell Script (.ps1)",
    "CFG": "Game Configuration File (.cfg)"
};

// Open the download details and installation modal
function openDownloadModal(card) {
    const title = card.dataset.title;
    const lang = card.dataset.lang;
    const color = card.dataset.color || '';
    const file = card.dataset.file;
    const size = card.dataset.size;
    const version = card.dataset.version;
    const desc = card.dataset.desc;
    const instruction = card.dataset.instruction;
    const isDisabled = card.dataset.disabled === "true";

    currentDownloadFile = file;
    currentDownloadTitle = title;
    currentDownloadDisabled = isDisabled;

    // Fill elements
    document.getElementById('modal-icon').textContent = card.querySelector('.card-icon').textContent;
    document.getElementById('modal-title').textContent = title;
    document.getElementById('modal-version').textContent = version;

    const pill = document.getElementById('modal-lang-pill');
    pill.textContent = "." + lang;
    pill.className = 'lang-pill modal-lang-pill ' + color;

    document.getElementById('modal-size').textContent = size;
    document.getElementById('modal-type').textContent = fileTypeNames[lang] || lang;
    document.getElementById('modal-downloads').textContent = getDownloadCount(file).toLocaleString() + " ครั้ง";

    document.getElementById('modal-desc').textContent = desc;
    document.getElementById('modal-instruction').textContent = instruction;

    // Apply color class to modal wrapper
    const modal = document.querySelector('.modal');
    modal.className = 'modal ' + color;

    // Change background headers dynamically based on tab color
    const top = document.querySelector('.modal-top');
    const actions = document.querySelector('.modal-actions');

    let bgColor = '#fff0f5'; // default/pink
    if (color === 'lav') bgColor = '#f8f5ff';
    else if (color === 'mint') bgColor = '#f0fbf7';
    else if (color === 'peach') bgColor = '#fff8f0';

    top.style.background = bgColor;
    actions.style.background = bgColor;

    // Reset/configure button states
    const dlBtn = document.getElementById('btn-download-file');
    const copyLinkBtn = document.getElementById('btn-copy-link');

    if (isDisabled) {
        dlBtn.disabled = true;
        dlBtn.textContent = "ดาวน์โหลดปิดชั่วคราว ❌";
        copyLinkBtn.disabled = true;
        copyLinkBtn.textContent = "คัดลอกไม่ได้ 🔒";
    } else {
        dlBtn.disabled = false;
        dlBtn.textContent = "ดาวน์โหลดไฟล์ทันที 📥";
        dlBtn.classList.remove('copied');

        copyLinkBtn.disabled = false;
        copyLinkBtn.textContent = "คัดลอกลิงก์ดาวน์โหลด 🔗";
        copyLinkBtn.classList.remove('copied');
    }

    // Display modal
    document.getElementById('modal').classList.add('open');
}

// Close the modal if the user clicks outside the modal card
function closeModalOutside(e) {
    if (e.target === document.getElementById('modal')) {
        document.getElementById('modal').classList.remove('open');
    }
}

// Trigger direct download of the selected file
function triggerDownload() {
    if (!currentDownloadFile || currentDownloadDisabled) return;

    // รองรับการดาวน์โหลดหลายไฟล์ (คั่นด้วยลูกน้ำ)
    const files = currentDownloadFile.split(',').map(f => f.trim());

    files.forEach((file, index) => {
        // หน่วงเวลาเล็กน้อยเพื่อป้องกันเบราว์เซอร์บล็อกการโหลดหลายไฟล์พร้อมกัน
        setTimeout(() => {
            const link = document.createElement("a");
            link.href = file;
            link.download = file.split('/').pop(); // Set filename
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        }, index * 400); // ดีเลย์ 400ms ต่อไฟล์
    });

    // Track download and update stat counters
    incrementDownload(currentDownloadFile);

    // Show visual status confirmation on button
    const dlBtn = document.getElementById('btn-download-file');
    dlBtn.textContent = "✓ เริ่มดาวน์โหลดแล้ว!";
    dlBtn.classList.add('copied');

    setTimeout(() => {
        dlBtn.textContent = "ดาวน์โหลดไฟล์ทันที 📥";
        dlBtn.classList.remove('copied');
    }, 2000);
}

// Copy direct absolute link to share download link
function copyDownloadLink() {
    if (!currentDownloadFile || currentDownloadDisabled) return;

    // ถ้าเป็นหลายไฟล์ ให้คัดลอกลิงก์ของไฟล์แรก
    const firstFile = currentDownloadFile.split(',')[0].trim();

    // Build absolute URL based on the browser current URL pathing
    const absoluteUrl = window.location.origin +
        window.location.pathname.substring(0, window.location.pathname.lastIndexOf('/')) +
        '/' + firstFile;

    navigator.clipboard.writeText(absoluteUrl).then(() => {
        const copyBtn = document.getElementById('btn-copy-link');
        copyBtn.textContent = "✓ คัดลอกสำเร็จ!";
        copyBtn.classList.add('copied');

        setTimeout(() => {
            copyBtn.textContent = "คัดลอกลิงก์ดาวน์โหลด 🔗";
            copyBtn.classList.remove('copied');
        }, 2000);
    }).catch(err => {
        console.error("Could not copy download link: ", err);
    });
}

// Close modal when Escape key is pressed
document.addEventListener('keydown', e => {
    if (e.key === 'Escape') {
        document.getElementById('modal').classList.remove('open');
    }
});

// Run statistic check on DOM initialization
document.addEventListener('DOMContentLoaded', () => {
    initStats();
});
