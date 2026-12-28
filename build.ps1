<#
  Shivam Vastu (शिवम् वास्तु) — Zero-Dependency Static Site Generator
  Reads config/site-config.json, config/cities.json, and config/content.json
  and generates all clean-URL HTML pages, assets/js/site-config.js,
  sitemap.xml, and robots.txt.

  Usage:
    powershell -ExecutionPolicy Bypass -File .\build.ps1
#>

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Read-JsonUtf8($relPath) {
  $full = Join-Path $Root $relPath
  $text = [System.IO.File]::ReadAllText($full, [System.Text.Encoding]::UTF8)
  return ($text | ConvertFrom-Json)
}

function Write-TextUtf8($relPath, $content) {
  $full = Join-Path $Root $relPath
  $dir = Split-Path -Parent $full
  if (-not (Test-Path $dir)) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
  }
  [System.IO.File]::WriteAllText($full, $content, $Utf8NoBom)
}

function Escape-Html($str) {
  if ($null -eq $str) { return "" }
  return [System.Net.WebUtility]::HtmlEncode([string]$str)
}

function Escape-Attr($str) {
  return (Escape-Html $str).Replace("'", "&#39;")
}

$cfg = Read-JsonUtf8 "config\site-config.json"
$cities = @(Read-JsonUtf8 "config\cities.json")
$content = Read-JsonUtf8 "config\content.json"

$SiteUrl = $cfg.seo.siteUrl.TrimEnd('/')
$SitemapUrls = New-Object System.Collections.Generic.List[string]
$Today = (Get-Date).ToString("yyyy-MM-dd")

# Generate runtime JS config from single source of truth
$runtimeObj = [ordered]@{
  brandName              = $cfg.brand.name
  whatsappNumber         = $cfg.contact.whatsappNumber
  whatsappDefaultMessage = $cfg.contact.whatsappDefaultMessage
  phoneDisplay           = $cfg.contact.phoneDisplay
  phoneHref              = $cfg.contact.phoneHref
  email                  = $cfg.contact.email
  formEndpoint           = $cfg.form.endpoint
}
$runtimeJs = "/* Auto-generated from config/site-config.json by build.ps1. Do not edit directly. */`nwindow.SHIVAM_VASTU_CONFIG = " + ($runtimeObj | ConvertTo-Json -Depth 4) + ";`n"
Write-TextUtf8 "assets\js\site-config.js" $runtimeJs

# Inline SVG Icons (explicit width/height prevents oversized rendering before/without CSS)
$IconPhone = '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.8 19.8 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.12 4.18 2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72c.12.9.33 1.78.63 2.62a2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.46-1.2a2 2 0 0 1 2.11-.45c.84.3 1.72.51 2.62.63A2 2 0 0 1 22 16.92z"/></svg>'
$IconWhatsApp = '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z"/></svg>'
$IconChevron = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="6 9 12 15 18 9"/></svg>'
$IconMenu = '<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="18" x2="21" y2="18"/></svg>'
$IconClose = '<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>'
$IconCheck = '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="20 6 9 17 4 12"/></svg>'
$IconArrow = '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><line x1="5" y1="12" x2="19" y2="12"/><polyline points="12 5 19 12 12 19"/></svg>'
$IconLotus = '<svg width="32" height="32" viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="1.25" aria-hidden="true"><path d="M20 4 C24 12 24 20 20 28 C16 20 16 12 20 4 Z"/><path d="M20 28 C13 24 8 18 7 11 C13 13 18 19 20 28 Z"/><path d="M20 28 C27 24 32 18 33 11 C27 13 22 19 20 28 Z"/><path d="M20 28 C11 28 5 24 3 19 C9 19 15 22 20 28 Z"/><path d="M20 28 C29 28 35 24 37 19 C31 19 25 22 20 28 Z"/><circle cx="20" cy="33" r="2"/></svg>'

$OrnamentDivider = "<div class=`"ornament-divider`" aria-hidden=`"true`">$IconLotus</div>"

function Build-WaHref($msg) {
  $encoded = [System.Uri]::EscapeDataString($msg)
  return "https://wa.me/$($cfg.contact.whatsappNumber)?text=$encoded"
}

function Build-LocalBusinessSchema($extraAreas) {
  $areas = @($cities | ForEach-Object { @{ "@type" = "City"; "name" = $_.name } })
  if ($extraAreas) { $areas = @($extraAreas) + $areas }
  $obj = [ordered]@{
    "@context"    = "https://schema.org"
    "@type"       = @("LocalBusiness", "ProfessionalService")
    "name"        = "$($cfg.brand.name) ($($cfg.brand.wordmarkHindi))"
    "alternateName" = $cfg.brand.name
    "description" = $cfg.seo.defaultDescription
    "url"         = "$SiteUrl/"
    "logo"        = "$SiteUrl/assets/images/shivam-vastu-logo.jpg"
    "image"       = "$SiteUrl/assets/images/hero-courtyard.jpg"
    "slogan"      = $cfg.brand.tagline
    "telephone"   = $cfg.contact.phoneHref
    "email"       = $cfg.contact.email
    "priceRange"  = $cfg.seo.priceRange
    "address"     = [ordered]@{
      "@type"           = "PostalAddress"
      "streetAddress"   = $cfg.contact.addressLine
      "addressLocality" = $cfg.contact.city
      "addressRegion"   = $cfg.contact.state
      "postalCode"      = $cfg.contact.postalCode
      "addressCountry"  = "IN"
    }
    "areaServed"  = $areas
    "openingHours" = "Mo-Sa 10:00-19:00"
    "serviceType" = @(
      "Vastu Shastra Consultation",
      "Residential Architecture",
      "Vastu-Compliant House Design",
      "Floor Plan Review",
      "Non-Demolition Vastu Remedies",
      "Interior Design"
    )
  }
  return ($obj | ConvertTo-Json -Depth 6 -Compress)
}

