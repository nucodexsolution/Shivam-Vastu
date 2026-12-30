/* ==========================================================================
   Shivam Vastu — Google Translate Controller (EN / Marathi / Hindi / Tamil)
   Syncs custom maroon-and-gold dropdowns with Google Translate cookie + widget
   while keeping English as the clean default language.
   ========================================================================== */
(function () {
  "use strict";

  const ALLOWED = ["en", "mr", "hi", "ta"];

  function getCurrentLang() {
    const match = document.cookie.match(/(?:^|;\s*)googtrans=\/en\/([a-z]{2})/);
    if (match && ALLOWED.indexOf(match[1]) !== -1) return match[1];
    return "en";
  }

  function setTranslateCookie(lang) {
    const host = location.hostname;
    const parts = host.split(".");
    const rootDomain = parts.length >= 2 ? "." + parts.slice(-2).join(".") : "";
    if (lang === "en") {
      document.cookie = "googtrans=; path=/; expires=Thu, 01 Jan 1970 00:00:00 GMT";
      if (rootDomain && host !== "localhost") {
        document.cookie = "googtrans=; path=/; domain=" + rootDomain + "; expires=Thu, 01 Jan 1970 00:00:00 GMT";
      }
    } else {
      document.cookie = "googtrans=/en/" + lang + "; path=/";
      if (rootDomain && host !== "localhost") {
        document.cookie = "googtrans=/en/" + lang + "; path=/; domain=" + rootDomain;
      }
    }
  }

  function applyLanguage(lang) {
    if (ALLOWED.indexOf(lang) === -1) return;
    setTranslateCookie(lang);
    const gtSelect = document.querySelector(".goog-te-combo");
    if (gtSelect) {
      gtSelect.value = lang === "en" ? "" : lang;
      gtSelect.dispatchEvent(new Event("change"));
      if (lang === "en") {
        // Reload cleanly when returning to original English text
        setTimeout(function () { location.reload(); }, 120);
      }
    } else {
      location.reload();
    }
  }

  // Expose Google Translate init callback
  window.googleTranslateElementInit = function () {
    if (!window.google || !window.google.translate) return;
    new window.google.translate.TranslateElement(
      {
        pageLanguage: "en",
        includedLanguages: "en,mr,hi,ta",
        autoDisplay: false
      },
      "google_translate_element"
    );
  };

  function bindSelectors() {
    const current = getCurrentLang();
    document.querySelectorAll("[data-lang-select]").forEach(function (sel) {
      sel.value = current;
      sel.addEventListener("change", function () {
        const next = sel.value;
        document.querySelectorAll("[data-lang-select]").forEach(function (other) { other.value = next; });
        applyLanguage(next);
      });
    });
  }

  function injectGoogleScript() {
    const el = document.createElement("div");
    el.id = "google_translate_element";
    document.body.appendChild(el);
    const s = document.createElement("script");
    s.src = "https://translate.google.com/translate_a/element.js?cb=googleTranslateElementInit";
    s.async = true;
    document.head.appendChild(s);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", function () { bindSelectors(); injectGoogleScript(); });
  } else {
    bindSelectors();
    injectGoogleScript();
  }
})();
