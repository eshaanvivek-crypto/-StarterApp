const shipImage = "ios/Assets.xcassets/CarnivalFirenzeShip.imageset/carnival-firenze-ship.png";
const packingItems = [
  "Travel documents and government ID",
  "Prescription medications",
  "Comfortable walking shoes",
  "Sun protection",
  "A small day bag for port visits"
];
const itineraryStops = [
  {
    day: "01",
    title: "Set sail from Long Beach",
    detail: "Embarkation day. Check your documents and assigned arrival time.",
    symbol: "↗"
  },
  {
    day: "02",
    title: "At sea",
    detail: "Settle in, find a favorite deck and enjoy a day onboard.",
    symbol: "≈"
  },
  {
    day: "03",
    title: "Port day",
    detail: "Check your booking for the confirmed destination and all-aboard time.",
    symbol: "⌖"
  },
  {
    day: "04",
    title: "Return to Long Beach",
    detail: "Disembarkation. Follow the ship's onboard instructions.",
    symbol: "↙"
  }
];

const main = document.querySelector("#main-content");
let activeTab = "home";
let storageNotice = "";
let checkedItems = new Set();

try {
  const saved = JSON.parse(localStorage.getItem("firenze.packing.checkedItems") || "[]");
  if (Array.isArray(saved)) {
    checkedItems = new Set(saved.filter((item) => packingItems.includes(item)));
  }
} catch {
  storageNotice = "This browser couldn't read the saved packing list. Changes may not persist.";
}

function header(eyebrow, title, subtitle) {
  return `<div class="page-heading">
    <p class="eyebrow">${eyebrow}</p>
    <h1>${title}</h1>
    <p class="page-subtitle">${subtitle}</p>
  </div>`;
}

function itineraryMarkup() {
  return `<div class="itinerary">${itineraryStops.map((stop) => `<article class="stop-card">
    <div class="day-number">DAY ${stop.day}</div>
    <div><h2>${stop.title}</h2><p>${stop.detail}</p></div>
    <span class="stop-icon" aria-hidden="true">${stop.symbol}</span>
  </article>`).join("")}</div>`;
}

function packingMarkup() {
  return `<section class="packing-card" aria-labelledby="packing-title">
    <div class="packing-header">
      <div><h2 id="packing-title">Your packing checklist</h2><p>Tick items off; this list saves in this browser.</p></div>
    </div>
    <div class="packing-list">${packingItems.map((item, index) => `<label class="packing-item">
      <input type="checkbox" data-packing-index="${index}" ${checkedItems.has(item) ? "checked" : ""}>
      <span>${item}</span>
    </label>`).join("")}</div>
    <p class="save-status" id="save-status" aria-live="polite">${storageNotice}</p>
  </section>`;
}

function homePage() {
  return `${header("YOUR CRUISE COMPANION", "Welcome aboard", "A little inspiration for your Carnival Firenze getaway.")}
    <section class="hero" aria-label="Carnival Firenze ship">
      <img class="hero-image" src="${shipImage}" alt="Carnival Firenze sailing on blue water">
      <div class="hero-content">
        <span class="hero-kicker">✦ &nbsp; A VOYAGE OF YOUR OWN</span>
        <h1>CARNIVAL<br>FIRENZE</h1>
        <p class="hero-copy">Italian-inspired days at sea. Keep your plans, ideas and essentials together.</p>
        <div class="hero-actions">
          <button class="button-gold" type="button" data-tab="itinerary">View sample itinerary <span aria-hidden="true">→</span></button>
          <button class="button-ghost" type="button" data-tab="ship">Explore the ship</button>
        </div>
      </div>
    </section>
    <div class="notice"><span aria-hidden="true">ⓘ</span><span><strong>Independent fan-made concept.</strong> Not affiliated with Carnival Cruise Line. This site has no booking connection or live sailing data.</span></div>
    <section aria-labelledby="start-title">
      <h2 class="section-title" id="start-title">Make it your voyage</h2>
      <p class="section-caption">A few handy places to start planning.</p>
      <div class="feature-grid">
        <button class="feature-card" type="button" data-tab="itinerary">
          <span class="feature-icon" aria-hidden="true">⌖</span>
          <span><strong>Browse a sample itinerary</strong><small>An illustrative route, not a live schedule</small></span>
        </button>
        <button class="feature-card" type="button" data-tab="ship" data-scroll="packing-title">
          <span class="feature-icon" aria-hidden="true">☑</span>
          <span><strong>Build your packing list</strong><small>Keep cruise-day essentials in this browser</small></span>
        </button>
        <a class="feature-card" href="https://www.carnival.com/">
          <span class="feature-icon" aria-hidden="true">↗</span>
          <span><strong>Check official details</strong><small>Verify dates, ports and travel requirements</small></span>
        </a>
      </div>
    </section>
    <section class="download-card" aria-labelledby="download-title">
      <div><h2 id="download-title">Take the companion with you</h2><p>Get the native iOS build for iPhone. The IPA is unsigned and needs to be signed before installation.</p></div>
      <a class="button-primary" href="https://github.com/eshaanvivek-crypto/-StarterApp/releases/latest/download/Carnival-Firenze.ipa">Download iOS IPA <span aria-hidden="true">↓</span></a>
    </section>`;
}

