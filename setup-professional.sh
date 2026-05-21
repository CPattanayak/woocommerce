#!/bin/sh
set -e

echo ""
echo "╔══════════════════════════════════════════════╗"
echo "║   TechStore Pro - Professional WooCommerce   ║"
echo "╚══════════════════════════════════════════════╝"
echo ""

# ─────────────────────────────────────────────
# 1. CHILD THEME
# ─────────────────────────────────────────────
echo "[1/8] Creating TechStore Pro child theme..."

THEME_DIR="/var/www/html/wp-content/themes/techstore-pro"
mkdir -p "$THEME_DIR"

# style.css - child theme declaration + full design system
cat > "$THEME_DIR/style.css" << 'ENDCSS'
/*
Theme Name: TechStore Pro
Theme URI: http://localhost:8081
Description: Professional electronics store child theme for Storefront
Author: TechStore
Template: storefront
Version: 1.0.0
*/

/* ── DESIGN TOKENS ─────────────────────────────────────── */
:root {
  --primary:        #1a1a2e;
  --primary-light:  #16213e;
  --accent:         #e94560;
  --accent-hover:   #c73652;
  --gold:           #f5a623;
  --text:           #2d2d2d;
  --text-muted:     #6b7280;
  --bg:             #f8f9fa;
  --white:          #ffffff;
  --border:         #e5e7eb;
  --radius:         12px;
  --radius-sm:      8px;
  --shadow-sm:      0 2px 8px rgba(0,0,0,0.08);
  --shadow-md:      0 8px 32px rgba(0,0,0,0.12);
  --shadow-lg:      0 16px 48px rgba(0,0,0,0.18);
  --transition:     0.3s cubic-bezier(0.4,0,0.2,1);
  --font-main:      'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
  --font-display:   'Poppins', var(--font-main);
}

/* ── GOOGLE FONTS ──────────────────────────────────────── */
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Poppins:wght@600;700;800&display=swap');

/* ── RESET & BASE ──────────────────────────────────────── */
*, *::before, *::after { box-sizing: border-box; }

body {
  font-family: var(--font-main);
  color: var(--text);
  background: var(--bg);
  line-height: 1.6;
  -webkit-font-smoothing: antialiased;
}

a { color: var(--accent); transition: color var(--transition); }
a:hover { color: var(--accent-hover); }

img { max-width: 100%; height: auto; display: block; }

/* ── TYPOGRAPHY ────────────────────────────────────────── */
h1, h2, h3, h4, h5, h6 {
  font-family: var(--font-display);
  font-weight: 700;
  line-height: 1.2;
  color: var(--primary);
}

/* ── HEADER ────────────────────────────────────────────── */
.site-header {
  background: var(--primary) !important;
  padding: 0 !important;
  box-shadow: var(--shadow-md);
  position: sticky;
  top: 0;
  z-index: 1000;
}

.site-header .col-full {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 40px;
  min-height: 72px;
  max-width: 1400px;
  margin: 0 auto;
}

/* Logo */
.site-branding {
  display: flex;
  align-items: center;
  gap: 12px;
}

.site-title {
  font-family: var(--font-display) !important;
  font-size: 1.6rem !important;
  font-weight: 800 !important;
  letter-spacing: -0.5px;
}

.site-title a {
  color: var(--white) !important;
  text-decoration: none;
  display: flex;
  align-items: center;
  gap: 8px;
}

.site-title a::before {
  content: '⚡';
  font-size: 1.4rem;
}

.site-description {
  color: rgba(255,255,255,0.5) !important;
  font-size: 0.75rem !important;
  letter-spacing: 2px;
  text-transform: uppercase;
}

/* Navigation */
.main-navigation {
  display: flex;
  align-items: center;
}

.main-navigation ul {
  display: flex;
  gap: 4px;
  list-style: none;
  margin: 0;
  padding: 0;
}

.main-navigation ul li a {
  color: rgba(255,255,255,0.85) !important;
  font-size: 0.9rem;
  font-weight: 500;
  padding: 8px 16px;
  border-radius: var(--radius-sm);
  text-decoration: none;
  transition: all var(--transition);
  letter-spacing: 0.3px;
}

.main-navigation ul li a:hover,
.main-navigation ul li.current-menu-item a {
  color: var(--white) !important;
  background: rgba(255,255,255,0.12);
}

/* Header Cart */
.site-header-cart {
  display: flex;
  align-items: center;
}

.site-header-cart .cart-contents {
  color: var(--white) !important;
  background: rgba(255,255,255,0.1);
  padding: 8px 16px;
  border-radius: 50px;
  font-size: 0.85rem;
  font-weight: 600;
  text-decoration: none;
  display: flex;
  align-items: center;
  gap: 8px;
  transition: all var(--transition);
  border: 1px solid rgba(255,255,255,0.2);
}

.site-header-cart .cart-contents:hover {
  background: var(--accent);
  border-color: var(--accent);
}

.site-header-cart .amount {
  color: var(--gold) !important;
  font-weight: 700;
}

/* ── HERO BANNER ────────────────────────────────────────── */
.hero-banner {
  background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 50%, #0f3460 100%);
  color: var(--white);
  padding: 100px 40px;
  text-align: center;
  position: relative;
  overflow: hidden;
}

