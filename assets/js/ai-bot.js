/* ==========================================================================
   Shivam Vastu — AI Greeting & Lead-Capture Assistant
   - Greets visitors calmly after a short delay (dismissible per session)
   - Collects Name, Phone/WhatsApp Number, Service Needed (+ optional City)
   - Uses server-side NVIDIA proxy (/api/chat) when deployed
   - Smoothly falls back to guided capture + /api/enquiries or localStorage
     so leads are never lost even before the NVIDIA key is connected
   ========================================================================== */
(function () {
  "use strict";

  const root = document.getElementById("sv-ai-bot");
  if (!root) return;

  const cfg = window.SHIVAM_VASTU_CONFIG || {};
  const waNum = cfg.whatsappNumber || "919326593788";
  const STORAGE_ENQUIRIES_KEY = "shivam_vastu_enquiries";
  const STORAGE_BOT_SETTINGS_KEY = "shivam_vastu_bot_settings";
  const SESSION_DISMISSED_KEY = "sv_bot_dismissed";
  const SESSION_OPENED_KEY = "sv_bot_greeted";
  const SESSION_LEAD_ID_KEY = "sv_bot_lead_id";

  const SERVICES = [
    "Vastu + Architecture (Combined)",
    "Residential Vastu",
    "Commercial Vastu",
    "Industrial / Factory Vastu",
    "Plot & Site Analysis",
    "Existing Property Remedies (No Demolition)",
    "Online Vastu Consultation",
    "Vastu-Compliant House Design",
    "Floor Plan Review",
    "Interior Design",
    "Renovation & Elevation"
  ];

  // State
  const lead = {
    id: sessionStorage.getItem(SESSION_LEAD_ID_KEY) || ("bot-" + Date.now() + "-" + Math.random().toString(36).slice(2, 7)),
    name: "",
    phone: "",
    service: "",
    city: "",
    message: ""
  };
  sessionStorage.setItem(SESSION_LEAD_ID_KEY, lead.id);

  let messages = [];
  let savedToServer = false;
  let apiMode = "auto"; // "auto" | "nvidia" | "guided"
  let isSending = false;
  let settings = {
    autoOpen: true,
    delayMs: 3500,
    welcomeMessage: "Namaste! Welcome to Shivam Vastu (शिवम् वास्तु). I can guide you on Vastu Shastra, B.Arch Architecture, or both combined. May I know your name and which service you're looking for?"
  };

  try {
    const localSettings = JSON.parse(localStorage.getItem(STORAGE_BOT_SETTINGS_KEY) || "null");
    if (localSettings && typeof localSettings === "object") {
      if (typeof localSettings.autoOpen === "boolean") settings.autoOpen = localSettings.autoOpen;
      if (typeof localSettings.delaySeconds === "number") settings.delayMs = Math.max(0, localSettings.delaySeconds) * 1000;
      if (localSettings.welcomeMessage) settings.welcomeMessage = localSettings.welcomeMessage;
    }
  } catch (_) {}

  // Render Widget Shell
  root.innerHTML =
    '<button type="button" class="sv-bot__launcher" data-bot-open aria-label="Open Shivam Vastu Assistant">' +
      '<img class="sv-bot__launcher-avatar" src="/assets/images/shivam-vastu-mark.png" alt="Shivam Vastu Assistant" width="38" height="38">' +
      '<span>Ask Shivam Vastu</span>' +
      '<span class="sv-bot__dot" aria-hidden="true"></span>' +
    '</button>' +
    '<section class="sv-bot__panel" role="dialog" aria-label="Shivam Vastu Enquiry Assistant" aria-modal="false">' +
      '<div class="sv-bot__header">' +
        '<div class="sv-bot__brand">' +
          '<img src="/assets/images/shivam-vastu-mark.png" alt="Shivam Vastu" width="38" height="38">' +
          '<div>' +
            '<div class="sv-bot__title">शिवम् वास्तु Assistant</div>' +
            '<div class="sv-bot__subtitle">Vishwesh &amp; Vagishwari Muley Studio</div>' +
          '</div>' +
        '</div>' +
        '<button type="button" class="sv-bot__close" data-bot-close aria-label="Minimize assistant">' +
          '<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>' +
        '</button>' +
      '</div>' +
      '<div class="sv-bot__messages" data-bot-messages aria-live="polite"></div>' +
      '<div class="sv-chips" data-bot-chips></div>' +
      '<div class="sv-bot__progress" data-bot-progress></div>' +
      '<form class="sv-bot__form" data-bot-form>' +
        '<input class="sv-bot__input" type="text" data-bot-input placeholder="Type your reply or phone number…" aria-label="Message to Shivam Vastu assistant" autocomplete="off">' +
        '<button class="sv-bot__send" type="submit" data-bot-send aria-label="Send message">' +
          '<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="22" y1="2" x2="11" y2="13"/><polygon points="22 2 15 22 11 13 2 9 22 2"/></svg>' +
        '</button>' +
      '</form>' +
      '<div class="sv-bot__privacy">Details are used solely by Shivam Vastu to follow up on your enquiry.</div>' +
    '</section>';

  const openBtn = root.querySelector("[data-bot-open]");
  const closeBtn = root.querySelector("[data-bot-close]");
  const msgList = root.querySelector("[data-bot-messages]");
  const chipsEl = root.querySelector("[data-bot-chips]");
  const progressEl = root.querySelector("[data-bot-progress]");
  const form = root.querySelector("[data-bot-form]");
  const input = root.querySelector("[data-bot-input]");
  const sendBtn = root.querySelector("[data-bot-send]");

  function addMessage(role, text, extraClass) {
    const div = document.createElement("div");
    div.className = "sv-msg sv-msg--" + role + (extraClass ? " " + extraClass : "");
    div.textContent = text;
    msgList.appendChild(div);
    msgList.scrollTop = msgList.scrollHeight;
    if (role === "bot" || role === "user") {
      messages.push({ role: role === "bot" ? "assistant" : "user", content: text });
    }
    return div;
  }

  function addSuccessCard(text) {
    const div = document.createElement("div");
    div.className = "sv-msg sv-msg--success";
    const waText =
      "Namaste Shivam Vastu, my name is " + (lead.name || "") +
      ". Phone: " + (lead.phone || "") +
      ". Service: " + (lead.service || "Consultation") +
      (lead.city ? ". City: " + lead.city : "") + ".";
    const waUrl = "https://wa.me/" + encodeURIComponent(waNum) + "?text=" + encodeURIComponent(waText);
    const p = document.createElement("div");
    p.textContent = text;
    div.appendChild(p);
    const link = document.createElement("a");
    link.href = waUrl;
    link.target = "_blank";
    link.rel = "noopener noreferrer";
    link.textContent = "Continue on WhatsApp →";
    link.style.cssText = "display:inline-block;margin-top:6px;font-weight:700;text-decoration:underline;color:#124830;";
    div.appendChild(link);
    msgList.appendChild(div);
    msgList.scrollTop = msgList.scrollHeight;
  }

  function renderProgress() {
    progressEl.innerHTML =
      '<span class="sv-bot__badge ' + (lead.name ? "is-done" : "") + '">' + (lead.name ? "✓ " : "○ ") + "Name</span>" +
      '<span class="sv-bot__badge ' + (lead.phone ? "is-done" : "") + '">' + (lead.phone ? "✓ " : "○ ") + "Phone</span>" +
      '<span class="sv-bot__badge ' + (lead.service ? "is-done" : "") + '">' + (lead.service ? "✓ " : "○ ") + "Service</span>";
  }

  function renderServiceChips() {
    chipsEl.innerHTML = "";
    if (lead.service) return;
    const starter = [
      "Vastu + Architecture (Combined)",
      "Residential Vastu",
      "Online Vastu Consultation",
      "Floor Plan Review"
    ];
    starter.forEach(function (svc) {
      const btn = document.createElement("button");
      btn.type = "button";
      btn.className = "sv-chip";
      btn.textContent = svc.replace(" (Combined)", "");
      btn.addEventListener("click", function () {
        handleUserText(svc);
      });
      chipsEl.appendChild(btn);
    });
  }

  function extractLocalLeadFields(text) {
    const clean = text.trim();

    // Phone extraction (8–15 digits allowing +91, spaces, hyphens)
    const phoneMatch = clean.match(/(?:\+?91[\s-]?)?([6-9][0-9\s-]{8,13})/);
    if (phoneMatch) {
      const digits = phoneMatch[0].replace(/[^0-9+]/g, "");
      if (digits.replace(/\D/g, "").length >= 10) {
        lead.phone = digits;
      }
    }

    // Service matching
    const low = clean.toLowerCase();
    for (let i = 0; i < SERVICES.length; i++) {
      const s = SERVICES[i];
      if (low.includes(s.toLowerCase()) ||
          (low.includes("both") && s.includes("Combined")) ||
          (low.includes("combined") && s.includes("Combined")) ||
          (low.includes("remed") && s.includes("Remedies")) ||
          (low.includes("factory") && s.includes("Factory")) ||
          (low.includes("industrial") && s.includes("Factory")) ||
          (low.includes("online") && s.includes("Online")) ||
          (low.includes("review") && s.includes("Floor Plan")) ||
          (low.includes("interior") && s.includes("Interior")) ||
          (low.includes("elevation") && s.includes("Renovation")) ||
          (low.includes("plot") && s.includes("Plot"))) {
        lead.service = s;
        break;
      }
    }
    if (!lead.service) {
      if (low.includes("vastu") && low.includes("arch")) lead.service = "Vastu + Architecture (Combined)";
      else if (low.includes("house design")) lead.service = "Vastu-Compliant House Design";
      else if (low.includes("commercial")) lead.service = "Commercial Vastu";
      else if (low.includes("vastu")) lead.service = "Residential Vastu";
      else if (low.includes("arch")) lead.service = "Residential Architecture";
    }

    // City hints
    const cities = ["Nashik", "Mumbai", "Pune", "Thane", "Navi Mumbai", "Ahmedabad", "Delhi", "Gurugram", "Noida", "Bengaluru", "Nagpur", "Indore"];
    for (let i = 0; i < cities.length; i++) {
      if (low.includes(cities[i].toLowerCase())) {
        lead.city = cities[i];
        break;
      }
    }

    // Name extraction if explicit or short plain name when asking for name
    const nameMatch = clean.match(/(?:my name is|i am|this is|name[:\s]+)\s*([A-Za-z][A-Za-z\s.]{1,36})/i);
    if (nameMatch) {
      lead.name = nameMatch[1].replace(/\b(from|and|looking|need|phone|number)\b.*$/i, "").trim();
    } else if (!lead.name && !phoneMatch && !lead.service && /^[A-Za-z][A-Za-z\s.]{1,30}$/.test(clean) && clean.split(/\s+/).length <= 3) {
      const skipWords = ["hi", "hello", "namaste", "hey", "ok", "yes", "no", "thanks", "thank you"];
      if (skipWords.indexOf(low) === -1) {
        lead.name = clean;
      }
    }

    if (clean.length > 12) {
      lead.message = (lead.message ? lead.message + " | " : "") + clean;
    }
  }

  function mergeServerLead(serverLead) {
    if (!serverLead || typeof serverLead !== "object") return;
    if (serverLead.name && !lead.name) lead.name = String(serverLead.name).trim();
    if (serverLead.phone && !lead.phone) lead.phone = String(serverLead.phone).trim();
    if (serverLead.service && !lead.service) lead.service = String(serverLead.service).trim();
    if (serverLead.city && !lead.city) lead.city = String(serverLead.city).trim();
  }

  function isLeadComplete() {
    return Boolean(lead.name && lead.phone && lead.service);
  }

  function saveLeadLocally() {
    try {
      const list = JSON.parse(localStorage.getItem(STORAGE_ENQUIRIES_KEY) || "[]");
      const idx = list.findIndex(function (item) { return item.id === lead.id; });
      const record = {
        id: lead.id,
        createdAt: idx >= 0 && list[idx].createdAt ? list[idx].createdAt : new Date().toISOString(),
        source: "ai_bot",
        name: lead.name,
        phone: lead.phone,
        city: lead.city || "Not specified",
        propertyType: "From AI Assistant",
        service: lead.service,
        message: lead.message || "Lead captured via Shivam Vastu AI greeting assistant.",
        transcript: messages.slice(),
        sourcePage: window.location.pathname,
        status: idx >= 0 ? list[idx].status : "new",
        adminNotes: idx >= 0 ? (list[idx].adminNotes || "") : ""
      };
      if (idx >= 0) list[idx] = record;
      else list.unshift(record);
      localStorage.setItem(STORAGE_ENQUIRIES_KEY, JSON.stringify(list));
    } catch (_) {}
  }

  async function persistLeadToServer() {
    saveLeadLocally();
    if (apiMode === "nvidia") return; // /api/chat already persists to D1 when live
    try {
      const res = await fetch("/api/enquiries", {
        method: "POST",
        headers: { "Content-Type": "application/json", Accept: "application/json" },
        body: JSON.stringify({
          id: lead.id,
          source: "ai_bot",
          name: lead.name,
          phone: lead.phone,
          city: lead.city || "Not specified",
          propertyType: "From AI Assistant",
          service: lead.service,
          message: lead.message || "Captured via AI greeting bot",
          transcript: messages,
          sourcePage: window.location.pathname
        })
      });
      if (res.ok) savedToServer = true;
    } catch (_) {
      // Running locally without Cloudflare Functions — localStorage record already saved
    }
  }

  function nextGuidedReply() {
    if (!lead.service) {
      return "Thank you" + (lead.name ? ", " + lead.name : "") + ". Which service are you looking for? You can tap a button below or type it (e.g., Residential Vastu, Architecture, or Vastu + Architecture).";
    }
    if (!lead.name) {
      return "Great choice — " + lead.service + ". May I have your full name so Vishwesh or Vagishwari Muley can address you properly?";
    }
    if (!lead.phone) {
      return "Thank you, " + lead.name + ". Please share your phone or WhatsApp number so our Nashik studio can reach out.";
    }
    if (!lead.city) {
      return "We have noted your details for " + lead.service + ". Which city is your property in (e.g., Nashik, Mumbai, Pune, or Online)?";
    }
    return "Thank you, " + lead.name + "! Your enquiry for " + lead.service + " (" + lead.city + ") is saved. You can also connect immediately on WhatsApp below.";
  }

  async function handleUserText(raw) {
    const text = raw.trim();
    if (!text || isSending) return;
    isSending = true;
    input.value = "";
    sendBtn.disabled = true;

    const hadCompleteBefore = isLeadComplete();
    addMessage("user", text);
    extractLocalLeadFields(text);
    renderProgress();
    renderServiceChips();

    const typing = document.createElement("div");
    typing.className = "sv-msg sv-msg--bot sv-typing";
    typing.setAttribute("aria-label", "Assistant is typing");
    typing.innerHTML = "<span></span><span></span><span></span>";
    msgList.appendChild(typing);
    msgList.scrollTop = msgList.scrollHeight;

    let replyText = "";
    if (apiMode !== "guided") {
      try {
        const res = await fetch("/api/chat", {
          method: "POST",
          headers: { "Content-Type": "application/json", Accept: "application/json" },
          body: JSON.stringify({
            leadId: lead.id,
            pageUrl: window.location.pathname,
            knownLead: lead,
            messages: messages.slice(-10)
          })
        });
        if (res.ok) {
          const data = await res.json();
          if (data && data.reply) {
            apiMode = "nvidia";
            replyText = data.reply;
            mergeServerLead(data.lead);
            if (data.leadSaved) savedToServer = true;
          }
        } else {
          apiMode = "guided";
        }
      } catch (_) {
        apiMode = "guided";
      }
    }

    typing.remove();
    if (!replyText) replyText = nextGuidedReply();

    addMessage("bot", replyText);
    renderProgress();
    renderServiceChips();

    if (isLeadComplete()) {
      await persistLeadToServer();
      if (!hadCompleteBefore) {
        addSuccessCard(
          savedToServer
            ? "Enquiry saved to our studio Admin Panel! Our team will contact you shortly."
            : "Enquiry saved locally (visible in Admin Panel). Connect the Cloudflare backend to sync live across devices."
        );
      }
    }

    isSending = false;
    sendBtn.disabled = false;
    input.focus();
  }

  function openBot(focusInput) {
    root.classList.add("is-open");
    if (messages.length === 0) {
      addMessage("bot", settings.welcomeMessage);
      renderProgress();
      renderServiceChips();
    }
    sessionStorage.setItem(SESSION_OPENED_KEY, "1");
    if (focusInput !== false) input.focus();
  }

  function closeBot() {
    root.classList.remove("is-open");
    sessionStorage.setItem(SESSION_DISMISSED_KEY, "1");
    openBtn.focus();
  }

  openBtn.addEventListener("click", function () { openBot(true); });
  closeBtn.addEventListener("click", closeBot);
  form.addEventListener("submit", function (e) {
    e.preventDefault();
    handleUserText(input.value);
  });
  root.addEventListener("keydown", function (e) {
    if (e.key === "Escape" && root.classList.contains("is-open")) closeBot();
  });

  // Auto-greet once per session on landing (non-intrusive delay)
  if (settings.autoOpen && !sessionStorage.getItem(SESSION_DISMISSED_KEY) && !sessionStorage.getItem(SESSION_OPENED_KEY)) {
    setTimeout(function () {
      if (!root.classList.contains("is-open") && !sessionStorage.getItem(SESSION_DISMISSED_KEY)) {
        openBot(false);
      }
    }, settings.delayMs);
  }
})();