function Build-Header($activePath) {
  $vastuDd = ($content.vastuServices | ForEach-Object {
    "<li><a href=`"/vastu-shastra/$($_.slug)/`">$(Escape-Html $_.title)<span class=`"dd-hindi`">$(Escape-Html $_.titleHindi)</span></a></li>"
  }) -join "`n            "
  $archDd = ($content.architectureServices | ForEach-Object {
    "<li><a href=`"/architecture/$($_.slug)/`">$(Escape-Html $_.title)<span class=`"dd-hindi`">$(Escape-Html $_.titleHindi)</span></a></li>"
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

  $waHeader = Build-WaHref $cfg.contact.whatsappDefaultMessage

  return @"
  <a class="skip-link" href="#main-content">Skip to main content</a>
  <header class="site-header">
    <div class="site-header__inner">
      <a class="brand-lockup" href="/" aria-label="Shivam Vastu Home">
        <img class="brand-lockup__mark" src="/assets/images/shivam-vastu-mark.png" alt="Shivam Vastu arch emblem" width="46" height="46">
        <span class="brand-lockup__text">
          <span class="brand-lockup__hindi">$(Escape-Html $cfg.brand.wordmarkHindi)</span>
          <span class="brand-lockup__en">$(Escape-Html $cfg.brand.name)</span>
        </span>
      </a>

      <nav class="desktop-nav" aria-label="Main navigation">
        <div class="nav-item"><a class="nav-link" href="/"$(Aria-Current '/')>Home</a></div>
        <div class="nav-item nav-item--has-menu">
          <a class="nav-link" href="/vastu-shastra/"$(Aria-Current '/vastu-shastra/')>Vastu Shastra $IconChevron</a>
          <ul class="dropdown" aria-label="Vastu Shastra services">
            <li><a href="/vastu-shastra/">All Vastu Services<span class="dd-hindi">संपूर्ण वास्तु सेवाएँ</span></a></li>
            $vastuDd
          </ul>
        </div>
        <div class="nav-item nav-item--has-menu">
          <a class="nav-link" href="/architecture/"$(Aria-Current '/architecture/')>Architecture $IconChevron</a>
          <ul class="dropdown" aria-label="Architecture services">
            <li><a href="/architecture/">All Architecture Services<span class="dd-hindi">संपूर्ण वास्तुकला सेवाएँ</span></a></li>
            $archDd
          </ul>
        </div>
        <div class="nav-item"><a class="nav-link" href="/vastu-architecture/"$(Aria-Current '/vastu-architecture/')>Vastu + Architecture</a></div>
        <div class="nav-item"><a class="nav-link" href="/projects/"$(Aria-Current '/projects/')>Projects</a></div>
        <div class="nav-item"><a class="nav-link" href="/blog/"$(Aria-Current '/blog/')>Blog</a></div>
        <div class="nav-item"><a class="nav-link" href="/about/"$(Aria-Current '/about/')>About</a></div>
        <div class="nav-item"><a class="nav-link" href="/contact/"$(Aria-Current '/contact/')>Contact</a></div>
      </nav>

      <div class="header-actions">
        <a class="btn btn--outline-gold btn--sm" href="tel:$(Escape-Attr $cfg.contact.phoneHref)" aria-label="Call Shivam Vastu">$IconPhone<span>Call</span></a>
        <a class="btn btn--whatsapp btn--sm" href="$(Escape-Attr $waHeader)" data-wa-message="$(Escape-Attr $cfg.contact.whatsappDefaultMessage)" target="_blank" rel="noopener noreferrer" aria-label="Message Shivam Vastu on WhatsApp">$IconWhatsApp<span>WhatsApp</span></a>
      </div>

      <button class="menu-toggle" type="button" data-menu-open aria-expanded="false" aria-controls="mobile-drawer" aria-label="Open menu">
        $IconMenu
      </button>
    </div>
  </header>

  <div class="mobile-drawer" id="mobile-drawer" data-mobile-drawer aria-hidden="true" role="dialog" aria-modal="true" aria-label="Mobile navigation">
    <div class="mobile-drawer__panel">
      <div class="mobile-drawer__head">
        <span class="brand-lockup__hindi">$(Escape-Html $cfg.brand.wordmarkHindi)</span>
        <button class="menu-toggle" type="button" data-menu-close aria-label="Close menu">$IconClose</button>
      </div>
      <ul class="mobile-nav">
        <li><a href="/">Home</a></li>
        <li>
          <details>
            <summary>Vastu Shastra $IconChevron</summary>
            <ul class="mobile-subnav">
              <li><a href="/vastu-shastra/">Overview</a></li>
              $vastuMobile
            </ul>
          </details>
        </li>
        <li>
          <details>
            <summary>Architecture $IconChevron</summary>
            <ul class="mobile-subnav">
              <li><a href="/architecture/">Overview</a></li>
              $archMobile
            </ul>
          </details>
        </li>
        <li><a href="/vastu-architecture/">Vastu + Architecture</a></li>
        <li><a href="/projects/">Projects</a></li>
        <li><a href="/blog/">Blog &amp; Resources</a></li>
        <li><a href="/about/">About</a></li>
        <li><a href="/contact/">Contact</a></li>
      </ul>
      <div class="btn-row" style="flex-direction:column;align-items:stretch;">
        <a class="btn btn--gold" href="tel:$(Escape-Attr $cfg.contact.phoneHref)">$IconPhone<span>Call $(Escape-Html $cfg.contact.phoneDisplay)</span></a>
        <a class="btn btn--whatsapp" href="$(Escape-Attr $waHeader)" data-wa-message="$(Escape-Attr $cfg.contact.whatsappDefaultMessage)" target="_blank" rel="noopener noreferrer">$IconWhatsApp<span>Chat on WhatsApp</span></a>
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
          <a class="brand-lockup" href="/" style="margin-bottom:1rem;">
            <img class="brand-lockup__mark" src="/assets/images/shivam-vastu-mark.png" alt="Shivam Vastu emblem" width="52" height="52" loading="lazy">
            <span class="brand-lockup__text">
              <span class="brand-lockup__hindi" style="font-size:1.45rem;">$(Escape-Html $cfg.brand.wordmarkHindi)</span>
              <span class="brand-lockup__en">$(Escape-Html $cfg.brand.tagline)</span>
            </span>
          </a>
          <p style="font-size:0.92rem;max-width:340px;margin-bottom:1.2rem;">Integrated Vastu Shastra consultancy and B.Arch architectural design — creating calm, enduring spaces crafted with integrity.</p>
          <div class="btn-row">
            <a class="btn btn--outline-gold btn--sm" href="tel:$(Escape-Attr $cfg.contact.phoneHref)">$IconPhone<span>Call</span></a>
            <a class="btn btn--whatsapp btn--sm" href="$(Escape-Attr $waHref)" data-wa-message="$(Escape-Attr $waMessage)" target="_blank" rel="noopener noreferrer">$IconWhatsApp<span>WhatsApp</span></a>
          </div>
        </div>

        <div>
          <h3 class="footer-title">Services</h3>
          <ul class="footer-links">
            <li><a href="/vastu-shastra/">Vastu Shastra Consultancy</a></li>
            <li><a href="/architecture/">Architecture Services</a></li>
            <li><a href="/vastu-architecture/">Vastu + Architecture (Combined)</a></li>
            <li><a href="/vastu-shastra/existing-property-remedies/">No-Demolition Remedies</a></li>
            <li><a href="/vastu-shastra/online-vastu-consultation/">Online Vastu Consultation</a></li>
            <li><a href="/architecture/floor-plan-review/">Floor Plan Review</a></li>
          </ul>
        </div>

        <div>
          <h3 class="footer-title">Explore</h3>
          <ul class="footer-links">
            <li><a href="/projects/">Projects Portfolio</a></li>
            <li><a href="/blog/">Blog &amp; Resources</a></li>
            <li><a href="/about/">About &amp; Credentials</a></li>
            <li><a href="/contact/">Contact &amp; Enquiry</a></li>
          </ul>
          <h3 class="footer-title" style="margin-top:1.4rem;">Service Cities</h3>
          <ul class="footer-links">
            $cityLinks
          </ul>
        </div>

        <div>
          <h3 class="footer-title">Contact Studio</h3>
          <ul class="footer-links" style="gap:0.65rem;">
            <li><strong>Phone:</strong> <a href="tel:$(Escape-Attr $cfg.contact.phoneHref)">$(Escape-Html $cfg.contact.phoneDisplay)</a></li>
            <li><strong>Email:</strong> <a href="mailto:$(Escape-Attr $cfg.contact.email)">$(Escape-Html $cfg.contact.email)</a></li>
            <li><strong>Studio:</strong> $(Escape-Html $cfg.contact.addressLine), $(Escape-Html $cfg.contact.city)</li>
            <li><strong>Hours:</strong> $(Escape-Html $cfg.contact.officeHours)</li>
          </ul>
        </div>
      </div>

      <div class="footer-bottom">
        <span>&copy; $((Get-Date).Year) $(Escape-Html $cfg.brand.name) ($(Escape-Html $cfg.brand.wordmarkHindi)). All rights reserved.</span>
        <span>Hirawadi, Nashik &middot; Maharashtra</span>
      </div>
    </div>
  </footer>

  <a class="floating-wa" href="$(Escape-Attr $waHref)" data-wa-message="$(Escape-Attr $waMessage)" target="_blank" rel="noopener noreferrer" aria-label="Chat with Shivam Vastu on WhatsApp">
    $IconWhatsApp
    <span>WhatsApp</span>
    <span class="floating-wa__pulse" aria-hidden="true"></span>
  </a>

  <div id="sv-ai-bot" class="sv-bot"></div>

  <div class="mobile-dock" aria-label="Quick contact actions">
    <a class="mobile-dock__call" href="tel:$(Escape-Attr $cfg.contact.phoneHref)">$IconPhone<span>Call Now</span></a>
    <a class="mobile-dock__wa" href="$(Escape-Attr $waHref)" data-wa-message="$(Escape-Attr $waMessage)" target="_blank" rel="noopener noreferrer">$IconWhatsApp<span>WhatsApp</span></a>
  </div>
"@
}

function Build-FinalCta($heading, $copy, $waMsg) {
  $waHref = Build-WaHref $waMsg
  return @"
  <section class="section surface-maroon jali-accent">
    <div class="container container--narrow" style="text-align:center;">
      <span class="eyebrow">Begin with Clarity</span>
      <h2>$(Escape-Html $heading)</h2>
      $OrnamentDivider
      <p class="lead" style="margin-bottom:2rem;">$(Escape-Html $copy)</p>
      <div class="btn-row btn-row--center">
        <a class="btn btn--gold" href="/contact/">Schedule Consultation</a>
        <a class="btn btn--whatsapp" href="$(Escape-Attr $waHref)" data-wa-message="$(Escape-Attr $waMsg)" target="_blank" rel="noopener noreferrer">$IconWhatsApp<span>WhatsApp Us</span></a>
        <a class="btn btn--outline-gold" href="tel:$(Escape-Attr $cfg.contact.phoneHref)">$IconPhone<span>$(Escape-Html $cfg.contact.phoneDisplay)</span></a>
      </div>
    </div>
  </section>
"@
}

function Build-PageHero($eyebrow, $hindi, $h1, $lead, $crumbs) {
  $crumbItems = ($crumbs | ForEach-Object {
    if ($_.url) {
      "<li><a href=`"$($_.url)`">$(Escape-Html $_.label)</a></li>"
    } else {
      "<li aria-current=`"page`">$(Escape-Html $_.label)</li>"
    }
  }) -join "`n        "
  $hindiHtml = if ($hindi) { "<span class=`"page-hero__hindi`">$(Escape-Html $hindi)</span>" } else { "" }
  return @"
  <section class="page-hero jali-accent">
    <div class="container">
      <nav aria-label="Breadcrumb">
        <ol class="breadcrumb">
          $crumbItems
        </ol>
      </nav>
      <span class="eyebrow eyebrow--left">$(Escape-Html $eyebrow)</span>
      $hindiHtml
      <h1>$(Escape-Html $h1)</h1>
      <p class="lead" style="max-width:700px;">$(Escape-Html $lead)</p>
    </div>
  </section>
"@
}

function Render-Page($routePath, $title, $description, $bodyHtml, $extraJsonLd, $waMessage, $ogImage) {
  $canonical = "$SiteUrl$routePath"
  if (-not $SitemapUrls.Contains($canonical)) {
    $SitemapUrls.Add($canonical) | Out-Null
  }
  $img = if ($ogImage) { "$SiteUrl$ogImage" } else { "$SiteUrl$($cfg.seo.ogImage)" }
  $wa = if ($waMessage) { $waMessage } else { $cfg.contact.whatsappDefaultMessage }

  $localSchema = Build-LocalBusinessSchema $null
  $extraLdTag = if ($extraJsonLd) { "`n  <script type=`"application/ld+json`">$extraJsonLd</script>" } else { "" }

  $html = @"
<!doctype html>
<html lang="en-IN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$(Escape-Html $title)</title>
  <meta name="description" content="$(Escape-Attr $description)">
  <meta name="robots" content="index, follow">
  <link rel="canonical" href="$(Escape-Attr $canonical)">
  <link rel="icon" type="image/png" href="/assets/images/favicon.png">
  <meta name="theme-color" content="#7A1E24">

  <meta property="og:type" content="website">
  <meta property="og:locale" content="en_IN">
  <meta property="og:site_name" content="$(Escape-Attr $cfg.brand.name)">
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
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:ital,wght@0,500;0,600;0,700;1,500&family=Inter:wght@400;500;600;700&family=Noto+Sans+Devanagari:wght@400;500;600&family=Tiro+Devanagari+Hindi:ital@0;1&display=swap" rel="stylesheet">

  <link rel="stylesheet" href="/assets/css/tokens.css">
  <link rel="stylesheet" href="/assets/css/main.css">
  <link rel="stylesheet" href="/assets/css/motion.css">
  <link rel="stylesheet" href="/assets/css/widgets.css">
  <link rel="stylesheet" href="/assets/css/responsive.css">

  <script type="application/ld+json">$localSchema</script>$extraLdTag
</head>
<body>
$(Build-Header $routePath)
  <main id="main-content">
$bodyHtml
  </main>
$(Build-Footer $wa)
  <script src="/assets/js/site-config.js" defer></script>
  <script src="/assets/js/main.js" defer></script>
  <script src="/assets/js/ai-bot.js" defer></script>
</body>
</html>
"@

  $relFile = if ($routePath -eq "/") {
    "index.html"
  } else {
    ($routePath.Trim('/') -replace '/', '\') + "\index.html"
  }
  Write-TextUtf8 $relFile $html
}

function Build-BreadcrumbLd($crumbs) {
  $list = @()
  $i = 1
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
    [ordered]@{
      "@type"          = "Question"
      "name"           = $_.q
      "acceptedAnswer" = [ordered]@{ "@type" = "Answer"; "text" = $_.a }
    }
  })
  return ([ordered]@{ "@context" = "https://schema.org"; "@type" = "FAQPage"; "mainEntity" = $entities } | ConvertTo-Json -Depth 6 -Compress)
}

function Build-FaqHtml($faqs) {
  if (-not $faqs -or $faqs.Count -eq 0) { return "" }
  $items = ($faqs | ForEach-Object {
    "<details class=`"faq-item`"><summary>$(Escape-Html $_.q)</summary><p>$(Escape-Html $_.a)</p></details>"
  }) -join "`n          "
  return @"
  <section class="section surface-linen">
    <div class="container container--narrow">
      <div class="section-header">
        <span class="eyebrow">Common Questions</span>
        <h2>Frequently Asked Questions</h2>
      </div>
      <div class="faq-list">
        $items
      </div>
    </div>
  </section>
"@
}

# ==========================================================================
# 1. HOME PAGE (/)
# ==========================================================================
$processHtml = ($content.processSteps | ForEach-Object {
  "<article class=`"step-card reveal`"><span class=`"step-card__num`">$(Escape-Html $_.number)</span><h3>$(Escape-Html $_.title)</h3><p style=`"color:var(--text-secondary);font-size:0.95rem;`">$(Escape-Html $_.desc)</p></article>"
}) -join "`n        "

$testimonialsHtml = ($content.testimonials | ForEach-Object {
  "<article class=`"quote-card reveal`"><span class=`"quote-card__mark`" aria-hidden=`"true`">&ldquo;</span><blockquote>$(Escape-Html $_.quote)</blockquote><div class=`"quote-card__author`">$(Escape-Html $_.author)</div><div class=`"quote-card__meta`">$(Escape-Html $_.role) &middot; $(Escape-Html $_.location)</div></article>"
}) -join "`n        "

$cityCardsHtml = ($cities | ForEach-Object {
  "<a class=`"city-pill reveal`" href=`"/vastu-consultant-in/$($_.slug)/`"><span class=`"city-pill__hindi`">$(Escape-Html $_.nameHindi)</span><span class=`"city-pill__name`">$(Escape-Html $_.name)</span><span class=`"city-pill__state`">$(Escape-Html $_.state)</span></a>"
}) -join "`n        "

$featuredProjectsHtml = ($content.projects | Select-Object -First 3 | ForEach-Object {
  @"
        <article class="card reveal">
          <div class="card__media">
            <img src="$($_.image)" alt="$(Escape-Attr $_.imageAlt)" width="800" height="600" loading="lazy">
          </div>
          <div class="card__body">
            <span class="card__tag">$(Escape-Html $_.categoryLabel)</span>
            <h3 class="card__title">$(Escape-Html $_.title)</h3>
            <p class="card__text">$(Escape-Html $_.summary)</p>
            <a class="card__link" href="/projects/">View Portfolio $IconArrow</a>
          </div>
        </article>
"@
}) -join "`n"

$homeBody = @"
  <section class="hero">
    <img class="hero__bg" src="/assets/images/hero-courtyard.jpg" alt="Sunlit Indian heritage courtyard seen through a deep maroon arch" width="1600" height="900" fetchpriority="high">
    <div class="hero__overlay" aria-hidden="true"></div>
    <div class="container">
      <div class="hero__grid">
        <div>
          <span class="eyebrow eyebrow--left">B.Arch Architect &amp; Vastu Consultant</span>
          <span class="hero__wordmark">$(Escape-Html $cfg.brand.wordmarkHindi)</span>
          <h1 class="hero__title">Spaces Aligned in <span>Harmony</span> &amp; Built with Discipline</h1>
          <p class="hero__tagline">$(Escape-Html $cfg.brand.tagline) &middot; $(Escape-Html $cfg.brand.taglineHindi)</p>
          <p class="hero__lead">Shivam Vastu unites formal B.Arch architecture with calm, non-superstitious Vastu Shastra consultancy — guiding residences, offices, and industrial spaces from initial plot study to enduring built reality.</p>
          <div class="btn-row">
            <a class="btn btn--gold" href="/contact/?service=vastu">Book Vastu Consultation</a>
            <a class="btn btn--outline-gold" href="/contact/?service=architecture">Start Your Architecture Project</a>
          </div>
        </div>
        <div class="hero__logo-showcase">
          <div class="logo-medallion">
            <img src="/assets/images/shivam-vastu-logo-hero.jpg" alt="Shivam Vastu official logo featuring arched floral motif, Devanagari wordmark, and Crafted with Integrity tagline" width="720" height="720">
          </div>
        </div>
      </div>
    </div>
  </section>

  <section class="trust-strip" aria-label="Studio pillars">
    <div class="container">
      <div class="trust-strip__grid">
        <div><span class="trust-strip__value">B.Arch + Vastu</span><span class="trust-strip__label">Two Disciplines, One Studio</span></div>
        <div><span class="trust-strip__value">Zero Demolition</span><span class="trust-strip__label">Practical Existing-Home Remedies</span></div>
        <div><span class="trust-strip__value">CAD Precision</span><span class="trust-strip__label">True-North Plan Analysis</span></div>
        <div><span class="trust-strip__value">Pan-India &amp; Global</span><span class="trust-strip__label">On-Site &amp; Online Consultations</span></div>
      </div>
    </div>
  </section>

  <section class="section surface-cream">
    <div class="container">
      <div class="section-header">
        <span class="eyebrow">Our Expertise</span>
        <h2>Thoughtful Services Across Vastu &amp; Architecture</h2>
        $OrnamentDivider
        <p class="lead">Choose standalone Vastu counsel, complete B.Arch design, or bring both together seamlessly from Day One.</p>
      </div>
      <div class="grid grid--3">
        <article class="card reveal">
          <div class="card__media">
            <img src="/assets/images/service-vastu.jpg" alt="Brass Vastu compass on a cream architectural floor plan" width="800" height="600" loading="lazy">
          </div>
          <div class="card__body">
            <span class="card__tag">Service Line 01</span>
            <h3 class="card__title">Vastu Shastra Consultancy</h3>
            <span class="card__hindi">वास्तु शास्त्र परामर्श</span>
            <p class="card__text">Residential, commercial, industrial, plot analysis, online reviews, and calm non-demolition remedies grounded in honest directional mapping.</p>
            <a class="card__link" href="/vastu-shastra/">Explore Vastu Services $IconArrow</a>
          </div>
        </article>

        <article class="card reveal">
          <div class="card__media">
            <img src="/assets/images/service-architecture.jpg" alt="Modern Indian residence with cream stone and arched jali screens at dusk" width="800" height="600" loading="lazy">
          </div>
          <div class="card__body">
            <span class="card__tag">Service Line 02</span>
            <h3 class="card__title">Architecture Services</h3>
            <span class="card__hindi">वास्तुकला एवं डिज़ाइन</span>
            <p class="card__text">B.Arch residential and commercial architecture, interiors, elevations, working drawings, and independent floor plan reviews.</p>
            <a class="card__link" href="/architecture/">Explore Architecture $IconArrow</a>
          </div>
        </article>

        <article class="card reveal" style="border-top-width:4px;">
          <div class="card__media">
            <img src="/assets/images/service-combined.svg" alt="Translucent Vastu zoning grid aligned over a residential architectural floor plan" width="800" height="600" loading="lazy">
          </div>
          <div class="card__body">
            <span class="card__tag">Signature Differentiator</span>
            <h3 class="card__title">Vastu + Architecture</h3>
            <span class="card__hindi">वास्तु एवं वास्तुकला का संगम</span>
            <p class="card__text">Our flagship integrated offer: one architect-led drawing set harmonizing daylight, airflow, structural elegance, and Vastu alignment simultaneously.</p>
            <a class="card__link" href="/vastu-architecture/">See How It Works $IconArrow</a>
          </div>
        </article>
      </div>
    </div>
  </section>

  <section class="section surface-maroon jali-accent">
    <div class="container">
      <div class="split">
        <div class="reveal">
          <span class="eyebrow eyebrow--left">Why Shivam Vastu</span>
          <h2 style="color:var(--sv-gold-200);">When Vastu &amp; Architecture Speak One Language</h2>
          <hr class="gold-rule gold-rule--left">
          <p class="lead">Most friction in Indian homebuilding begins when a finished floor plan is sent to a separate Vastu advisor after columns and stairs are fixed. Shivam Vastu solves this at the drawing board.</p>
          <ul class="value-list">
            <li>$IconCheck<span><strong>No Conflicting Revisions:</strong> One coordinated plan balancing orientation, plumbing risers, daylight, and family comfort.</span></li>
            <li>$IconCheck<span><strong>Modern, Not Dated:</strong> Classical Vastu harmony expressed through clean contemporary proportions and warm natural materials.</span></li>
            <li>$IconCheck<span><strong>Integrity Over Fear:</strong> Clear, transparent explanations — never fear-driven advice or unnecessary demolition.</span></li>
            <li>$IconCheck<span><strong>B.Arch Technical Rigor:</strong> Practical CAD drawings ready for structural consultants, municipal filings, and site execution.</span></li>
          </ul>
          <div class="btn-row">
            <a class="btn btn--gold" href="/vastu-architecture/">Explore Vastu + Architecture</a>
            <a class="btn btn--outline-gold" href="/architecture/floor-plan-review/">Request Plan Review</a>
          </div>
        </div>
        <div class="arch-frame reveal">
          <div class="arch-frame__inner" style="aspect-ratio:4/5;">
            <img src="/assets/images/project-villa.jpg" alt="Contemporary Vastu-compliant Indian courtyard villa with arched colonnade" width="800" height="1000" loading="lazy">
          </div>
        </div>
      </div>
    </div>
  </section>

  <section class="section surface-cream">
    <div class="container">
      <div class="section-header">
        <span class="eyebrow">How We Work</span>
        <h2>A Calm, Transparent Four-Step Process</h2>
        $OrnamentDivider
      </div>
      <div class="grid grid--4">
        $processHtml
      </div>
    </div>
  </section>

  <section class="section surface-linen">
    <div class="container">
      <div class="section-header">
        <span class="eyebrow">Selected Concepts</span>
        <h2>Featured Portfolio Preview</h2>
        <p class="lead">Concept placeholders below illustrate our visual direction until verified project photography is supplied.</p>
      </div>
      <div class="grid grid--3">
        $featuredProjectsHtml
      </div>
      <div style="text-align:center;margin-top:2.5rem;">
        <a class="btn btn--outline-maroon" href="/projects/">View All Projects</a>
      </div>
    </div>
  </section>

  <section class="section surface-maroon jali-accent">
    <div class="container">
      <div class="section-header">
        <span class="eyebrow">Client Reflections</span>
        <h2>Voices of Trust</h2>
        <p class="lead">Sample Indian client testimonials from Nashik, Mumbai, and Pune — verify or replace with published client reviews in <code>config/content.json</code>.</p>
      </div>
      <div class="grid grid--4">
        $testimonialsHtml
      </div>
    </div>
  </section>

  <section class="section surface-cream">
    <div class="container">
      <div class="section-header">
        <span class="eyebrow">Service Locations</span>
        <h2>Vastu &amp; Architecture Across India &amp; Online</h2>
        <p class="lead">Visit our dedicated city pages or schedule a structured online consultation from anywhere in the world.</p>
      </div>
      <div class="city-grid">
        $cityCardsHtml
      </div>
    </div>
  </section>

$(Build-FaqHtml $content.homeFaqs)

$(Build-FinalCta "Ready to Design a Calm, Harmonious Space?" "Share your plot dimensions, existing floor plan, or renovation goals for a clear, honest consultation with Shivam Vastu." "Namaste Shivam Vastu, I would like to book a consultation for my project.")
"@

Render-Page "/" $cfg.seo.defaultTitle $cfg.seo.defaultDescription $homeBody (Build-FaqLd $content.homeFaqs) $cfg.contact.whatsappDefaultMessage "/assets/images/hero-courtyard.jpg"

# ==========================================================================
# 2. VASTU SHASTRA OVERVIEW + 6 SUBPAGES
# ==========================================================================
$vastuCards = ($content.vastuServices | ForEach-Object {
  @"
        <article class="card reveal">
          <div class="card__media">
            <img src="$($_.image)" alt="$(Escape-Attr $_.imageAlt)" width="800" height="600" loading="lazy">
          </div>
          <div class="card__body">
            <span class="card__tag">Vastu Shastra</span>
            <h3 class="card__title">$(Escape-Html $_.title)</h3>
            <span class="card__hindi">$(Escape-Html $_.titleHindi)</span>
            <p class="card__text">$(Escape-Html $_.shortDesc)</p>
            <a class="card__link" href="/vastu-shastra/$($_.slug)/">Learn More $IconArrow</a>
          </div>
        </article>
"@
}) -join "`n"

$vastuOverviewBody = @"
$(Build-PageHero "Service Line 01" "वास्तु शास्त्र परामर्श" "Vastu Shastra Consultancy" "Practical, honest Vastu planning services for homes, workplaces, factories, and land — grounded in verified directional readings and architectural clarity." @(@{label="Home";url="/"},@{label="Vastu Shastra"}))
  <section class="section surface-cream">
    <div class="container">
      <div class="grid grid--3">
        $vastuCards
      </div>
    </div>
  </section>
$(Build-FinalCta "Need a Practical Vastu Evaluation?" "Whether you are shortlisting a plot, buying a flat, or seeking non-demolition remedies, we begin with calm clarity." "Namaste Shivam Vastu, I would like to enquire about Vastu Shastra consultancy.")
"@

Render-Page "/vastu-shastra/" "Vastu Shastra Consultant & Planning Services | Shivam Vastu" "Residential, commercial, industrial Vastu Shastra consultancy, plot analysis, online reviews, and remedies without demolition by Shivam Vastu." $vastuOverviewBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Vastu Shastra";url="/vastu-shastra/"})) "Namaste Shivam Vastu, I would like to enquire about Vastu Shastra services." "/assets/images/service-vastu.jpg"

foreach ($svc in $content.vastuServices) {
  $delivHtml = ($svc.deliverables | ForEach-Object { "<li>$IconCheck<span>$(Escape-Html $_)</span></li>" }) -join "`n            "
  $idealHtml = ($svc.idealFor | ForEach-Object { "<li>$IconCheck<span>$(Escape-Html $_)</span></li>" }) -join "`n            "
  $waMsg = "Namaste Shivam Vastu, I would like to enquire about $($svc.title)."
  $waHref = Build-WaHref $waMsg
  $crumbs = @(@{label="Home";url="/"},@{label="Vastu Shastra";url="/vastu-shastra/"},@{label=$svc.title})
  $svcBody = @"
$(Build-PageHero "Vastu Shastra" $svc.titleHindi $svc.title $svc.shortDesc $crumbs)
  <section class="section surface-cream">
    <div class="container">
      <div class="split">
        <div>
          <span class="eyebrow eyebrow--left">Overview</span>
          <h2 style="color:var(--sv-maroon-700);">Calm, Architectural Approach</h2>
          <p class="lead" style="margin-bottom:1.5rem;">$(Escape-Html $svc.intro)</p>
          <h3 style="color:var(--sv-maroon-700);margin-top:2rem;">What You Receive</h3>
          <ul class="value-list">$delivHtml</ul>
          <h3 style="color:var(--sv-maroon-700);">Ideal For</h3>
          <ul class="value-list">$idealHtml</ul>
          <div class="btn-row">
            <a class="btn btn--maroon" href="/contact/?service=$([System.Uri]::EscapeDataString($svc.title))">Enquire for $(Escape-Html $svc.title)</a>
            <a class="btn btn--whatsapp" href="$(Escape-Attr $waHref)" data-wa-message="$(Escape-Attr $waMsg)" target="_blank" rel="noopener noreferrer">$IconWhatsApp<span>WhatsApp</span></a>
          </div>
        </div>
        <div class="arch-frame">
          <div class="arch-frame__inner" style="aspect-ratio:4/5;">
            <img src="$($svc.image)" alt="$(Escape-Attr $svc.imageAlt)" width="800" height="1000" loading="lazy">
          </div>
        </div>
      </div>
    </div>
  </section>
$(Build-FaqHtml $svc.faqs)
$(Build-FinalCta "Discuss Your $($svc.title) Requirement" "Share your floor plan or property details on WhatsApp or via our enquiry form for a structured consultation." $waMsg)
"@
  Render-Page "/vastu-shastra/$($svc.slug)/" $svc.metaTitle $svc.metaDescription $svcBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Vastu Shastra";url="/vastu-shastra/"},@{label=$svc.title;url="/vastu-shastra/$($svc.slug)/"})) $waMsg $svc.image
}

# ==========================================================================
# 3. ARCHITECTURE OVERVIEW + 6 SUBPAGES
# ==========================================================================
$archCards = ($content.architectureServices | ForEach-Object {
  @"
        <article class="card reveal">
          <div class="card__media">
            <img src="$($_.image)" alt="$(Escape-Attr $_.imageAlt)" width="800" height="600" loading="lazy">
          </div>
          <div class="card__body">
            <span class="card__tag">Architecture</span>
            <h3 class="card__title">$(Escape-Html $_.title)</h3>
            <span class="card__hindi">$(Escape-Html $_.titleHindi)</span>
            <p class="card__text">$(Escape-Html $_.shortDesc)</p>
            <a class="card__link" href="/architecture/$($_.slug)/">Learn More $IconArrow</a>
          </div>
        </article>
"@
}) -join "`n"

$archOverviewBody = @"
$(Build-PageHero "Service Line 02" "वास्तुकला एवं डिज़ाइन" "Architecture Services" "Formal B.Arch architectural design balancing natural light, cross-ventilation, structural discipline, timeless elevations, and seamless Vastu harmony." @(@{label="Home";url="/"},@{label="Architecture"}))
  <section class="section surface-cream">
    <div class="container">
      <div class="grid grid--3">
        $archCards
      </div>
    </div>
  </section>
$(Build-FinalCta "Starting a New Build or Renovation?" "Partner with a B.Arch practitioner who brings together enduring design and spatial harmony from the very first sketch." "Namaste Shivam Vastu, I would like to start an architecture project.")
"@

Render-Page "/architecture/" "Architecture Services by B.Arch Architect | Shivam Vastu" "Residential architecture, Vastu-compliant house design, interior design, commercial architecture, floor plan reviews, and elevation renovations." $archOverviewBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Architecture";url="/architecture/"})) "Namaste Shivam Vastu, I would like to enquire about Architecture services." "/assets/images/service-architecture.jpg"

foreach ($svc in $content.architectureServices) {
  $delivHtml = ($svc.deliverables | ForEach-Object { "<li>$IconCheck<span>$(Escape-Html $_)</span></li>" }) -join "`n            "
  $idealHtml = ($svc.idealFor | ForEach-Object { "<li>$IconCheck<span>$(Escape-Html $_)</span></li>" }) -join "`n            "
  $waMsg = "Namaste Shivam Vastu, I would like to enquire about $($svc.title)."
  $waHref = Build-WaHref $waMsg
  $crumbs = @(@{label="Home";url="/"},@{label="Architecture";url="/architecture/"},@{label=$svc.title})
  $svcBody = @"
$(Build-PageHero "Architecture" $svc.titleHindi $svc.title $svc.shortDesc $crumbs)
  <section class="section surface-cream">
    <div class="container">
      <div class="split">
        <div>
          <span class="eyebrow eyebrow--left">Overview</span>
          <h2 style="color:var(--sv-maroon-700);">Disciplined Design, Warm Livability</h2>
          <p class="lead" style="margin-bottom:1.5rem;">$(Escape-Html $svc.intro)</p>
          <h3 style="color:var(--sv-maroon-700);margin-top:2rem;">Deliverables</h3>
          <ul class="value-list">$delivHtml</ul>
          <h3 style="color:var(--sv-maroon-700);">Ideal For</h3>
          <ul class="value-list">$idealHtml</ul>
          <div class="btn-row">
            <a class="btn btn--maroon" href="/contact/?service=$([System.Uri]::EscapeDataString($svc.title))">Start This Project</a>
            <a class="btn btn--whatsapp" href="$(Escape-Attr $waHref)" data-wa-message="$(Escape-Attr $waMsg)" target="_blank" rel="noopener noreferrer">$IconWhatsApp<span>WhatsApp</span></a>
          </div>
        </div>
        <div class="arch-frame">
          <div class="arch-frame__inner" style="aspect-ratio:4/5;">
            <img src="$($svc.image)" alt="$(Escape-Attr $svc.imageAlt)" width="800" height="1000" loading="lazy">
          </div>
        </div>
      </div>
    </div>
  </section>
$(Build-FaqHtml $svc.faqs)
$(Build-FinalCta "Let Us Craft Your $($svc.title)" "Reach out with your plot size, city, and brief so we can outline the right scope and drawing schedule." $waMsg)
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
$(Build-PageHero "Signature Offer" "वास्तु एवं वास्तुकला का एकीकृत दृष्टिकोण" "Vastu + Architecture — Under One Roof" "The rarest advantage in Indian building design: working directly with a B.Arch architect and Vastu Shastra consultant from your very first line on paper." @(@{label="Home";url="/"},@{label="Vastu + Architecture"}))
  <section class="section surface-cream">
    <div class="container">
      <div class="split">
        <div>
          <span class="eyebrow eyebrow--left">Why Integration Matters</span>
          <h2 style="color:var(--sv-maroon-700);">One Vision, Zero Conflicting Advice</h2>
          <p class="lead">Traditional homebuilding splits two intertwined disciplines across two consultants. An architect prioritizes light, structure, and proportion; a separate Vastu advisor revises the plan afterward. The result is wasted space, delayed construction, and uneasy compromises.</p>
          <p>At Shivam Vastu, every grid, wall, courtyard, window, and material finish emerges from a single disciplined process — delivering timeless architecture that is effortlessly Vastu-aligned.</p>
          <div class="btn-row" style="margin-top:1.75rem;">
            <a class="btn btn--maroon" href="/contact/?service=Vastu+%2B+Architecture+(Combined)">Book Combined Consultation</a>
            <a class="btn btn--outline-maroon" href="/architecture/vastu-compliant-house-design/">View House Design Scope</a>
          </div>
        </div>
        <div class="arch-frame">
          <div class="arch-frame__inner" style="aspect-ratio:4/3;">
            <img src="/assets/images/service-combined.svg" alt="Vastu directional vellum aligned harmoniously over architectural floor plan" width="800" height="600" loading="lazy">
          </div>
        </div>
      </div>
    </div>
  </section>

  <section class="section surface-linen">
    <div class="container">
      <div class="section-header">
        <span class="eyebrow">Side-by-Side Comparison</span>
        <h2>Separate Consultants vs. Integrated Studio</h2>
      </div>
      <div class="compare-wrap">
        <table class="compare-table">
          <thead>
            <tr>
              <th scope="col">Dimension</th>
              <th scope="col">Separate Architect &amp; Vastu Advisor</th>
              <th scope="col">Shivam Vastu Integrated Approach</th>
            </tr>
          </thead>
          <tbody>
            $compareRows
          </tbody>
        </table>
      </div>
    </div>
  </section>

  <section class="section surface-cream">
    <div class="container">
      <div class="section-header">
        <span class="eyebrow">Integrated Workflow</span>
        <h2>Step-by-Step: From Plot to Handover</h2>
        $OrnamentDivider
      </div>
      <div class="grid grid--4">
        $processHtml
      </div>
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
          <div class="card__media">
            <img src="$($_.image)" alt="$(Escape-Attr $_.imageAlt)" width="800" height="600" loading="lazy">
          </div>
          <div class="card__body">
            <span class="card__tag">$(Escape-Html $_.categoryLabel)</span>
            <h2 class="card__title">$(Escape-Html $_.title)</h2>
            <p class="card__text">$(Escape-Html $_.summary)</p>
            <p style="font-size:0.84rem;color:var(--text-accent-light);margin-top:auto;"><strong>$(Escape-Html $_.location)</strong> &middot; $(Escape-Html $_.area) &middot; $(Escape-Html $_.year)</p>
          </div>
        </article>
"@
}) -join "`n"

$projectsBody = @"
$(Build-PageHero "Portfolio" "प्रोजेक्ट्स एवं कार्य झलक" "Selected Projects" "Filter through sample Vastu Shastra audits, architectural commissions, and integrated Vastu + Architecture concepts." @(@{label="Home";url="/"},@{label="Projects"}))
  <section class="section surface-cream">
    <div class="container">
      <div class="notice-banner" style="margin-bottom:2rem;">
        <strong>Placeholder Notice:</strong> The project cards below display bespoke architectural concept visuals and sample metadata. Replace entries in <code>config/content.json</code> with verified completed project photographs, areas, and cities before launch.
      </div>
      <div class="filter-bar" role="group" aria-label="Filter projects by category" data-filter-group="projects">
        <button class="filter-btn" type="button" data-filter="all" aria-pressed="true">All Work</button>
        <button class="filter-btn" type="button" data-filter="vastu" aria-pressed="false">Vastu Shastra</button>
        <button class="filter-btn" type="button" data-filter="architecture" aria-pressed="false">Architecture</button>
        <button class="filter-btn" type="button" data-filter="combined" aria-pressed="false">Vastu + Architecture</button>
      </div>
      <p data-filter-count="projects" aria-live="polite" style="text-align:center;color:var(--text-secondary);font-size:0.88rem;margin-top:-1.5rem;margin-bottom:2rem;">Showing $($content.projects.Count) items</p>
      <div class="grid grid--3" data-filter-target="projects">
        $projectCards
      </div>
    </div>
  </section>
$(Build-FinalCta "Envisioning Your Own Residence or Office?" "Share your brief and let us create a space tailored to your plot, lifestyle, and goals." "Namaste Shivam Vastu, I explored your projects portfolio and would like to discuss my project.")
"@

Render-Page "/projects/" "Vastu & Architecture Portfolio Projects | Shivam Vastu" "Explore Shivam Vastu portfolio projects spanning residential Vastu consultancy, B.Arch architecture, interiors, elevations, and integrated designs." $projectsBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Projects";url="/projects/"})) "Namaste Shivam Vastu, I would like to discuss a project similar to your portfolio." "/assets/images/project-villa.jpg"

# ==========================================================================
# 6. BLOG / RESOURCES (/blog/ + 3 articles)
# ==========================================================================
$blogCards = ($content.blogPosts | ForEach-Object {
  $catSlug = ($_.category.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
  @"
        <article class="card reveal" data-category="$catSlug">
          <div class="card__media">
            <img src="$($_.image)" alt="$(Escape-Attr $_.imageAlt)" width="800" height="600" loading="lazy">
          </div>
          <div class="card__body">
            <span class="card__tag">$(Escape-Html $_.category) &middot; $(Escape-Html $_.readTime)</span>
            <h2 class="card__title">$(Escape-Html $_.title)</h2>
            <span class="card__hindi">$(Escape-Html $_.titleHindi)</span>
            <p class="card__text">$(Escape-Html $_.excerpt)</p>
            <a class="card__link" href="/blog/$($_.slug)/">Read Article $IconArrow</a>
          </div>
        </article>
"@
}) -join "`n"

$blogBody = @"
$(Build-PageHero "Journal & Resources" "ज्ञान एवं मार्गदर्शन" "Vastu & Architecture Resources" "Calm, practical guides answering common questions about Vastu tips, non-demolition remedies, and integrated home design." @(@{label="Home";url="/"},@{label="Blog"}))
  <section class="section surface-cream">
    <div class="container">
      <div class="filter-bar" role="group" aria-label="Filter articles by category" data-filter-group="blog">
        <button class="filter-btn" type="button" data-filter="all" aria-pressed="true">All Articles</button>
        <button class="filter-btn" type="button" data-filter="vastu-tips" aria-pressed="false">Vastu Tips</button>
        <button class="filter-btn" type="button" data-filter="remedies-faqs" aria-pressed="false">Remedies &amp; FAQs</button>
        <button class="filter-btn" type="button" data-filter="vastu-architecture" aria-pressed="false">Vastu + Architecture</button>
      </div>
      <div class="grid grid--3" data-filter-target="blog">
        $blogCards
      </div>
    </div>
  </section>
$(Build-FinalCta "Have a Specific Vastu or Design Question?" "Send us your question directly — we respond calmly and clearly without jargon." "Namaste Shivam Vastu, I read your blog and have a question about my home.")
"@

Render-Page "/blog/" "Vastu Tips & Architecture Resources Blog | Shivam Vastu" "Practical Vastu Shastra tips, non-demolition remedies guide, and architectural insights written calmly by Shivam Vastu." $blogBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Blog";url="/blog/"})) "Namaste Shivam Vastu, I have a question after reading your resources." "/assets/images/project-interior.jpg"

foreach ($post in $content.blogPosts) {
  $secHtml = ($post.sections | ForEach-Object {
    "<h2>$(Escape-Html $_.heading)</h2><p>$(Escape-Html $_.body)</p>"
  }) -join "`n      "
  $articleLd = ([ordered]@{
    "@context"      = "https://schema.org"
    "@type"         = "BlogPosting"
    "headline"      = $post.title
    "description"   = $post.metaDescription
    "datePublished" = $post.date
    "image"         = "$SiteUrl$($post.image)"
    "author"        = [ordered]@{ "@type" = "Organization"; "name" = $cfg.brand.name }
    "publisher"     = [ordered]@{ "@type" = "Organization"; "name" = $cfg.brand.name }
  } | ConvertTo-Json -Depth 5 -Compress)

  $postBody = @"
$(Build-PageHero $post.category $post.titleHindi $post.title "$($post.date) · $($post.readTime)" @(@{label="Home";url="/"},@{label="Blog";url="/blog/"},@{label=$post.title}))
  <section class="section surface-cream">
    <div class="container container--narrow">
      <div class="arch-frame" style="margin-bottom:2.5rem;">
        <div class="arch-frame__inner" style="aspect-ratio:16/9;">
          <img src="$($post.image)" alt="$(Escape-Attr $post.imageAlt)" width="1200" height="675">
        </div>
      </div>
      <article class="article-body">
        <p class="lead">$(Escape-Html $post.excerpt)</p>
        $secHtml
      </article>
      <div style="margin-top:3rem;padding-top:1.5rem;border-top:1px solid var(--border-subtle);display:flex;justify-content:space-between;flex-wrap:wrap;gap:1rem;">
        <a class="btn btn--outline-maroon" href="/blog/">&larr; Back to All Articles</a>
        <a class="btn btn--maroon" href="/contact/">Ask About Your Floor Plan</a>
      </div>
    </div>
  </section>
"@
  Render-Page "/blog/$($post.slug)/" $post.metaTitle $post.metaDescription $postBody $articleLd "Namaste Shivam Vastu, I read '$($post.title)' and would like to consult with you." $post.image
}

# ==========================================================================
# 7. ABOUT (/about/)
# ==========================================================================
$credCards = ($cfg.founder.credentials | ForEach-Object {
  "<div class=`"step-card`"><span class=`"card__tag`">$(Escape-Html $_.label)</span><p style=`"font-weight:600;color:var(--sv-maroon-900);margin:0;`">$(Escape-Html $_.value)</p></div>"
}) -join "`n        "
$teamCards = ($cfg.team | ForEach-Object {
  $photoRel = ($_.photo.TrimStart('/')) -replace '/', '\'
  $photoExists = Test-Path (Join-Path $Root $photoRel)
  $portraitInner = if ($photoExists) {
    "<img src=`"$($_.photo)`" alt=`"Portrait of $(Escape-Attr $_.name), $(Escape-Attr $_.role)`" width=`"400`" height=`"500`" loading=`"lazy`">"
  } else {
    "<div class=`"profile-card__placeholder`"><svg viewBox=`"0 0 24 24`" width=`"44`" height=`"44`" fill=`"none`" stroke=`"#F0D47E`" stroke-width=`"1.3`" aria-hidden=`"true`"><circle cx=`"12`" cy=`"8`" r=`"4`"/><path d=`"M4 20c1.5-4 14.5-4 16 0`"/></svg><span class=`"profile-card__initials`">$(Escape-Html $_.initials)</span><span class=`"profile-card__hint`">Photo Slot<br><code>$(Escape-Html ($_.photo.TrimStart('/')))</code></span></div>"
  }
  @"
        <article class="profile-card reveal">
          <div class="arch-frame profile-card__frame">
            <div class="arch-frame__inner profile-card__portrait">
              $portraitInner
            </div>
          </div>
          <span class="card__tag">$(Escape-Html $_.role)</span>
          <h3 style="color:var(--sv-maroon-700);margin-bottom:0.2rem;">$(Escape-Html $_.name)</h3>
          <span class="card__hindi">$(Escape-Html $_.roleHindi)</span>
          <p style="color:var(--text-secondary);margin:0;max-width:420px;">$(Escape-Html $_.summary)</p>
        </article>
"@
}) -join "`n"
$bioHtml = ($cfg.founder.bioParagraphs | ForEach-Object { "<p>$(Escape-Html $_)</p>" }) -join "`n          "

$aboutBody = @"
$(Build-PageHero "About the Studio" "शिवम् वास्तु परिचय" "Crafted with Integrity" "Uniting Vastutadnya Vishwesh Muley and Architect Vagishwari Muley (B.Arch) in Hirawadi, Nashik." @(@{label="Home";url="/"},@{label="About"}))
  <section class="section surface-cream">
    <div class="container">
      <div class="notice-banner" style="margin-bottom:2.5rem;">
        <strong>Verification Note:</strong> University/year, Council of Architecture (COA) registration number, and classical Vastu lineage details marked in brackets are placeholders. Update them in <code>config/site-config.json</code> and re-run <code>build.ps1</code> before publishing live.
      </div>
      <div class="split">
        <div>
          <span class="eyebrow eyebrow--left">The Principals</span>
          <h2 style="color:var(--sv-maroon-700);">$(Escape-Html $cfg.founder.name)</h2>
          <p style="font-weight:600;color:var(--text-accent-light);margin-bottom:1.25rem;">$(Escape-Html $cfg.founder.title) &middot; Hirawadi, Nashik</p>
          $bioHtml
          <div class="btn-row" style="margin-top:1.75rem;">
            <a class="btn btn--maroon" href="/contact/">Connect with the Studio</a>
            <a class="btn btn--outline-maroon" href="/vastu-architecture/">Our Philosophy</a>
          </div>
        </div>
        <div class="arch-frame">
          <div class="arch-frame__inner" style="aspect-ratio:1/1;background:var(--sv-maroon-600);display:flex;align-items:center;justify-content:center;padding:1rem;">
            <img src="/assets/images/shivam-vastu-logo-hero.jpg" alt="Shivam Vastu emblem" width="720" height="720" style="object-fit:contain;">
          </div>
        </div>
      </div>

      <div style="margin-top:3.5rem;">
        <h2 style="color:var(--sv-maroon-700);text-align:center;margin-bottom:1.75rem;">Two Disciplines, Dedicated Leadership</h2>
        <div class="grid grid--2">
          $teamCards
        </div>
      </div>

      <div style="margin-top:4rem;">
        <h2 style="color:var(--sv-maroon-700);text-align:center;margin-bottom:2rem;">Qualifications &amp; Studio Details</h2>
        <div class="grid grid--4">
          $credCards
        </div>
      </div>
    </div>
  </section>
$(Build-FinalCta "Work Directly with Vishwesh & Vagishwari Muley" "Every floor plan and consultation receives calm, personal attention from our Hirawadi, Nashik studio." "Namaste Shivam Vastu, I would like to connect with Vishwesh Muley and Vagishwari Muley regarding a consultation.")
"@

Render-Page "/about/" "About Shivam Vastu | Vishwesh Muley & Vagishwari Muley | Nashik" "Meet Vastutadnya Vishwesh Muley and Architect Vagishwari Muley (B.Arch) at Shivam Vastu, Hirawadi, Nashik — uniting Vastu Shastra and architecture." $aboutBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="About";url="/about/"})) "Namaste Shivam Vastu, I would like to learn more about your studio in Hirawadi, Nashik." "/assets/images/shivam-vastu-logo.jpg"

