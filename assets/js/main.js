/* ==========================================================================
   Shivam Vastu — Client Interactions
   Mobile drawer, accessible dropdowns, portfolio/blog filters,
   WhatsApp link builder, enquiry form validation, and subtle reveal motion.
   ========================================================================== */
(function () {
  "use strict";

  document.documentElement.classList.add("js-ready");

  const config = window.SHIVAM_VASTU_CONFIG || {};

  // 1. Mobile Navigation Drawer
  const menuToggle = document.querySelector("[data-menu-open]");
  const drawer = document.querySelector("[data-mobile-drawer]");
  const menuClose = document.querySelector("[data-menu-close]");

  function openDrawer() {
    if (!drawer) return;
    drawer.classList.add("is-open");
    drawer.setAttribute("aria-hidden", "false");
    if (menuToggle) menuToggle.setAttribute("aria-expanded", "true");
    document.body.style.overflow = "hidden";
    if (menuClose) menuClose.focus();
  }

  function closeDrawer() {
    if (!drawer) return;
    drawer.classList.remove("is-open");
    drawer.setAttribute("aria-hidden", "true");
    if (menuToggle) {
      menuToggle.setAttribute("aria-expanded", "false");
      menuToggle.focus();
    }
    document.body.style.overflow = "";
  }

  if (menuToggle && drawer) {
    menuToggle.addEventListener("click", openDrawer);
    if (menuClose) menuClose.addEventListener("click", closeDrawer);
    drawer.addEventListener("click", function (e) {
      if (e.target === drawer) closeDrawer();
    });
    document.addEventListener("keydown", function (e) {
      if (e.key === "Escape" && drawer.classList.contains("is-open")) {
        closeDrawer();
      }
    });
  }

  // 2. Desktop Dropdown Keyboard Support
  const menuItems = document.querySelectorAll(".nav-item--has-menu");
  menuItems.forEach(function (item) {
    const trigger = item.querySelector(".nav-link");
    if (!trigger) return;
    trigger.addEventListener("click", function (e) {
      // Allow navigation on second click or mouse; toggle nicely for touch laptops
      if (window.matchMedia("(hover: none)").matches && !item.classList.contains("nav-item--open")) {
        e.preventDefault();
        menuItems.forEach(function (other) {
          if (other !== item) other.classList.remove("nav-item--open");
        });
        item.classList.add("nav-item--open");
      }
    });
    item.addEventListener("keydown", function (e) {
      if (e.key === "Escape") {
        item.classList.remove("nav-item--open");
        trigger.focus();
      }
    });
  });

  document.addEventListener("click", function (e) {
    if (!e.target.closest(".nav-item--has-menu")) {
      menuItems.forEach(function (item) {
        item.classList.remove("nav-item--open");
      });
    }
  });

  // 3. Filterable Grids (Projects & Blog)
  document.querySelectorAll("[data-filter-group]").forEach(function (group) {
    const groupId = group.getAttribute("data-filter-group");
    const targetGrid = document.querySelector('[data-filter-target="' + groupId + '"]');
    if (!targetGrid) return;
    const buttons = group.querySelectorAll("[data-filter]");
    const cards = targetGrid.querySelectorAll("[data-category]");
    const countEl = document.querySelector('[data-filter-count="' + groupId + '"]');

    buttons.forEach(function (btn) {
      btn.addEventListener("click", function () {
        const value = btn.getAttribute("data-filter");
        buttons.forEach(function (b) {
          b.setAttribute("aria-pressed", b === btn ? "true" : "false");
        });
        let visible = 0;
        cards.forEach(function (card) {
          const cats = (card.getAttribute("data-category") || "").split(/\s+/);
          const match = value === "all" || cats.includes(value);
          card.classList.toggle("is-hidden", !match);
          if (match) visible++;
        });
        if (countEl) {
          countEl.textContent = "Showing " + visible + (visible === 1 ? " item" : " items");
        }
      });
    });
  });

  // 4. Contextual WhatsApp Link Enhancement
  if (config.whatsappNumber) {
    document.querySelectorAll("[data-wa-message]").forEach(function (link) {
      const msg = link.getAttribute("data-wa-message") || config.whatsappDefaultMessage || "";
      link.setAttribute(
        "href",
        "https://wa.me/" + encodeURIComponent(config.whatsappNumber) + "?text=" + encodeURIComponent(msg)
      );
    });
  }

  // 5. Enquiry Form Validation & Submission (Configurable Endpoint)
  const enquiryForm = document.querySelector("[data-enquiry-form]");
  if (enquiryForm) {
    const statusBox = enquiryForm.querySelector("[data-form-status]");
    const submitBtn = enquiryForm.querySelector('button[type="submit"]');

    function setFieldError(input, message) {
      const errEl = enquiryForm.querySelector('[data-error-for="' + input.name + '"]');
      if (message) {
        input.setAttribute("aria-invalid", "true");
        if (errEl) errEl.textContent = message;
      } else {
        input.removeAttribute("aria-invalid");
        if (errEl) errEl.textContent = "";
      }
    }

    function showStatus(type, htmlMessage) {
      if (!statusBox) return;
      statusBox.className = "form-status form-status--" + type;
      statusBox.innerHTML = htmlMessage;
      statusBox.classList.remove("is-hidden");
      statusBox.setAttribute("role", "status");
      statusBox.focus();
    }

    function validateForm() {
      let valid = true;
      let firstInvalid = null;

      const name = enquiryForm.elements["name"];
      const phone = enquiryForm.elements["phone"];
      const city = enquiryForm.elements["city"];
      const propertyType = enquiryForm.elements["propertyType"];
      const service = enquiryForm.elements["service"];
      const message = enquiryForm.elements["message"];

      const checks = [
        [name, name.value.trim().length >= 2, "Please enter your full name."],
        [phone, /^[+]?[0-9\s\-()]{8,16}$/.test(phone.value.trim()), "Please enter a valid phone or WhatsApp number."],
        [city, city.value.trim().length >= 2, "Please enter your city or location."],
        [propertyType, propertyType.value.trim().length > 0, "Please select a property type."],
        [service, service.value.trim().length > 0, "Please select the service you need."],
        [message, message.value.trim().length >= 10, "Please share a short note about your requirement (at least 10 characters)."]
      ];

      checks.forEach(function (pair) {
        const [field, ok, msg] = pair;
        setFieldError(field, ok ? "" : msg);
        if (!ok) {
          valid = false;
          if (!firstInvalid) firstInvalid = field;
        }
      });

      if (firstInvalid) firstInvalid.focus();
      return valid;
    }

    // Clear inline error as user edits
    enquiryForm.querySelectorAll("input, select, textarea").forEach(function (el) {
      el.addEventListener("input", function () {
        if (el.getAttribute("aria-invalid") === "true") {
          setFieldError(el, "");
        }
      });
    });

    enquiryForm.addEventListener("submit", async function (e) {
      e.preventDefault();
      if (!validateForm()) return;

      const data = {
        id: "frm-" + Date.now() + "-" + Math.random().toString(36).slice(2, 7),
        source: "contact_form",
        name: enquiryForm.elements["name"].value.trim(),
        phone: enquiryForm.elements["phone"].value.trim(),
        city: enquiryForm.elements["city"].value.trim(),
        propertyType: enquiryForm.elements["propertyType"].value.trim(),
        service: enquiryForm.elements["service"].value.trim(),
        message: enquiryForm.elements["message"].value.trim(),
        sourcePage: window.location.pathname,
        createdAt: new Date().toISOString(),
        submittedAt: new Date().toISOString(),
        status: "new",
        adminNotes: ""
      };

      const endpoint = (config.formEndpoint || "").trim();
      const isPlaceholder = !endpoint || endpoint.includes("REPLACE_WITH_YOUR_FORM_ID");

      if (submitBtn) {
        submitBtn.disabled = true;
        submitBtn.textContent = "Sending enquiry…";
      }

      const waSummary =
        "Namaste Shivam Vastu, my name is " + data.name +
        ". I am enquiring from " + data.city +
        " regarding " + data.service +
        " (" + data.propertyType + "). " + data.message;
      const waHref =
        "https://wa.me/" + encodeURIComponent(config.whatsappNumber || "919326593788") +
        "?text=" + encodeURIComponent(waSummary);

      try {
        // 1. Always mirror locally for instant Admin Panel Local Preview
        const key = "shivam_vastu_enquiries";
        const saved = JSON.parse(localStorage.getItem(key) || "[]");
        saved.unshift(data);
        localStorage.setItem(key, JSON.stringify(saved));

        // 2. Try first-party Cloudflare D1 backend (/api/enquiries)
        let delivered = false;
        try {
          const apiResp = await fetch("/api/enquiries", {
            method: "POST",
            headers: { "Content-Type": "application/json", Accept: "application/json" },
            body: JSON.stringify(data)
          });
          if (apiResp.ok) delivered = true;
        } catch (_) {}

        // 3. Optionally also forward to external Formspree/custom endpoint if configured
        if (!delivered && !isPlaceholder) {
          const resp = await fetch(endpoint, {
            method: "POST",
            headers: { "Content-Type": "application/json", Accept: "application/json" },
            body: JSON.stringify(data)
          });
          if (!resp.ok) throw new Error("Request failed with status " + resp.status);
          delivered = true;
        }

        enquiryForm.reset();
        if (delivered) {
          showStatus(
            "success",
            "<strong>Thank you, " + escapeHtml(data.name) + ".</strong> We have received your enquiry for " + escapeHtml(data.service) +
            " and saved it in our studio inbox. You can also <a href=\"" + waHref + "\" target=\"_blank\" rel=\"noopener noreferrer\" style=\"text-decoration:underline;font-weight:700;\">message us on WhatsApp</a>."
          );
        } else {
          showStatus(
            "success",
            "<strong>Thank you, " + escapeHtml(data.name) + ".</strong> Your enquiry is recorded locally (viewable in <code>/admin/</code>). " +
            "For immediate assistance, <a href=\"" + waHref + "\" target=\"_blank\" rel=\"noopener noreferrer\" style=\"text-decoration:underline;font-weight:700;\">send this directly on WhatsApp</a>."
          );
        }
      } catch (err) {
        showStatus(
          "error",
          "We could not submit your enquiry right now. Please try again or <a href=\"" + waHref + "\" target=\"_blank\" rel=\"noopener noreferrer\" style=\"text-decoration:underline;font-weight:700;\">reach us directly on WhatsApp</a>."
        );
      } finally {
        if (submitBtn) {
          submitBtn.disabled = false;
          submitBtn.textContent = "Submit Enquiry";
        }
      }
    });
  }

  function escapeHtml(str) {
    return String(str)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  // 7. Hero 3-Slide Auto-Switch (Every 5 Seconds) + 3 Interactive Cards
  const heroRoot = document.querySelector("[data-hero-slider]");
  if (heroRoot) {
    const slides = heroRoot.querySelectorAll("[data-hero-slide]");
    const cards = heroRoot.querySelectorAll("[data-hero-card]");
    const cardsWrap = heroRoot.querySelector(".hero__cards");
    const copyBox = heroRoot.querySelector("[data-hero-copy]");
    const titleEl = heroRoot.querySelector("[data-hero-title]");
    const leadEl = heroRoot.querySelector("[data-hero-lead]");
    const sealEl = heroRoot.querySelector("[data-hero-seal]");

    const SLIDE_DATA = [
      {
        seal: "Trusted Vastu Shastra Consultant & B.Arch Studio",
        titleMain: "Vastu Consultant",
        titleMuted: "for Harmonious Living.",
        lead: "Led by Vastutadnya Vishwesh Muley and Architect Vagishwari Muley (B.Arch), Shivam Vastu brings four decades of Vedic heritage into calm, non-demolition Vastu consultancy."
      },
      {
        seal: "Integrated Vastu + Architecture Studio",
        titleMain: "Designed Together",
        titleMuted: "from Day One.",
        lead: "One studio uniting Vastu directional alignment, natural daylight, and B.Arch engineering — eliminating costly redesigns and awkward floor plans."
      },
      {
        seal: "Four Decades of Vedic Heritage",
        titleMain: "Calm Interiors",
        titleMuted: "Crafted with Integrity.",
        lead: "Timeless residential and commercial spaces across Nashik, Mumbai, Pune, and online worldwide — grounded in clarity without superstition."
      }
    ];

    let activeIdx = 0;
    let timer = null;

    function goToSlide(idx) {
      activeIdx = (idx + slides.length) % slides.length;
      slides.forEach(function (img, i) { img.classList.toggle("is-active", i === activeIdx); });
      cards.forEach(function (btn, i) {
        const isCurrent = i === activeIdx;
        btn.classList.toggle("is-active", isCurrent);
        btn.setAttribute("aria-pressed", isCurrent ? "true" : "false");
        // Restart 5s bar cleanly
        const bar = btn.querySelector(".hero-card__bar");
        if (bar) {
          bar.style.animation = "none";
          void bar.offsetWidth;
          bar.style.animation = "";
        }
      });

      const d = SLIDE_DATA[activeIdx];
      if (d && copyBox) {
        copyBox.classList.add("is-switching");
        setTimeout(function () {
          if (sealEl) sealEl.textContent = d.seal;
          if (titleEl) {
            titleEl.innerHTML = d.titleMain + '<span class="hero__line-muted">' + d.titleMuted + "</span>";
          }
          if (leadEl) leadEl.textContent = d.lead;
          copyBox.classList.remove("is-switching");
        }, 180);
      }
    }

    function startTimer() {
      if (reducedMotion) return;
      clearInterval(timer);
      timer = setInterval(function () { goToSlide(activeIdx + 1); }, 5000);
    }

    cards.forEach(function (btn, i) {
      btn.addEventListener("click", function () {
        goToSlide(i);
        startTimer();
      });
    });

    if (cardsWrap) {
      cardsWrap.addEventListener("mouseenter", function () {
        cardsWrap.classList.add("is-paused");
        clearInterval(timer);
      });
      cardsWrap.addEventListener("mouseleave", function () {
        cardsWrap.classList.remove("is-paused");
        startTimer();
      });
    }

    startTimer();
  }

  // 6. Modern Architectural Motion System
  // - Gold scroll progress bar & elevated sticky header
  // - Auto-staggered scroll reveals for sections, cards, FAQs & gold rules
  // - Cinematic image curtain reveal + zoom-settle on all content photos
  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  // 6a. Scroll progress hairline & header state
  const header = document.querySelector(".site-header");
  let progressBar = document.querySelector(".sv-scroll-progress");
  if (!progressBar && !reducedMotion) {
    progressBar = document.createElement("div");
    progressBar.className = "sv-scroll-progress";
    progressBar.setAttribute("aria-hidden", "true");
    document.body.prepend(progressBar);
  }

  function updateScrollChrome() {
    const scrollTop = window.scrollY || document.documentElement.scrollTop || 0;
    if (header) header.classList.toggle("is-scrolled", scrollTop > 24);
    if (progressBar) {
      const docHeight = document.documentElement.scrollHeight - window.innerHeight;
      const ratio = docHeight > 0 ? Math.min(1, Math.max(0, scrollTop / docHeight)) : 0;
      progressBar.style.transform = "scaleX(" + ratio.toFixed(4) + ")";
    }
  }
  window.addEventListener("scroll", updateScrollChrome, { passive: true });
  updateScrollChrome();

  // 6b. Auto-tag sections, cards, panels, images, and gold rules for smooth choreography
  document.querySelectorAll(
    ".section-header, .section-head-row, .floating-trust__card, .cat-tile, .card, .dark-showcase, .legacy-panel, .step-card, .city-pill, .faq-item, .notice-banner, .contact-panel, .form-card, .profile-card"
  ).forEach(function (el) {
    if (!el.classList.contains("reveal")) el.classList.add("reveal");
  });

  document.querySelectorAll(".card__media, .cat-tile, .mini-card__img, .arch-frame__inner").forEach(function (el) {
    if (el.closest(".hero")) return;
    el.classList.add("sv-img-reveal");
  });

  // Apply gentle sibling stagger across grid & list items
  document.querySelectorAll(".grid, .tile-grid, .city-grid, .faq-list, .floating-trust__card").forEach(function (group) {
    const children = group.children;
    for (let i = 0; i < children.length; i++) {
      const child = children[i];
      const delay = Math.min(i, 5) * 90;
      child.style.setProperty("--reveal-delay", delay + "ms");
      const media = child.querySelector && child.querySelector(".sv-img-reveal");
      if (media) media.style.setProperty("--reveal-delay", (delay + 70) + "ms");
    }
  });

  const animatedEls = document.querySelectorAll(".reveal, .reveal-left, .reveal-right, .sv-img-reveal, .gold-rule, .ornament-divider");

  if ("IntersectionObserver" in window && !reducedMotion) {
    const observer = new IntersectionObserver(
      function (entries, obs) {
        entries.forEach(function (entry) {
          if (entry.isIntersecting) {
            entry.target.classList.add("is-visible");
            obs.unobserve(entry.target);
          }
        });
      },
      { threshold: 0.08, rootMargin: "0px 0px -28px 0px" }
    );
    animatedEls.forEach(function (el) {
      const rect = el.getBoundingClientRect();
      if (rect.top < window.innerHeight * 0.96) {
        el.classList.add("is-visible");
      } else {
        observer.observe(el);
      }
    });

    // Safety fallback so fast programmatic jumps never leave content hidden
    window.addEventListener("load", function () {
      setTimeout(function () {
        animatedEls.forEach(function (el) {
          const rect = el.getBoundingClientRect();
          if (rect.top < window.innerHeight + 120) el.classList.add("is-visible");
        });
      }, 650);
    });
  } else {
    animatedEls.forEach(function (el) {
      el.classList.add("is-visible");
    });
  }
})();
