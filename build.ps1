<#
  Shivam Vastu — Modern Luxury Static Site Generator (English + Google Translate)
  Renders 29 clean-URL pages with quiet-luxury component craft aligned to the
  logo's Deep Heritage Maroon, Metallic Gold & Warm Alabaster palette.

  Usage:
    powershell -ExecutionPolicy Bypass -File .\build.ps1
#>

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Utf8Bom = New-Object System.Text.UTF8Encoding($true)
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Read-JsonUtf8($relPath) {
  $full = Join-Path $Root $relPath
  $text = [System.IO.File]::ReadAllText($full, [System.Text.Encoding]::UTF8)
  return ($text | ConvertFrom-Json)
}

function Write-TextUtf8($relPath, $content) {
  $full = Join-Path $Root $relPath
  $dir = Split-Path -Parent $full
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  [System.IO.File]::WriteAllText($full, $content, $Utf8NoBom)
}

function Escape-Html($str) {
  if ($null -eq $str) { return "" }
  return [System.Net.WebUtility]::HtmlEncode([string]$str)
}
function Escape-Attr($str) { return (Escape-Html $str).Replace("'", "&#39;") }

$cfg = Read-JsonUtf8 "config\site-config.json"
$cities = @(Read-JsonUtf8 "config\cities.json")
$content = Read-JsonUtf8 "config\content.json"

$SiteUrl = $cfg.seo.siteUrl.TrimEnd('/')
$SitemapUrls = New-Object System.Collections.Generic.List[string]
$Today = (Get-Date).ToString("yyyy-MM-dd")

# Generate runtime JS config
$runtimeObj = [ordered]@{
  brandName              = $cfg.brand.name
  whatsappNumber         = $cfg.contact.whatsappNumber
  whatsappDefaultMessage = $cfg.contact.whatsappDefaultMessage
  phoneDisplay           = $cfg.contact.phoneDisplay
  phoneHref              = $cfg.contact.phoneHref
  email                  = $cfg.contact.email
  formEndpoint           = $cfg.form.endpoint
}
Write-TextUtf8 "assets\js\site-config.js" ("/* Auto-generated from config/site-config.json */`nwindow.SHIVAM_VASTU_CONFIG = " + ($runtimeObj | ConvertTo-Json -Depth 4) + ";`n")

# Crisp Inline SVGs (explicit width/height on every icon!)
$IconPhone = '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.8 19.8 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.12 4.18 2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72c.12.9.33 1.78.63 2.62a2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.46-1.2a2 2 0 0 1 2.11-.45c.84.3 1.72.51 2.62.63A2 2 0 0 1 22 16.92z"/></svg>'
$IconWhatsApp = '<svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12.04 2C6.58 2 2.13 6.45 2.13 11.91c0 1.75.46 3.45 1.32 4.95L2.05 22l5.25-1.38a9.87 9.87 0 0 0 4.74 1.21h.01c5.46 0 9.91-4.45 9.91-9.91 0-2.65-1.03-5.14-2.9-7.01A9.816 9.816 0 0 0 12.04 2zm5.79 14.07c-.24.67-1.41 1.29-1.94 1.36-.5.08-1.13.11-1.82-.11-.42-.13-.96-.31-1.65-.61-2.91-1.26-4.8-4.2-4.95-4.39-.14-.2-1.18-1.57-1.18-3 0-1.42.74-2.12 1.01-2.41.26-.29.58-.36.77-.36h.56c.18 0 .42-.07.66.5.24.58.82 2 .89 2.15.07.14.12.31.02.5-.1.2-.14.31-.29.48-.14.17-.3.38-.43.51-.14.14-.29.3-.12.59.17.29.74 1.22 1.59 1.98 1.09.97 2.02 1.27 2.31 1.42.29.14.46.12.63-.07.17-.2.72-.84.91-1.13.19-.29.38-.24.65-.14.26.1 1.68.79 1.97.94.29.14.48.22.55.34.07.12.07.69-.17 1.36z"/></svg>'
$IconMail = '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="2" y="4" width="20" height="16" rx="2"/><polyline points="22,6 12,13 2,6"/></svg>'
$IconPin = '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/></svg>'
$IconGlobe = '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><line x1="2" y1="12" x2="22" y2="12"/><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"/></svg>'
$IconCompass = '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><polygon points="16.24 7.76 14.12 14.12 7.76 16.24 9.88 9.88 16.24 7.76"/></svg>'
$IconLayers = '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polygon points="12 2 2 7 12 12 22 7 12 2"/><polyline points="2 17 12 22 22 17"/><polyline points="2 12 12 17 22 12"/></svg>'
$IconShield = '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><polyline points="9 12 11 14 15 10"/></svg>'
$IconSpark = '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 2l2.4 7.2L22 12l-7.6 2.8L12 22l-2.4-7.2L2 12l7.6-2.8z"/></svg>'
$IconChevron = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="6 9 12 15 18 9"/></svg>'
$IconMenu = '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><line x1="4" y1="7" x2="20" y2="7"/><line x1="4" y1="12" x2="20" y2="12"/><line x1="4" y1="17" x2="20" y2="17"/></svg>'
$IconClose = '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>'
$IconCheck = '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="20 6 9 17 4 12"/></svg>'
$IconArrow = '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><line x1="5" y1="12" x2="19" y2="12"/><polyline points="12 5 19 12 12 19"/></svg>'
$IconArrowUpRight = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><line x1="7" y1="17" x2="17" y2="7"/><polyline points="7 7 17 7 17 17"/></svg>'
$IconLotus = '<svg width="26" height="26" viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="1.25" aria-hidden="true"><path d="M20 4 C24 12 24 20 20 28 C16 20 16 12 20 4 Z"/><path d="M20 28 C13 24 8 18 7 11 C13 13 18 19 20 28 Z"/><path d="M20 28 C27 24 32 18 33 11 C27 13 22 19 20 28 Z"/><circle cx="20" cy="33" r="1.8"/></svg>'

$OrnamentDivider = "<div class=`"ornament-divider`" aria-hidden=`"true`">$IconLotus</div>"

function Build-WaHref($msg) {
  return "https://wa.me/$($cfg.contact.whatsappNumber)?text=$([System.Uri]::EscapeDataString($msg))"
}

function Build-LocalBusinessSchema($extraAreas) {
  $areas = @($cities | ForEach-Object { @{ "@type" = "City"; "name" = $_.name } })
  if ($extraAreas) { $areas = @($extraAreas) + $areas }
  $obj = [ordered]@{
    "@context"     = "https://schema.org"
    "@type"        = @("LocalBusiness", "ProfessionalService")
    "name"         = $cfg.brand.name
    "description"  = $cfg.seo.defaultDescription
    "url"          = "$SiteUrl/"
    "logo"         = "$SiteUrl/assets/images/shivam-vastu-logo.jpg"
    "image"        = "$SiteUrl/assets/images/hero-courtyard.jpg"
    "slogan"       = $cfg.brand.tagline
    "telephone"    = $cfg.contact.phoneHref
    "email"        = $cfg.contact.email
    "priceRange"   = $cfg.seo.priceRange
    "address"      = [ordered]@{
      "@type"           = "PostalAddress"
      "streetAddress"   = $cfg.contact.addressLine
      "addressLocality" = $cfg.contact.city
      "addressRegion"   = $cfg.contact.state
      "addressCountry"  = "IN"
    }
    "areaServed"   = $areas
    "openingHours" = "Mo-Sa 10:00-19:00"
  }
  return ($obj | ConvertTo-Json -Depth 6 -Compress)
}

function Build-BreadcrumbLd($crumbs) {
  $list = @(); $i = 1
  foreach ($c in $crumbs) {
    $u = if ($c.url) { "$SiteUrl$($c.url)" } else { "$SiteUrl/" }
    $list += [ordered]@{ "@type" = "ListItem"; "position" = $i; "name" = $c.label; "item" = $u }
    $i++
  }
  return ([ordered]@{ "@context" = "https://schema.org"; "@type" = "BreadcrumbList"; "itemListElement" = $list } | ConvertTo-Json -Depth 5 -Compress)
}

function Build-FaqLd($faqs) {
  if (-not $faqs -or $faqs.Count -eq 0) { return $null }
  $entities = @($faqs | ForEach-Object {
    [ordered]@{ "@type" = "Question"; "name" = $_.q; "acceptedAnswer" = [ordered]@{ "@type" = "Answer"; "text" = $_.a } }
  })
  return ([ordered]@{ "@context" = "https://schema.org"; "@type" = "FAQPage"; "mainEntity" = $entities } | ConvertTo-Json -Depth 6 -Compress)
}

