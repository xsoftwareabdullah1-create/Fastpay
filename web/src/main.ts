import { activity as localActivity, demoBalance as localBalance, demoUser as localUser, type Activity } from "./demo-data";
import { getModeLabel } from "./demo-runtime.js";
import "./style.css";

type Page = "Home" | "Activity" | "Rewards" | "Profile";
const root = document.querySelector<HTMLDivElement>("#app");
if (!root) throw new Error("FastPay root element was not found.");
const appRoot: HTMLDivElement = root;

let page: Page = "Home";
let notice = "";
let amount = "250";
let showDemoScan = false;
let activityRows: Activity[] = localActivity;
let demoBalance = localBalance;
let demoUser = localUser;
let apiStatus = "Connecting to demo API…";
let lastSimulationId = "";
const apiBaseValue = import.meta.env.VITE_API_BASE_URL || "http://localhost:8080";
const apiBase = apiBaseValue.endsWith("/") ? apiBaseValue.slice(0, -1) : apiBaseValue;

async function loadDemoData(): Promise<void> {
  try {
    const [profileResponse, activityResponse] = await Promise.all([
      fetch(`${apiBase}/api/v1/demo/profile`),
      fetch(`${apiBase}/api/v1/demo/activity`)
    ]);
    if (!profileResponse.ok || !activityResponse.ok) throw new Error("Demo API request failed");
    const profile = await profileResponse.json() as { mode: string; name: string; handle: string; financialAccountsConnected: boolean };
    const records = await activityResponse.json() as { mode: string; items: Array<{ id: string; title: string; amount: number; direction: "in" | "out"; status: "Completed" | "Pending" }> };
    if (profile.mode !== "demo" || records.mode !== "demo" || profile.financialAccountsConnected) throw new Error("Unexpected API mode");
    demoUser = { name: profile.name, initials: profile.name.slice(0,1).toUpperCase(), handle: profile.handle };
    activityRows = records.items.map(item => ({ ...item, detail: "Java demo API", date: "Demo record" }));
    apiStatus = "Java demo API connected";
  } catch {
    activityRows = localActivity;
    demoBalance = localBalance;
    demoUser = localUser;
    apiStatus = "Local demo data · API offline";
  }
  render();
}


const money = (value: number) => new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR", maximumFractionDigits: 2 }).format(value);
const icon = (name: string) => {
  const paths: Record<string, string> = {
    home: '<path d="m3 10 9-7 9 7v10a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z"/>',
    activity: '<path d="M3 12h4l3-8 4 16 3-8h4"/>',
    gift: '<rect x="3" y="8" width="18" height="13" rx="2"/><path d="M12 8v13M3 12h18M12 8H7a2.5 2.5 0 1 1 2.5-2.5C9.5 7 12 8 12 8Zm0 0h5a2.5 2.5 0 1 0-2.5-2.5C14.5 7 12 8 12 8Z"/>',
    user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
    arrow: '<path d="M7 17 17 7M7 7h10v10"/>',
    plus: '<path d="M12 5v14M5 12h14"/>',
    scan: '<path d="M4 8V5a1 1 0 0 1 1-1h3m8 0h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3m-8 0H5a1 1 0 0 1-1-1v-3M8 12h8"/>'
  };
  return `<svg viewBox="0 0 24 24" aria-hidden="true">${paths[name] ?? ""}</svg>`;
};

function row(item: Activity): string {
  const sign = item.direction === "in" ? "+" : "−";
  return `<article class="activity-row"><div class="activity-mark">${item.direction === "in" ? "IN" : "OUT"}</div><div class="activity-copy"><strong>${item.title}</strong><span>${item.detail} · ${item.date}</span></div><div class="activity-amount"><strong class="${item.direction}">${sign}${money(item.amount)}</strong><span>${item.status}</span></div></article>`;
}

