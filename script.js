const firebaseConfig = {
    apiKey: "AIzaSyBdD-WLkR8qv3PwH5olNCBiAi5wU_ojdfA",
    authDomain: "bananaorder.firebaseapp.com",
    databaseURL: "https://bananaorder-default-rtdb.asia-southeast1.firebasedatabase.app",
    projectId: "bananaorder",
    storageBucket: "bananaorder.firebasestorage.app",
    messagingSenderId: "556082870280",
    appId: "1:556082870280:web:c6b1dc46c2494f215b79bd"
};

firebase.initializeApp(firebaseConfig);
const db = firebase.database();

const uiTexts = {
    zh: {
        htmlLang: "zh-TW",
        backLang: "‹ 選擇語言",
        selectTable: "請選擇桌號",
        confirmTable: "確認並開始點餐",
        backTable: "‹ 重新選擇桌號",
        backTableShort: "‹ 換桌",
        tableLbl: "桌號",
        inside: "內",
        outside: "外",
        cartBtn: "購物車",
        backMenu: "‹ 繼續點餐",
        cartTitle: "購物車",
        checkoutBtn: "送出訂單",
        sending: "送出中…",
        allCategory: "全部",
        otherCategory: "其他",
        emptyCategory: "這個分類目前沒有餐點",
        loadingMenu: "菜單載入中…",
        add: "加入購物車",
        remove: "減少一份",
        viewDish: "查看餐點",
        close: "關閉",
        added: "已加入：{name}",
        promo: "特別酒類 3 瓶 $200 折抵",
        totalText: "總計",
        emptyCart: "購物車是空的，先去菜單選幾道菜吧。",
        requireTable: "請先選擇桌號",
        orderSuccess: "訂單已送出，餐點準備中！",
        sendFailed: "訂單沒有送出，請再試一次或告知店員。",
        offline: "網路已中斷，正在重新連線…",
        submittedBtn: "📜 已點餐點",
        submittedTitle: "已送出的餐點",
        submittedNote: "已送出的餐點無法修改，需要調整請告知店員。",
        noSubmitted: "目前還沒有送出的餐點。",
        firstOrder: "首次點餐",
        addOn: "加點"
    },
    en: {
        htmlLang: "en",
        backLang: "‹ Language",
        selectTable: "Choose your table",
        confirmTable: "Start ordering",
        backTable: "‹ Change table",
        backTableShort: "‹ Table",
        tableLbl: "Table",
        inside: "inside",
        outside: "outside",
        cartBtn: "Cart",
        backMenu: "‹ Back to menu",
        cartTitle: "Your cart",
        checkoutBtn: "Send order",
        sending: "Sending…",
        allCategory: "All",
        otherCategory: "Other",
        emptyCategory: "No dishes in this category right now",
        loadingMenu: "Loading the menu…",
        add: "Add to cart",
        remove: "Remove one",
        viewDish: "View dish",
        close: "Close",
        added: "Added: {name}",
        promo: "Special liquor, 3 for $200",
        totalText: "Total",
        emptyCart: "Your cart is empty. Pick something from the menu.",
        requireTable: "Please choose your table first",
        orderSuccess: "Order sent! We're preparing your food.",
        sendFailed: "Your order was not sent. Try again or tell our staff.",
        offline: "No connection. Reconnecting…",
        submittedBtn: "📜 My orders",
        submittedTitle: "Your orders",
        submittedNote: "Sent orders can't be changed here. Please ask our staff.",
        noSubmitted: "You haven't sent an order yet.",
        firstOrder: "First order",
        addOn: "Added"
    },
    jp: {
        htmlLang: "ja",
        backLang: "‹ 言語選択",
        selectTable: "テーブル番号を選んでください",
        confirmTable: "注文を始める",
        backTable: "‹ テーブルを変更",
        backTableShort: "‹ 席変更",
        tableLbl: "テーブル",
        inside: "店内側",
        outside: "外側",
        cartBtn: "カート",
        backMenu: "‹ メニューに戻る",
        cartTitle: "カート",
        checkoutBtn: "注文する",
        sending: "送信中…",
        allCategory: "すべて",
        otherCategory: "その他",
        emptyCategory: "このカテゴリーの料理は現在ありません",
        loadingMenu: "メニューを読み込んでいます…",
        add: "カートに追加",
        remove: "1つ減らす",
        viewDish: "料理を見る",
        close: "閉じる",
        added: "追加しました：{name}",
        promo: "特別酒 3本 $200 割引",
        totalText: "合計",
        emptyCart: "カートは空です。メニューから料理をお選びください。",
        requireTable: "先にテーブル番号を選んでください",
        orderSuccess: "ご注文を承りました。お料理をご用意します。",
        sendFailed: "注文を送信できませんでした。もう一度お試しいただくか、スタッフにお声がけください。",
        offline: "接続が切れました。再接続しています…",
        submittedBtn: "📜 注文履歴",
        submittedTitle: "注文済みの料理",
        submittedNote: "注文後の変更はできません。変更はスタッフにお声がけください。",
        noSubmitted: "まだ注文がありません。",
        firstOrder: "最初の注文",
        addOn: "追加注文"
    },
    kr: {
        htmlLang: "ko",
        backLang: "‹ 언어 선택",
        selectTable: "테이블 번호를 선택하세요",
        confirmTable: "주문 시작",
        backTable: "‹ 테이블 변경",
        backTableShort: "‹ 테이블",
        tableLbl: "테이블",
        inside: "안쪽",
        outside: "바깥쪽",
        cartBtn: "장바구니",
        backMenu: "‹ 메뉴로 돌아가기",
        cartTitle: "장바구니",
        checkoutBtn: "주문하기",
        sending: "전송 중…",
        allCategory: "전체",
        otherCategory: "기타",
        emptyCategory: "현재 이 카테고리에 메뉴가 없습니다",
        loadingMenu: "메뉴를 불러오는 중…",
        add: "장바구니에 담기",
        remove: "하나 빼기",
        viewDish: "메뉴 보기",
        close: "닫기",
        added: "담았습니다: {name}",
        promo: "특별 주류 3병 $200 할인",
        totalText: "합계",
        emptyCart: "장바구니가 비어 있습니다. 메뉴에서 골라 주세요.",
        requireTable: "먼저 테이블 번호를 선택해 주세요",
        orderSuccess: "주문이 접수되었습니다. 음식을 준비하겠습니다.",
        sendFailed: "주문이 전송되지 않았습니다. 다시 시도하거나 직원에게 말씀해 주세요.",
        offline: "연결이 끊겼습니다. 다시 연결하는 중…",
        submittedBtn: "📜 주문 내역",
        submittedTitle: "주문한 메뉴",
        submittedNote: "전송된 주문은 변경할 수 없습니다. 직원에게 말씀해 주세요.",
        noSubmitted: "아직 주문한 메뉴가 없습니다.",
        firstOrder: "첫 주문",
        addOn: "추가 주문"
    }
};

const categoriesMap = {
    "涼拌": { zh: "涼拌", en: "Cold Dishes", jp: "和え物・冷菜", kr: "냉채·무침" },
    "生鮮": { zh: "生鮮", en: "Fresh Seafood", jp: "鮮魚・刺身", kr: "회·생해산물" },
    "燒烤": { zh: "燒烤", en: "Grilled", jp: "焼き物", kr: "구이" },
    "熱炒": { zh: "熱炒", en: "Stir-fried", jp: "炒め物", kr: "볶음" },
    "火鍋": { zh: "火鍋", en: "Hot Pot", jp: "鍋料理", kr: "전골·훠궈" },
    "蒜酥": { zh: "蒜酥", en: "Crispy Garlic", jp: "揚げニンニク和え", kr: "마늘 후레이크" },
    "三杯煲仔": { zh: "三杯煲仔", en: "Three-Cup & Clay Pot", jp: "三杯煮・土鍋", kr: "싼베이·뚝배기" },
    "鐵板": { zh: "鐵板", en: "Sizzling Plate", jp: "鉄板料理", kr: "철판 요리" }
};

const extraItems = {
    "烤海魚": { en: "Grilled Sea Fish", jp: "海魚の塩焼き", kr: "바다생선구이" },
    "清蒸海魚": { en: "Steamed Sea Fish", jp: "海魚の姿蒸し", kr: "바다생선찜" },
    "飲料/啤酒 ($50)": { en: "Soft Drink / Beer ($50)", jp: "ソフトドリンク／ビール ($50)", kr: "음료/맥주 ($50)" },
    "啤酒 ($80)": { en: "Beer ($80)", jp: "ビール ($80)", kr: "맥주 ($80)" },
    "一般啤酒 ($90)": { en: "Regular Beer ($90)", jp: "ビール（レギュラー） ($90)", kr: "일반 맥주 ($90)" },
    "飲料 ($100)": { en: "Soft Drink ($100)", jp: "ソフトドリンク ($100)", kr: "음료 ($100)" },
    "啤酒 ($100)": { en: "Beer ($100)", jp: "ビール ($100)", kr: "맥주 ($100)" },
    "特別酒類 (促銷3瓶200)": { en: "Special Liquor (3 for $200)", jp: "特別酒（3本 $200）", kr: "특별 주류 (3병 $200)" },
    "啤酒 ($110)": { en: "Beer ($110)", jp: "ビール ($110)", kr: "맥주 ($110)" },
    "啤酒 ($120)": { en: "Beer ($120)", jp: "ビール ($120)", kr: "맥주 ($120)" },
    "高級酒類 ($250)": { en: "Premium Liquor ($250)", jp: "高級酒 ($250)", kr: "고급 주류 ($250)" }
};