# ==========================================================================
# 8. CONTACT (/contact/)
# ==========================================================================
$propOptions = ($cfg.form.propertyTypes | ForEach-Object { "<option value=`"$(Escape-Attr $_)`">$(Escape-Html $_)</option>" }) -join "`n                  "
$svcOptions = ($cfg.form.serviceOptions | ForEach-Object { "<option value=`"$(Escape-Attr $_)`">$(Escape-Html $_)</option>" }) -join "`n                  "
$cityListInline = ($cities | ForEach-Object { "<a class=`"city-pill`" href=`"/vastu-consultant-in/$($_.slug)/`"><span class=`"city-pill__hindi`">$(Escape-Html $_.nameHindi)</span><span class=`"city-pill__name`">$(Escape-Html $_.name)</span><span class=`"city-pill__state`">$(Escape-Html $_.state)</span></a>" }) -join "`n        "

$mapContent = if ($cfg.contact.mapEmbedUrl) {
  "<iframe src=`"$(Escape-Attr $cfg.contact.mapEmbedUrl)`" title=`"Shivam Vastu Studio Location Map`" loading=`"lazy`" referrerpolicy=`"no-referrer-when-downgrade`" allowfullscreen></iframe>"
} else {
  "<h3 style=`"color:var(--sv-maroon-700);margin-bottom:0.5rem;`">Studio Map Embed Placeholder</h3><p style=`"max-width:420px;margin:0;`">$(Escape-Html $cfg.contact.mapNote)</p>"
}

$contactWaHref = Build-WaHref $cfg.contact.whatsappDefaultMessage
$contactBody = @"
$(Build-PageHero "Get in Touch" "संपर्क एवं परामर्श" "Book Your Consultation" "Share your property details, city, and requirement. We respond promptly via phone, email, or WhatsApp." @(@{label="Home";url="/"},@{label="Contact"}))
  <section class="section surface-cream">
    <div class="container">
      <div class="split" style="align-items:start;">
        <div class="form-card">
          <h2 style="color:var(--sv-maroon-700);margin-bottom:0.5rem;">Enquiry Form</h2>
          <p style="color:var(--text-secondary);font-size:0.94rem;margin-bottom:1.5rem;">Fields marked with * are required. You can also connect instantly via WhatsApp.</p>
          <form data-enquiry-form novalidate>
            <div class="form-grid form-grid--2">
              <div class="field">
                <label for="f-name">Full Name *</label>
                <input id="f-name" name="name" type="text" autocomplete="name" required>
                <span class="field__error" data-error-for="name" aria-live="polite"></span>
              </div>
              <div class="field">
                <label for="f-phone">Phone / WhatsApp *</label>
                <input id="f-phone" name="phone" type="tel" autocomplete="tel" placeholder="+91 93265 93788" required>
                <span class="field__error" data-error-for="phone" aria-live="polite"></span>
              </div>
            </div>

            <div class="form-grid form-grid--2" style="margin-top:1rem;">
              <div class="field">
                <label for="f-city">City / Location *</label>
                <input id="f-city" name="city" type="text" autocomplete="address-level2" placeholder="e.g., Nashik, Mumbai, Pune" required>
                <span class="field__error" data-error-for="city" aria-live="polite"></span>
              </div>
              <div class="field">
                <label for="f-prop">Property Type *</label>
                <select id="f-prop" name="propertyType" required>
                  <option value="">Select property type</option>
                  $propOptions
                </select>
                <span class="field__error" data-error-for="propertyType" aria-live="polite"></span>
              </div>
            </div>

            <div class="field" style="margin-top:1rem;">
              <label for="f-service">Service Needed *</label>
              <select id="f-service" name="service" required>
                <option value="">Select a service</option>
                $svcOptions
              </select>
              <span class="field__error" data-error-for="service" aria-live="polite"></span>
            </div>

            <div class="field" style="margin-top:1rem;">
              <label for="f-msg">Tell Us About Your Project *</label>
              <textarea id="f-msg" name="message" placeholder="Plot size / built-up area, facing (if known), timeline, or whether you need a plan review or remedies..." required></textarea>
              <span class="field__error" data-error-for="message" aria-live="polite"></span>
            </div>

            <div style="margin-top:1.5rem;display:flex;flex-wrap:wrap;gap:0.75rem;align-items:center;">
              <button class="btn btn--gold" type="submit">Submit Enquiry</button>
              <a class="btn btn--whatsapp" href="$(Escape-Attr $contactWaHref)" data-wa-message="$(Escape-Attr $cfg.contact.whatsappDefaultMessage)" target="_blank" rel="noopener noreferrer">$IconWhatsApp<span>Quick WhatsApp</span></a>
            </div>
            <p style="font-size:0.8rem;color:var(--text-secondary);margin-top:0.85rem;">$(Escape-Html $cfg.form.demoNote)</p>
            <div class="form-status is-hidden" data-form-status tabindex="-1"></div>
          </form>
        </div>

        <div style="display:grid;gap:1.5rem;">
          <div class="step-card">
            <h3 style="margin-bottom:1rem;">Direct Studio Contact</h3>
            <ul class="value-list" style="margin:0 0 1.25rem;">
              <li>$IconPhone<span><strong>Phone:</strong> <a href="tel:$(Escape-Attr $cfg.contact.phoneHref)" style="color:var(--sv-maroon-700);font-weight:600;">$(Escape-Html $cfg.contact.phoneDisplay)</a></span></li>
              <li>$IconWhatsApp<span><strong>WhatsApp:</strong> <a href="$(Escape-Attr $contactWaHref)" target="_blank" rel="noopener noreferrer" style="color:var(--sv-whatsapp);font-weight:600;">Start click-to-chat</a></span></li>
              <li>$IconCheck<span><strong>Email:</strong> <a href="mailto:$(Escape-Attr $cfg.contact.email)" style="color:var(--sv-maroon-700);font-weight:600;">$(Escape-Html $cfg.contact.email)</a></span></li>
              <li>$IconCheck<span><strong>Address:</strong> $(Escape-Html $cfg.contact.addressLine), $(Escape-Html $cfg.contact.city), $(Escape-Html $cfg.contact.state) $(Escape-Html $cfg.contact.postalCode)</span></li>
              <li>$IconCheck<span><strong>Hours:</strong> $(Escape-Html $cfg.contact.officeHours)</span></li>
            </ul>
          </div>
          <div class="map-box">
            $mapContent
          </div>
        </div>
      </div>

      <div style="margin-top:4rem;">
        <div class="section-header">
          <span class="eyebrow">Service Areas</span>
          <h2>On-Site Cities &amp; Global Online Support</h2>
          <p class="lead">$(Escape-Html $cfg.serviceAreasSummary)</p>
        </div>
        <div class="city-grid">
          $cityListInline
        </div>
      </div>
    </div>
  </section>
"@

Render-Page "/contact/" "Contact Shivam Vastu | Book Vastu or Architecture Consultation" "Contact Shivam Vastu for residential, commercial, industrial Vastu Shastra consultations, B.Arch architectural design, and online floor plan reviews." $contactBody (Build-BreadcrumbLd @(@{label="Home";url="/"},@{label="Contact";url="/contact/"})) $cfg.contact.whatsappDefaultMessage "/assets/images/service-vastu.jpg"

# ==========================================================================
# 9. DATA-DRIVEN CITY LANDING PAGES (/vastu-consultant-in/<slug>/)
# ==========================================================================
foreach ($c in $cities) {
  $hoodsHtml = ($c.neighborhoods | ForEach-Object { "<li style=`"padding:0.45rem 0.9rem;border:1px solid var(--border-gold-soft);border-radius:999px;background:var(--sv-cream-50);font-size:0.9rem;`">$(Escape-Html $_)</li>" }) -join "`n          "
  $waCity = "Namaste Shivam Vastu, I am looking for a Vastu consultant / architect in $($c.name)."
  $waCityHref = Build-WaHref $waCity
  $cityLd = Build-LocalBusinessSchema @{ "@type" = "City"; "name" = $c.name }

  $cityBody = @"
$(Build-PageHero "City Consultation" "वास्तु परामर्श — $($c.nameHindi)" "Vastu Consultant in $($c.name)" "Integrated Vastu Shastra consultancy and B.Arch architectural design serving homes, apartments, offices, and industrial spaces across $($c.name), $($c.state)." @(@{label="Home";url="/"},@{label="Contact";url="/contact/"},@{label="Vastu Consultant in $($c.name)"}))
  <section class="section surface-cream">
    <div class="container">
      <div class="split">
        <div>
          <span class="eyebrow eyebrow--left">Serving $(Escape-Html $c.name)</span>
          <h2 style="color:var(--sv-maroon-700);">Calm Vastu &amp; Architectural Clarity in $(Escape-Html $c.name)</h2>
          <p class="lead">$(Escape-Html $c.localNote)</p>
          <p>$(Escape-Html $c.climateTip)</p>
          <div class="btn-row" style="margin-top:1.75rem;">
            <a class="btn btn--gold" href="/contact/">Book $(Escape-Html $c.name) Consultation</a>
            <a class="btn btn--whatsapp" href="$(Escape-Attr $waCityHref)" data-wa-message="$(Escape-Attr $waCity)" target="_blank" rel="noopener noreferrer">$IconWhatsApp<span>WhatsApp</span></a>
          </div>
        </div>
        <div class="arch-frame">
          <div class="arch-frame__inner" style="aspect-ratio:4/3;">
            <img src="/assets/images/project-villa.jpg" alt="Vastu-compliant modern Indian residence design available for clients in $(Escape-Attr $c.name)" width="800" height="600" loading="lazy">
          </div>
        </div>
      </div>

      <div style="margin-top:3.5rem;">
        <h3 style="color:var(--sv-maroon-700);margin-bottom:1rem;">Areas Served in $(Escape-Html $c.name)</h3>
        <ul style="list-style:none;padding:0;margin:0;display:flex;flex-wrap:wrap;gap:0.65rem;">
          $hoodsHtml
        </ul>
      </div>
    </div>
  </section>

  <section class="section surface-linen">
    <div class="container">
      <div class="section-header">
        <span class="eyebrow">Available Services</span>
        <h2>How We Help Clients in $(Escape-Html $c.name)</h2>
      </div>
      <div class="grid grid--3">
        <article class="card"><div class="card__body"><h3 class="card__title">Residential &amp; Apartment Vastu</h3><p class="card__text">Pre-purchase flat checks, independent bungalow layouts, and zero-demolition corrections tailored to urban $(Escape-Html $c.name) properties.</p><a class="card__link" href="/vastu-shastra/residential-vastu/">Explore $IconArrow</a></div></article>
        <article class="card"><div class="card__body"><h3 class="card__title">Vastu + Architecture Design</h3><p class="card__text">Full B.Arch home planning uniting daylight, passive cooling, and directional harmony from Day One.</p><a class="card__link" href="/vastu-architecture/">Explore $IconArrow</a></div></article>
        <article class="card"><div class="card__body"><h3 class="card__title">Floor Plan Review &amp; Online Audit</h3><p class="card__text">Fast CAD/PDF second opinions with annotated markups and live video walkthroughs before construction begins.</p><a class="card__link" href="/architecture/floor-plan-review/">Explore $IconArrow</a></div></article>
      </div>
    </div>
  </section>
$(Build-FinalCta "Looking for the Best Vastu Consultant in $($c.name)?" "Start with a calm, honest review of your floor plan, plot, or existing space." $waCity)
"@

  Render-Page "/vastu-consultant-in/$($c.slug)/" "Best Vastu Consultant in $($c.name) | Architect & Vastu | Shivam Vastu" "Consult Shivam Vastu for residential, commercial, industrial Vastu Shastra, floor plan reviews, and B.Arch house design in $($c.name), $($c.state)." $cityBody $cityLd $waCity "/assets/images/project-villa.jpg"
}

# ==========================================================================
# 10. SITEMAP.XML & ROBOTS.TXT
# ==========================================================================
$urlNodes = ($SitemapUrls | ForEach-Object {
  "  <url><loc>$(Escape-Html $_)</loc><lastmod>$Today</lastmod><changefreq>monthly</changefreq></url>"
}) -join "`n"
$sitemapXml = "<?xml version=`"1.0`" encoding=`"UTF-8`"?>`n<urlset xmlns=`"http://www.sitemaps.org/schemas/sitemap/0.9`">`n$urlNodes`n</urlset>`n"
Write-TextUtf8 "sitemap.xml" $sitemapXml

$robotsTxt = "User-agent: *`nAllow: /`nDisallow: /admin/`nDisallow: /api/`n`nSitemap: $SiteUrl/sitemap.xml`n"
Write-TextUtf8 "robots.txt" $robotsTxt

Write-Output "BUILD_COMPLETE: Generated $($SitemapUrls.Count) clean-URL pages, assets/js/site-config.js, sitemap.xml, and robots.txt."