.hero-banner::before {
  content: '';
  position: absolute;
  top: -50%;
  left: -50%;
  width: 200%;
  height: 200%;
  background: radial-gradient(circle at 60% 40%, rgba(233,69,96,0.15) 0%, transparent 50%),
              radial-gradient(circle at 20% 80%, rgba(245,166,35,0.1) 0%, transparent 40%);
  animation: pulse 8s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% { transform: scale(1) rotate(0deg); }
  50% { transform: scale(1.05) rotate(3deg); }
}

.hero-banner .inner {
  position: relative;
  z-index: 1;
  max-width: 800px;
  margin: 0 auto;
}

.hero-banner .badge {
  display: inline-block;
  background: rgba(233,69,96,0.2);
  color: var(--accent);
  border: 1px solid rgba(233,69,96,0.4);
  padding: 6px 18px;
  border-radius: 50px;
  font-size: 0.8rem;
  font-weight: 600;
  letter-spacing: 2px;
  text-transform: uppercase;
  margin-bottom: 24px;
}

.hero-banner h1 {
  font-family: var(--font-display);
  font-size: clamp(2.5rem, 5vw, 4rem);
  font-weight: 800;
  color: var(--white);
  margin: 0 0 20px;
  line-height: 1.1;
}

.hero-banner h1 span {
  color: var(--accent);
}

.hero-banner p {
  font-size: 1.2rem;
  color: rgba(255,255,255,0.75);
  margin: 0 0 40px;
  max-width: 560px;
  margin-left: auto;
  margin-right: auto;
}

.hero-banner .hero-buttons {
  display: flex;
  gap: 16px;
  justify-content: center;
  flex-wrap: wrap;
}

.hero-btn-primary {
  background: var(--accent) !important;
  color: var(--white) !important;
  padding: 16px 40px !important;
  border-radius: 50px !important;
  font-size: 1rem !important;
  font-weight: 700 !important;
  text-decoration: none !important;
  transition: all var(--transition) !important;
  display: inline-flex;
  align-items: center;
  gap: 8px;
  box-shadow: 0 8px 24px rgba(233,69,96,0.4);
}

.hero-btn-primary:hover {
  background: var(--accent-hover) !important;
  transform: translateY(-2px);
  box-shadow: 0 12px 32px rgba(233,69,96,0.5) !important;
}

.hero-btn-secondary {
  background: transparent !important;
  color: var(--white) !important;
  padding: 15px 40px !important;
  border-radius: 50px !important;
  font-size: 1rem !important;
  font-weight: 600 !important;
  text-decoration: none !important;
  border: 2px solid rgba(255,255,255,0.4) !important;
  transition: all var(--transition) !important;
  display: inline-flex;
  align-items: center;
  gap: 8px;
}

.hero-btn-secondary:hover {
  border-color: var(--white) !important;
  background: rgba(255,255,255,0.1) !important;
}

.hero-stats {
  display: flex;
  justify-content: center;
  gap: 60px;
  margin-top: 70px;
  padding-top: 50px;
  border-top: 1px solid rgba(255,255,255,0.1);
}

.hero-stat .number {
  font-family: var(--font-display);
  font-size: 2rem;
  font-weight: 800;
  color: var(--white);
  display: block;
}

.hero-stat .label {
  font-size: 0.8rem;
  color: rgba(255,255,255,0.5);
  letter-spacing: 1px;
  text-transform: uppercase;
}

/* ── TRUST BAR ──────────────────────────────────────────── */
.trust-bar {
  background: var(--white);
  border-bottom: 1px solid var(--border);
  padding: 20px 40px;
}

.trust-bar .inner {
  max-width: 1200px;
  margin: 0 auto;
  display: flex;
  justify-content: space-around;
  align-items: center;
  flex-wrap: wrap;
  gap: 20px;
}

.trust-item {
  display: flex;
  align-items: center;
  gap: 12px;
  color: var(--text);
  font-size: 0.9rem;
  font-weight: 500;
}

.trust-item .icon {
  font-size: 1.5rem;
}

/* ── SECTION HEADINGS ───────────────────────────────────── */
.section-heading {
  text-align: center;
  margin-bottom: 50px;
  padding: 0 20px;
}

.section-heading .eyebrow {
  display: inline-block;
  color: var(--accent);
  font-size: 0.8rem;
  font-weight: 700;
  letter-spacing: 3px;
  text-transform: uppercase;
  margin-bottom: 12px;
}

.section-heading h2 {
  font-size: clamp(1.8rem, 3vw, 2.5rem);
  color: var(--primary);
  margin: 0 0 16px;
}

.section-heading p {
  color: var(--text-muted);
  font-size: 1.05rem;
  max-width: 560px;
  margin: 0 auto;
}

/* ── CATEGORY CARDS ─────────────────────────────────────── */
.category-section {
  padding: 80px 40px;
  background: var(--bg);
}

.category-section .inner {
  max-width: 1200px;
  margin: 0 auto;
}

.category-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
  gap: 24px;
}

.category-card {
  background: var(--white);
  border-radius: var(--radius);
  padding: 40px 24px 32px;
  text-align: center;
  text-decoration: none !important;
  transition: all var(--transition);
  border: 1px solid var(--border);
  box-shadow: var(--shadow-sm);
  display: block;
}

.category-card:hover {
  transform: translateY(-6px);
  box-shadow: var(--shadow-lg);
  border-color: var(--accent);
}

.category-card .cat-icon {
  font-size: 3rem;
  margin-bottom: 16px;
  display: block;
}

.category-card h3 {
  font-size: 1.1rem;
  color: var(--primary);
  margin: 0 0 8px;
}

.category-card p {
  font-size: 0.85rem;
  color: var(--text-muted);
  margin: 0;
}