const beverages = [
    [50, "飲料/啤酒 ($50)", "🥤 飲料/啤酒 ($50)"],
    [80, "啤酒 ($80)", "🍺 啤酒 ($80)"],
    [90, "一般啤酒 ($90)", "🍺 一般啤酒 ($90)"],
    [100, "飲料 ($100)", "🍹 飲料 ($100)"],
    [100, "啤酒 ($100)", "🍺 啤酒 ($100)"],
    [100, "特別酒類 (促銷3瓶200)", "🍾 特別酒類 ($100 / 3瓶200)"],
    [110, "啤酒 ($110)", "🍺 啤酒 ($110)"],
    [120, "啤酒 ($120)", "🍺 啤酒 ($120)"],
    [250, "高級酒類 ($250)", "🍷 高級酒類 ($250)"]
];

const tables = ["1", "2", "3", "4-1", "4-2", "4外", "5", "6-1", "6-2", "7", "8", "10", "11", "15", "16外", "16內"];
const MENU_RANGES = [["0", "7"], ["8", "19"], ["20", "39"], ["40", null]];
const LANGS = ["en", "jp", "kr"];
const LEDGER_PAGE = 30;
const AUTH_SDK = 'https://www.gstatic.com/firebasejs/9.23.0/firebase-auth-compat.js';
const SESSION_HOURS = 3;

let menuParts = MENU_RANGES.map(() => null);
let menuData = [];
let savedOrders = [];
let ledgerData = [];
let currentLang = 'zh';
let currentTable = '';
let currentCategory = 'all';
let editingItemId = null;
let cart = [];
let cartBatchId = '';
let salesChartInstance = null;
let isAdmin = false;
let isConnected = false;
let isSending = false;
let adminTab = 'orders';
let ledgerShown = LEDGER_PAGE;
let ledgerRef = null;
let currentScreen = 'lang-screen';
const scrollPositions = {};