function Build-Header($activePath) {
  $isHome = ($activePath -eq "/")
  $headerClass = if ($isHome) { "site-header site-header--overlay" } else { "site-header" }

  $vastuDd = ($content.vastuServices | ForEach-Object {
    "<li><a href=`"/vastu-shastra/$($_.slug)/`">$(Escape-Html $_.title)</a></li>"
  }) -join "`n            "
  $archDd = ($content.architectureServices | ForEach-Object {
    "<li><a href=`"/architecture/$($_.slug)/`">$(Escape-Html $_.title)</a></li>"
  }) -join "`n            "
  $vastuMobile = ($content.vastuServices | ForEach-Object {
    "<li><a href=`"/vastu-shastra/$($_.slug)/`">$(Escape-Html $_.title)</a></li>"
  }) -join "`n            "
  $archMobile = ($content.architectureServices | ForEach-Object {
    "<li><a href=`"/architecture/$($_.slug)/`">$(Escape-Html $_.title)</a></li>"
  }) -join "`n            "

  function Aria-Current($p) {
    if ($activePath -eq $p) { return ' aria-current="page"' }
    if ($p -ne '/' -and $activePath.StartsWith($p)) { return ' aria-current="page"' }
    return ''
  }

  return @"
  <a class="skip-link" href="#main-content">Skip to main content</a>
  <div class="announce-bar">
    <div class="announce-bar__inner">
      <span class="announce-bar__text"><strong>40+ Years of Vedic Heritage</strong> &middot; Nashik, Mumbai, Pune &amp; Online Worldwide</span>
      <select class="sv-lang-select" data-lang-select aria-label="Translate website language">
        <option value="en">English</option>
        <option value="mr">Marathi</option>
        <option value="hi">Hindi</option>
        <option value="ta">Tamil</option>
      </select>
    </div>
  </div>

  <header class="$headerClass">
    <div class="site-header__inner">
      <a class="brand-lockup" href="/" aria-label="Shivam Vastu Home">
        <img class="brand-lockup__mark" src="/assets/images/shivam-vastu-mark.png" alt="Shivam Vastu arch emblem" width="42" height="42">
        <span class="brand-lockup__text">
          <span class="brand-lockup__name">Shivam Vastu</span>
          <span class="brand-lockup__tag">Crafted with Integrity</span>
        </span>
      </a>

      <nav class="desktop-nav" aria-label="Main navigation">
        <div class="nav-item"><a class="nav-link" href="/"$(Aria-Current '/')>Home</a></div>
        <div class="nav-item nav-item--has-menu">
          <a class="nav-link" href="/vastu-shastra/"$(Aria-Current '/vastu-shastra/')>Services $IconChevron</a>
          <div class="dropdown dropdown--wide" aria-label="Vastu and Architecture services">
            <div>
              <div class="dropdown__group-title">Vastu Shastra Consultancy</div>
              <ul style="list-style:none;padding:0;margin:0;">
                <li><a href="/vastu-shastra/">All Vastu Services</a></li>
                $vastuDd
              </ul>
            </div>
            <div>
              <div class="dropdown__group-title">Architecture &amp; Design</div>
              <ul style="list-style:none;padding:0;margin:0;">
                <li><a href="/architecture/">All Architecture Services</a></li>
                $archDd
              </ul>
            </div>
            <div class="dropdown__featured">
              <a href="/vastu-architecture/">Flagship: Integrated Vastu + Architecture &rarr;</a>
            </div>
          </div>
        </div>
        <div class="nav-item"><a class="nav-link" href="/projects/"$(Aria-Current '/projects/')>Projects</a></div>
        <div class="nav-item"><a class="nav-link" href="/blog/"$(Aria-Current '/blog/')>Blog</a></div>
        <div class="nav-item"><a class="nav-link" href="/about/"$(Aria-Current '/about/')>About</a></div>
        <div class="nav-item"><a class="nav-link" href="/contact/"$(Aria-Current '/contact/')>Contact</a></div>
      </nav>

      <div class="header-actions">
        <a class="btn btn--outline-gold btn--sm" href="/contact/"><span>Book Consultation</span>$IconArrowUpRight</a>
      </div>

      <button class="menu-toggle" type="button" data-menu-open aria-expanded="false" aria-controls="mobile-drawer" aria-label="Open menu">
        $IconMenu
      </button>
    </div>
  </header>

  <div class="mobile-drawer" id="mobile-drawer" data-mobile-drawer aria-hidden="true" role="dialog" aria-modal="true" aria-label="Mobile navigation">
    <div class="mobile-drawer__panel">
      <div class="mobile-drawer__head">
        <span class="brand-lockup__name" style="font-size:1.1rem;">Shivam Vastu</span>
        <button class="menu-toggle" type="button" data-menu-close aria-label="Close menu">$IconClose</button>
      </div>
      <select class="sv-lang-select sv-lang-mobile" data-lang-select aria-label="Translate website language">
        <option value="en">Language: English</option>
        <option value="mr">Translate to Marathi</option>
        <option value="hi">Translate to Hindi</option>
        <option value="ta">Translate to Tamil</option>
      </select>
      <ul class="mobile-nav">
        <li><a href="/">Home</a></li>
        <li><details><summary>Services $IconChevron</summary><ul class="mobile-subnav"><li><a href="/vastu-shastra/"><strong>Vastu Shastra Services</strong></a></li>$vastuMobile<li><a href="/architecture/" style="margin-top:6px;"><strong>Architecture &amp; Design</strong></a></li>$archMobile<li><a href="/vastu-architecture/" style="margin-top:6px;"><strong>Vastu + Architecture (Combined)</strong></a></li></ul></details></li>
        <li><a href="/projects/">Projects</a></li>
        <li><a href="/blog/">Blog</a></li>
        <li><a href="/about/">About</a></li>
        <li><a href="/contact/">Contact</a></li>
      </ul>
      <div class="btn-row" style="flex-direction:column;align-items:stretch;">
        <a class="btn btn--gold" href="/contact/"><span>Start a Project</span>$IconArrowUpRight</a>
        <a class="btn btn--outline-gold" href="tel:$(Escape-Attr $cfg.contact.phoneHref)">$IconPhone<span>Call Studio</span></a>
      </div>
    </div>
  </div>
"@
}

function Build-Footer($waMessage) {
  $cityLinks = ($cities | ForEach-Object {
    "<li><a href=`"/vastu-consultant-in/$($_.slug)/`">Vastu Consultant in $(Escape-Html $_.name)</a></li>"
  }) -join "`n          "
  $waHref = Build-WaHref $waMessage
  return @"
  <footer class="site-footer">
    <div class="container">
      <div class="footer-grid">
        <div>
          <a class="brand-lockup" href="/" style="margin-bottom:1.1rem;">
            <img class="brand-lockup__mark" src="/assets/images/shivam-vastu-mark.png" alt="Shivam Vastu emblem" width="46" height="46" loading="lazy">
            <span class="brand-lockup__text">
              <span class="brand-lockup__name">Shivam Vastu</span>
              <span class="brand-lockup__tag">Crafted with Integrity</span>
            </span>
          </a>
          <p style="font-size:0.88rem;max-width:320px;margin-bottom:1.3rem;">Integrated Vastu Shastra consultancy and B.Arch architectural design rooted in four decades of family Vedic heritage.</p>
          <a class="btn btn--outline-gold btn--sm" href="tel:$(Escape-Attr $cfg.contact.phoneHref)">$IconPhone<span>$(Escape-Html $cfg.contact.phoneDisplay)</span></a>
        </div>

        <div>
          <h3 class="footer-title">Services</h3>
          <ul class="footer-links">
            <li><a href="/vastu-shastra/">Vastu Shastra Consultancy</a></li>
            <li><a href="/architecture/">Architecture Services</a></li>
            <li><a href="/vastu-architecture/">Vastu + Architecture</a></li>
            <li><a href="/vastu-shastra/existing-property-remedies/">No-Demolition Remedies</a></li>
            <li><a href="/vastu-shastra/online-vastu-consultation/">Online Consultation</a></li>
            <li><a href="/architecture/floor-plan-review/">Floor Plan Review</a></li>
          </ul>
        </div>

        <div>
          <h3 class="footer-title">Cities</h3>
          <ul class="footer-links">
            $cityLinks
          </ul>
        </div>

        <div>
          <h3 class="footer-title">Studio</h3>
          <ul class="footer-links">
            <li><a href="/projects/">Projects Portfolio</a></li>
            <li><a href="/blog/">Journal &amp; Resources</a></li>
            <li><a href="/about/">About &amp; Heritage</a></li>
            <li><a href="/contact/">Contact Studio</a></li>
            <li style="margin-top:6px;"><a href="mailto:$(Escape-Attr $cfg.contact.email)">$(Escape-Html $cfg.contact.email)</a></li>
            <li>$(Escape-Html $cfg.contact.addressLine), $(Escape-Html $cfg.contact.city), $(Escape-Html $cfg.contact.state)</li>
          </ul>
        </div>
      </div>

      <div class="footer-bottom">
        <span>&copy; $((Get-Date).Year) Shivam Vastu. All rights reserved.</span>
        <span>Hirawadi, Nashik &middot; Maharashtra</span>
      </div>
    </div>
  </footer>

  <a class="floating-wa" href="$(Escape-Attr $waHref)" data-wa-message="$(Escape-Attr $waMessage)" target="_blank" rel="noopener noreferrer" aria-label="Chat with Shivam Vastu on WhatsApp" title="WhatsApp Shivam Vastu">
    $IconWhatsApp
  </a>

  <div id="sv-ai-bot" class="sv-bot"></div>
"@
}

function Build-FinalCta($heading, $copy, $waMsg) {
  $waHref = Build-WaHref $waMsg
  return @"
  <section class="section surface-maroon">
    <div class="container container--narrow" style="text-align:center;">
      <span class="eyebrow eyebrow--center">Begin with Clarity</span>
      <h2>$(Escape-Html $heading)</h2>
      $OrnamentDivider
      <p class="lead" style="margin-bottom:2rem;">$(Escape-Html $copy)</p>
      <div class="btn-row btn-row--center">
        <a class="btn btn--gold" href="/contact/"><span>Schedule Consultation</span>$IconArrowUpRight</a>
        <a class="btn btn--outline-gold" href="$(Escape-Attr $waHref)" data-wa-message="$(Escape-Attr $waMsg)" target="_blank" rel="noopener noreferrer">$IconWhatsApp<span>WhatsApp Us</span></a>
      </div>
    </div>
  </section>
"@
}

function Build-PageHero($eyebrow, $h1, $lead, $crumbs) {
  $crumbItems = ($crumbs | ForEach-Object {
    if ($_.url) { "<li><a href=`"$($_.url)`">$(Escape-Html $_.label)</a></li>" }
    else { "<li aria-current=`"page`">$(Escape-Html $_.label)</li>" }
  }) -join "`n        "
  return @"
  <section class="page-hero">
    <div class="container">
      <nav aria-label="Breadcrumb"><ol class="breadcrumb">$crumbItems</ol></nav>
      <span class="eyebrow">$(Escape-Html $eyebrow)</span>
      <h1>$(Escape-Html $h1)</h1>
      <p class="lead" style="max-width:680px;">$(Escape-Html $lead)</p>
    </div>
  </section>
"@
}

function Build-FaqHtml($faqs) {
  if (-not $faqs -or $faqs.Count -eq 0) { return "" }
  $items = ($faqs | ForEach-Object {
    "<details class=`"faq-item`"><summary>$(Escape-Html $_.q)</summary><p>$(Escape-Html $_.a)</p></details>"
  }) -join "`n        "
  return @"
  <section class="section surface-linen">
    <div class="container container--narrow">
      <div class="section-header">
        <span class="eyebrow eyebrow--center">Common Questions</span>
        <h2>Frequently Asked <em>Questions</em></h2>
      </div>
      <div class="faq-list">
        $items
      </div>
    </div>
  </section>
"@
}

function Render-Page($routePath, $title, $description, $bodyHtml, $extraJsonLd, $waMessage, $ogImage) {
  $canonical = "$SiteUrl$routePath"
  if (-not $SitemapUrls.Contains($canonical)) { $SitemapUrls.Add($canonical) | Out-Null }
  $img = if ($ogImage) { "$SiteUrl$ogImage" } else { "$SiteUrl$($cfg.seo.ogImage)" }
  $wa = if ($waMessage) { $waMessage } else { $cfg.contact.whatsappDefaultMessage }
  $localSchema = Build-LocalBusinessSchema $null
  $extraLdTag = if ($extraJsonLd) { "`n  <script type=`"application/ld+json`">$extraJsonLd</script>" } else { "" }

  $html = @"
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$(Escape-Html $title)</title>
  <meta name="description" content="$(Escape-Attr $description)">
  <meta name="robots" content="index, follow">
  <link rel="canonical" href="$(Escape-Attr $canonical)">
  <link rel="icon" type="image/png" href="/assets/images/favicon.png">
  <meta name="theme-color" content="#FAF7F2">

  <meta property="og:type" content="website">
  <meta property="og:locale" content="en_IN">
  <meta property="og:site_name" content="Shivam Vastu">
  <meta property="og:title" content="$(Escape-Attr $title)">
  <meta property="og:description" content="$(Escape-Attr $description)">
  <meta property="og:url" content="$(Escape-Attr $canonical)">
  <meta property="og:image" content="$(Escape-Attr $img)">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="$(Escape-Attr $title)">
  <meta name="twitter:description" content="$(Escape-Attr $description)">
  <meta name="twitter:image" content="$(Escape-Attr $img)">

  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500&family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">

  <link rel="stylesheet" href="/assets/css/tokens.css?v=11">
  <link rel="stylesheet" href="/assets/css/main.css?v=11">
  <link rel="stylesheet" href="/assets/css/motion.css?v=11">
  <link rel="stylesheet" href="/assets/css/widgets.css?v=11">
  <link rel="stylesheet" href="/assets/css/translate.css?v=11">
  <link rel="stylesheet" href="/assets/css/responsive.css?v=11">

  <script type="application/ld+json">$localSchema</script>$extraLdTag
</head>
<body>
$(Build-Header $routePath)
  <main id="main-content">
$bodyHtml
  </main>
$(Build-Footer $wa)
  <script src="/assets/js/site-config.js?v=11" defer></script>
  <script src="/assets/js/main.js?v=11" defer></script>
  <script src="/assets/js/ai-bot.js?v=11" defer></script>
  <script src="/assets/js/translate.js?v=11" defer></script>
</body>
</html>
"@
  $relFile = if ($routePath -eq "/") { "index.html" } else { ($routePath.Trim('/') -replace '/', '\') + "\index.html" }
  Write-TextUtf8 $relFile $html
}

# Reusable fragments
$processHtml = ($content.processSteps | ForEach-Object {
  "<article class=`"step-card reveal`"><span class=`"step-card__num`">$(Escape-Html $_.number)</span><h3>$(Escape-Html $_.title)</h3><p style=`"color:var(--text-secondary);font-size:0.93rem;margin:0;`">$(Escape-Html $_.desc)</p></article>"
}) -join "`n        "

$testimonialsHtml = ($content.testimonials | ForEach-Object {
  "<article class=`"quote-card reveal`"><span class=`"quote-card__mark`" aria-hidden=`"true`">&ldquo;</span><blockquote>$(Escape-Html $_.quote)</blockquote><div class=`"quote-card__author`">$(Escape-Html $_.author)</div><div class=`"quote-card__meta`">$(Escape-Html $_.role) &middot; $(Escape-Html $_.location)</div></article>"
}) -join "`n        "

$cityCardsHtml = ($cities | ForEach-Object {
  "<a class=`"city-pill reveal`" href=`"/vastu-consultant-in/$($_.slug)/`"><span class=`"city-pill__name`">$(Escape-Html $_.name)</span><span class=`"city-pill__state`">$(Escape-Html $_.state)</span></a>"
}) -join "`n        "

$featuredProjectsHtml = ($content.projects | Select-Object -First 3 | ForEach-Object {
  @"
        <article class="card reveal">
          <div class="card__media">
            <img src="$($_.image)" alt="$(Escape-Attr $_.imageAlt)" width="800" height="600" loading="lazy">
          </div>
          <div class="card__body">
            <span class="card__tag">$(Escape-Html $_.categoryLabel) &middot; $(Escape-Html $_.location)</span>
            <h3 class="card__title">$(Escape-Html $_.title)</h3>
            <a class="card__link" href="/projects/">Explore Project $IconArrow</a>
          </div>
        </article>
"@
}) -join "`n"

# ==========================================================================
# 1. HOME PAGE (/) — ARCHEVO + DECOR + GAURIK Modern Luxury Architecture
# ==========================================================================
$homeBody = @"
  <section class="hero" data-hero-slider>
    <div class="hero__slides" aria-hidden="true">
      <img class="hero__bg is-active" data-hero-slide src="/assets/images/hero-courtyard.jpg" alt="Sunlit Indian heritage courtyard seen through a warm arch" width="1600" height="900" fetchpriority="high">
      <img class="hero__bg" data-hero-slide src="/assets/images/project-villa.jpg" alt="Contemporary Vastu-compliant Indian courtyard villa" width="1600" height="900" loading="lazy">
      <img class="hero__bg" data-hero-slide src="/assets/images/project-interior.jpg" alt="Calm modern cream limewash living room interior" width="1600" height="900" loading="lazy">
    </div>
    <div class="hero__overlay" aria-hidden="true"></div>

    <div class="container hero__main">
      <div class="hero__split">
        <div class="hero__copy hero__slide-copy" data-hero-copy>
          <div class="hero__seal">
            <img src="/assets/images/shivam-vastu-mark.png" alt="Shivam Vastu emblem" width="32" height="32">
            <span data-hero-seal>Trusted Vastu Shastra Consultant &amp; B.Arch Studio</span>
          </div>
          <h1 class="hero__title" data-hero-title>Vastu Consultant<span class="hero__line-muted">for Harmonious Living.</span></h1>
          <div class="hero__divider" aria-hidden="true"></div>
          <p class="hero__lead" data-hero-lead>Led by Vastutadnya Vishwesh Muley and Architect Vagishwari Muley (B.Arch), Shivam Vastu brings four decades of Vedic heritage into calm, non-demolition Vastu consultancy.</p>
          <div class="btn-row">
            <a class="btn btn--gold" href="/contact/?service=vastu"><span>Book Consultation</span>$IconArrowUpRight</a>
            <a class="btn btn--outline-gold" href="/projects/">Explore Projects</a>
          </div>
        </div>

        <div class="hero__cards" role="group" aria-label="Featured studio highlights">
          <button type="button" class="hero-card is-active" data-hero-card aria-pressed="true">
            <img class="hero-card__thumb" src="/assets/images/service-vastu.jpg" alt="Vastu Shastra" width="56" height="56">
            <span>
              <span class="hero-card__num">01 &middot; Vastu Shastra</span>
              <span class="hero-card__title">Vastu Consultancy</span>
              <span class="hero-card__sub">Homes, Offices &amp; Remedies</span>
            </span>
            <span class="hero-card__bar" aria-hidden="true"></span>
          </button>
          <button type="button" class="hero-card" data-hero-card aria-pressed="false">
            <img class="hero-card__thumb" src="/assets/images/project-villa.jpg" alt="Vastu + Architecture" width="56" height="56">
            <span>
              <span class="hero-card__num">02 &middot; Signature Offer</span>
              <span class="hero-card__title">Vastu + Architecture</span>
              <span class="hero-card__sub">One Unified Blueprint</span>
            </span>
            <span class="hero-card__bar" aria-hidden="true"></span>
          </button>
          <button type="button" class="hero-card" data-hero-card aria-pressed="false">
            <img class="hero-card__thumb" src="/assets/images/project-interior.jpg" alt="Calm Interiors" width="56" height="56">
            <span>
              <span class="hero-card__num">03 &middot; Design &amp; Review</span>
              <span class="hero-card__title">Interiors &amp; Plan Review</span>
              <span class="hero-card__sub">Nashik, Mumbai, Pune &amp; Online</span>
            </span>
            <span class="hero-card__bar" aria-hidden="true"></span>
          </button>
        </div>
      </div>

      <div class="hero__stats" aria-label="Studio highlights">
        <div class="hero-stat"><span class="hero-stat__icon">$IconSpark</span><div><span class="hero-stat__val">40+ Yrs</span><span class="hero-stat__lbl">Vedic Family Heritage</span></div></div>
        <div class="hero-stat"><span class="hero-stat__icon">$IconLayers</span><div><span class="hero-stat__val">B.Arch + Vastu</span><span class="hero-stat__lbl">One Integrated Studio</span></div></div>
        <div class="hero-stat"><span class="hero-stat__icon">$IconShield</span><div><span class="hero-stat__val">Zero Breakage</span><span class="hero-stat__lbl">No-Demolition Remedies</span></div></div>
        <div class="hero-stat"><span class="hero-stat__icon">$IconGlobe</span><div><span class="hero-stat__val">Global</span><span class="hero-stat__lbl">Nashik, Mumbai, Pune &amp; Online</span></div></div>
      </div>
    </div>
  </section>

  <!-- Floating White Trust Card overlapping Hero (DECOR aesthetic) -->
  <div class="container floating-trust">
    <div class="floating-trust__card reveal">
      <div class="floating-trust__item">
        <span class="floating-trust__circle">$IconCompass</span>
        <h3>True-North Audits</h3>
        <p>Scaled CAD directional mapping with zero guesswork</p>
      </div>
      <div class="floating-trust__item">
        <span class="floating-trust__circle">$IconLayers</span>
        <h3>Integrated Design</h3>
        <p>Vastu &amp; B.Arch drafted together from Day One</p>
      </div>
      <div class="floating-trust__item">
        <span class="floating-trust__circle">$IconShield</span>
        <h3>Calm Integrity</h3>
        <p>No fear tactics or unnecessary demolition</p>
      </div>
      <div class="floating-trust__item">
        <span class="floating-trust__circle">$IconGlobe</span>
        <h3>Online Worldwide</h3>
        <p>Annotated PDF plans &amp; live video walkthroughs</p>
      </div>
    </div>
  </div>

  <!-- Explore by Category Overlay Tiles (DECOR + GAURIK aesthetic) -->
  <section class="section section--tight surface-cream">
    <div class="container">
      <div class="section-head-row">
        <div>
          <span class="eyebrow">Explore Disciplines</span>
          <h2>Curated Services for <em>Every Space</em></h2>
        </div>
        <a class="arrow-link" href="/vastu-shastra/">View All Services $IconArrow</a>
      </div>
      <div class="tile-grid">
        <a class="cat-tile reveal" href="/vastu-shastra/residential-vastu/">
          <img src="/assets/images/service-vastu.jpg" alt="Brass Vastu compass resting on a warm architectural floor plan" width="800" height="1000" loading="lazy">
          <div class="cat-tile__meta"><span class="cat-tile__title">Vastu Shastra</span><span class="cat-tile__sub">6 Consultancy Services</span></div>
        </a>
        <a class="cat-tile reveal" href="/architecture/residential-architecture/">
          <img src="/assets/images/service-architecture.jpg" alt="Sunlit modern Indian courtyard residence facade" width="800" height="1000" loading="lazy">
          <div class="cat-tile__meta"><span class="cat-tile__title">Architecture</span><span class="cat-tile__sub">6 B.Arch Design Services</span></div>
        </a>
        <a class="cat-tile reveal" href="/architecture/interior-design/">
          <img src="/assets/images/project-interior.jpg" alt="Warm modern cream limewash living room interior" width="800" height="1000" loading="lazy">
          <div class="cat-tile__meta"><span class="cat-tile__title">Interiors</span><span class="cat-tile__sub">Calm Modern Living</span></div>
        </a>
        <a class="cat-tile reveal" href="/vastu-shastra/commercial-vastu/">
          <img src="/assets/images/project-commercial.jpg" alt="Minimalist boutique commercial office reception in travertine and teak" width="800" height="1000" loading="lazy">
          <div class="cat-tile__meta"><span class="cat-tile__title">Commercial</span><span class="cat-tile__sub">Offices &amp; Showrooms</span></div>
        </a>
      </div>
    </div>
  </section>

  <!-- Dark Rounded Showcase Banner — Vastu + Architecture (1 crisp blueprint visual, zero clutter) -->
  <section class="section surface-cream" style="padding-top:1.5rem;">
    <div class="container">
      <div class="dark-showcase reveal">
        <div>
          <span class="eyebrow">Signature Differentiator</span>
          <h2>Vastu &amp; Architecture,<br><em>thoughtfully united.</em></h2>
          <p class="lead" style="margin-bottom:2rem;">When one studio drafts both directional harmony and architectural form from the very first sketch, rooms flow naturally, daylight shines deep inside, and costly redesigns disappear.</p>
          <div class="btn-row">
            <a class="btn btn--gold" href="/vastu-architecture/"><span>Explore Combined Offer</span>$IconArrow</a>
            <a class="btn btn--outline-gold" href="/architecture/floor-plan-review/">Plan Review</a>
          </div>
        </div>
        <div>
          <a class="mini-card" href="/architecture/vastu-compliant-house-design/">
            <div class="mini-card__img" style="aspect-ratio:16/10;"><img src="/assets/images/service-combined.svg" alt="Vastu directional grid layered over courtyard floor plan" width="800" height="500" loading="lazy"></div>
            <div class="mini-card__body"><span class="mini-card__label">Ground-Up Planning</span><h3 class="mini-card__title">One Coordinated Blueprint for Vastu &amp; B.Arch</h3></div>
          </a>
        </div>
      </div>
    </div>
  </section>

  <!-- Heritage Story Band (Pure Editorial Typography — zero duplicate photo) -->
  <section class="section surface-linen">
    <div class="container">
      <div class="legacy-panel reveal">
        <div class="split" style="align-items:start;">
          <div>
            <span class="eyebrow">Our Heritage</span>
            <h2 style="color:var(--sv-ink-900);">Rooted in Four Decades of <em>Vedic Wisdom</em></h2>
            <p class="legacy-quote" style="margin-top:1.25rem;margin-bottom:0;">&ldquo;Inspired by our father, Shri Mukund Vijayrao Muley, whose forty-plus years of devotion as a Purohit and scholar of ancient scriptures guide every principle we uphold today.&rdquo;</p>
          </div>
          <div style="padding-top:0.5rem;">
            <p style="color:var(--text-secondary);font-size:1.02rem;line-height:1.78;">Carrying forward that lineage, Vastutadnya <strong>Vishwesh Muley</strong> and Architect <strong>Vagishwari Muley (B.Arch)</strong> bridge timeless Vastu Shastra knowledge with calm, contemporary architectural living from our studio in Hirawadi, Nashik.</p>
            <p style="color:var(--text-secondary);font-size:0.96rem;">Every home, office, and site is guided with transparent drawings, honest directional reasoning, and respect for how families live today.</p>
            <div class="btn-row" style="margin-top:1.5rem;">
              <a class="btn btn--maroon" href="/about/"><span>Read Our Story</span>$IconArrow</a>
            </div>
          </div>
        </div>
      </div>
    </div>
  </section>

  <!-- Featured Portfolio Row (3 unique projects, clean editorial rhythm) -->
  <section class="section surface-cream">
    <div class="container">
      <div class="section-head-row">
        <div>
          <span class="eyebrow">Selected Concepts</span>
          <h2>Featured <em>Portfolio</em></h2>
          <p>Sample concept visuals illustrating our aesthetic direction until verified project photographs are added.</p>
        </div>
        <a class="arrow-link" href="/projects/">View All Projects $IconArrow</a>
      </div>
      <div class="grid grid--3">
        $featuredProjectsHtml
      </div>
    </div>
  </section>

  <!-- 4-Step Process -->
  <section class="section surface-linen">
    <div class="container">
      <div class="section-header">
        <span class="eyebrow eyebrow--center">How We Work</span>
        <h2>A Calm, Four-Step <em>Process</em></h2>
      </div>
      <div class="grid grid--4">
        $processHtml
      </div>
    </div>
  </section>

  <!-- 8 Client Testimonials (Single-Line Right-to-Left Marquee) -->
  <section class="section surface-maroon">
    <div class="container">
      <div class="section-header">
        <span class="eyebrow eyebrow--center">Client Reflections</span>
        <h2>Voices of <em>Trust</em></h2>
        <p class="lead">Sample reflections from Nashik, Mumbai, and Pune — hover any card to pause.</p>
      </div>
    </div>
    <div class="marquee-wrap" aria-label="Client testimonials">
      <div class="marquee-track">
        $testimonialsHtml
        $testimonialsHtml
      </div>
    </div>
  </section>

  <!-- Cities -->
  <section class="section surface-cream">
    <div class="container">
      <div class="section-head-row">
        <div>
          <span class="eyebrow">Where We Work</span>
          <h2>Serving Cities Across <em>India &amp; Online</em></h2>
        </div>
        <a class="arrow-link" href="/contact/">Book Consultation $IconArrow</a>
      </div>
      <div class="city-grid">
        $cityCardsHtml
      </div>
    </div>
  </section>

$(Build-FaqHtml $content.homeFaqs)

$(Build-FinalCta "Ready to Design a Calm, Harmonious Space?" "Share your plot size, floor plan, or renovation brief for an honest consultation with Vishwesh and Vagishwari Muley." "Namaste Shivam Vastu, I would like to book a consultation for my project.")
"@

Render-Page "/" "Shivam Vastu | Trusted Vastu Shastra Consultant & Architect | Nashik, Mumbai, Pune" $cfg.seo.defaultDescription $homeBody (Build-FaqLd $content.homeFaqs) $cfg.contact.whatsappDefaultMessage "/assets/images/hero-courtyard.jpg"

# ==========================================================================
# 2. VASTU SHASTRA OVERVIEW + 6 SUBPAGES
# ==========================================================================
$vastuCards = ($content.vastuServices | ForEach-Object {
  @"
        <article class="card reveal">
          <div class="card__media"><img src="$($_.image)" alt="$(Escape-Attr $_.imageAlt)" width="800" height="600" loading="lazy"></div>
          <div class="card__body">
            <span class="card__tag">Vastu Shastra</span>
            <h2 class="card__title">$(Escape-Html $_.title)</h2>
            <p class="card__text">$(Escape-Html $_.shortDesc)</p>
            <a class="card__link" href="/vastu-shastra/$($_.slug)/">Explore Service $IconArrow</a>
          </div>
        </article>
"@
}) -join "`n"

$vastuOverviewBody = @"
$(Build-PageHero "Service Line 01" "Vastu Shastra Consultancy" "Calm, practical Vastu planning for homes, offices, factories, and land — grounded in accurate directional mapping." @(@{label="Home";url="/"},@{label="Vastu Shastra"}))
  <section class="section surface-cream"><div class="container"><div class="grid grid--3">$vastuCards</div></div></section>
$(Build-FinalCta "Need a Practical Vastu Evaluation?" "Whether buying a plot, reviewing a flat, or seeking non-demolition remedies, we begin with calm clarity." "Namaste Shivam Vastu, I would like to enquire about Vastu Shastra consultancy.")
"@
Render-Page "/vastu-shastra/" "Vastu Shastra Consultant & Planning Services | Shivam Vastu" "Residential, commercial, industrial Vastu consultancy, plot analysis, online reviews, and remedies without demolition by Shivam Vastu." $vastuOverviewBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Vastu Shastra";url="/vastu-shastra/"})) "Namaste Shivam Vastu, I would like to enquire about Vastu Shastra services." "/assets/images/service-vastu.jpg"

foreach ($svc in $content.vastuServices) {
  $delivHtml = ($svc.deliverables | ForEach-Object { "<li>$IconCheck<span>$(Escape-Html $_)</span></li>" }) -join "`n            "
  $idealHtml = ($svc.idealFor | ForEach-Object { "<li>$IconCheck<span>$(Escape-Html $_)</span></li>" }) -join "`n            "
  $waMsg = "Namaste Shivam Vastu, I would like to enquire about $($svc.title)."
  $waHref = Build-WaHref $waMsg
  $svcBody = @"
$(Build-PageHero "Vastu Shastra" $svc.title $svc.shortDesc @(@{label="Home";url="/"},@{label="Vastu Shastra";url="/vastu-shastra/"},@{label=$svc.title}))
  <section class="section surface-cream">
    <div class="container">
      <div class="split">
        <div>
          <span class="eyebrow">Overview</span>
          <h2 style="color:var(--sv-maroon-900);">Calm, Architectural <em>Approach</em></h2>
          <p class="lead">$(Escape-Html $svc.intro)</p>
          <h3 style="color:var(--sv-maroon-900);margin-top:2rem;">What You Receive</h3>
          <ul class="value-list">$delivHtml</ul>
          <h3 style="color:var(--sv-maroon-900);">Ideal For</h3>
          <ul class="value-list">$idealHtml</ul>
          <div class="btn-row">
            <a class="btn btn--maroon" href="/contact/?service=$([System.Uri]::EscapeDataString($svc.title))"><span>Enquire Now</span>$IconArrowUpRight</a>
            <a class="btn btn--whatsapp" href="$(Escape-Attr $waHref)" data-wa-message="$(Escape-Attr $waMsg)" target="_blank" rel="noopener noreferrer">$IconWhatsApp<span>WhatsApp</span></a>
          </div>
        </div>
        <div class="arch-frame"><div class="arch-frame__inner" style="aspect-ratio:4/5;"><img src="$($svc.image)" alt="$(Escape-Attr $svc.imageAlt)" width="800" height="1000" loading="lazy"></div></div>
      </div>
    </div>
  </section>
$(Build-FaqHtml $svc.faqs)
$(Build-FinalCta "Discuss Your $($svc.title) Requirement" "Share your floor plan or property details for a structured consultation with Vishwesh Muley." $waMsg)
"@
  Render-Page "/vastu-shastra/$($svc.slug)/" $svc.metaTitle $svc.metaDescription $svcBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Vastu Shastra";url="/vastu-shastra/"},@{label=$svc.title;url="/vastu-shastra/$($svc.slug)/"})) $waMsg $svc.image
}

# ==========================================================================
# 3. ARCHITECTURE OVERVIEW + 6 SUBPAGES
# ==========================================================================
$archCards = ($content.architectureServices | ForEach-Object {
  @"
        <article class="card reveal">
          <div class="card__media"><img src="$($_.image)" alt="$(Escape-Attr $_.imageAlt)" width="800" height="600" loading="lazy"></div>
          <div class="card__body">
            <span class="card__tag">Architecture</span>
            <h2 class="card__title">$(Escape-Html $_.title)</h2>
            <p class="card__text">$(Escape-Html $_.shortDesc)</p>
            <a class="card__link" href="/architecture/$($_.slug)/">Explore Service $IconArrow</a>
          </div>
        </article>
"@
}) -join "`n"

$archOverviewBody = @"
$(Build-PageHero "Service Line 02" "Architecture Services" "Formal B.Arch architectural design balancing daylight, cross-ventilation, structural discipline, timeless elevations, and seamless Vastu harmony." @(@{label="Home";url="/"},@{label="Architecture"}))
  <section class="section surface-cream"><div class="container"><div class="grid grid--3">$archCards</div></div></section>
$(Build-FinalCta "Starting a New Build or Renovation?" "Partner with Architect Vagishwari Muley (B.Arch) and Vastutadnya Vishwesh Muley from Day One." "Namaste Shivam Vastu, I would like to start an architecture project.")
"@
Render-Page "/architecture/" "Architecture Services by B.Arch Architect | Shivam Vastu" "Residential architecture, Vastu-compliant house design, interior design, commercial architecture, floor plan reviews, and elevation renovations." $archOverviewBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Architecture";url="/architecture/"})) "Namaste Shivam Vastu, I would like to enquire about Architecture services." "/assets/images/service-architecture.jpg"

foreach ($svc in $content.architectureServices) {
  $delivHtml = ($svc.deliverables | ForEach-Object { "<li>$IconCheck<span>$(Escape-Html $_)</span></li>" }) -join "`n            "
  $idealHtml = ($svc.idealFor | ForEach-Object { "<li>$IconCheck<span>$(Escape-Html $_)</span></li>" }) -join "`n            "
  $waMsg = "Namaste Shivam Vastu, I would like to enquire about $($svc.title)."
  $waHref = Build-WaHref $waMsg
  $svcBody = @"
$(Build-PageHero "Architecture" $svc.title $svc.shortDesc @(@{label="Home";url="/"},@{label="Architecture";url="/architecture/"},@{label=$svc.title}))
  <section class="section surface-cream">
    <div class="container">
      <div class="split">
        <div>
          <span class="eyebrow">Overview</span>
          <h2 style="color:var(--sv-maroon-900);">Disciplined Design, <em>Warm Livability</em></h2>
          <p class="lead">$(Escape-Html $svc.intro)</p>
          <h3 style="color:var(--sv-maroon-900);margin-top:2rem;">Deliverables</h3>
          <ul class="value-list">$delivHtml</ul>
          <h3 style="color:var(--sv-maroon-900);">Ideal For</h3>
          <ul class="value-list">$idealHtml</ul>
          <div class="btn-row">
            <a class="btn btn--maroon" href="/contact/?service=$([System.Uri]::EscapeDataString($svc.title))"><span>Start This Project</span>$IconArrowUpRight</a>
            <a class="btn btn--whatsapp" href="$(Escape-Attr $waHref)" data-wa-message="$(Escape-Attr $waMsg)" target="_blank" rel="noopener noreferrer">$IconWhatsApp<span>WhatsApp</span></a>
          </div>
        </div>
        <div class="arch-frame"><div class="arch-frame__inner" style="aspect-ratio:4/5;"><img src="$($svc.image)" alt="$(Escape-Attr $svc.imageAlt)" width="800" height="1000" loading="lazy"></div></div>
      </div>
    </div>
  </section>
$(Build-FaqHtml $svc.faqs)
$(Build-FinalCta "Let Us Craft Your $($svc.title)" "Reach out with your plot size, city, and brief so we can outline scope and schedule." $waMsg)
"@
  Render-Page "/architecture/$($svc.slug)/" $svc.metaTitle $svc.metaDescription $svcBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Architecture";url="/architecture/"},@{label=$svc.title;url="/architecture/$($svc.slug)/"})) $waMsg $svc.image
}

# ==========================================================================
# 4. VASTU + ARCHITECTURE (/vastu-architecture/)
# ==========================================================================
$compareRows = ($content.combinedComparison | ForEach-Object {
  "<tr><th scope=`"row`">$(Escape-Html $_.aspect)</th><td>$(Escape-Html $_.separate)</td><td class=`"is-highlight`">$(Escape-Html $_.integrated)</td></tr>"
}) -join "`n            "

$combinedBody = @"
$(Build-PageHero "Signature Offer" "Vastu + Architecture" "Work directly with Vastutadnya Vishwesh Muley and Architect Vagishwari Muley (B.Arch) from your very first sketch." @(@{label="Home";url="/"},@{label="Vastu + Architecture"}))
  <section class="section surface-cream">
    <div class="container">
      <div class="split">
        <div>
          <span class="eyebrow">Why Integration Matters</span>
          <h2 style="color:var(--sv-maroon-900);">One Vision, <em>Zero Compromises</em></h2>
          <p class="lead">Traditional homebuilding splits two intertwined disciplines across two advisors — creating wasted corridors, conflicting drawings, and delayed timelines.</p>
          <p style="color:var(--text-secondary);">At Shivam Vastu, directional alignment, structural logic, natural light, ventilation, and exterior proportions emerge together in a single coherent drawing set.</p>
          <div class="btn-row" style="margin-top:1.75rem;">
            <a class="btn btn--maroon" href="/contact/?service=Vastu+%2B+Architecture+(Combined)"><span>Book Combined Consultation</span>$IconArrowUpRight</a>
            <a class="btn btn--outline-maroon" href="/architecture/vastu-compliant-house-design/">House Design Scope</a>
          </div>
        </div>
        <div class="arch-frame"><div class="arch-frame__inner" style="aspect-ratio:4/3;"><img src="/assets/images/service-combined.svg" alt="Vastu directional grid layered over courtyard floor plan" width="800" height="600" loading="lazy"></div></div>
      </div>
    </div>
  </section>

  <section class="section surface-linen">
    <div class="container">
      <div class="section-header"><span class="eyebrow eyebrow--center">Side-by-Side</span><h2>Separate Advisors vs. <em>Integrated Studio</em></h2></div>
      <div class="compare-wrap">
        <table class="compare-table">
          <thead><tr><th scope="col">Dimension</th><th scope="col">Separate Architect &amp; Vastu Advisor</th><th scope="col">Shivam Vastu Combined Studio</th></tr></thead>
          <tbody>$compareRows</tbody>
        </table>
      </div>
    </div>
  </section>

  <section class="section surface-cream">
    <div class="container">
      <div class="section-header"><span class="eyebrow eyebrow--center">Workflow</span><h2>From Plot to <em>Handover</em></h2></div>
      <div class="grid grid--4">$processHtml</div>
    </div>
  </section>
$(Build-FinalCta "Design Your Home Once — Design It Right" "Combine B.Arch craftsmanship with authentic Vastu Shastra clarity from Day One." "Namaste Shivam Vastu, I am interested in the combined Vastu + Architecture package.")
"@
Render-Page "/vastu-architecture/" "Architect and Vastu Consultant | Vastu + Architecture | Shivam Vastu" "Work with one B.Arch architect and Vastu Shastra consultant from Day One. Integrated Vastu-compliant house design with zero conflicting revisions." $combinedBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Vastu + Architecture";url="/vastu-architecture/"})) "Namaste Shivam Vastu, I am interested in your combined Vastu + Architecture service." "/assets/images/project-villa.jpg"

# ==========================================================================
# 5. PROJECTS (/projects/)
# ==========================================================================
$projectCards = ($content.projects | ForEach-Object {
  @"
        <article class="card reveal" data-category="$($_.category)">
          <div class="card__media"><img src="$($_.image)" alt="$(Escape-Attr $_.imageAlt)" width="800" height="600" loading="lazy"></div>
          <div class="card__body">
            <span class="card__tag">$(Escape-Html $_.categoryLabel)</span>
            <h2 class="card__title">$(Escape-Html $_.title)</h2>
            <p class="card__text">$(Escape-Html $_.summary)</p>
            <p style="font-size:0.8rem;color:var(--sv-gold-800);margin-top:auto;"><strong>$(Escape-Html $_.location)</strong> &middot; $(Escape-Html $_.area)</p>
          </div>
        </article>
"@
}) -join "`n"

$projectsBody = @"
$(Build-PageHero "Portfolio" "Selected Projects" "Filter through sample Vastu Shastra audits, architectural commissions, and integrated Vastu + Architecture concepts." @(@{label="Home";url="/"},@{label="Projects"}))
  <section class="section surface-cream">
    <div class="container">
      <div class="notice-banner" style="margin-bottom:2rem;"><strong>Note:</strong> Cards below display architectural concept visuals and sample details until verified completed project photography is supplied in <code>config/content.json</code>.</div>
      <div class="filter-bar" role="group" aria-label="Filter projects by category" data-filter-group="projects">
        <button class="filter-btn" type="button" data-filter="all" aria-pressed="true">All Work</button>
        <button class="filter-btn" type="button" data-filter="vastu" aria-pressed="false">Vastu Shastra</button>
        <button class="filter-btn" type="button" data-filter="architecture" aria-pressed="false">Architecture</button>
        <button class="filter-btn" type="button" data-filter="combined" aria-pressed="false">Vastu + Architecture</button>
      </div>
      <p data-filter-count="projects" aria-live="polite" style="text-align:center;color:var(--text-secondary);font-size:0.84rem;margin-top:-1.5rem;margin-bottom:2rem;">Showing $($content.projects.Count) items</p>
      <div class="grid grid--3" data-filter-target="projects">$projectCards</div>
    </div>
  </section>
$(Build-FinalCta "Envisioning Your Own Residence or Office?" "Share your brief and let us create a space tailored to your plot, lifestyle, and goals." "Namaste Shivam Vastu, I explored your projects portfolio and would like to discuss my project.")
"@
Render-Page "/projects/" "Vastu & Architecture Portfolio Projects | Shivam Vastu" "Explore Shivam Vastu portfolio projects spanning residential Vastu consultancy, B.Arch architecture, interiors, elevations, and integrated designs." $projectsBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Projects";url="/projects/"})) "Namaste Shivam Vastu, I would like to discuss a project similar to your portfolio." "/assets/images/project-villa.jpg"

# ==========================================================================
# 6. BLOG / JOURNAL (/blog/ + 3 articles)
# ==========================================================================
$blogCards = ($content.blogPosts | ForEach-Object {
  $catSlug = ($_.category.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
  @"
        <article class="card reveal" data-category="$catSlug">
          <div class="card__media"><img src="$($_.image)" alt="$(Escape-Attr $_.imageAlt)" width="800" height="600" loading="lazy"></div>
          <div class="card__body">
            <span class="card__tag">$(Escape-Html $_.category) &middot; $(Escape-Html $_.readTime)</span>
            <h2 class="card__title">$(Escape-Html $_.title)</h2>
            <p class="card__text">$(Escape-Html $_.excerpt)</p>
            <a class="card__link" href="/blog/$($_.slug)/">Read Article $IconArrow</a>
          </div>
        </article>
"@
}) -join "`n"

$blogBody = @"
$(Build-PageHero "Journal & Resources" "Vastu & Architecture Journal" "Calm, practical guides answering common questions about Vastu principles, non-demolition remedies, and integrated design." @(@{label="Home";url="/"},@{label="Journal"}))
  <section class="section surface-cream">
    <div class="container">
      <div class="filter-bar" role="group" aria-label="Filter articles by category" data-filter-group="blog">
        <button class="filter-btn" type="button" data-filter="all" aria-pressed="true">All Articles</button>
        <button class="filter-btn" type="button" data-filter="vastu-tips" aria-pressed="false">Vastu Tips</button>
        <button class="filter-btn" type="button" data-filter="remedies-faqs" aria-pressed="false">Remedies &amp; FAQs</button>
        <button class="filter-btn" type="button" data-filter="vastu-architecture" aria-pressed="false">Vastu + Architecture</button>
      </div>
      <div class="grid grid--3" data-filter-target="blog">$blogCards</div>
    </div>
  </section>
$(Build-FinalCta "Have a Specific Vastu or Design Question?" "Send us your question directly — we respond calmly and clearly without jargon." "Namaste Shivam Vastu, I read your journal and have a question about my home.")
"@
Render-Page "/blog/" "Vastu Tips & Architecture Resources Blog | Shivam Vastu" "Practical Vastu Shastra tips, non-demolition remedies guide, and architectural insights written calmly by Shivam Vastu." $blogBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Blog";url="/blog/"})) "Namaste Shivam Vastu, I have a question after reading your journal." "/assets/images/project-interior.jpg"

foreach ($post in $content.blogPosts) {
  $secHtml = ($post.sections | ForEach-Object { "<h2>$(Escape-Html $_.heading)</h2><p>$(Escape-Html $_.body)</p>" }) -join "`n      "
  $articleLd = ([ordered]@{
    "@context" = "https://schema.org"; "@type" = "BlogPosting"
    "headline" = $post.title; "description" = $post.metaDescription; "datePublished" = $post.date
    "image" = "$SiteUrl$($post.image)"
    "author" = [ordered]@{ "@type" = "Organization"; "name" = "Shivam Vastu" }
    "publisher" = [ordered]@{ "@type" = "Organization"; "name" = "Shivam Vastu" }
  } | ConvertTo-Json -Depth 5 -Compress)

  $postBody = @"
$(Build-PageHero $post.category $post.title "$($post.date) · $($post.readTime)" @(@{label="Home";url="/"},@{label="Journal";url="/blog/"},@{label=$post.title}))
  <section class="section surface-cream">
    <div class="container container--narrow">
      <div class="arch-frame" style="margin-bottom:2.5rem;"><div class="arch-frame__inner" style="aspect-ratio:16/9;"><img src="$($post.image)" alt="$(Escape-Attr $post.imageAlt)" width="1200" height="675"></div></div>
      <article class="article-body"><p class="lead">$(Escape-Html $post.excerpt)</p>$secHtml</article>
      <div style="margin-top:3rem;padding-top:1.5rem;border-top:1px solid var(--border-hairline);display:flex;justify-content:space-between;flex-wrap:wrap;gap:1rem;">
        <a class="btn btn--outline-maroon" href="/blog/">&larr; All Articles</a>
        <a class="btn btn--maroon" href="/contact/">Ask About Your Plan</a>
      </div>
    </div>
  </section>
"@
  Render-Page "/blog/$($post.slug)/" $post.metaTitle $post.metaDescription $postBody $articleLd "Namaste Shivam Vastu, I read '$($post.title)' and would like to consult with you." $post.image
}

# ==========================================================================
# 7. ABOUT (/about/) — Real 40-Year Vedic Legacy + Principal Portrait Slots
# ==========================================================================
$credCards = ($cfg.founder.credentials | ForEach-Object {
  "<div class=`"step-card`"><span class=`"card__tag`">$(Escape-Html $_.label)</span><p style=`"font-weight:600;color:var(--sv-maroon-900);margin:0;font-size:0.93rem;`">$(Escape-Html $_.value)</p></div>"
}) -join "`n        "

$teamCards = ($cfg.team | ForEach-Object {
  $photoRel = ($_.photo.TrimStart('/')) -replace '/', '\'
  $photoExists = Test-Path (Join-Path $Root $photoRel)
  $portraitInner = if ($photoExists) {
    "<img src=`"$($_.photo)`" alt=`"Portrait of $(Escape-Attr $_.name), $(Escape-Attr $_.role)`" width=`"400`" height=`"500`" loading=`"lazy`">"
  } else {
    "<div class=`"profile-card__placeholder`"><svg width=`"44`" height=`"44`" viewBox=`"0 0 24 24`" fill=`"none`" stroke=`"#EFD99A`" stroke-width=`"1.3`" aria-hidden=`"true`"><circle cx=`"12`" cy=`"8`" r=`"4`"/><path d=`"M4 20c1.5-4 14.5-4 16 0`"/></svg><span class=`"profile-card__initials`">$(Escape-Html $_.initials)</span><span class=`"profile-card__hint`">Photo Slot<br><code>$(Escape-Html ($_.photo.TrimStart('/')))</code></span></div>"
  }
  @"
        <article class="profile-card reveal">
          <div class="arch-frame profile-card__frame"><div class="arch-frame__inner profile-card__portrait">$portraitInner</div></div>
          <span class="card__tag">$(Escape-Html $_.role)</span>
          <h3 style="color:var(--sv-maroon-900);margin-bottom:0.25rem;">$(Escape-Html $_.name)</h3>
          <p style="font-size:0.84rem;color:var(--sv-gold-800);margin-bottom:0.8rem;">$(Escape-Html $_.roleHindi)</p>
          <p style="color:var(--text-secondary);margin:0;max-width:420px;font-size:0.93rem;">$(Escape-Html $_.summary)</p>
        </article>
"@
}) -join "`n"

$bioHtml = ($cfg.founder.bioParagraphs | ForEach-Object { "<p style=`"color:var(--text-secondary);`">$(Escape-Html $_)</p>" }) -join "`n          "

$aboutBody = @"
$(Build-PageHero "About Us" "Crafted with Integrity" "A family legacy of Vedic knowledge united with formal B.Arch architecture in Hirawadi, Nashik." @(@{label="Home";url="/"},@{label="About Us"}))
  <section class="section surface-cream">
    <div class="container">
      <div class="legacy-panel reveal" style="margin-bottom:3.5rem;">
        <div class="split">
          <div>
            <span class="eyebrow">Our Story &amp; Lineage</span>
            <h2 style="color:var(--sv-maroon-900);">$(Escape-Html $cfg.founder.legacyTitle)</h2>
            <p class="legacy-quote">&ldquo;Honoring <strong>$(Escape-Html $cfg.founder.legacyHonoree)</strong> — over forty years of dedicated service as a Purohit and scholar of ancient Vedic scriptures.&rdquo;</p>
            $bioHtml
          </div>
          <div class="arch-frame">
            <div class="arch-frame__inner" style="aspect-ratio:1/1;background:var(--sv-maroon-600);display:flex;align-items:center;justify-content:center;padding:1rem;">
              <img src="/assets/images/shivam-vastu-logo-hero.jpg" alt="Shivam Vastu emblem" width="720" height="720" style="object-fit:contain;">
            </div>
          </div>
        </div>
      </div>

      <div class="section-header">
        <span class="eyebrow eyebrow--center">Leadership</span>
        <h2>Two Disciplines, <em>Dedicated Stewardship</em></h2>
      </div>
      <div class="grid grid--2" style="margin-bottom:4rem;">
        $teamCards
      </div>

      <div class="section-header">
        <span class="eyebrow eyebrow--center">Studio Profile</span>
        <h2>Heritage &amp; <em>Qualifications</em></h2>
      </div>
      <div class="grid grid--4">
        $credCards
      </div>
    </div>
  </section>
$(Build-FinalCta "Work Directly with Vishwesh & Vagishwari Muley" "Every floor plan and consultation receives calm, personal attention from our Hirawadi, Nashik studio." "Namaste Shivam Vastu, I would like to connect with Vishwesh Muley and Vagishwari Muley.")
"@
Render-Page "/about/" "About Shivam Vastu | Vishwesh Muley & Vagishwari Muley | Nashik" "Rooted in 40+ years of Vedic heritage through Shri Mukund Vijayrao Muley, Shivam Vastu unites Vastutadnya Vishwesh Muley and Architect Vagishwari Muley (B.Arch) in Nashik." $aboutBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="About";url="/about/"})) "Namaste Shivam Vastu, I would like to learn more about your studio in Hirawadi, Nashik." "/assets/images/shivam-vastu-logo.jpg"

# ==========================================================================
# 8. CONTACT (/contact/) — ARCODE INTERIOR Split Card + Validated Form
# ==========================================================================
$propOptions = ($cfg.form.propertyTypes | ForEach-Object { "<option value=`"$(Escape-Attr $_)`">$(Escape-Html $_)</option>" }) -join "`n                  "
$svcOptions = ($cfg.form.serviceOptions | ForEach-Object { "<option value=`"$(Escape-Attr $_)`">$(Escape-Html $_)</option>" }) -join "`n                  "
$cityListInline = ($cities | ForEach-Object { "<a class=`"city-pill`" href=`"/vastu-consultant-in/$($_.slug)/`"><span class=`"city-pill__name`">$(Escape-Html $_.name)</span><span class=`"city-pill__state`">$(Escape-Html $_.state)</span></a>" }) -join "`n        "
$mapContent = if ($cfg.contact.mapEmbedUrl) {
  "<iframe src=`"$(Escape-Attr $cfg.contact.mapEmbedUrl)`" title=`"Shivam Vastu Studio Map`" loading=`"lazy`" allowfullscreen></iframe>"
} else {
  "<h3 style=`"color:var(--sv-maroon-900);margin-bottom:0.5rem;`">Studio Map Embed Placeholder</h3><p style=`"max-width:420px;margin:0;`">$(Escape-Html $cfg.contact.mapNote)</p>"
}
$contactWaHref = Build-WaHref $cfg.contact.whatsappDefaultMessage

$contactBody = @"
$(Build-PageHero "Get in Touch" "Book Your Consultation" "Reach our Hirawadi, Nashik studio for on-site visits across Maharashtra or structured online consultations worldwide." @(@{label="Home";url="/"},@{label="Contact"}))
  <section class="section surface-cream">
    <div class="container">
      <!-- Balanced 2-Column Editorial Contact Split (Zero bloated photo stacks!) -->
      <div class="contact-split">
        <aside class="contact-panel reveal">
          <div>
            <span class="eyebrow">Shivam Vastu Studio</span>
            <h2>Direct <em>Contact</em></h2>
            <p class="lead">Speak directly with Vishwesh Muley (Vastutadnya) or Vagishwari Muley (B.Arch).</p>
            <div class="arcode-list">
              <div class="arcode-row">
                <span class="arcode-icon">$IconPhone</span>
                <div><span class="arcode-label">Phone &amp; WhatsApp</span><span class="arcode-value"><a href="tel:$(Escape-Attr $cfg.contact.phoneHref)">$(Escape-Html $cfg.contact.phoneDisplay)</a></span></div>
              </div>
              <div class="arcode-row">
                <span class="arcode-icon">$IconPin</span>
                <div><span class="arcode-label">Studio Address</span><span class="arcode-value">$(Escape-Html $cfg.contact.addressLine), $(Escape-Html $cfg.contact.city), $(Escape-Html $cfg.contact.state)</span></div>
              </div>
              <div class="arcode-row">
                <span class="arcode-icon">$IconMail</span>
                <div><span class="arcode-label">Email</span><span class="arcode-value"><a href="mailto:$(Escape-Attr $cfg.contact.email)">$(Escape-Html $cfg.contact.email)</a></span></div>
              </div>
              <div class="arcode-row">
                <span class="arcode-icon">$IconGlobe</span>
                <div><span class="arcode-label">Website</span><span class="arcode-value">www.shivamvastu.com</span></div>
              </div>
            </div>
          </div>
          <div class="contact-panel__foot">
            <strong>Office Hours:</strong> $(Escape-Html $cfg.contact.officeHours)
          </div>
        </aside>

        <div class="form-card reveal">
          <span class="eyebrow">Direct Enquiry</span>
          <h2 style="color:var(--sv-ink-900);margin-bottom:0.5rem;">Start Your <em>Conversation</em></h2>
          <p style="color:var(--text-secondary);font-size:0.92rem;margin-bottom:1.5rem;">Fields marked * are required. You can also message us directly on WhatsApp.</p>
          <form data-enquiry-form novalidate>
            <div class="form-grid form-grid--2">
              <div class="field"><label for="f-name">Full Name *</label><input id="f-name" name="name" type="text" autocomplete="name" required><span class="field__error" data-error-for="name" aria-live="polite"></span></div>
              <div class="field"><label for="f-phone">Phone / WhatsApp *</label><input id="f-phone" name="phone" type="tel" autocomplete="tel" placeholder="+91 93265 93788" required><span class="field__error" data-error-for="phone" aria-live="polite"></span></div>
            </div>
            <div class="form-grid form-grid--2" style="margin-top:1rem;">
              <div class="field"><label for="f-city">City / Location *</label><input id="f-city" name="city" type="text" placeholder="e.g., Nashik, Mumbai, Pune" required><span class="field__error" data-error-for="city" aria-live="polite"></span></div>
              <div class="field"><label for="f-prop">Property Type *</label><select id="f-prop" name="propertyType" required><option value="">Select property type</option>$propOptions</select><span class="field__error" data-error-for="propertyType" aria-live="polite"></span></div>
            </div>
            <div class="field" style="margin-top:1rem;"><label for="f-service">Service Needed *</label><select id="f-service" name="service" required><option value="">Select a service</option>$svcOptions</select><span class="field__error" data-error-for="service" aria-live="polite"></span></div>
            <div class="field" style="margin-top:1rem;"><label for="f-msg">Tell Us About Your Project *</label><textarea id="f-msg" name="message" placeholder="Plot size / built-up area, facing (if known), timeline, or whether you need a plan review or remedies..." required></textarea><span class="field__error" data-error-for="message" aria-live="polite"></span></div>
            <div style="margin-top:1.5rem;display:flex;flex-wrap:wrap;gap:0.75rem;">
              <button class="btn btn--gold" type="submit">Submit Enquiry</button>
              <a class="btn btn--whatsapp" href="$(Escape-Attr $contactWaHref)" data-wa-message="$(Escape-Attr $cfg.contact.whatsappDefaultMessage)" target="_blank" rel="noopener noreferrer">$IconWhatsApp<span>Quick WhatsApp</span></a>
            </div>
            <div class="form-status is-hidden" data-form-status tabindex="-1"></div>
          </form>
        </div>
      </div>

      <div class="map-box" style="margin-bottom:4rem;">$mapContent</div>

      <div>
        <div class="section-header"><span class="eyebrow eyebrow--center">Service Areas</span><h2>On-Site &amp; Online <em>Coverage</em></h2><p class="lead">$(Escape-Html $cfg.serviceAreasSummary)</p></div>
        <div class="city-grid">$cityListInline</div>
      </div>
    </div>
  </section>
"@
Render-Page "/contact/" "Contact Shivam Vastu | Hirawadi, Nashik | Mumbai & Pune" "Contact Shivam Vastu (+91 93265 93788, contact@shivamvastu.com) in Hirawadi, Nashik for Vastu Shastra consultations, B.Arch design, and online floor plan reviews." $contactBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Contact";url="/contact/"})) $cfg.contact.whatsappDefaultMessage "/assets/images/service-vastu.jpg"

# ==========================================================================
# 9. CITY LANDING PAGES (/vastu-consultant-in/<slug>/)
# ==========================================================================
foreach ($c in $cities) {
  $hoodsHtml = ($c.neighborhoods | ForEach-Object { "<li style=`"padding:0.45rem 1rem;border:1px solid var(--border-hairline);border-radius:999px;background:#FFFFFF;font-size:0.86rem;`">$(Escape-Html $_)</li>" }) -join "`n          "
  $waCity = "Namaste Shivam Vastu, I am looking for a Vastu consultant / architect in $($c.name)."
  $waCityHref = Build-WaHref $waCity
  $cityLd = Build-LocalBusinessSchema @{ "@type" = "City"; "name" = $c.name }

  $cityBody = @"
$(Build-PageHero "Service Area" "Vastu Consultant in $($c.name)" "Integrated Vastu Shastra consultancy and B.Arch architecture serving $($c.name), $($c.state)." @(@{label="Home";url="/"},@{label="Contact";url="/contact/"},@{label="Vastu Consultant in $($c.name)"}))
  <section class="section surface-cream">
    <div class="container">
      <div class="split">
        <div>
          <span class="eyebrow">Serving $(Escape-Html $c.name)</span>
          <h2 style="color:var(--sv-maroon-900);">Calm Vastu &amp; Architectural Clarity in <em>$(Escape-Html $c.name)</em></h2>
          <p class="lead">$(Escape-Html $c.localNote)</p>
          <p style="color:var(--text-secondary);">$(Escape-Html $c.climateTip)</p>
          <div class="btn-row" style="margin-top:1.75rem;">
            <a class="btn btn--gold" href="/contact/"><span>Book $(Escape-Html $c.name) Consultation</span>$IconArrowUpRight</a>
            <a class="btn btn--whatsapp" href="$(Escape-Attr $waCityHref)" data-wa-message="$(Escape-Attr $waCity)" target="_blank" rel="noopener noreferrer">$IconWhatsApp<span>WhatsApp</span></a>
          </div>
        </div>
        <div class="arch-frame"><div class="arch-frame__inner" style="aspect-ratio:4/3;"><img src="/assets/images/project-villa.jpg" alt="Vastu-compliant modern residence available for $(Escape-Attr $c.name)" width="800" height="600" loading="lazy"></div></div>
      </div>
      <div style="margin-top:3.5rem;">
        <h3 style="color:var(--sv-maroon-900);margin-bottom:1rem;">Areas Served in $(Escape-Html $c.name)</h3>
        <ul style="list-style:none;padding:0;margin:0;display:flex;flex-wrap:wrap;gap:0.65rem;">$hoodsHtml</ul>
      </div>
    </div>
  </section>
$(Build-FinalCta "Looking for a Trusted Vastu Consultant in $($c.name)?" "Start with a calm, honest review of your floor plan, plot, or existing space." $waCity)
"@
  Render-Page "/vastu-consultant-in/$($c.slug)/" "Best Vastu Consultant in $($c.name) | Architect & Vastu | Shivam Vastu" "Consult Shivam Vastu for residential, commercial, industrial Vastu Shastra, floor plan reviews, and B.Arch house design in $($c.name), $($c.state)." $cityBody $cityLd $waCity "/assets/images/project-villa.jpg"
}

# ==========================================================================
# 10. SITEMAP.XML & ROBOTS.TXT
# ==========================================================================
$urlNodes = ($SitemapUrls | ForEach-Object { "  <url><loc>$(Escape-Html $_)</loc><lastmod>$Today</lastmod><changefreq>monthly</changefreq></url>" }) -join "`n"
Write-TextUtf8 "sitemap.xml" "<?xml version=`"1.0`" encoding=`"UTF-8`"?>`n<urlset xmlns=`"http://www.sitemaps.org/schemas/sitemap/0.9`">`n$urlNodes`n</urlset>`n"
Write-TextUtf8 "robots.txt" "User-agent: *`nAllow: /`nDisallow: /admin/`nDisallow: /api/`n`nSitemap: $SiteUrl/sitemap.xml`n"

Write-Output "BUILD_COMPLETE: Generated $($SitemapUrls.Count) modern luxury pages, assets/js/site-config.js, sitemap.xml, and robots.txt."