function render(): void {
  const nav = (name: Page, glyph: string) => `<button class="nav-item ${page === name ? "active" : ""}" data-page="${name}">${icon(glyph)}<span>${name}</span></button>`;
  let content = "";
  if (page === "Home") content = `
    <section class="welcome"><div><p class="eyebrow">FASTPAY DEMO ACCOUNT</p><h1>Good afternoon, ${demoUser.name}</h1><p class="muted">Your demo money space, all in one place.</p></div><div class="avatar">${demoUser.initials}</div></section>
    <section class="balance-card"><div class="balance-top"><span>Demo balance</span><span class="demo-tag">SAMPLE DATA</span></div><div class="balance">${money(demoBalance)}</div><p>Not real money · No bank account connected</p><div class="balance-actions"><button class="primary-button" data-action="send">${icon("arrow")} Send demo</button><button class="light-button" data-action="scan">${icon("scan")} Scan preview</button></div></section>
    <section class="section"><div class="section-heading"><h2>Quick actions</h2></div><div class="quick-grid"><button class="quick-action" data-action="send"><span class="quick-icon">${icon("arrow")}</span><strong>Send</strong><small>Simulate a transfer</small></button><button class="quick-action" data-action="scan"><span class="quick-icon">${icon("scan")}</span><strong>Scan</strong><small>QR demo preview</small></button><button class="quick-action" data-page="Activity"><span class="quick-icon">${icon("activity")}</span><strong>Activity</strong><small>View sample records</small></button><button class="quick-action" data-page="Rewards"><span class="quick-icon">${icon("gift")}</span><strong>Rewards</strong><small>Demo rewards</small></button></div></section>
    <section class="section"><div class="section-heading"><h2>Recent activity</h2><button class="text-button" data-page="Activity">See all</button></div><div class="activity-list">${activityRows.slice(0,3).map(row).join("")}</div></section>`;
  if (page === "Activity") content = `<section class="page-heading"><p class="eyebrow">YOUR RECORDS</p><h1>Activity</h1><p class="muted">All entries below are fictional demo transactions.</p></section><section class="panel"><div class="activity-list">${activityRows.map(row).join("")}</div></section>`;
  if (page === "Rewards") content = `<section class="page-heading"><p class="eyebrow">FASTPAY PERKS</p><h1>Rewards</h1><p class="muted">A preview of the rewards experience.</p></section><section class="reward-card"><p class="eyebrow">DEMO POINTS</p><h2>420 <small>points</small></h2><p>Sample points balance for interface preview.</p></section><section class="panel reward-line"><div><strong>Welcome reward</strong><p class="muted">Demo milestone</p></div><strong>+200 pts</strong></section><section class="panel reward-line"><div><strong>First scan preview</strong><p class="muted">Try the QR demonstration</p></div><strong>+50 pts</strong></section>`;
  if (page === "Profile") content = `<section class="page-heading"><p class="eyebrow">ACCOUNT</p><h1>Profile</h1><p class="muted">Demo profile and app preferences.</p></section><section class="panel profile-panel"><div class="avatar large">${demoUser.initials}</div><div><h2>${demoUser.name}</h2><p class="muted">${demoUser.handle}</p><span class="demo-tag">DEMO PROFILE</span></div></section><section class="panel settings-list"><div><strong>Security centre</strong><span>PIN and biometrics are not enabled in this prototype.</span></div><div><strong>Connected accounts</strong><span>No bank or payment accounts connected.</span></div><div><strong>Privacy</strong><span>Sample data only. No financial credentials requested.</span></div></section>`;
  appRoot.innerHTML = `
    <div class="app-shell"><aside class="sidebar"><a class="brand" href="#" data-page="Home"><span class="brand-mark">F</span><span>fastpay</span></a><p class="nav-label">MENU</p><nav>${nav("Home","home")}${nav("Activity","activity")}${nav("Rewards","gift")}${nav("Profile","user")}</nav><div class="sidebar-foot"><span class="status-dot"></span> ${apiStatus}</div></aside>
    <main class="main-area"><header class="topbar"><span>Personal</span><span class="topbar-right">${getModeLabel()} <span class="avatar small">D</span></span></header><div class="content">${content}</div><footer>FastPay prototype <span>·</span> No real payments are processed</footer></main></div>
    <div class="toast ${notice ? "visible" : ""}" role="status">${notice}</div>
    <dialog id="send-dialog"><form method="dialog" id="send-form"><div class="dialog-head"><div><p class="eyebrow">SAFE PREVIEW</p><h2>Send demo amount</h2></div><button class="close-button" value="cancel" aria-label="Close">×</button></div><p class="muted">This only creates a temporary on-screen simulation. No money will move.</p><label for="amount">Amount (₹)</label><input id="amount" inputmode="decimal" value="${amount}" min="1" max="5000" /><label for="recipient">Demo recipient</label><select id="recipient"><option>Sample Contact</option><option>Demo Store</option><option>Test Account</option></select><button class="primary-button full" value="confirm">Simulate demo transfer</button></form></dialog>
    <dialog id="review-dialog"><div class="dialog-head"><div><p class="eyebrow">PAYMENT REVIEW</p><h2>Review demo payment</h2></div><button class="close-button" data-close="review" aria-label="Close">×</button></div><div class="review-summary"><span>Recipient</span><strong id="review-recipient">Sample Contact</strong><span>Demo amount</span><strong id="review-amount">₹250.00</strong><span>Payment type</span><strong>Simulation only</strong></div><p class="muted">This is a preview. It cannot debit an account or send money.</p><button class="primary-button full" data-action="confirm-demo">Confirm simulation</button></dialog>
    <dialog id="receipt-dialog"><div class="dialog-head"><div><p class="eyebrow">DEMO RECEIPT</p><h2>Simulation recorded</h2></div><button class="close-button" data-close="receipt" aria-label="Close">×</button></div><div class="receipt-mark">DEMO</div><p id="receipt-copy" class="receipt-copy">No money was sent.</p><div class="receipt-id" id="receipt-id"></div><button class="primary-button full" data-close="receipt">Done</button></dialog>
    <dialog id="scan-dialog"><div class="dialog-head"><div><p class="eyebrow">CAMERA NOT CONNECTED</p><h2>Scan preview</h2></div><button class="close-button" data-close="scan" aria-label="Close">×</button></div><div class="scan-frame"><div class="scan-corners"></div><span>QR PREVIEW</span></div><p class="muted">This preview does not access your camera or read payment QR codes.</p><button class="primary-button full" data-action="simulate-scan">Show sample QR result</button><p id="scan-result" class="scan-result">${showDemoScan ? "FASTPAY-DEMO-QR-ONLY · Not payable" : ""}</p></dialog>
  `;
  appRoot.querySelectorAll<HTMLElement>("[data-page]").forEach(el => el.addEventListener("click", () => { page = el.dataset.page as Page; notice = ""; render(); }));
  appRoot.querySelectorAll<HTMLElement>("[data-action]").forEach(el => el.addEventListener("click", () => {
    const action = el.dataset.action;
    if (action === "send") (document.querySelector("#send-dialog") as HTMLDialogElement).showModal();
    if (action === "scan") (document.querySelector("#scan-dialog") as HTMLDialogElement).showModal();
    if (action === "simulate-scan") { showDemoScan = true; const result = document.querySelector("#scan-result"); if (result) result.textContent = "FASTPAY-DEMO-QR-ONLY · Not payable"; }
  }));
  appRoot.querySelectorAll<HTMLElement>("[data-close]").forEach(el => el.addEventListener("click", () => (document.querySelector("#scan-dialog") as HTMLDialogElement).close()));
  const sendForm = document.querySelector<HTMLFormElement>("#send-form");
  sendForm?.addEventListener("submit", event => {
    if ((event as SubmitEvent).submitter && ((event as SubmitEvent).submitter as HTMLButtonElement).value === "confirm") {
      event.preventDefault();
      const value = Number((document.querySelector("#amount") as HTMLInputElement).value);
      const recipient = (document.querySelector("#recipient") as HTMLSelectElement).value;
      if (!Number.isFinite(value) || value <= 0 || value > 5000) {
        notice = "Enter a demo amount between ₹1 and ₹5,000.";
        render();
        return;
      }
      amount = String(value);
      (document.querySelector("#review-amount") as HTMLElement).textContent = money(value);
      (document.querySelector("#review-recipient") as HTMLElement).textContent = recipient;
      (document.querySelector("#send-dialog") as HTMLDialogElement).close();
      (document.querySelector("#review-dialog") as HTMLDialogElement).showModal();
    }
  });
  appRoot.querySelectorAll<HTMLElement>("[data-close]").forEach(el => el.addEventListener("click", () => {
    const target = el.dataset.close;
    (document.querySelector(target === "review" ? "#review-dialog" : target === "receipt" ? "#receipt-dialog" : "#scan-dialog") as HTMLDialogElement).close();
  }));
  appRoot.querySelector('[data-action="confirm-demo"]')?.addEventListener("click", async event => {
    const button = event.currentTarget as HTMLButtonElement;
    const value = Number(amount);
    const recipient = (document.querySelector("#review-recipient") as HTMLElement).textContent || "Demo recipient";
    button.disabled = true;
    button.textContent = "Recording simulation…";
    let source = "Local demo only";
    try {
      const response = await fetch(`${apiBase}/api/v1/demo/transfer`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ amount: value, recipient })
      });
      const result = await response.json() as { mode: string; processed: boolean; message: string };
      if (!response.ok || result.mode !== "simulation" || result.processed !== false) throw new Error("Invalid demo response");
      source = "Java demo API";
    } catch {
      source = "Local fallback";
    }
    lastSimulationId = `FP-DEMO-${Date.now().toString().slice(-8)}`;
    activityRows.unshift({
      id: lastSimulationId,
      title: `Demo payment · ${recipient}`,
      detail: `${source} · No money moved`,
      amount: value,
      direction: "out",
      date: "Just now",
      status: "Pending"
    });
    (document.querySelector("#review-dialog") as HTMLDialogElement).close();
    notice = `${money(value)} demo simulation recorded. No money was sent.`;
    render();
    (document.querySelector("#receipt-copy") as HTMLElement).textContent = `${money(value)} for ${recipient}. This is only a local/API simulation; no account was charged and no payment was made.`;
    (document.querySelector("#receipt-id") as HTMLElement).textContent = `Reference: ${lastSimulationId}`;
    (document.querySelector("#receipt-dialog") as HTMLDialogElement).showModal();
  });
}
render();
void loadDemoData();