/* ── WOOCOMMERCE PRODUCTS ───────────────────────────────── */
.woocommerce-page .site-main,
.woocommerce .site-main {
  max-width: 1400px;
  margin: 0 auto;
  padding: 60px 40px;
}

.products-section {
  padding: 80px 40px;
  background: var(--white);
}

.products-section .inner {
  max-width: 1400px;
  margin: 0 auto;
}

/* Product grid */
ul.products {
  display: grid !important;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)) !important;
  gap: 28px !important;
  list-style: none !important;
  margin: 0 !important;
  padding: 0 !important;
}

ul.products li.product {
  background: var(--white) !important;
  border-radius: var(--radius) !important;
  border: 1px solid var(--border) !important;
  overflow: hidden !important;
  transition: all var(--transition) !important;
  box-shadow: var(--shadow-sm) !important;
  margin: 0 !important;
  padding: 0 !important;
  display: flex !important;
  flex-direction: column !important;
}

ul.products li.product:hover {
  transform: translateY(-6px) !important;
  box-shadow: var(--shadow-lg) !important;
  border-color: rgba(233,69,96,0.3) !important;
}

/* Product image container */
ul.products li.product a img,
ul.products li.product .woocommerce-loop-product__link img {
  width: 100% !important;
  height: 240px !important;
  object-fit: cover !important;
  transition: transform var(--transition) !important;
}

ul.products li.product:hover img {
  transform: scale(1.04) !important;
}

/* Product image wrapper */
ul.products li.product .woocommerce-loop-product__link {
  display: block;
  overflow: hidden;
  position: relative;
}

/* Sale badge */
ul.products li.product .onsale {
  background: var(--accent) !important;
  color: var(--white) !important;
  border-radius: 4px !important;
  font-size: 0.75rem !important;
  font-weight: 700 !important;
  padding: 4px 10px !important;
  letter-spacing: 0.5px;
  top: 12px !important;
  left: 12px !important;
}

/* Product info */
ul.products li.product .woocommerce-loop-product__title,
ul.products li.product h2 {
  font-family: var(--font-display) !important;
  font-size: 1rem !important;
  font-weight: 600 !important;
  color: var(--primary) !important;
  padding: 16px 20px 4px !important;
  margin: 0 !important;
  line-height: 1.4 !important;
}

ul.products li.product .price {
  padding: 0 20px 4px !important;
  font-size: 1.1rem !important;
  font-weight: 700 !important;
  color: var(--accent) !important;
}

ul.products li.product .price del {
  color: var(--text-muted) !important;
  font-size: 0.9rem !important;
  font-weight: 400 !important;
}

ul.products li.product .star-rating {
  padding: 0 20px 8px !important;
  font-size: 0.8rem !important;
}

/* Add to Cart button */
ul.products li.product .button,
ul.products li.product .add_to_cart_button {
  margin: auto 20px 20px !important;
  background: var(--primary) !important;
  color: var(--white) !important;
  border: none !important;
  border-radius: var(--radius-sm) !important;
  padding: 12px 24px !important;
  font-size: 0.9rem !important;
  font-weight: 600 !important;
  cursor: pointer !important;
  transition: all var(--transition) !important;
  text-align: center !important;
  letter-spacing: 0.3px;
  display: block !important;
  text-decoration: none !important;
}

ul.products li.product .button:hover,
ul.products li.product .add_to_cart_button:hover {
  background: var(--accent) !important;
  transform: none !important;
  box-shadow: 0 4px 16px rgba(233,69,96,0.35) !important;
}

ul.products li.product .button.added {
  background: #22c55e !important;
}

/* ── SINGLE PRODUCT PAGE ────────────────────────────────── */
.single-product .product {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 60px;
  align-items: start;
}

.single-product .woocommerce-product-gallery {
  border-radius: var(--radius);
  overflow: hidden;
  box-shadow: var(--shadow-md);
}

.single-product .summary {
  padding: 20px 0;
}

.single-product .product_title {
  font-size: 2rem !important;
  margin-bottom: 12px !important;
}

.single-product .price {
  font-size: 2rem !important;
  color: var(--accent) !important;
  font-weight: 800 !important;
  margin-bottom: 24px !important;
}

.single-product .single_add_to_cart_button {
  background: var(--accent) !important;
  color: var(--white) !important;
  border: none !important;
  border-radius: 50px !important;
  padding: 16px 48px !important;
  font-size: 1.05rem !important;
  font-weight: 700 !important;
  cursor: pointer !important;
  transition: all var(--transition) !important;
  box-shadow: 0 8px 24px rgba(233,69,96,0.4) !important;
}

.single-product .single_add_to_cart_button:hover {
  background: var(--accent-hover) !important;
  transform: translateY(-2px) !important;
}

/* ── SHOP HEADER ────────────────────────────────────────── */
.woocommerce-products-header {
  background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
  padding: 60px 40px;
  text-align: center;
  margin-bottom: 0 !important;
}

.woocommerce-products-header__title {
  color: var(--white) !important;
  font-size: 2.5rem !important;
  margin: 0 !important;
}

/* ── CART & CHECKOUT ────────────────────────────────────── */
.woocommerce-cart .cart_totals,
.woocommerce-checkout .woocommerce-checkout {
  background: var(--white);
  border-radius: var(--radius);
  padding: 32px;
  box-shadow: var(--shadow-sm);
  border: 1px solid var(--border);
}