function itineraryPage() {
  return `${header("PLAN AHEAD", "Sample itinerary", "A simple starting point for your own cruise plans.")}
    <p class="route-note"><strong>Illustrative route only.</strong> This is not a confirmed sailing, port schedule or booking. Always use your cruise documents for dates, destinations and all-aboard times.</p>
    ${itineraryMarkup()}
    <section class="download-card">
      <div><h2>Make a checklist before you go</h2><p>Keep a few essentials handy for your sailing.</p></div>
      <button class="button-primary" type="button" data-tab="ship" data-scroll="packing-title">Open packing list <span aria-hidden="true">→</span></button>
    </section>`;
}

function shipPage() {
  return `${header("MEET YOUR SHIP", "Carnival Firenze", "A ship-inspired guide for keeping your own cruise plans close.")}
    <section class="ship-panel">
      <img src="${shipImage}" alt="Carnival Firenze cruise ship at sea">
      <div class="ship-panel-copy">
        <span class="hero-kicker">✦ &nbsp; YOUR DAYS AT SEA</span>
        <h2>Bring a little Italian flair to sea.</h2>
        <p>Use this independent guide to keep your plans and essentials in one place. Ship features and services can change; confirm current information with official Carnival channels.</p>
      </div>
    </section>
    <div class="ship-sections">
      <article class="info-card"><h2>Before you sail</h2><ul><li>Confirm your terminal and arrival window.</li><li>Review travel documents and entry requirements.</li><li>Check port calls, excursions and all-aboard times.</li></ul></article>
      <article class="info-card"><h2>About this guide</h2><p>This is an independent fan-made concept. It doesn't access bookings or provide live schedules, onboard venue hours or official travel advice.</p></article>
    </div>
    ${packingMarkup()}`;
}

function render() {
  main.innerHTML = activeTab === "itinerary" ? itineraryPage() : activeTab === "ship" ? shipPage() : homePage();
  document.querySelectorAll("[data-nav-tab]").forEach((button) => {
    if (button.dataset.navTab === activeTab) {
      button.setAttribute("aria-current", "page");
    } else {
      button.removeAttribute("aria-current");
    }
  });
}

document.addEventListener("click", (event) => {
  const button = event.target.closest("[data-tab]");
  if (!button || !["home", "itinerary", "ship"].includes(button.dataset.tab)) return;
  event.preventDefault();
  activeTab = button.dataset.tab;
  render();
  main.focus({ preventScroll: true });
  if (button.dataset.scroll) {
    document.getElementById(button.dataset.scroll)?.scrollIntoView({ behavior: "smooth", block: "center" });
  } else {
    window.scrollTo({ top: 0, behavior: "smooth" });
  }
});

document.addEventListener("change", (event) => {
  const checkbox = event.target.closest("[data-packing-index]");
  if (!checkbox) return;
  const item = packingItems[Number(checkbox.dataset.packingIndex)];
  if (checkbox.checked) checkedItems.add(item);
  else checkedItems.delete(item);
  const status = document.querySelector("#save-status");
  try {
    localStorage.setItem("firenze.packing.checkedItems", JSON.stringify([...checkedItems]));
    storageNotice = `${checkedItems.size} of ${packingItems.length} items checked. Saved in this browser.`;
  } catch {
    storageNotice = "Your changes are checked for this visit but couldn't be saved by this browser.";
  }
  if (status) status.textContent = storageNotice;
});

render();
