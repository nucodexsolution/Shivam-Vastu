/* ==========================================================================
   Shivam Vastu Admin Panel Logic
   - Live mode: Cloudflare Pages Functions (/api/admin/* + D1)
   - Local Preview mode: Browser localStorage enquiries when API is absent
   - Date-wise grouping strictly in IST (Asia/Kolkata)
   ========================================================================== */
(function () {
  "use strict";

  const STORAGE_ENQUIRIES_KEY = "shivam_vastu_enquiries";
  const STORAGE_SETTINGS_KEY = "shivam_vastu_bot_settings";
  const STATUS_OPTIONS = ["new", "contacted", "booked", "closed"];

  let mode = "live"; // "live" | "local"
  let allEnquiries = [];
  let activeRange = "all";

  const loginView = document.getElementById("login-view");
  const appView = document.getElementById("app-view");
  const loginForm = document.getElementById("login-form");
  const loginError = document.getElementById("login-error");
  const localModeBox = document.getElementById("local-mode-box");
  const openLocalBtn = document.getElementById("open-local-btn");
  const modePill = document.getElementById("mode-pill");
  const dateGroupsEl = document.getElementById("date-groups");
  const seedBtn = document.getElementById("btn-seed-demo");
  const drawer = document.getElementById("detail-drawer");
  const drawerBody = document.getElementById("drawer-body");
  const drawerName = document.getElementById("d-name");

  function esc(str) {
    return String(str == null ? "" : str)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  function istDateKey(iso) {
    try {
      const d = new Date(iso);
      return new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Kolkata", year: "numeric", month: "2-digit", day: "2-digit" }).format(d);
    } catch {
      return "Unknown";
    }
  }

  function istTimeLabel(iso) {
    try {
      return new Intl.DateTimeFormat("en-IN", { timeZone: "Asia/Kolkata", hour: "2-digit", minute: "2-digit", hour12: true }).format(new Date(iso));
    } catch {
      return "";
    }
  }

  function friendlyDateLabel(key) {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(key)) return key;
    const today = istDateKey(new Date().toISOString());
    const yest = istDateKey(new Date(Date.now() - 86400000).toISOString());
    const nice = new Intl.DateTimeFormat("en-IN", { timeZone: "Asia/Kolkata", day: "numeric", month: "short", year: "numeric" }).format(new Date(key + "T12:00:00+05:30"));
    if (key === today) return "Today · " + nice;
    if (key === yest) return "Yesterday · " + nice;
    return nice;
  }

  async function init() {
    try {
      const res = await fetch("/api/admin/me", { credentials: "same-origin" });
      if (res.ok) {
        mode = "live";
        enterApp();
        return;
      }
      if (res.status === 404 || res.status === 405 || res.status === 501) {
        localModeBox.classList.remove("is-hidden");
      }
    } catch {
      localModeBox.classList.remove("is-hidden");
    }
  }

  loginForm.addEventListener("submit", async function (e) {
    e.preventDefault();
    loginError.classList.add("is-hidden");
    const username = loginForm.elements["username"].value.trim();
    const password = loginForm.elements["password"].value;

    try {
      const res = await fetch("/api/admin/login", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        credentials: "same-origin",
        body: JSON.stringify({ username, password })
      });
      if (res.ok) {
        mode = "live";
        enterApp();
      } else {
        const data = await res.json().catch(() => ({}));
        if (res.status === 404 || res.status === 405) {
          localModeBox.classList.remove("is-hidden");
          loginError.textContent = "Server API is not deployed on this preview host. Use Local Preview below.";
        } else {
          loginError.textContent = data.error || "Invalid username or password.";
        }
        loginError.classList.remove("is-hidden");
      }
    } catch {
      localModeBox.classList.remove("is-hidden");
      loginError.textContent = "Unable to reach /api/admin/login. Open Local Preview below.";
      loginError.classList.remove("is-hidden");
    }
  });

  openLocalBtn.addEventListener("click", function () {
    mode = "local";
    enterApp();
  });

  document.getElementById("logout-btn").addEventListener("click", async function () {
    if (mode === "live") {
      try { await fetch("/api/admin/logout", { method: "POST", credentials: "same-origin" }); } catch {}
    }
    appView.classList.add("is-hidden");
    loginView.classList.remove("is-hidden");
  });

  function enterApp() {
    loginView.classList.add("is-hidden");
    appView.classList.remove("is-hidden");
    modePill.textContent = mode === "live" ? "Live D1" : "Local Preview";
    seedBtn.classList.toggle("is-hidden", mode !== "local");
    loadEnquiries();
    loadSettings();
  }

  // Tabs
  document.querySelectorAll("[data-tab]").forEach(function (btn) {
    btn.addEventListener("click", function () {
      const target = btn.getAttribute("data-tab");
      document.querySelectorAll("[data-tab]").forEach(function (b) { b.classList.toggle("is-active", b === btn); });
      document.getElementById("tab-enquiries").classList.toggle("is-hidden", target !== "enquiries");
      document.getElementById("tab-settings").classList.toggle("is-hidden", target !== "settings");
    });
  });

  async function loadEnquiries() {
    if (mode === "live") {
      try {
        const res = await fetch("/api/admin/enquiries", { credentials: "same-origin" });
        if (!res.ok) throw new Error();
        const data = await res.json();
        allEnquiries = data.enquiries || [];
      } catch {
        allEnquiries = [];
      }
    } else {
      try {
        const raw = JSON.parse(localStorage.getItem(STORAGE_ENQUIRIES_KEY) || "[]");
        allEnquiries = raw.map(function (r, idx) {
          return {
            id: r.id || "local-" + idx,
            createdAt: r.createdAt || r.submittedAt || new Date().toISOString(),
            source: r.source || "contact_form",
            name: r.name || "Unnamed",
            phone: r.phone || "",
            city: r.city || "",
            propertyType: r.propertyType || "",
            service: r.service || "",
            message: r.message || "",
            transcript: Array.isArray(r.transcript) ? r.transcript : [],
            sourcePage: r.sourcePage || "/",
            status: r.status || "new",
            adminNotes: r.adminNotes || ""
          };
        });
      } catch {
        allEnquiries = [];
      }
    }
    allEnquiries.sort(function (a, b) { return new Date(b.createdAt) - new Date(a.createdAt); });
    renderKPIs();
    renderFiltered();
  }

  function renderKPIs() {
    const todayKey = istDateKey(new Date().toISOString());
    const weekCut = new Date(Date.now() - 6 * 86400000);
    const weekKey = istDateKey(weekCut.toISOString());

    document.getElementById("kpi-today").textContent = allEnquiries.filter((e) => istDateKey(e.createdAt) === todayKey).length;
    document.getElementById("kpi-week").textContent = allEnquiries.filter((e) => istDateKey(e.createdAt) >= weekKey).length;
    document.getElementById("kpi-total").textContent = allEnquiries.length;
    document.getElementById("kpi-bot").textContent = allEnquiries.filter((e) => e.source === "ai_bot").length;
    document.getElementById("kpi-form").textContent = allEnquiries.filter((e) => e.source !== "ai_bot").length;
    document.getElementById("kpi-new").textContent = allEnquiries.filter((e) => e.status === "new").length;
  }

  function getFiltered() {
    const q = document.getElementById("f-search").value.trim().toLowerCase();
    const src = document.getElementById("f-source").value;
    const st = document.getElementById("f-status").value;
    const from = document.getElementById("f-from").value;
    const to = document.getElementById("f-to").value;

    return allEnquiries.filter(function (e) {
      const dk = istDateKey(e.createdAt);
      if (src && e.source !== src) return false;
      if (st && e.status !== st) return false;
      if (from && dk < from) return false;
      if (to && dk > to) return false;
      if (q) {
        const hay = (e.name + " " + e.phone + " " + e.city + " " + e.service + " " + e.message).toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });
  }

  function renderFiltered() {
    const list = getFiltered();
    if (list.length === 0) {
      dateGroupsEl.innerHTML = '<div class="adm-empty">No enquiries match your current filters.</div>';
      return;
    }

    const groups = new Map();
    list.forEach(function (item) {
      const key = istDateKey(item.createdAt);
      if (!groups.has(key)) groups.set(key, []);
      groups.get(key).push(item);
    });

    dateGroupsEl.innerHTML = "";
    groups.forEach(function (items, key) {
      const card = document.createElement("div");
      card.className = "adm-date-group";
      const head = document.createElement("div");
      head.className = "adm-date-head";
      head.innerHTML = "<span>" + esc(friendlyDateLabel(key)) + "</span><span class=\"adm-date-count\">" + items.length + (items.length === 1 ? " lead" : " leads") + "</span>";
      card.appendChild(head);

      const wrap = document.createElement("div");
      wrap.className = "adm-table-wrap";
      const rows = items.map(function (item) {
        const waDigits = String(item.phone).replace(/\D/g, "");
        const waFull = waDigits.length === 10 ? "91" + waDigits : waDigits;
        const waMsg = encodeURIComponent("Namaste " + item.name + ", thank you for contacting Shivam Vastu regarding " + item.service + ".");
        const badgeClass = item.source === "ai_bot" ? "adm-badge--bot" : "adm-badge--form";
        const badgeLabel = item.source === "ai_bot" ? "AI Bot" : "Form";
        const opts = STATUS_OPTIONS.map(function (s) {
          return '<option value="' + s + '"' + (item.status === s ? " selected" : "") + ">" + s.charAt(0).toUpperCase() + s.slice(1) + "</option>";
        }).join("");
        return '<tr>' +
          '<td><strong>' + esc(item.name) + '</strong><br><span style="color:#5B3A35;font-size:0.78rem;">' + esc(istTimeLabel(item.createdAt)) + '</span></td>' +
          '<td><a href="tel:' + esc(item.phone) + '" style="color:#7A1E24;font-weight:600;">' + esc(item.phone) + '</a><br><span style="color:#5B3A35;font-size:0.78rem;">' + esc(item.city || "—") + '</span></td>' +
          '<td>' + esc(item.service) + '</td>' +
          '<td><span class="adm-badge ' + badgeClass + '">' + badgeLabel + '</span></td>' +
          '<td><select class="adm-input" style="min-height:34px;font-size:0.8rem;" data-status-id="' + esc(item.id) + '" aria-label="Status for ' + esc(item.name) + '">' + opts + '</select></td>' +
          '<td><div class="adm-actions-cell">' +
            '<a class="adm-btn adm-btn--wa adm-btn--sm" href="https://wa.me/' + esc(waFull) + '?text=' + waMsg + '" target="_blank" rel="noopener noreferrer">WA</a>' +
            '<button type="button" class="adm-btn adm-btn--outline adm-btn--sm" data-open-id="' + esc(item.id) + '">Details</button>' +
          '</div></td>' +
        '</tr>';
      }).join("");

      wrap.innerHTML = '<table class="adm-table"><thead><tr><th>Name &amp; Time</th><th>Phone &amp; City</th><th>Service</th><th>Source</th><th>Status</th><th>Actions</th></tr></thead><tbody>' + rows + '</tbody></table>';
      card.appendChild(wrap);
      dateGroupsEl.appendChild(card);
    });

    dateGroupsEl.querySelectorAll("[data-status-id]").forEach(function (sel) {
      sel.addEventListener("change", function () {
        updateEnquiry(sel.getAttribute("data-status-id"), { status: sel.value });
      });
    });
    dateGroupsEl.querySelectorAll("[data-open-id]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        const rec = allEnquiries.find((e) => e.id === btn.getAttribute("data-open-id"));
        if (rec) openDrawer(rec);
      });
    });
  }

  async function updateEnquiry(id, patch) {
    const rec = allEnquiries.find((e) => e.id === id);
    if (!rec) return;
    if (patch.status) rec.status = patch.status;
    if (typeof patch.adminNotes === "string") rec.adminNotes = patch.adminNotes;

    if (mode === "live") {
      await fetch("/api/admin/enquiries", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        credentials: "same-origin",
        body: JSON.stringify({ id, ...patch })
      });
    } else {
      localStorage.setItem(STORAGE_ENQUIRIES_KEY, JSON.stringify(allEnquiries));
    }
    renderKPIs();
  }

  async function deleteEnquiry(id) {
    if (!confirm("Delete this enquiry permanently?")) return;
    if (mode === "live") {
      await fetch("/api/admin/enquiries?id=" + encodeURIComponent(id), { method: "DELETE", credentials: "same-origin" });
    }
    allEnquiries = allEnquiries.filter((e) => e.id !== id);
    if (mode === "local") localStorage.setItem(STORAGE_ENQUIRIES_KEY, JSON.stringify(allEnquiries));
    drawer.classList.add("is-hidden");
    renderKPIs();
    renderFiltered();
  }

  function openDrawer(rec) {
    drawerName.textContent = rec.name;
    const transcriptHtml = (rec.transcript && rec.transcript.length)
      ? '<div class="adm-transcript">' + rec.transcript.map(function (m) {
          return '<div class="adm-tr-msg adm-tr-msg--' + (m.role === "user" ? "user" : "assistant") + '"><strong>' + (m.role === "user" ? "Visitor" : "Bot") + ':</strong> ' + esc(m.content) + '</div>';
        }).join("") + '</div>'
      : '<p style="font-size:0.84rem;color:#5B3A35;margin:0;">No chat transcript (submitted via Contact Form).</p>';

    drawerBody.innerHTML =
      '<div><strong>Phone:</strong> <a href="tel:' + esc(rec.phone) + '">' + esc(rec.phone) + '</a></div>' +
      '<div><strong>City:</strong> ' + esc(rec.city || "—") + ' &middot; <strong>Property:</strong> ' + esc(rec.propertyType || "—") + '</div>' +
      '<div><strong>Service:</strong> ' + esc(rec.service) + '</div>' +
      '<div><strong>Received:</strong> ' + esc(friendlyDateLabel(istDateKey(rec.createdAt))) + ' at ' + esc(istTimeLabel(rec.createdAt)) + '</div>' +
      '<div><strong>Source Page:</strong> <code>' + esc(rec.sourcePage || "/") + '</code></div>' +
      '<div><strong>Message / Summary:</strong><p style="margin:6px 0 0;background:#FFF;padding:10px;border-radius:6px;border:1px solid #E7DAC4;">' + esc(rec.message || "—") + '</p></div>' +
      '<div><strong>AI Conversation Transcript:</strong>' + transcriptHtml + '</div>' +
      '<div class="adm-field"><label for="d-notes">Internal Studio Notes</label><textarea id="d-notes" rows="3" placeholder="Follow-up call notes, fee quote, site visit date…">' + esc(rec.adminNotes || "") + '</textarea></div>' +
      '<div style="display:flex;gap:10px;flex-wrap:wrap;">' +
        '<button type="button" class="adm-btn adm-btn--gold" id="d-save-notes">Save Notes</button>' +
        '<button type="button" class="adm-btn adm-btn--danger" id="d-delete">Delete</button>' +
      '</div>';

    document.getElementById("d-save-notes").addEventListener("click", async function () {
      const notes = document.getElementById("d-notes").value;
      await updateEnquiry(rec.id, { adminNotes: notes });
      this.textContent = "Saved ✓";
      setTimeout(() => { this.textContent = "Save Notes"; }, 1400);
    });
    document.getElementById("d-delete").addEventListener("click", function () { deleteEnquiry(rec.id); });
    drawer.classList.remove("is-hidden");
  }

  document.getElementById("drawer-close").addEventListener("click", function () { drawer.classList.add("is-hidden"); });
  drawer.addEventListener("click", function (e) { if (e.target === drawer) drawer.classList.add("is-hidden"); });

  // Filter bindings
  ["f-search", "f-source", "f-status", "f-from", "f-to"].forEach(function (id) {
    document.getElementById(id).addEventListener("input", renderFiltered);
  });

  document.querySelectorAll("[data-range]").forEach(function (btn) {
    btn.addEventListener("click", function () {
      activeRange = btn.getAttribute("data-range");
      document.querySelectorAll("[data-range]").forEach((b) => b.classList.toggle("is-active", b === btn));
      const today = istDateKey(new Date().toISOString());
      if (activeRange === "all") {
        document.getElementById("f-from").value = "";
        document.getElementById("f-to").value = "";
      } else if (activeRange === "today") {
        document.getElementById("f-from").value = today;
        document.getElementById("f-to").value = today;
      } else if (activeRange === "7d") {
        document.getElementById("f-from").value = istDateKey(new Date(Date.now() - 6 * 86400000).toISOString());
        document.getElementById("f-to").value = today;
      } else if (activeRange === "30d") {
        document.getElementById("f-from").value = istDateKey(new Date(Date.now() - 29 * 86400000).toISOString());
        document.getElementById("f-to").value = today;
      }
      renderFiltered();
    });
  });

  // CSV Export
  document.getElementById("btn-export-csv").addEventListener("click", function () {
    const list = getFiltered();
    const header = ["Date (IST)", "Time (IST)", "Source", "Name", "Phone", "City", "Property Type", "Service", "Status", "Message", "Admin Notes"];
    const lines = [header.join(",")].concat(list.map(function (r) {
      return [istDateKey(r.createdAt), istTimeLabel(r.createdAt), r.source, r.name, r.phone, r.city, r.propertyType, r.service, r.status, r.message, r.adminNotes]
        .map((v) => '"' + String(v == null ? "" : v).replace(/"/g, '""') + '"').join(",");
    }));
    const blob = new Blob(["\uFEFF" + lines.join("\n")], { type: "text/csv;charset=utf-8;" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = "shivam-vastu-enquiries-" + istDateKey(new Date().toISOString()) + ".csv";
    a.click();
    URL.revokeObjectURL(url);
  });

  // Seed sample leads (local preview only)
  seedBtn.addEventListener("click", function () {
    const now = Date.now();
    const sample = [
      { id: "sample-1", createdAt: new Date(now - 3600000).toISOString(), source: "ai_bot", name: "Siddharth Deshpande", phone: "+919822001122", city: "Nashik", propertyType: "Plot / Vacant Land", service: "Vastu + Architecture (Combined)", message: "40x60 east-facing plot near Gangapur Road.", transcript: [{ role: "assistant", content: "Namaste! Welcome to Shivam Vastu." }, { role: "user", content: "Hi, I am Siddharth Deshpande, 9822001122, looking for Vastu + Architecture in Nashik." }], sourcePage: "/", status: "new", adminNotes: "" },
      { id: "sample-2", createdAt: new Date(now - 86400000).toISOString(), source: "contact_form", name: "Meera Sawant", phone: "+919819002233", city: "Mumbai", propertyType: "Apartment / Flat", service: "Existing Property Remedies (No Demolition)", message: "3BHK flat in Powai needing calm non-demolition review.", transcript: [], sourcePage: "/contact/", status: "contacted", adminNotes: "Shared floor plan checklist on WhatsApp." },
      { id: "sample-3", createdAt: new Date(now - 3 * 86400000).toISOString(), source: "ai_bot", name: "Prashant Patwardhan", phone: "+919765003344", city: "Pune", propertyType: "Office / Showroom / Retail", service: "Commercial Vastu", message: "Boutique clinic in Kothrud.", transcript: [{ role: "user", content: "Prashant Patwardhan, 9765003344, commercial vastu Pune." }], sourcePage: "/vastu-shastra/commercial-vastu/", status: "booked", adminNotes: "Online video walkthrough scheduled." }
    ];
    localStorage.setItem(STORAGE_ENQUIRIES_KEY, JSON.stringify(sample));
    loadEnquiries();
  });

  // Settings Tab
  async function loadSettings() {
    const sNvidia = document.getElementById("status-nvidia");
    const sDb = document.getElementById("status-db");

    if (mode === "live") {
      try {
        const res = await fetch("/api/admin/settings", { credentials: "same-origin" });
        const data = await res.json();
        sNvidia.textContent = data.nvidiaKeyConfigured ? "Connected" : "Missing Env Var";
        sNvidia.className = "adm-badge " + (data.nvidiaKeyConfigured ? "adm-badge--ok" : "adm-badge--warn");
        sDb.textContent = data.databaseConfigured ? "Connected" : "Missing Binding";
        sDb.className = "adm-badge " + (data.databaseConfigured ? "adm-badge--ok" : "adm-badge--warn");
        if (data.settings) {
          document.getElementById("s-auto-open").checked = Boolean(data.settings.autoOpen);
          document.getElementById("s-delay").value = data.settings.delaySeconds ?? 4;
          document.getElementById("s-model").value = data.settings.nvidiaModel || "qwen/qwen4-35b-a3b";
          document.getElementById("s-welcome").value = data.settings.welcomeMessage || "";
        }
      } catch {}
    } else {
      sNvidia.textContent = "Server Only (Deploy to Connect)";
      sNvidia.className = "adm-badge adm-badge--warn";
      sDb.textContent = "Local Browser Storage";
      sDb.className = "adm-badge adm-badge--warn";
      const localS = JSON.parse(localStorage.getItem(STORAGE_SETTINGS_KEY) || "null") || {};
      document.getElementById("s-auto-open").checked = localS.autoOpen !== false;
      document.getElementById("s-delay").value = localS.delaySeconds ?? 4;
      document.getElementById("s-model").value = localS.nvidiaModel || "qwen/qwen4-35b-a3b";
      document.getElementById("s-welcome").value = localS.welcomeMessage || "Namaste! Welcome to Shivam Vastu (शिवम् वास्तु). May I know your name and which service you are looking for?";
    }
  }

  document.getElementById("settings-form").addEventListener("submit", async function (e) {
    e.preventDefault();
    const payload = {
      autoOpen: document.getElementById("s-auto-open").checked,
      delaySeconds: Number(document.getElementById("s-delay").value) || 4,
      nvidiaModel: document.getElementById("s-model").value.trim() || "qwen/qwen4-35b-a3b",
      welcomeMessage: document.getElementById("s-welcome").value.trim()
    };
    const status = document.getElementById("settings-status");
    if (mode === "live") {
      const res = await fetch("/api/admin/settings", {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        credentials: "same-origin",
        body: JSON.stringify(payload)
      });
      status.textContent = res.ok ? "Settings saved to D1 database." : "Could not save settings.";
    } else {
      localStorage.setItem(STORAGE_SETTINGS_KEY, JSON.stringify(payload));
      status.textContent = "Saved locally for this browser preview.";
    }
  });

  init();
})();