.woocommerce .button.checkout-button,
.woocommerce #place_order {
  background: var(--accent) !important;
  color: var(--white) !important;
  border-radius: 50px !important;
  padding: 16px 48px !important;
  font-size: 1.05rem !important;
  font-weight: 700 !important;
  border: none !important;
  width: 100% !important;
  transition: all var(--transition) !important;
  box-shadow: 0 8px 24px rgba(233,69,96,0.3) !important;
}

.woocommerce .button.checkout-button:hover,
.woocommerce #place_order:hover {
  background: var(--accent-hover) !important;
  transform: translateY(-2px) !important;
}

/* ── FOOTER ─────────────────────────────────────────────── */
.site-footer {
  background: var(--primary) !important;
  color: rgba(255,255,255,0.7) !important;
  padding: 60px 40px 30px !important;
}

.site-footer .col-full {
  max-width: 1400px;
  margin: 0 auto;
}

.site-footer a { color: rgba(255,255,255,0.6) !important; }
.site-footer a:hover { color: var(--white) !important; }

.footer-widgets-grid {
  display: grid;
  grid-template-columns: 2fr 1fr 1fr 1fr;
  gap: 48px;
  margin-bottom: 48px;
  padding-bottom: 48px;
  border-bottom: 1px solid rgba(255,255,255,0.1);
}

.footer-brand p {
  color: rgba(255,255,255,0.5);
  font-size: 0.9rem;
  line-height: 1.7;
  margin: 12px 0 24px;
}

.footer-social {
  display: flex;
  gap: 12px;
}

.footer-social a {
  width: 40px;
  height: 40px;
  background: rgba(255,255,255,0.1) !important;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.1rem;
  text-decoration: none;
  transition: all var(--transition);
}

.footer-social a:hover {
  background: var(--accent) !important;
  color: var(--white) !important;
}

.footer-col h4 {
  color: var(--white) !important;
  font-size: 0.9rem;
  font-weight: 700;
  letter-spacing: 1.5px;
  text-transform: uppercase;
  margin: 0 0 20px;
}

.footer-col ul {
  list-style: none;
  margin: 0;
  padding: 0;
}

.footer-col ul li {
  margin-bottom: 10px;
}

.footer-col ul li a {
  font-size: 0.9rem;
  transition: all var(--transition);
}

.footer-col ul li a:hover {
  color: var(--white) !important;
  padding-left: 4px;
}

.footer-bottom {
  display: flex;
  justify-content: space-between;
  align-items: center;
  flex-wrap: wrap;
  gap: 16px;
}

.footer-bottom p {
  margin: 0;
  font-size: 0.85rem;
  color: rgba(255,255,255,0.4);
}

.footer-payment {
  display: flex;
  gap: 10px;
  align-items: center;
}

.payment-badge {
  background: rgba(255,255,255,0.1);
  border-radius: 6px;
  padding: 4px 10px;
  font-size: 0.75rem;
  font-weight: 600;
  color: rgba(255,255,255,0.6) !important;
  border: 1px solid rgba(255,255,255,0.15);
}

/* ── STOREFRONT OVERRIDES ───────────────────────────────── */
.storefront-handheld-footer-bar { display: none !important; }

.woocommerce-breadcrumb {
  background: var(--white) !important;
  padding: 14px 40px !important;
  margin: 0 !important;
  font-size: 0.85rem !important;
  border-bottom: 1px solid var(--border) !important;
  color: var(--text-muted) !important;
  max-width: 100% !important;
}

.woocommerce-breadcrumb a { color: var(--primary) !important; }

/* Sidebar */
.widget {
  background: var(--white) !important;
  border-radius: var(--radius) !important;
  padding: 24px !important;
  margin-bottom: 24px !important;
  border: 1px solid var(--border) !important;
  box-shadow: var(--shadow-sm) !important;
}

.widget-title {
  font-family: var(--font-display) !important;
  font-size: 1rem !important;
  font-weight: 700 !important;
  color: var(--primary) !important;
  text-transform: uppercase !important;
  letter-spacing: 1px !important;
  padding-bottom: 12px !important;
  border-bottom: 2px solid var(--accent) !important;
  margin-bottom: 16px !important;
}

/* Price filter */
.widget_price_filter .price_slider_wrapper .ui-widget-content {
  background: var(--accent) !important;
}

/* ── RESPONSIVE ─────────────────────────────────────────── */
@media (max-width: 1024px) {
  .footer-widgets-grid { grid-template-columns: 1fr 1fr; }
}

@media (max-width: 768px) {
  .site-header .col-full { padding: 0 20px; flex-wrap: wrap; }
  .hero-banner { padding: 60px 20px; }
  .hero-stats { gap: 30px; }
  .category-section, .products-section { padding: 50px 20px; }
  .footer-widgets-grid { grid-template-columns: 1fr; gap: 32px; }
  .single-product .product { grid-template-columns: 1fr; }
  ul.products { grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)) !important; }
}

/* ── NOTICES & FLASH MESSAGES ───────────────────────────── */
.woocommerce-message,
.woocommerce-info,
.woocommerce-error {
  border-radius: var(--radius-sm) !important;
  border-top: none !important;
  border-left: 4px solid var(--accent) !important;
}