const $ = id => document.getElementById(id);
const t = () => uiTexts[currentLang];
const money = n => `$${Number(n || 0).toLocaleString('en-US')}`;
const newId = prefix => prefix + Date.now().toString(36) + Math.random().toString(36).slice(2, 7);
const toList = data => (data ? (Array.isArray(data) ? data : Object.values(data)) : []).filter(Boolean);
const esc = text => String(text ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const dateTimeText = () => new Date().toLocaleString('zh-TW', { hourCycle: 'h23' });
const timeText = () => new Date().toLocaleTimeString('zh-TW', { hourCycle: 'h23', hour: '2-digit', minute: '2-digit' });

window.calculateOrderTotal = function(items) {
    return items.reduce((sum, item) => sum + item.price * item.quantity, 0) - wineDiscount(items);
};

function wineDiscount(items) {
    const bottles = items
        .filter(item => item.name.includes("特別酒類") && item.price === 100)
        .reduce((sum, item) => sum + item.quantity, 0);
    return Math.floor(bottles / 3) * 100;
}

let toastTimer = null;
function toast(message, isError) {
    const box = $('toast');
    clearTimeout(toastTimer);
    if (box.matches(':popover-open')) box.hidePopover();
    box.textContent = message;
    box.classList.toggle('error', Boolean(isError));
    box.showPopover();
    toastTimer = setTimeout(() => box.hidePopover(), isError ? 5000 : 2200);
}

function ask(message, { ok = '確定', login = false, email = '', pin = false, canUseAccount = false } = {}) {
    const dialog = $('ask-dialog');
    $('ask-message').textContent = message;
    $('ask-ok').textContent = ok;
    $('ask-login').hidden = !login;
    $('ask-login').disabled = !login;
    $('ask-email').value = email;
    $('ask-password').value = '';
    $('ask-pin-box').hidden = !pin;
    $('ask-pin-box').disabled = !pin;
    $('ask-use-account').hidden = !canUseAccount;
    $('ask-pin').value = '';
    dialog.returnValue = '';
    dialog.showModal();
    if (login) $(email ? 'ask-password' : 'ask-email').focus();
    if (pin) $('ask-pin').focus();
    return new Promise(resolve => {
        dialog.addEventListener('close', () => {
            const accepted = dialog.returnValue === 'ok' || dialog.returnValue === 'account';
            let answer = true;
            if (login) answer = { email: $('ask-email').value.trim(), password: $('ask-password').value };
            if (pin) answer = { pin: $('ask-pin').value.trim(), useAccount: dialog.returnValue === 'account' };
            $('ask-password').value = '';
            $('ask-pin').value = '';
            resolve(accepted ? answer : null);
        }, { once: true });
    });
}

function saveSession() {
    try {
        sessionStorage.setItem('stir-fry-order', JSON.stringify({ lang: currentLang, table: currentTable, cart, cartBatchId, at: Date.now() }));
    } catch (error) {
        console.warn(error);
    }
}

function restoreSession() {
    let saved = null;
    try {
        saved = JSON.parse(sessionStorage.getItem('stir-fry-order'));
    } catch (error) {
        console.warn(error);
    }
    if (!saved || Date.now() - saved.at > SESSION_HOURS * 3600000 || !uiTexts[saved.lang]) return;
    currentLang = saved.lang;
    cart = saved.cart || [];
    cartBatchId = saved.cartBatchId || '';
    if (tables.includes(saved.table)) {
        currentTable = saved.table;
        showScreen('menu-screen');
    }
}

function showScreen(id, fromHistory) {
    scrollPositions[currentScreen] = window.scrollY;
    $(currentScreen).style.display = 'none';
    currentScreen = id;
    $(id).style.display = id === 'lang-screen' ? 'flex' : 'block';
    if (!fromHistory) history.pushState({ screen: id }, '');
    if (id === 'menu-screen') renderMenu();
    if (id === 'cart-screen') renderCart();
    if (id === 'submitted-screen') renderSubmitted();
    if (id === 'admin-screen') switchAdminTab(adminTab);
    if (id === 'ledger-screen') filterLedger();
    window.scrollTo(0, id === 'menu-screen' || id === 'admin-screen' ? scrollPositions[id] || 0 : 0);
}

window.addEventListener('popstate', event => {
    document.querySelectorAll('dialog[open]').forEach(dialog => dialog.close());
    let target = event.state?.screen || 'lang-screen';
    if (['menu-screen', 'cart-screen', 'submitted-screen'].includes(target) && !currentTable) target = 'table-screen';
    if (['admin-screen', 'ledger-screen'].includes(target) && !isAdmin) target = 'lang-screen';
    showScreen(target, true);
});

const langIndex = lang => LANGS.indexOf(lang);

function isUntranslated(item, field, lang) {
    const zh = (item[`${field}_zh`] || '').trim();
    const value = (item[`${field}_${lang}`] || '').trim();
    const allChinese = value === zh && (lang !== 'jp' || (item[`${field}_en`] || '').trim() === zh);
    return Boolean(zh) && (!value || value.startsWith('翻譯中') || allChinese);
}

const isManual = (item, field, lang) => Boolean(item.manual?.[`${field}_${lang}`]) && Boolean((item[`${field}_${lang}`] || '').trim());

function builtInTranslation(field, zh) {
    if (!zh || !window.MenuTranslator) return null;
    return field === 'name' ? MenuTranslator.name(zh) : MenuTranslator.description(zh);
}

function translated(item, field, lang) {
    const stored = (item[`${field}_${lang}`] || '').trim();
    if (isManual(item, field, lang)) return stored;
    const builtIn = builtInTranslation(field, item[`${field}_zh`]);
    if (builtIn) return builtIn[langIndex(lang)];
    return isUntranslated(item, field, lang) ? '' : stored;
}

function localized(item, field) {
    const zh = (item[`${field}_zh`] || '').trim();
    const main = currentLang === 'zh' ? '' : translated(item, field, currentLang);
    return main ? { main, sub: zh } : { main: zh, sub: '' };
}

function dishDescription(item) {
    const zh = (item.desc_zh || '').trim();
    if (!zh || (item.name_zh || '').includes(zh)) return '';
    const text = currentLang === 'zh' ? zh : translated(item, 'desc', currentLang);
    return text.toLowerCase() === localized(item, 'name').main.toLowerCase() ? '' : text;
}

function orderItemName(orderItem) {
    const menuItem = menuData.find(item => item.id === orderItem.id);
    if (menuItem && menuItem.name_zh === orderItem.name) return localized(menuItem, 'name');
    const extra = extraItems[orderItem.name];
    if (extra && currentLang !== 'zh') return { main: extra[currentLang], sub: orderItem.name };
    const builtIn = currentLang === 'zh' ? null : builtInTranslation('name', orderItem.name);
    return builtIn ? { main: builtIn[langIndex(currentLang)], sub: orderItem.name } : { main: orderItem.name, sub: '' };
}

const nameHTML = ({ main, sub }) => `${esc(main)}${sub ? `<small lang="zh-TW">${esc(sub)}</small>` : ''}`;

function tableHTML(table) {
    const match = table.match(/^(\d+)(內|外)$/);
    if (!match || currentLang === 'zh') return esc(table);
    return `${match[1]} <small>${match[2] === '內' ? t().inside : t().outside}</small>`;
}

function renderTables() {
    const chosen = document.querySelector('#table-select input:checked')?.value || currentTable;
    $('table-select').innerHTML = tables.map(table => `
        <label><input type="radio" name="table" value="${table}" ${table === chosen ? 'checked' : ''}><span>${tableHTML(table)}</span></label>`).join('');
}

function updateUITexts() {
    const text = t();
    document.documentElement.lang = text.htmlLang;
    $('ui-select-table-title').innerText = text.selectTable;
    $('ui-confirm-table-btn').innerText = text.confirmTable;
    $('ui-back-lang-from-table').innerText = text.backLang;
    $('ui-back-table').innerText = text.backTableShort;
    $('ui-back-table').setAttribute('aria-label', text.backTable);
    $('ui-table-label').innerText = text.tableLbl;
    $('ui-cart-label').innerText = text.cartBtn;
    $('ui-back-menu').innerText = text.backMenu;
    $('ui-cart-title').innerText = text.cartTitle;
    $('ui-checkout-btn').innerText = isSending ? text.sending : text.checkoutBtn;
    $('ui-submitted-btn').innerText = text.submittedBtn;
    $('ui-submitted-title').innerText = text.submittedTitle;
    $('ui-back-menu-submitted').innerText = text.backMenu;
    $('offline-bar').innerText = text.offline;
    $('current-table-display').innerHTML = tableHTML(currentTable);
    renderTables();
    updateCartCount();
}

window.chooseLang = function(lang) {
    currentLang = lang;
    updateUITexts();
    saveSession();
    showScreen('table-screen');
};

window.backToLangFromTable = function() {
    showScreen('lang-screen');
};

window.confirmTable = function() {
    const chosen = document.querySelector('#table-select input:checked');
    if (!chosen) return toast(t().requireTable, true);
    currentTable = chosen.value;
    currentCategory = 'all';
    scrollPositions['menu-screen'] = 0;
    $('current-table-display').innerHTML = tableHTML(currentTable);
    saveSession();
    showScreen('menu-screen');
};

window.backToTable = function() {
    currentTable = '';
    const chosen = document.querySelector('#table-select input:checked');
    if (chosen) chosen.checked = false;
    saveSession();
    showScreen('table-screen');
};

window.backToMenu = function() {
    showScreen('menu-screen');
};

window.backToMenuFromSubmitted = function() {
    showScreen('menu-screen');
};

function openCache() {
    return new Promise((resolve, reject) => {
        const request = indexedDB.open('stir-fry-order', 1);
        request.onupgradeneeded = () => request.result.createObjectStore('menu');
        request.onsuccess = () => resolve(request.result);
        request.onerror = () => reject(request.error);
    });
}

async function readMenuCache() {
    const cache = await openCache();
    return new Promise((resolve, reject) => {
        const request = cache.transaction('menu').objectStore('menu').get('parts');
        request.onsuccess = () => resolve(request.result);
        request.onerror = () => reject(request.error);
    });
}

let cacheTimer = null;
function writeMenuCache() {
    clearTimeout(cacheTimer);
    cacheTimer = setTimeout(async () => {
        try {
            const cache = await openCache();
            cache.transaction('menu', 'readwrite').objectStore('menu').put(menuParts, 'parts');
        } catch (error) {
            console.warn(error);
        }
    }, 1500);
}

function applyMenu() {
    menuData = menuParts.flatMap(part => part || []);
    cart.forEach(line => {
        const item = menuData.find(menuItem => menuItem.id === line.id);
        if (item) line.price = item.price;
    });
    updateCartCount();
    if (currentScreen === 'menu-screen') renderMenu();
    if (currentScreen === 'cart-screen') renderCart();
    if (currentScreen === 'admin-screen' && adminTab === 'menu') renderAdminMenu();
}

const menuIsLoaded = () => menuParts.every(Boolean);

function listenToMenu() {
    const received = MENU_RANGES.map(() => false);
    MENU_RANGES.forEach(([start, end], index) => {
        let query = db.ref('restaurant_menu').orderByKey().startAt(start);
        if (end) query = query.endAt(end);
        query.on('value', snapshot => {
            const part = [];
            snapshot.forEach(child => {
                const value = child.val();
                if (value && typeof value === 'object') part.push({ ...value, id: value.id || child.key, _key: child.key });
            });
            menuParts[index] = part;
            received[index] = true;
            applyMenu();
            if (received.every(Boolean)) {
                writeMenuCache();
                fillMissingTranslations();
            }
        }, error => toast(`菜單讀取失敗：${error.message}`, true));
    });
    readMenuCache().then(cached => {
        if (!Array.isArray(cached) || cached.length !== MENU_RANGES.length) return;
        menuParts = menuParts.map((part, index) => received[index] ? part : cached[index]);
        applyMenu();
    }).catch(error => console.warn(error));
}

const imageUrls = new Map();
async function imageUrl(item) {
    const source = item.image_url || '';
    if (!source.startsWith('data:')) return source;
    const known = imageUrls.get(item.id);
    if (known && known.source === source) return known.url;
    const blob = await (await fetch(source)).blob();
    const url = URL.createObjectURL(blob);
    if (known) URL.revokeObjectURL(known.url);
    imageUrls.set(item.id, { source, url });
    return url;
}

const cards = new Map();
const imageObserver = new IntersectionObserver(entries => {
    entries.forEach(async entry => {
        if (!entry.isIntersecting) return;
        imageObserver.unobserve(entry.target);
        const item = menuData.find(menuItem => menuItem.id === entry.target.dataset.id);
        if (!item) return;
        const url = await imageUrl(item);
        if (url) entry.target.querySelector('img').src = url;
    });
}, { rootMargin: '600px' });

const quantityOf = id => cart.find(line => line.id === id)?.quantity || 0;

function stepperHTML(id) {
    const quantity = quantityOf(id);
    return `${quantity ? `<button data-act="less" aria-label="${t().remove}">−</button><output>${quantity}</output>` : ''}<button class="add" data-act="more" aria-label="${t().add}">+</button>`;
}

function dishCard(item) {
    let card = cards.get(item.id);
    if (!card) {
        const element = document.createElement('article');
        element.className = 'menu-item';
        element.dataset.id = item.id;
        element.innerHTML = '<button class="dish-photo" data-act="view"><img alt="" decoding="async"></button><div class="menu-info"></div>';
        card = { element, image: null, signature: '' };
        cards.set(item.id, card);
    }
    if (card.image !== item.image_url) {
        card.image = item.image_url;
        imageObserver.unobserve(card.element);
        imageObserver.observe(card.element);
    }
    const name = localized(item, 'name');
    const desc = dishDescription(item);
    const signature = JSON.stringify([currentLang, name, desc, item.price]);
    if (card.signature !== signature) {
        card.signature = signature;
        card.element.querySelector('.dish-photo').setAttribute('aria-label', `${t().viewDish}: ${name.main}`);
        card.element.querySelector('.menu-info').innerHTML = `
            <h4 class="dish-main-name">${esc(name.main)}</h4>
            ${name.sub ? `<span class="dish-sub-name" lang="zh-TW">${esc(name.sub)}</span>` : ''}
            <p class="dish-desc">${esc(desc)}</p>
            <div class="dish-foot"><span class="price">${money(item.price)}</span><div class="stepper">${stepperHTML(item.id)}</div></div>`;
    }
    return card.element;
}

function categoryName(category) {
    if (category === 'all') return t().allCategory;
    return categoriesMap[category]?.[currentLang] || t().otherCategory;
}

function renderCategoryScroll() {
    $('category-scroll').innerHTML = ['all', ...Object.keys(categoriesMap)].map(category =>
        `<button class="category-tab" data-category="${category}" onclick="switchCategory('${category}')">${categoryName(category)}</button>`).join('');
    markCategory();
}

function markCategory() {
    const bar = $('category-scroll');
    bar.querySelectorAll('.category-tab').forEach(tab => {
        const active = tab.dataset.category === currentCategory;
        tab.classList.toggle('active', active);
        tab.setAttribute('aria-pressed', active);
        if (active) bar.scrollTo({ left: tab.offsetLeft - bar.offsetLeft - (bar.clientWidth - tab.offsetWidth) / 2, behavior: 'smooth' });
    });
}

window.switchCategory = function(category) {
    currentCategory = category;
    markCategory();
    renderFilteredMenu();
    window.scrollTo(0, 0);
};

let categoryLang = '';
function renderMenu() {
    if (categoryLang !== currentLang) {
        categoryLang = currentLang;
        renderCategoryScroll();
    } else {
        markCategory();
    }
    renderFilteredMenu();
}

function renderFilteredMenu() {
    const container = $('menu-container');
    const known = Object.keys(categoriesMap);
    const groups = (currentCategory === 'all' ? [...known, 'other'] : [currentCategory]).map(category => ({
        category,
        items: menuData.filter(item => category === 'other' ? !known.includes(item.category) : item.category === category)
    })).filter(group => group.items.length);

    if (!groups.length) {
        container.innerHTML = `<p class="empty">${menuIsLoaded() ? t().emptyCategory : t().loadingMenu}</p>`;
        return;
    }
    container.replaceChildren(...groups.map(group => {
        const section = document.createElement('section');
        section.className = 'menu-group';
        section.innerHTML = `<h3>${categoryName(group.category)}</h3><div class="menu-list"></div>`;
        section.lastChild.append(...group.items.map(dishCard));
        return section;
    }));
}

function setQuantity(id, change) {
    const item = menuData.find(menuItem => menuItem.id === id);
    const line = cart.find(cartLine => cartLine.id === id);
    if (isSending || (!item && !line)) return false;
    if (line) line.quantity += change;
    else if (change > 0) cart.push({ id: item.id, name: item.name_zh, price: item.price, quantity: change });
    cart = cart.filter(cartLine => cartLine.quantity > 0);
    updateCartCount();
    saveSession();
    document.querySelectorAll(`.stepper[data-id="${CSS.escape(id)}"], .menu-item[data-id="${CSS.escape(id)}"] .stepper`).forEach(stepper => {
        const hadFocus = stepper.contains(document.activeElement);
        stepper.innerHTML = stepperHTML(id);
        if (hadFocus) stepper.querySelector('.add').focus();
    });
    const card = cards.get(id);
    if (card && !card.element.isConnected) card.element.querySelector('.stepper').innerHTML = stepperHTML(id);
    return true;
}

window.addToCart = function(itemId, quantity = 1) {
    if (!setQuantity(itemId, quantity)) return;
    const button = $('ui-cart-btn');
    button.classList.remove('bump');
    void button.offsetWidth;
    button.classList.add('bump');
};

window.removeFromCart = function(itemId) {
    setQuantity(itemId, -1);
};

function updateCartCount() {
    $('cart-count').innerText = cart.reduce((sum, line) => sum + line.quantity, 0);
    $('cart-total').innerText = cart.length ? money(calculateOrderTotal(cart)) : '';
}

function handleDishClick(event) {
    const button = event.target.closest('[data-act]');
    if (!button) return;
    const id = button.closest('[data-id]').dataset.id;
    if (button.dataset.act === 'more') addToCart(id);
    if (button.dataset.act === 'less') removeFromCart(id);
    if (button.dataset.act === 'view') showDish(id);
    if (currentScreen === 'cart-screen') renderCart();
}

async function showDish(id) {
    const item = menuData.find(menuItem => menuItem.id === id);
    const dialog = $('dish-dialog');
    const name = localized(item, 'name');
    const desc = dishDescription(item);
    const url = await imageUrl(item);
    dialog.innerHTML = `
        ${url ? `<img src="${esc(url)}" alt="${esc(name.main)}">` : ''}
        <div class="dish-full">
            <h2>${esc(name.main)}</h2>
            ${name.sub ? `<span class="dish-sub-name" lang="zh-TW">${esc(name.sub)}</span>` : ''}
            <p>${esc(desc)}</p>
            <div class="dish-foot"><span class="price">${money(item.price)}</span><div class="stepper" data-id="${esc(id)}">${stepperHTML(id)}</div></div>
            <button class="btn-quiet" data-close>${t().close}</button>
        </div>`;
    dialog.showModal();
}

window.showCart = function() {
    showScreen('cart-screen');
};

function promoHTML(items, label) {
    const discount = wineDiscount(items);
    return discount ? `<div class="promo">🎉 ${label}：−${money(discount)}</div>` : '';
}

function renderCart() {
    const focused = document.activeElement?.closest('#cart-list [data-id]')?.dataset.id;
    const act = document.activeElement?.dataset?.act;
    $('ui-checkout-btn').hidden = !cart.length;
    $('cart-list').innerHTML = cart.length ? cart.map(line => `
        <li data-id="${esc(line.id)}">
            <div class="line-name">${nameHTML(orderItemName(line))}</div>
            <div class="stepper" data-id="${esc(line.id)}">${stepperHTML(line.id)}</div>
            <div class="line-price">${money(line.price * line.quantity)}</div>
        </li>`).join('') + `
        ${promoHTML(cart, t().promo)}
        <div class="grand-total"><span>${t().totalText}</span><span>NT${money(calculateOrderTotal(cart))}</span></div>`
        : `<p class="empty">${t().emptyCart}</p>`;
    if (focused && act) $('cart-list').querySelector(`[data-id="${CSS.escape(focused)}"] [data-act="${act}"]`)?.focus();
}

const ordersRef = db.ref('restaurant_orders');
const orderKey = order => order.id || `T_${order.table || ''}`;
const findOrder = (orders, key) => orders.find(order => orderKey(order) === key);
const orderStarted = order => order.items[0]?.batchId || '';

function readOrders(snapshot) {
    const orders = [];
    snapshot.forEach(child => {
        const order = child.val();
        if (order && typeof order === 'object') orders.push({ ...order, items: toList(order.items), _key: child.key });
    });
    return orders.sort((a, b) => orderStarted(a) < orderStarted(b) ? -1 : orderStarted(a) > orderStarted(b) ? 1 : 0);
}

function changeOrder(key, change) {
    const target = findOrder(savedOrders, key);
    if (!target) return Promise.resolve(null);
    let result = null;
    return ordersRef.child(target._key).transaction(current => {
        result = null;
        if (!current || orderKey(current) !== key) return current;
        const order = { ...current, items: toList(current.items) };
        if (!change(order)) return current;
        result = order;
        return order.items.length ? order : null;
    }).then(({ committed }) => committed ? result : null);
}

function touch(order) {
    order.time = dateTimeText();
    order.total = calculateOrderTotal(order.items);
}

window.checkout = async function() {
    if (isSending) return;
    if (!cart.length) return toast(t().emptyCart, true);
    if (!currentTable) return toast(t().requireTable, true);
    if (!isConnected) return toast(t().offline, true);

    isSending = true;
    $('ui-checkout-btn').disabled = true;
    $('ui-checkout-btn').innerText = t().sending;
    cartBatchId = cartBatchId || newId('B');
    saveSession();
    const batchId = cartBatchId;
    const table = currentTable;
    const addTime = timeText();
    const lines = cart.map(({ id, name, price, quantity }) => ({ id, name, price, quantity }));

    try {
        const orders = readOrders(await ordersRef.once('value'));
        const existing = orders.find(order => order.table === table);
        if (!existing?.items.some(item => item.batchId === batchId)) {
            const orderPath = existing?._key || `T_${table}`;
            const changes = { [`${orderPath}/time`]: dateTimeText() };
            if (orderPath === `T_${table}`) changes[`${orderPath}/table`] = table;
            lines.forEach((line, index) => {
                changes[`${orderPath}/items/${batchId}_${String(index).padStart(3, '0')}`] = { ...line, isAddOn: Boolean(existing), addTime, batchId };
            });
            await ordersRef.update(changes);
        }
        cart = [];
        cartBatchId = '';
        cards.forEach((card, id) => { card.element.querySelector('.stepper').innerHTML = stepperHTML(id); });
        updateCartCount();
        toast(t().orderSuccess);
        if (currentScreen === 'cart-screen') showScreen('menu-screen');
    } catch (error) {
        console.error(error);
        toast(t().sendFailed, true);
    } finally {
        isSending = false;
        $('ui-checkout-btn').disabled = false;
        $('ui-checkout-btn').innerText = t().checkoutBtn;
        saveSession();
    }
};

function groupItems(items) {
    const groups = new Map([['original', { addOn: false, time: '', entries: [] }]]);
    toList(items).forEach((item, index) => {
        const key = item.isAddOn ? item.batchId || `time_${item.addTime}` : 'original';
        if (!groups.has(key)) groups.set(key, { addOn: true, time: item.addTime || '時間未知', entries: [] });
        const group = groups.get(key);
        if (!group.time) group.time = item.addTime || '';
        group.entries.push({ item, index });
    });
    return [...groups.values()];
}

window.showSubmittedOrders = function() {
    showScreen('submitted-screen');
};

function renderSubmitted() {
    const container = $('submitted-list-container');
    const order = savedOrders.find(savedOrder => savedOrder.table === currentTable);
    const items = toList(order?.items);
    if (!items.length) {
        container.innerHTML = `<p class="empty">${t().noSubmitted}</p>`;
        return;
    }
    container.innerHTML = `<p>${t().submittedNote}</p>` + groupItems(items).filter(group => group.entries.length).map(group => `
        <h3 class="batch-title">${group.addOn ? t().addOn : t().firstOrder}<time>${esc(group.time)}</time></h3>
        <ul class="line-list">${group.entries.map(({ item }) => `
            <li><b>${item.quantity}×</b><div class="line-name">${nameHTML(orderItemName(item))}</div><div class="line-price">${money(item.price * item.quantity)}</div></li>`).join('')}
        </ul>`).join('') + `
        ${promoHTML(items, t().promo)}
        <div class="grand-total"><span>${t().totalText}</span><span>NT${money(calculateOrderTotal(items))}</span></div>`;
}

async function getAuth() {
    if (!firebase.auth) await loadScript(AUTH_SDK);
    const auth = firebase.auth();
    if (!getAuth.ready) {
        getAuth.ready = new Promise(resolve => {
            auth.onAuthStateChanged(user => {
                resolve();
                if (!user && isAdmin) leaveAdmin();
            });
        });
    }
    await getAuth.ready;
    return auth;
}

function loginErrorText(error) {
    const code = String(error.code || '');
    if (/wrong-password|user-not-found|invalid-email|invalid-credential|invalid-login-credentials|missing-password/.test(code) || /INVALID_LOGIN_CREDENTIALS/.test(error.message)) return '信箱或密碼不對，請再試一次。';
    if (code === 'auth/too-many-requests') return '密碼錯太多次，請過幾分鐘再試。';
    if (code === 'auth/user-disabled') return '這個帳號已經停用。';
    if (code === 'auth/network-request-failed') return '連不上網路，請檢查網路後再試一次。';
    if (code === 'auth/operation-not-allowed' || code === 'auth/configuration-not-found') return 'Firebase 還沒有開啟「電子郵件/密碼」登入。';
    return `登入失敗：${error.message}`;
}

const isDenied = error => /permission[_ ]denied/i.test(`${error.code} ${error.message}`);
const canReadLedger = () => db.ref('restaurant_ledger').limitToLast(1).once('value');

const LOGIN_EMAIL = 'stir-fry-admin-email';
const QUICK_PIN = 'stir-fry-admin-pin';

function readDevice(name) {
    try {
        return localStorage.getItem(name) || '';
    } catch (error) {
        return '';
    }
}

function saveDevice(name, value) {
    try {
        if (value) localStorage.setItem(name, value);
        else localStorage.removeItem(name);
    } catch (error) {
        console.warn(error);
    }
    return readDevice(name) === value;
}

async function askQuickPin() {
    let message = '請輸入簡易密碼';
    while (true) {
        const answer = await ask(message, { pin: true, canUseAccount: true, ok: '進入後台' });
        if (!answer) return null;
        if (answer.useAccount) return 'account';
        if (answer.pin === readDevice(QUICK_PIN)) return 'ok';
        message = '簡易密碼不對，請再試一次。';
    }
}

function showQuickPinState() {
    const active = Boolean(readDevice(QUICK_PIN));
    $('ui-quick-pin').innerText = active ? '停用簡易密碼' : '設定簡易密碼';
    $('ui-logout-admin').innerText = active ? '鎖定並返回首頁' : '登出並返回首頁';
}

window.setQuickPin = async function() {
    if (readDevice(QUICK_PIN)) {
        if (!await ask('停用後，這台裝置按「登出」就要重新輸入信箱和密碼。\n確定要停用簡易密碼嗎？', { ok: '停用' })) return;
        saveDevice(QUICK_PIN, '');
        toast('簡易密碼已停用');
    } else {
        const answer = await ask('設定後，這台裝置只要輸入簡易密碼就能進後台。\n只在自己人用的裝置設定，不要設在客人會拿到的裝置。', { pin: true, ok: '設定' });
        if (!answer?.pin) return;
        if (!saveDevice(QUICK_PIN, answer.pin)) return toast('這個瀏覽器無法記住簡易密碼，請不要使用無痕模式。', true);
        toast('簡易密碼設定好了');
    }
    showQuickPinState();
};

async function askLogin(message, ok, email, signIn) {
    let notice = '';
    while (true) {
        const login = await ask(notice ? `${notice}\n${message}` : message, { login: true, ok, email });
        if (!login) return false;
        email = login.email;
        try {
            await signIn(login);
            return true;
        } catch (error) {
            console.warn(error);
            notice = isDenied(error) ? '這個帳號沒有權限，請換一個帳號。' : loginErrorText(error);
        }
    }
}

let isLoggingIn = false;
window.adminLogin = async function() {
    if (isLoggingIn) return;
    isLoggingIn = true;
    try {
        const auth = await getAuth();
        const unlocked = auth.currentUser && readDevice(QUICK_PIN) ? await askQuickPin() : 'ok';
        if (!unlocked) return;
        if (auth.currentUser && unlocked === 'ok') {
            try {
                await canReadLedger();
                return enterAdmin();
            } catch (error) {
                if (!isDenied(error)) throw error;
                await auth.signOut();
            }
        }
        const entered = await askLogin('請用管理員帳號登入', '登入', readDevice(LOGIN_EMAIL), async ({ email, password }) => {
            await auth.signInWithEmailAndPassword(email, password);
            try {
                await canReadLedger();
            } catch (error) {
                await auth.signOut();
                throw error;
            }
            saveDevice(LOGIN_EMAIL, email);
        });
        if (entered) enterAdmin();
    } catch (error) {
        console.error(error);
        toast(`無法登入：${error.message}`, true);
    } finally {
        isLoggingIn = false;
    }
};

function enterAdmin() {
    isAdmin = true;
    currentLang = 'zh';
    updateUITexts();
    showQuickPinState();
    listenToLedger();
    showScreen('admin-screen');
    if (menuIsLoaded()) fillMissingTranslations();
}

function leaveAdmin() {
    isAdmin = false;
    ledgerRef?.off();
    ledgerRef = null;
    ledgerData = [];
    $('filtered-ledger-list').innerHTML = '';
    $('filtered-total-revenue').innerText = '0';
    $('filtered-count').innerText = '';
    salesChartInstance?.destroy();
    salesChartInstance = null;
    document.querySelectorAll('dialog[open]').forEach(dialog => dialog.close());
    if (['admin-screen', 'ledger-screen'].includes(currentScreen)) showScreen('lang-screen');
}

window.logoutAdmin = async function() {
    leaveAdmin();
    if (readDevice(QUICK_PIN)) return;
    try {
        await (await getAuth()).signOut();
    } catch (error) {
        toast(`登出失敗：${error.message}`, true);
    }
};

window.switchAdminTab = function(tab) {
    adminTab = tab;
    document.querySelectorAll('.admin-tabs button').forEach(button => button.setAttribute('aria-selected', button.dataset.tab === tab));
    document.querySelectorAll('.admin-panel').forEach(panel => { panel.hidden = panel.dataset.panel !== tab; });
    if (tab === 'orders') renderAdminOrders();
    if (tab === 'menu') renderAdminMenu();
    if (tab === 'sales') renderSalesChart();
};

const scripts = {};
function loadScript(source) {
    scripts[source] = scripts[source] || new Promise((resolve, reject) => {
        const script = document.createElement('script');
        script.src = source;
        script.onload = resolve;
        script.onerror = () => {
            delete scripts[source];
            reject(new Error(`無法載入 ${source}`));
        };
        document.head.append(script);
    });
    return scripts[source];
}

function columnsHTML(items, removable) {
    return `<div class="order-columns">${groupItems(items).map(group => `
        <div class="order-column ${group.addOn ? 'add-on' : ''}">
            <h4>${group.addOn ? `⚡ 加點 (${esc(group.time)})` : '🧾 原始餐點'}</h4>
            ${group.entries.map(({ item, index }) => `
                <div class="order-row"><b>${item.quantity}×</b><span>${esc(item.name)}</span><em>${money(item.price * item.quantity)}</em>
                ${removable ? `<button data-remove="${index}" aria-label="刪除 ${esc(item.name)}">刪除</button>` : ''}</div>`).join('') || '<p>無</p>'}
        </div>`).join('')}</div>`;
}

function orderCardHTML(order, index) {
    return `
        <div class="order-head"><h3>桌號 ${esc(order.table || '未填')}</h3><time>訂單 #${index + 1}，更新於 ${esc(order.time)}</time></div>
        ${columnsHTML(order.items, true)}
        ${promoHTML(order.items, '特別酒類促銷總折抵')}
        <div class="quick-add" data-quick hidden>
            <div>
                <select data-field="fish-type" aria-label="海鮮種類"><option value="烤海魚">🐟 烤海魚</option><option value="清蒸海魚">🐟 清蒸海魚</option></select>
                <input data-field="fish-price" type="number" inputmode="numeric" min="1" placeholder="時價" aria-label="時價金額">
                <label>數量 <input class="qty" data-field="fish-qty" type="number" inputmode="numeric" min="1" value="1"></label>
                <button class="btn-primary" data-do="fish">加點海鮮</button>
            </div>
            <div>
                <select data-field="bev-type" aria-label="酒水種類">${beverages.map(([, , label], position) => `<option value="${position}">${label}</option>`).join('')}</select>
                <label>數量 <input class="qty" data-field="bev-qty" type="number" inputmode="numeric" min="1" value="1"></label>
                <button class="btn-primary" data-do="bev">加點酒水</button>
            </div>
        </div>
        <div class="settle">
            <span>應收總額 <strong>NT${money(order.total)}</strong></span>
            <label>實收 $ <input data-field="cash" type="number" inputmode="numeric" min="0"></label>
            <span>找零 <strong data-change>NT$0</strong></span>
            <div class="settle-actions">
                <button class="btn-outline" data-do="quick">快速加點</button>
                <button class="btn-primary" data-do="complete">確認結帳並印入帳本</button>
                <button class="btn-danger-quiet" data-do="cancel">取消訂單</button>
            </div>
        </div>`;
}

const orderCards = new Map();
function renderAdminOrders() {
    $('order-count').innerText = savedOrders.length;
    if (currentScreen !== 'admin-screen' || adminTab !== 'orders') return;
    const container = $('admin-orders');
    if (!savedOrders.length) {
        orderCards.clear();
        container.innerHTML = '<p class="empty">目前沒有未結帳的訂單。</p>';
        return;
    }
    const keys = new Set();
    const elements = savedOrders.map((order, index) => {
        const key = orderKey(order);
        keys.add(key);
        order.items = toList(order.items);
        order.total = calculateOrderTotal(order.items);
        const signature = JSON.stringify([index, order]);
        let card = orderCards.get(key);
        if (!card) {
            const element = document.createElement('div');
            element.className = 'order-card';
            element.dataset.key = key;
            card = { element, signature: '' };
            orderCards.set(key, card);
        }
        if (card.signature !== signature) {
            card.signature = signature;
            refreshOrderCard(card.element, order, index);
        }
        return card.element;
    });
    [...orderCards.keys()].filter(key => !keys.has(key)).forEach(key => orderCards.delete(key));
    const same = container.children.length === elements.length && elements.every((element, index) => container.children[index] === element);
    if (!same) container.replaceChildren(...elements);
}

function refreshOrderCard(element, order, index) {
    const values = {};
    element.querySelectorAll('[data-field]').forEach(field => { values[field.dataset.field] = field.value; });
    const quickOpen = element.querySelector('[data-quick]')?.hidden === false;
    const scrollLeft = element.querySelector('.order-columns')?.scrollLeft || 0;
    const focused = element.contains(document.activeElement) ? document.activeElement.dataset.field : null;
    element.innerHTML = orderCardHTML(order, index);
    Object.entries(values).forEach(([name, value]) => { element.querySelector(`[data-field="${name}"]`).value = value; });
    element.querySelector('[data-quick]').hidden = !quickOpen;
    element.querySelector('.order-columns').scrollLeft = scrollLeft;
    if (focused) element.querySelector(`[data-field="${focused}"]`).focus();
    calcChange(orderKey(order));
}

const orderField = (key, name) => orderCards.get(key).element.querySelector(`[data-field="${name}"]`);

window.calcChange = function(key) {
    const order = findOrder(savedOrders, key);
    const card = orderCards.get(key);
    if (!order || !card) return;
    const display = card.element.querySelector('[data-change]');
    const received = parseInt(orderField(key, 'cash').value);
    const change = isNaN(received) ? 0 : received - order.total;
    display.innerText = change < 0 ? `不足 NT${money(-change)}` : `NT${money(change)}`;
    display.classList.toggle('short', change < 0);
};

window.toggleQuickAdd = function(key) {
    const panel = orderCards.get(key).element.querySelector('[data-quick]');
    panel.hidden = !panel.hidden;
};

async function runOrderChange(key, change, successMessage) {
    if (!isConnected) {
        toast('網路已中斷，請等連線恢復後再試。', true);
        return null;
    }
    try {
        const result = await changeOrder(key, change);
        if (!result) toast('這筆訂單剛剛有變動，請確認後再試一次。', true);
        else if (successMessage) toast(successMessage);
        return result;
    } catch (error) {
        toast(isDenied(error) ? '沒有權限，請登出後重新登入。' : `儲存失敗：${error.message}`, true);
        return null;
    }
}

function addStaffItem(key, item) {
    const line = { ...item, isAddOn: true, addTime: timeText(), batchId: newId('B') };
    return runOrderChange(key, order => {
        order.items.push(line);
        touch(order);
        return true;
    }, `已加點 ${item.name} × ${item.quantity}`);
}

window.addFishToOrder = async function(key) {
    const price = parseInt(orderField(key, 'fish-price').value);
    const quantity = parseInt(orderField(key, 'fish-qty').value);
    if (!(price > 0)) return toast('請輸入正確的時價金額', true);
    if (!(quantity > 0)) return toast('請輸入正確的數量', true);
    const name = orderField(key, 'fish-type').value;
    if (await addStaffItem(key, { id: newId('FISH_'), name, price, quantity }) && orderCards.has(key)) {
        orderField(key, 'fish-price').value = '';
        orderField(key, 'fish-qty').value = 1;
    }
};

window.addBevToOrder = async function(key) {
    const [price, name] = beverages[orderField(key, 'bev-type').value];
    const quantity = parseInt(orderField(key, 'bev-qty').value);
    if (!(quantity > 0)) return toast('請輸入正確的數量', true);
    if (await addStaffItem(key, { id: newId('BEV_'), name, price, quantity }) && orderCards.has(key)) {
        orderField(key, 'bev-qty').value = 1;
    }
};

window.removeOrderItem = async function(key, itemIndex) {
    const target = findOrder(savedOrders, key)?.items[itemIndex];
    if (!target || !await ask(`確定要刪除「${target.name} × ${target.quantity}」嗎？`, { ok: '刪除' })) return;
    await runOrderChange(key, order => {
        const item = order.items[itemIndex];
        if (!item || item.name !== target.name || item.quantity !== target.quantity || item.batchId !== target.batchId) return null;
        order.items.splice(itemIndex, 1);
        touch(order);
        return true;
    }, '已刪除');
};

async function takeOrder(key, expectedTotal) {
    let taken = null;
    const removed = await runOrderChange(key, order => {
        if (calculateOrderTotal(order.items) !== expectedTotal) return false;
        taken = { ...order };
        order.items = [];
        return true;
    });
    return removed && taken;
}

window.completeOrder = async function(key) {
    const order = findOrder(savedOrders, key);
    if (!order) return;
    const total = calculateOrderTotal(order.items);
    const received = parseInt(orderField(key, 'cash').value);
    if (received < total) return toast('實收金額不足，請確認後再結帳', true);
    if (!await ask(`桌號 ${order.table}\n確認結帳 NT${money(total)}，並記入帳本？`, { ok: '確認結帳' })) return;
    const paid = await takeOrder(key, total);
    if (!paid) return;
    paid.total = total;
    paid.paidTime = dateTimeText();
    paid.paidTimestamp = Date.now();
    try {
        await db.ref('restaurant_ledger').push(paid);
        toast('結帳成功，已寫入帳本');
    } catch (error) {
        delete paid.paidTime;
        delete paid.paidTimestamp;
        const path = findOrder(savedOrders, orderKey(paid))?._key || `T_${paid.table}`;
        await ordersRef.child(path).transaction(current => {
            const restored = current ? { ...current, items: [...paid.items, ...toList(current.items)] } : { ...paid };
            touch(restored);
            return restored;
        });
        toast(`寫入帳本失敗，訂單已放回未結帳：${error.message}`, true);
    }
};

window.deleteOrder = async function(key) {
    const order = findOrder(savedOrders, key);
    if (!order || !await ask(`確定要取消桌號 ${order.table} 的訂單嗎？\n取消後不會記入帳本。`, { ok: '取消訂單' })) return;
    if (await takeOrder(key, calculateOrderTotal(order.items))) toast('已取消訂單');
};

window.clearOrders = async function() {
    if (!savedOrders.length) return toast('目前沒有未結帳的訂單');
    if (!await ask(`確定要清空全部 ${savedOrders.length} 筆未結帳訂單嗎？\n清空後無法復原。`, { ok: '全部清空' })) return;
    try {
        await ordersRef.remove();
        toast('未結帳訂單已清空');
    } catch (error) {
        toast(`清空失敗：${error.message}`, true);
    }
};

const PUSH_CHARS = '-0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz';
function paidAt(order, key) {
    if (order.paidTimestamp) return order.paidTimestamp;
    if (/^-[\w-]{19}$/.test(key)) return [...key.slice(0, 8)].reduce((sum, char) => sum * 64 + PUSH_CHARS.indexOf(char), 0);
    const text = order.paidTime || order.time || '';
    const yearFirst = text.match(/(\d{4})\D+(\d{1,2})\D+(\d{1,2})/);
    if (yearFirst) return new Date(yearFirst[1], yearFirst[2] - 1, yearFirst[3]).getTime();
    const monthFirst = text.match(/(\d{1,2})\/(\d{1,2})\/(\d{4})/);
    return monthFirst ? new Date(monthFirst[3], monthFirst[1] - 1, monthFirst[2]).getTime() : 0;
}

function listenToLedger() {
    if (ledgerRef) return;
    ledgerRef = db.ref('restaurant_ledger');
    ledgerRef.on('value', snapshot => {
        ledgerData = [];
        snapshot.forEach(child => {
            const order = child.val();
            if (order) ledgerData.push({ ...order, items: toList(order.items), total: Number(order.total) || 0, _paidAt: paidAt(order, child.key) });
        });
        ledgerData.sort((a, b) => b._paidAt - a._paidAt);
        if (currentScreen === 'ledger-screen') renderLedger();
        if (currentScreen === 'admin-screen' && adminTab === 'sales') renderSalesChart();
    }, error => {
        ledgerRef = null;
        if (isAdmin) toast(`帳本讀取失敗：${error.message}`, true);
    });
}

window.openLedger = function() {
    showScreen('ledger-screen');
};

window.closeLedger = function() {
    showScreen('admin-screen');
};

function dateInputValue(date) {
    return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
}

function rangeDates(range) {
    const now = new Date();
    const day = offset => new Date(now.getFullYear(), now.getMonth(), now.getDate() + offset);
    const dates = {
        today: [day(0), day(0)],
        week: [day(-6), day(0)],
        month: [new Date(now.getFullYear(), now.getMonth(), 1), day(0)],
        lastMonth: [new Date(now.getFullYear(), now.getMonth() - 1, 1), new Date(now.getFullYear(), now.getMonth(), 0)]
    }[range];
    return dates ? dates.map(dateInputValue) : ['', ''];
}

window.setLedgerRange = function(range) {
    [$('filter-start').value, $('filter-end').value] = rangeDates(range);
    filterLedger();
};

window.filterLedger = function() {
    ledgerShown = LEDGER_PAGE;
    renderLedger();
};

window.showMoreLedger = function() {
    ledgerShown += LEDGER_PAGE;
    renderLedger();
};

function renderLedger() {
    const start = $('filter-start').value;
    const end = $('filter-end').value;
    const from = start ? new Date(`${start}T00:00:00`).getTime() : -Infinity;
    const until = end ? new Date(`${end}T23:59:59.999`).getTime() : Infinity;
    const orders = ledgerData.filter(order => order._paidAt >= from && order._paidAt <= until);
    document.querySelectorAll('.range-buttons button').forEach(button => {
        button.setAttribute('aria-pressed', rangeDates(button.dataset.range).join() === [start, end].join());
    });
    $('filtered-total-revenue').innerText = orders.reduce((sum, order) => sum + order.total, 0).toLocaleString('en-US');
    $('filtered-count').innerText = `共 ${orders.length} 筆`;
    $('ledger-more').hidden = orders.length <= ledgerShown;
    $('filtered-ledger-list').innerHTML = orders.slice(0, ledgerShown).map(order => `
        <div class="order-card ledger-card">
            <div class="order-head"><h3>桌號 ${esc(order.table || '未填')}</h3><time>結帳 ${esc(order.paidTime || order.time)}</time></div>
            ${columnsHTML(order.items, false)}
            ${promoHTML(order.items, '促銷折抵')}
            <div class="ledger-total">總額 NT${money(order.total)}</div>
        </div>`).join('') || `<p class="empty">${ledgerData.length ? '這段期間沒有結帳紀錄。' : '目前沒有結帳紀錄。'}</p>`;
}

window.clearLedger = async function() {
    let owner = null;
    try {
        const auth = await getAuth();
        await askLogin('清空帳本會刪除所有營業額紀錄，無法復原。\n請輸入老闆的帳號和密碼：', '清空帳本', auth.currentUser?.email || '', async ({ email, password }) => {
            owner = owner || firebase.initializeApp(firebaseConfig, newId('owner'));
            await owner.auth().setPersistence(firebase.auth.Auth.Persistence.NONE);
            await owner.auth().signInWithEmailAndPassword(email, password);
            await owner.database().ref('restaurant_ledger').remove();
            toast('帳本已清空');
        });
    } catch (error) {
        toast(`清空失敗：${error.message}`, true);
    } finally {
        owner?.delete();
    }
};

async function renderSalesChart() {
    const sales = {};
    ledgerData.forEach(order => order.items.forEach(item => {
        sales[item.name] = (sales[item.name] || 0) + item.quantity;
    }));
    const rows = Object.entries(sales).sort((a, b) => b[1] - a[1]);
    const box = document.querySelector('.chart-container');
    $('sales-empty').hidden = rows.length > 0;
    box.hidden = !rows.length;
    if (!rows.length) return;
    try {
        await loadScript('https://cdn.jsdelivr.net/npm/chart.js@4.4.4/dist/chart.umd.js');
    } catch (error) {
        toast(error.message, true);
        return;
    }
    if (salesChartInstance) salesChartInstance.destroy();
    box.style.height = `${rows.length * 32 + 50}px`;
    salesChartInstance = new Chart($('salesChart'), {
        type: 'bar',
        data: { labels: rows.map(row => row[0]), datasets: [{ label: '銷售數量', data: rows.map(row => row[1]), backgroundColor: '#BF1A1F', borderRadius: 3, maxBarThickness: 20 }] },
        options: {
            indexAxis: 'y',
            maintainAspectRatio: false,
            animation: false,
            plugins: { legend: { display: false } },
            scales: {
                x: { beginAtZero: true, ticks: { precision: 0 }, grid: { color: '#DDDEDD' } },
                y: { ticks: { autoSkip: false, color: '#231A17', font: { size: 14 } }, grid: { display: false } }
            }
        }
    });
}

const langNames = { en: '英', jp: '日', kr: '韓' };

function renderAdminMenu() {
    $('admin-menu-list').innerHTML = menuData.map(item => {
        const missing = LANGS.filter(lang => ['name', 'desc'].some(field => item[`${field}_zh`] && !translated(item, field, lang))).map(lang => langNames[lang]);
        return `<div class="admin-menu-item" data-id="${esc(item.id)}">
            <div><strong>${esc(item.name_zh)}</strong> ${money(item.price)}
            <small>${esc(item.category || '未分類')}${missing.length ? `，<span class="missing">缺${missing.join('、')}文翻譯</span>` : ''}</small>
            <small class="dish-translations">${LANGS.map(lang => `<span lang="${uiTexts[lang].htmlLang}">${esc(translated(item, 'name', lang))}</span>`).join('')}</small></div>
            <button class="btn-outline" data-edit>編輯</button>
            <button class="btn-danger-quiet" data-delete>刪除</button>
        </div>`;
    }).join('') || `<p class="empty">${menuIsLoaded() ? '目前沒有餐點，從上方表單新增第一道。' : '菜單載入中…'}</p>`;
}

const fieldInput = (type, lang) => $(`new-${type}-${lang}`);

window.editMenuItem = function(itemId) {
    const item = menuData.find(menuItem => menuItem.id === itemId);
    if (!item) return;
    resetTranslations();
    editingItemId = itemId;
    ['name', 'desc'].forEach(type => ['zh', ...LANGS].forEach(lang => { fieldInput(type, lang).value = lang === 'zh' ? item[`${type}_zh`] || '' : translated(item, type, lang); }));
    manualFields = { ...item.manual };
    $('new-category').value = item.category || '熱炒';
    $('new-price').value = item.price;
    $('new-img').value = '';
    $('ui-save-btn').innerText = '確認修改餐點';
    $('ui-cancel-btn').style.display = 'block';
    document.querySelector('.add-item-form').classList.add('editing');
    document.querySelector('.add-item-form').scrollIntoView({ block: 'start' });
};

window.cancelEdit = function() {
    resetTranslations();
    editingItemId = null;
    manualFields = {};
    ['name', 'desc'].forEach(type => ['zh', ...LANGS].forEach(lang => { fieldInput(type, lang).value = ''; }));
    $('new-price').value = '';
    $('new-img').value = '';
    $('ui-save-btn').innerText = '儲存新餐點';
    $('ui-cancel-btn').style.display = 'none';
    document.querySelector('.add-item-form').classList.remove('editing');
};

window.deleteMenuItem = async function(itemId) {
    const item = menuData.find(menuItem => menuItem.id === itemId);
    if (!item || !await ask(`確定要刪除「${item.name_zh}」嗎？`, { ok: '刪除' })) return;
    try {
        await db.ref(`restaurant_menu/${item._key}`).remove();
        if (editingItemId === itemId) cancelEdit();
        toast('已刪除餐點');
    } catch (error) {
        toast(`刪除失敗：${error.message}`, true);
    }
};

let manualFields = {};

async function translateWithGoogle(text, lang) {
    const target = { en: 'en', jp: 'ja', kr: 'ko' }[lang];
    const source = (window.LOCAL_FOOD_TERMS || []).reduce((result, [local, common]) => result.replaceAll(local, common), text.trim());
    try {
        const response = await fetch(`https://translate.googleapis.com/translate_a/single?client=gtx&sl=zh-TW&tl=${target}&dt=t&q=${encodeURIComponent(source)}`);
        if (!response.ok) return '';
        const data = await response.json();
        const result = (data?.[0] || []).map(segment => segment[0]).join('').trim();
        return lang === 'en' ? result.charAt(0).toUpperCase() + result.slice(1) : result;
    } catch (error) {
        console.warn(error);
        return '';
    }
}

async function translateField(type, text) {
    return builtInTranslation(type, text) || Promise.all(LANGS.map(lang => translateWithGoogle(text, lang)));
}

const translations = { name: { timer: null, run: 0, pending: null }, desc: { timer: null, run: 0, pending: null } };

function resetTranslations() {
    Object.values(translations).forEach(state => {
        clearTimeout(state.timer);
        state.timer = null;
        state.pending = null;
        state.run++;
    });
    $('translate-status').innerText = '';
}

function startTranslation(type) {
    const state = translations[type];
    clearTimeout(state.timer);
    state.timer = null;
    const run = ++state.run;
    const text = fieldInput(type, 'zh').value;
    $('translate-status').innerText = '翻譯中…';
    state.pending = translateField(type, text).then(results => {
        if (run !== state.run) return;
        LANGS.forEach((lang, index) => {
            fieldInput(type, lang).value = results[index];
            delete manualFields[`${type}_${lang}`];
        });
        $('translate-status').innerText = results.every(Boolean) ? '翻譯完成，可直接修改' : '部分翻譯失敗，請手動填寫';
        state.pending = null;
    });
    return state.pending;
}

function scheduleTranslation(type) {
    const state = translations[type];
    clearTimeout(state.timer);
    state.timer = null;
    state.run++;
    state.pending = null;
    if (!fieldInput(type, 'zh').value.trim()) {
        LANGS.forEach(lang => { fieldInput(type, lang).value = ''; });
        $('translate-status').innerText = '';
        return;
    }
    state.timer = setTimeout(() => startTranslation(type), 800);
}

function finishTranslations() {
    return Promise.all(Object.entries(translations).map(([type, state]) => state.timer ? startTranslation(type) : state.pending));
}

const wait = ms => new Promise(resolve => setTimeout(resolve, ms));

let isFillingTranslations = false;
const failedTranslations = new Set();

async function fillMissingTranslations() {
    if (!isAdmin || isFillingTranslations) return;
    isFillingTranslations = true;
    let failures = 0;
    try {
        for (const { id } of [...menuData]) {
            for (const type of ['name', 'desc']) {
                for (const lang of LANGS) {
                    const item = menuData.find(menuItem => menuItem.id === id);
                    const zh = (item?.[`${type}_zh`] || '').trim();
                    const attempt = `${zh}|${lang}`;
                    if (!zh || translated(item, type, lang) || failedTranslations.has(attempt)) continue;
                    const value = await translateWithGoogle(zh, lang);
                    await wait(350);
                    if (!isAdmin) return;
                    const latest = menuData.find(menuItem => menuItem.id === id);
                    if (!value || value === zh) {
                        failedTranslations.add(attempt);
                        if (++failures >= 3) return;
                    } else if (latest && latest[`${type}_zh`]?.trim() === zh && !translated(latest, type, lang)) {
                        failures = 0;
                        await db.ref(`restaurant_menu/${latest._key}`).update({ [`${type}_${lang}`]: value });
                    }
                }
            }
        }
    } catch (error) {
        console.warn(error);
    } finally {
        isFillingTranslations = false;
    }
}

function resizeImage(source, maxWidth, quality) {
    return new Promise((resolve, reject) => {
        const image = new Image();
        image.onload = () => {
            const scale = Math.min(1, maxWidth / image.width);
            const canvas = document.createElement('canvas');
            canvas.width = Math.round(image.width * scale);
            canvas.height = Math.round(image.height * scale);
            const context = canvas.getContext('2d');
            context.fillStyle = '#FFF';
            context.fillRect(0, 0, canvas.width, canvas.height);
            context.drawImage(image, 0, 0, canvas.width, canvas.height);
            resolve(canvas.toDataURL('image/jpeg', quality));
        };
        image.onerror = () => reject(new Error('無法讀取這張圖片，請改用 JPG 或 PNG'));
        image.src = source;
    });
}

async function compressAndSaveImage(file) {
    const source = URL.createObjectURL(file);
    try {
        return await resizeImage(source, 800, 0.8);
    } finally {
        URL.revokeObjectURL(source);
    }
}

window.compressAllOldImages = async function() {
    const large = menuData.filter(item => (item.image_url || '').startsWith('data:image') && item.image_url.length >= 100000);
    if (!large.length) return toast('照片都已經壓縮過了');
    if (!await ask(`有 ${large.length} 張照片可以壓縮，壓縮後無法還原成原圖。要開始嗎？`, { ok: '開始壓縮' })) return;
    const button = $('compress-btn');
    const label = button.innerText;
    button.disabled = true;
    let failed = 0;
    for (const [index, item] of large.entries()) {
        button.innerText = `壓縮中 ${index + 1}/${large.length}`;
        try {
            const compressed = await resizeImage(item.image_url, 500, 0.6);
            if (compressed.length < item.image_url.length) await db.ref(`restaurant_menu/${item._key}`).update({ image_url: compressed });
        } catch (error) {
            console.error(error);
            failed++;
        }
    }
    button.innerText = label;
    button.disabled = false;
    toast(failed ? `${failed} 張照片壓縮失敗，其餘已完成` : '照片壓縮完成', failed > 0);
};

window.addNewItem = async function() {
    const button = $('ui-save-btn');
    const file = $('new-img').files[0];
    const price = parseInt($('new-price').value);
    const nameZh = fieldInput('name', 'zh').value.trim();
    if (!nameZh || !fieldInput('desc', 'zh').value.trim() || isNaN(price)) return toast('請填寫中文名稱、中文簡介與價格', true);
    if (!editingItemId && !file) return toast('請選擇餐點圖片', true);
    if (!menuIsLoaded()) return toast('菜單還在載入，請稍候再儲存', true);

    const editing = editingItemId ? menuData.find(item => item.id === editingItemId) : null;
    if (editingItemId && !editing) return toast('這道餐點已經被刪除', true);
    button.disabled = true;
    try {
        await finishTranslations();
        const payload = { category: $('new-category').value, price };
        ['name', 'desc'].forEach(type => ['zh', ...LANGS].forEach(lang => { payload[`${type}_${lang}`] = fieldInput(type, lang).value.trim(); }));
        payload.manual = Object.fromEntries(Object.entries(manualFields).filter(([field]) => payload[field]));
        if (file) payload.image_url = await compressAndSaveImage(file);
        if (editing) {
            await db.ref(`restaurant_menu/${editing._key}`).update(payload);
        } else {
            const lastKey = Math.max(-1, ...menuData.map(item => Number(item._key)).filter(Number.isInteger));
            await db.ref(`restaurant_menu/${lastKey + 1}`).set({ id: 'A_' + Date.now(), ...payload });
        }
        cancelEdit();
        toast(editing ? `已更新「${nameZh}」` : `已新增「${nameZh}」`);
    } catch (error) {
        toast(`儲存失敗：${error.message}`, true);
    } finally {
        button.disabled = false;
    }
};

$('new-category').innerHTML = Object.keys(categoriesMap).map(category => `<option>${category}</option>`).join('');
$('new-name-zh').addEventListener('input', () => scheduleTranslation('name'));
$('new-desc-zh').addEventListener('input', () => scheduleTranslation('desc'));
['name', 'desc'].forEach(type => LANGS.forEach(lang => fieldInput(type, lang).addEventListener('input', event => {
    if (event.target.value.trim()) manualFields[`${type}_${lang}`] = true;
    else delete manualFields[`${type}_${lang}`];
})));
$('ask-cancel').addEventListener('click', () => $('ask-dialog').close());
$('ask-use-account').addEventListener('click', () => $('ask-dialog').close('account'));
$('menu-container').addEventListener('click', handleDishClick);
$('cart-list').addEventListener('click', handleDishClick);
$('dish-dialog').addEventListener('click', event => {
    if (event.target === $('dish-dialog') || event.target.closest('[data-close]')) $('dish-dialog').close();
    else handleDishClick(event);
});
$('admin-orders').addEventListener('input', event => {
    if (event.target.dataset.field === 'cash') calcChange(event.target.closest('.order-card').dataset.key);
});
$('admin-orders').addEventListener('click', event => {
    const button = event.target.closest('button');
    if (!button) return;
    const key = button.closest('.order-card').dataset.key;
    if (button.dataset.remove) return removeOrderItem(key, Number(button.dataset.remove));
    ({ fish: addFishToOrder, bev: addBevToOrder, quick: toggleQuickAdd, complete: completeOrder, cancel: deleteOrder })[button.dataset.do]?.(key);
});
$('admin-menu-list').addEventListener('click', event => {
    const id = event.target.closest('[data-id]')?.dataset.id;
    if (event.target.closest('[data-edit]')) editMenuItem(id);
    if (event.target.closest('[data-delete]')) deleteMenuItem(id);
});

let offlineTimer = null;
db.ref('.info/connected').on('value', snapshot => {
    isConnected = snapshot.val() === true;
    clearTimeout(offlineTimer);
    if (isConnected) $('offline-bar').hidden = true;
    else offlineTimer = setTimeout(() => { $('offline-bar').hidden = false; }, 4000);
});

ordersRef.on('value', snapshot => {
    savedOrders = readOrders(snapshot);
    renderAdminOrders();
    if (currentScreen === 'submitted-screen') renderSubmitted();
}, error => toast(`訂單讀取失敗：${error.message}`, true));

history.scrollRestoration = 'manual';
history.replaceState({ screen: 'lang-screen' }, '');
restoreSession();
updateUITexts();
listenToMenu();