.woocommerce-message { border-left-color: #22c55e !important; }
.woocommerce-error { border-left-color: var(--accent) !important; }

/* ── ANIMATIONS ─────────────────────────────────────────── */
@keyframes fadeInUp {
  from { opacity: 0; transform: translateY(20px); }
  to { opacity: 1; transform: translateY(0); }
}

.hero-banner .inner { animation: fadeInUp 0.8s ease-out; }

ENDCSS

echo "  ✓ style.css created"

# functions.php - child theme functions
cat > "$THEME_DIR/functions.php" << 'ENDPHP'
<?php
/**
 * TechStore Pro - Child Theme Functions
 */

// Enqueue parent + child styles
add_action('wp_enqueue_scripts', 'techstore_enqueue_styles', 20);
function techstore_enqueue_styles() {
    wp_enqueue_style('storefront-style', get_template_directory_uri() . '/style.css');
    wp_enqueue_style('techstore-style', get_stylesheet_uri(), ['storefront-style'], '1.0.0');
}

// Custom homepage template via page template
add_filter('template_include', 'techstore_homepage_template');
function techstore_homepage_template($template) {
    if (is_front_page() && !is_shop()) {
        $custom = get_stylesheet_directory() . '/templates/homepage.php';
        if (file_exists($custom)) return $custom;
    }
    return $template;
}

// Remove default Storefront homepage sections
remove_action('homepage', 'storefront_homepage_content', 10);
remove_action('homepage', 'storefront_product_categories', 20);
remove_action('homepage', 'storefront_recent_products', 30);
remove_action('homepage', 'storefront_featured_products', 40);
remove_action('homepage', 'storefront_popular_products', 50);
remove_action('homepage', 'storefront_on_sale_products', 60);
remove_action('homepage', 'storefront_best_selling_products', 70);

// Add custom homepage content
add_action('homepage', 'techstore_homepage_sections', 10);
function techstore_homepage_sections() {
    get_template_part('templates/homepage-content');
}

// Customize header
add_action('wp_head', 'techstore_custom_head');
function techstore_custom_head() {
    echo '<link rel="preconnect" href="https://fonts.googleapis.com">';
    echo '<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>';
}

// Add body classes
add_filter('body_class', 'techstore_body_classes');
function techstore_body_classes($classes) {
    $classes[] = 'techstore-pro';
    return $classes;
}

// Custom excerpt length
add_filter('excerpt_length', fn() => 20);

// Disable the storefront sticky header that can conflict
add_filter('storefront_sticky_header', '__return_false');

ENDPHP

echo "  ✓ functions.php created"

# Create templates directory
mkdir -p "$THEME_DIR/templates"

# homepage-content.php - the actual homepage content
cat > "$THEME_DIR/templates/homepage-content.php" << 'ENDHTML'
<?php
// Hero Section
$shop_url = get_permalink(wc_get_page_id('shop'));
?>

<!-- Hero Banner -->
<section class="hero-banner">
  <div class="inner">
    <div class="badge">🔥 Summer Sale — Up to 40% Off</div>
    <h1>The Best Tech,<br><span>Delivered to You</span></h1>
    <p>Shop our curated collection of premium laptops, monitors, keyboards, and peripherals — all backed by our best-price guarantee.</p>
    <div class="hero-buttons">
      <a href="<?php echo esc_url($shop_url); ?>" class="hero-btn-primary">
        Shop Now →
      </a>
      <a href="<?php echo esc_url($shop_url); ?>?orderby=price-desc" class="hero-btn-secondary">
        View Deals
      </a>
    </div>
    <div class="hero-stats">
      <div class="hero-stat">
        <span class="number">500+</span>
        <span class="label">Products</span>
      </div>
      <div class="hero-stat">
        <span class="number">24/7</span>
        <span class="label">Support</span>
      </div>
      <div class="hero-stat">
        <span class="number">99%</span>
        <span class="label">Satisfaction</span>
      </div>
      <div class="hero-stat">
        <span class="number">Free</span>
        <span class="label">Shipping $50+</span>
      </div>
    </div>
  </div>
</section>

<!-- Trust Bar -->
<div class="trust-bar">
  <div class="inner">
    <div class="trust-item"><span class="icon">🚚</span><span>Free Shipping on orders over $50</span></div>
    <div class="trust-item"><span class="icon">🔒</span><span>Secure 256-bit SSL Checkout</span></div>
    <div class="trust-item"><span class="icon">↩️</span><span>30-Day Hassle-Free Returns</span></div>
    <div class="trust-item"><span class="icon">🏆</span><span>2-Year Warranty on All Products</span></div>
    <div class="trust-item"><span class="icon">💬</span><span>24/7 Expert Support</span></div>
  </div>
</div>

<!-- Category Section -->
<section class="category-section">
  <div class="inner">
    <div class="section-heading">
      <span class="eyebrow">Browse By Category</span>
      <h2>Shop Our Collections</h2>
      <p>Explore our wide range of premium tech products, handpicked for performance and reliability.</p>
    </div>
    <div class="category-grid">
      <a href="<?php echo esc_url($shop_url); ?>" class="category-card">
        <span class="cat-icon">💻</span>
        <h3>Laptops</h3>
        <p>Ultrabooks & workstations</p>
      </a>
      <a href="<?php echo esc_url($shop_url); ?>" class="category-card">
        <span class="cat-icon">🖥️</span>
        <h3>Monitors</h3>
        <p>4K, curved & ultrawide</p>
      </a>
      <a href="<?php echo esc_url($shop_url); ?>" class="category-card">
        <span class="cat-icon">⌨️</span>
        <h3>Keyboards</h3>
        <p>Mechanical & wireless</p>
      </a>
      <a href="<?php echo esc_url($shop_url); ?>" class="category-card">
        <span class="cat-icon">🖱️</span>
        <h3>Mice</h3>
        <p>Ergonomic & gaming</p>
      </a>
      <a href="<?php echo esc_url($shop_url); ?>" class="category-card">
        <span class="cat-icon">🔌</span>
        <h3>Accessories</h3>
        <p>Cables, hubs & more</p>
      </a>
    </div>
  </div>
</section>

<!-- Featured Products -->
<section class="products-section">
  <div class="inner">
    <div class="section-heading">
      <span class="eyebrow">Featured Products</span>
      <h2>Top Picks This Week</h2>
      <p>Our best-selling products, chosen by thousands of satisfied customers.</p>
    </div>
    <?php
    $args = [
      'post_type'      => 'product',
      'posts_per_page' => 5,
      'post_status'    => 'publish',
      'orderby'        => 'date',
      'order'          => 'DESC',
    ];
    $products = new WP_Query($args);
    if ($products->have_posts()):
        woocommerce_product_loop_start();
        while ($products->have_posts()): $products->the_post();
            wc_get_template_part('content', 'product');
        endwhile;
        woocommerce_product_loop_end();
        wp_reset_postdata();
    endif;
    ?>
    <div style="text-align:center;margin-top:40px;">
      <a href="<?php echo esc_url($shop_url); ?>" class="hero-btn-primary">
        View All Products →
      </a>
    </div>
  </div>
</section>

<!-- Value Props -->
<section style="background:var(--primary);padding:80px 40px;">
  <div style="max-width:1200px;margin:0 auto;">
    <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:40px;">
      <div style="text-align:center;color:#fff;">
        <div style="font-size:3rem;margin-bottom:16px;">🎯</div>
        <h3 style="color:#fff;margin:0 0 12px;">Curated Selection</h3>
        <p style="color:rgba(255,255,255,0.6);font-size:0.95rem;margin:0;">Every product is tested and vetted by our expert team before it hits the shelves.</p>
      </div>
      <div style="text-align:center;color:#fff;">
        <div style="font-size:3rem;margin-bottom:16px;">💰</div>
        <h3 style="color:#fff;margin:0 0 12px;">Best Price Guarantee</h3>
        <p style="color:rgba(255,255,255,0.6);font-size:0.95rem;margin:0;">Find it cheaper? We'll match it — no questions asked.</p>
      </div>
      <div style="text-align:center;color:#fff;">
        <div style="font-size:3rem;margin-bottom:16px;">⚡</div>
        <h3 style="color:#fff;margin:0 0 12px;">Fast Delivery</h3>
        <p style="color:rgba(255,255,255,0.6);font-size:0.95rem;margin:0;">Same-day dispatch on orders before 2pm. Most orders arrive within 2 days.</p>
      </div>
      <div style="text-align:center;color:#fff;">
        <div style="font-size:3rem;margin-bottom:16px;">🛡️</div>
        <h3 style="color:#fff;margin:0 0 12px;">Buyer Protection</h3>
        <p style="color:rgba(255,255,255,0.6);font-size:0.95rem;margin:0;">Shop with confidence. Every purchase is protected by our buyer guarantee.</p>
      </div>
    </div>
  </div>
</section>

ENDHTML

echo "  ✓ homepage template created"

# screenshot.php placeholder
cat > "$THEME_DIR/screenshot.php" << 'ENDPHP'
<?php // Theme screenshot placeholder ?>
ENDPHP

echo "  ✓ Child theme structure complete"

# ─────────────────────────────────────────────
# 2. CUSTOM FOOTER TEMPLATE
# ─────────────────────────────────────────────
echo "[2/8] Creating custom footer..."

cat > "$THEME_DIR/footer.php" << 'ENDFOOTER'
<?php
/**
 * TechStore Pro Footer
 */
?>
</div><!-- .col-full -->
</div><!-- .container -->

<footer id="colophon" class="site-footer" role="contentinfo">
  <div class="col-full">
    <div class="footer-widgets-grid">
      <!-- Brand column -->
      <div class="footer-brand">
        <h2 style="color:#fff;font-size:1.5rem;margin:0;">⚡ TechStore Pro</h2>
        <p>Your one-stop destination for premium technology products. We bring you the best in laptops, peripherals, and accessories at unbeatable prices.</p>
        <div class="footer-social">
          <a href="#" title="Twitter">🐦</a>
          <a href="#" title="Facebook">📘</a>
          <a href="#" title="Instagram">📸</a>
          <a href="#" title="YouTube">▶️</a>
        </div>
      </div>
      <!-- Quick links -->
      <div class="footer-col">
        <h4>Quick Links</h4>
        <ul>
          <li><a href="<?php echo esc_url(home_url('/')); ?>">Home</a></li>
          <li><a href="<?php echo esc_url(get_permalink(wc_get_page_id('shop'))); ?>">Shop</a></li>
          <li><a href="<?php echo esc_url(get_permalink(wc_get_page_id('cart'))); ?>">Cart</a></li>
          <li><a href="<?php echo esc_url(get_permalink(wc_get_page_id('checkout'))); ?>">Checkout</a></li>
          <li><a href="<?php echo esc_url(get_permalink(wc_get_page_id('myaccount'))); ?>">My Account</a></li>
        </ul>
      </div>
      <!-- Support -->
      <div class="footer-col">
        <h4>Support</h4>
        <ul>
          <li><a href="#">FAQ</a></li>
          <li><a href="#">Shipping Policy</a></li>
          <li><a href="#">Returns & Refunds</a></li>
          <li><a href="#">Track Your Order</a></li>
          <li><a href="#">Contact Us</a></li>
        </ul>
      </div>
      <!-- Contact -->
      <div class="footer-col">
        <h4>Contact</h4>
        <ul>
          <li style="color:rgba(255,255,255,0.6);font-size:0.9rem;">📍 123 Main Street, Test City</li>
          <li style="color:rgba(255,255,255,0.6);font-size:0.9rem;">📞 +1 (555) 123-4567</li>
          <li style="color:rgba(255,255,255,0.6);font-size:0.9rem;">✉️ support@techstore.pro</li>
          <li style="color:rgba(255,255,255,0.6);font-size:0.9rem;margin-top:12px;">Mon–Fri: 9am–6pm EST</li>
        </ul>
      </div>
    </div>
    <!-- Footer bottom -->
    <div class="footer-bottom">
      <p>&copy; <?php echo date('Y'); ?> TechStore Pro. All rights reserved.</p>
      <div class="footer-payment">
        <span class="payment-badge">VISA</span>
        <span class="payment-badge">MC</span>
        <span class="payment-badge">AMEX</span>
        <span class="payment-badge">PayPal</span>
        <span class="payment-badge">Apple Pay</span>
      </div>
    </div>
  </div>
</footer>

<?php wp_footer(); ?>
</body>
</html>
ENDFOOTER

echo "  ✓ footer.php created"

# ─────────────────────────────────────────────
# 3. ACTIVATE CHILD THEME
# ─────────────────────────────────────────────
echo "[3/8] Activating TechStore Pro theme..."
wp theme activate techstore-pro
echo "  ✓ Theme activated"

# ─────────────────────────────────────────────
# 4. SITE TITLE & TAGLINE
# ─────────────────────────────────────────────
echo "[4/8] Configuring site identity..."
wp option update blogname "TechStore Pro"
wp option update blogdescription "Premium Tech at Unbeatable Prices"
wp option update woocommerce_store_address "123 Tech Boulevard"
wp option update woocommerce_store_city "San Francisco"
wp option update woocommerce_store_postcode "94102"
wp option update woocommerce_store_country "US:CA"
wp option update woocommerce_currency "USD"
wp option update woocommerce_currency_pos "left"
wp option update woocommerce_price_num_decimals "2"
wp option update woocommerce_price_thousand_sep ","
wp option update woocommerce_price_decimal_sep "."
wp option update woocommerce_weight_unit "lbs"
wp option update woocommerce_dimension_unit "in"
wp option update woocommerce_enable_reviews "yes"
wp option update woocommerce_review_rating_required "no"
wp option update woocommerce_enable_shipping_calc "yes"
wp option update woocommerce_shop_page_display "both"
wp option update woocommerce_category_archive_display "both"
wp option update woocommerce_default_catalog_orderby "popularity"
wp option update woocommerce_catalog_columns "4"
wp option update woocommerce_catalog_rows "4"
echo "  ✓ Site settings configured"

# ─────────────────────────────────────────────
# 5. SET HOMEPAGE
# ─────────────────────────────────────────────
echo "[5/8] Setting up homepage..."

# Create a static front page
HOME_ID=$(wp post list --post_type=page --name=home --field=ID --format=csv 2>/dev/null | head -1)
if [ -z "$HOME_ID" ]; then
  HOME_ID=$(wp post create \
    --post_type=page \
    --post_title="Home" \
    --post_name="home" \
    --post_status=publish \
    --post_content="" \
    --porcelain)
  echo "  Created homepage ID: $HOME_ID"
else
  echo "  Homepage already exists: $HOME_ID"
fi

wp option update show_on_front "page"
wp option update page_on_front "$HOME_ID"
echo "  ✓ Static homepage set"

# ─────────────────────────────────────────────
# 6. NAVIGATION MENUS
# ─────────────────────────────────────────────
echo "[6/8] Creating navigation menus..."

SHOP_ID=$(wp post list --post_type=page --name=shop --field=ID --format=csv 2>/dev/null | head -1)
CART_ID=$(wp post list --post_type=page --name=cart --field=ID --format=csv 2>/dev/null | head -1)
ACCOUNT_ID=$(wp post list --post_type=page --name=my-account --field=ID --format=csv 2>/dev/null | head -1)

# Check if menu already exists
MENU_ID=$(wp menu list --fields=term_id,name --format=csv 2>/dev/null | grep "Main Menu" | cut -d',' -f1)
if [ -z "$MENU_ID" ]; then
  MENU_ID=$(wp menu create "Main Menu" --porcelain)
  echo "  Created menu ID: $MENU_ID"
fi

# Clear and rebuild menu items
wp menu item add-custom "$MENU_ID" "Home" "http://localhost:8081" 2>/dev/null || true
[ -n "$SHOP_ID" ] && wp menu item add-post "$MENU_ID" "$SHOP_ID" 2>/dev/null || true
[ -n "$CART_ID" ] && wp menu item add-post "$MENU_ID" "$CART_ID" 2>/dev/null || true
[ -n "$ACCOUNT_ID" ] && wp menu item add-post "$MENU_ID" "$ACCOUNT_ID" 2>/dev/null || true

wp menu location assign "$MENU_ID" primary 2>/dev/null || true
echo "  ✓ Navigation menu created"

# ─────────────────────────────────────────────
# 7. PRODUCT IMAGES
# ─────────────────────────────────────────────
echo "[7/8] Adding product images..."

# Function to download and attach image to product
attach_product_image() {
  PRODUCT_ID="$1"
  IMG_URL="$2"
  IMG_TITLE="$3"
  FILENAME="$4"

  TMP_FILE="/tmp/$FILENAME"

  # Download image
  if wget -q --timeout=30 -O "$TMP_FILE" "$IMG_URL" 2>/dev/null && [ -s "$TMP_FILE" ]; then
    # Import to media library and attach to product
    ATTACH_ID=$(wp media import "$TMP_FILE" \
      --title="$IMG_TITLE" \
      --post_id="$PRODUCT_ID" \
      --featured_image \
      --porcelain 2>/dev/null)

    if [ -n "$ATTACH_ID" ]; then
      echo "  ✓ Image attached to product $PRODUCT_ID (attachment: $ATTACH_ID)"
    else
      echo "  ✗ Failed to attach image for product $PRODUCT_ID"
    fi
    rm -f "$TMP_FILE"
  else
    echo "  ✗ Failed to download image from $IMG_URL"
  fi
}

# Get product IDs by name
LAPTOP_ID=$(wp wc --user=admin product list --search="Dell XPS" --field=id --format=csv 2>/dev/null | head -1)
MOUSE_ID=$(wp wc --user=admin product list --search="Logitech MX" --field=id --format=csv 2>/dev/null | head -1)
KEYBOARD_ID=$(wp wc --user=admin product list --search="Keychron" --field=id --format=csv 2>/dev/null | head -1)
MONITOR_ID=$(wp wc --user=admin product list --search="LG 27UP" --field=id --format=csv 2>/dev/null | head -1)
CABLE_ID=$(wp wc --user=admin product list --search="Anker USB" --field=id --format=csv 2>/dev/null | head -1)

echo "  Product IDs: Laptop=$LAPTOP_ID Mouse=$MOUSE_ID Keyboard=$KEYBOARD_ID Monitor=$MONITOR_ID Cable=$CABLE_ID"

# Use picsum.photos seeded images (reliable, free, no API key)
# Seed numbers chosen to give relevant-looking tech product images

[ -n "$LAPTOP_ID" ] && attach_product_image "$LAPTOP_ID" \
  "https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=800&q=80&fm=jpg" \
  "Dell XPS 13 Laptop" "laptop.jpg" || true

[ -n "$MOUSE_ID" ] && attach_product_image "$MOUSE_ID" \
  "https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?w=800&q=80&fm=jpg" \
  "Logitech MX Master 3 Mouse" "mouse.jpg" || true

[ -n "$KEYBOARD_ID" ] && attach_product_image "$KEYBOARD_ID" \
  "https://images.unsplash.com/photo-1601445638532-3c6f6c3aa1d6?w=800&q=80&fm=jpg" \
  "Keychron K4 Mechanical Keyboard" "keyboard.jpg" || true

[ -n "$MONITOR_ID" ] && attach_product_image "$MONITOR_ID" \
  "https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?w=800&q=80&fm=jpg" \
  "LG 27UP550 4K Monitor" "monitor.jpg" || true

[ -n "$CABLE_ID" ] && attach_product_image "$CABLE_ID" \
  "https://images.unsplash.com/photo-1625948515395-c85c6d0a3bb6?w=800&q=80&fm=jpg" \
  "Anker USB-C Cable 6ft" "cable.jpg" || true

echo "  ✓ Product images processed"

# ─────────────────────────────────────────────
# 8. STOREFRONT CUSTOMIZER SETTINGS
# ─────────────────────────────────────────────
echo "[8/8] Applying Storefront customizer settings..."

wp option update theme_mods_techstore-pro '{
  "storefront_header_background_color": "#1a1a2e",
  "storefront_header_text_color": "#ffffff",
  "storefront_header_link_color": "#ffffff",
  "storefront_footer_background_color": "#1a1a2e",
  "storefront_footer_heading_color": "#ffffff",
  "storefront_footer_text_color": "#9ca3af",
  "storefront_footer_link_color": "#9ca3af",
  "storefront_accent_color": "#e94560",
  "storefront_button_background_color": "#e94560",
  "storefront_button_text_color": "#ffffff",
  "storefront_button_alt_background_color": "#1a1a2e",
  "storefront_button_alt_text_color": "#ffffff",
  "storefront_text_color": "#2d2d2d",
  "storefront_heading_color": "#1a1a2e",
  "storefront_hero_heading_color": "#1a1a2e",
  "storefront_layout": "right",
  "storefront_homepage_control": 1,
  "storefront_sticky_header": false
}' --format=json

echo "  ✓ Customizer settings applied"

# Enable COD and BACS payment
wp option update woocommerce_cod_settings '{"enabled":"yes","title":"Cash on Delivery","description":"Pay with cash upon delivery.","instructions":"Pay with cash upon delivery."}' --format=json
wp option update woocommerce_bacs_settings '{"enabled":"yes","title":"Bank Transfer","description":"Make your payment directly to our bank account."}' --format=json

# Flush rewrite rules
wp rewrite flush --hard
echo "  ✓ Rewrite rules flushed"

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║         ✅ TechStore Pro Setup Complete!             ║"
echo "╠══════════════════════════════════════════════════════╣"
echo "║  🌐 Store:    http://localhost:8081                  ║"
echo "║  🛒 Shop:     http://localhost:8081/shop             ║"
echo "║  ⚙️  Admin:   http://localhost:8081/wp-admin         ║"
echo "║  👤 Username: admin                                  ║"
echo "║  🔑 Password: admin123                               ║"
echo "╚══════════════════════════════════════════════════════╝"
echo ""
