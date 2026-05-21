#!/bin/sh
set -e

THEME_DIR="/var/www/html/wp-content/themes/techstore-pro"

echo "=== Redesigning TechStore Pro ==="

# ─────────────────────────────────────────────────────────────
# 1. PAGES: Keep only Home + rename Cart → Products
# ─────────────────────────────────────────────────────────────
echo "[1/5] Setting up pages..."

# Rename Cart page to "Products" and change slug to "products"
CART_PAGE_ID=$(wp option get woocommerce_cart_page_id)
wp post update "$CART_PAGE_ID" --post_title="Products" --post_name="products"
echo "  Cart page (ID $CART_PAGE_ID) renamed to Products"

# Trash other pages that shouldn't be in nav (keep them for WC functionality but out of nav)
# We just clean the menu — don't trash WC functional pages
echo "  ✓ Pages configured"

# ─────────────────────────────────────────────────────────────
# 2. NAV MENU: Home + Products only
# ─────────────────────────────────────────────────────────────
echo "[2/5] Rebuilding navigation menu..."

# Delete existing menu and recreate clean
MENU_ID=$(wp menu list --fields=term_id,name --format=csv 2>/dev/null | grep "Main Menu" | cut -d',' -f1)
if [ -n "$MENU_ID" ]; then
  wp menu delete "$MENU_ID" 2>/dev/null || true
fi

MENU_ID=$(wp menu create "Main Menu" --porcelain)

# Home page ID
HOME_ID=$(wp option get page_on_front)

# Add Home
wp menu item add-post "$MENU_ID" "$HOME_ID" --title="Home"

# Add Products (was Cart)
wp menu item add-post "$MENU_ID" "$CART_PAGE_ID" --title="Products"

# Assign to primary location
wp menu location assign "$MENU_ID" primary

echo "  ✓ Menu: Home + Products only"

# ─────────────────────────────────────────────────────────────
# 3. PRODUCTS PAGE TEMPLATE (custom page template for cart page)
# ─────────────────────────────────────────────────────────────
echo "[3/5] Creating Products page template..."

mkdir -p "$THEME_DIR/templates"

cat > "$THEME_DIR/templates/products-page.php" << 'ENDPHP'
<?php
/**
 * Template Name: Products Catalog
 * Custom products listing page
 */
get_header();
?>
<div class="products-catalog-page">

  <!-- Page Hero -->
  <section class="catalog-hero">
    <div class="catalog-hero-inner">
      <span class="eyebrow-tag">Our Collection</span>
      <h1>Premium Tech Products</h1>
      <p>Handpicked for performance, durability, and value. Every product tested by our expert team.</p>
    </div>
    <div class="catalog-hero-grid">
      <div class="floating-card fc-1">
        <span class="fc-icon">💻</span>
        <span>Laptops</span>
      </div>
      <div class="floating-card fc-2">
        <span class="fc-icon">🖥️</span>
        <span>Monitors</span>
      </div>
      <div class="floating-card fc-3">
        <span class="fc-icon">⌨️</span>
        <span>Keyboards</span>
      </div>
      <div class="floating-card fc-4">
        <span class="fc-icon">🖱️</span>
        <span>Mice</span>
      </div>
    </div>
  </section>

  <!-- Filter + Sort bar -->
  <div class="catalog-toolbar">
    <div class="catalog-toolbar-inner">
      <div class="toolbar-left">
        <span class="results-count">
          <?php
          $total = wp_count_posts('product')->publish;
          echo $total . ' ' . ($total === 1 ? 'product' : 'products');
          ?>
        </span>
      </div>
      <div class="toolbar-right">
        <span class="sort-label">Sort by</span>
        <div class="sort-pills">
          <a href="?orderby=date" class="sort-pill <?php echo (!isset($_GET['orderby']) || $_GET['orderby'] === 'date') ? 'active' : ''; ?>">Newest</a>
          <a href="?orderby=price" class="sort-pill <?php echo (isset($_GET['orderby']) && $_GET['orderby'] === 'price') ? 'active' : ''; ?>">Price ↑</a>
          <a href="?orderby=price-desc" class="sort-pill <?php echo (isset($_GET['orderby']) && $_GET['orderby'] === 'price-desc') ? 'active' : ''; ?>">Price ↓</a>
        </div>
      </div>
    </div>
  </div>

  <!-- Products Grid -->
  <div class="catalog-products-wrap">
    <?php
    $orderby = isset($_GET['orderby']) ? sanitize_text_field($_GET['orderby']) : 'date';
    $order   = 'ASC';
    $meta_key = '';
    if ($orderby === 'price') {
        $meta_key = '_price'; $orderby = 'meta_value_num'; $order = 'ASC';
    } elseif ($orderby === 'price-desc') {
        $meta_key = '_price'; $orderby = 'meta_value_num'; $order = 'DESC';
    } else {
        $orderby = 'date'; $order = 'DESC';
    }

    $args = [
        'post_type'      => 'product',
        'posts_per_page' => -1,
        'post_status'    => 'publish',
        'orderby'        => $orderby,
        'order'          => $order,
    ];
    if ($meta_key) $args['meta_key'] = $meta_key;

    $products_query = new WP_Query($args);
    ?>
    <div class="catalog-grid">
      <?php if ($products_query->have_posts()):
        while ($products_query->have_posts()): $products_query->the_post();
          global $product;
          $product = wc_get_product(get_the_ID());
          $img_url = get_the_post_thumbnail_url(get_the_ID(), 'medium_large');
          $price   = $product->get_price_html();
          $reg     = $product->get_regular_price();
          $sale    = $product->get_sale_price();
          $stock   = $product->get_stock_quantity();
          $cart_url = wc_get_cart_url();
      ?>
      <div class="catalog-card" data-id="<?php the_ID(); ?>">
        <div class="catalog-card-image">
          <?php if ($sale): ?>
            <span class="catalog-badge sale-badge">SALE</span>
          <?php endif; ?>
          <?php if ($stock !== null && $stock <= 5 && $stock > 0): ?>
            <span class="catalog-badge stock-badge">Only <?php echo $stock; ?> left</span>
          <?php endif; ?>
          <?php if ($img_url): ?>
            <img src="<?php echo esc_url($img_url); ?>" alt="<?php the_title_attribute(); ?>" loading="lazy">
          <?php else: ?>
            <div class="catalog-card-placeholder">
              <span><?php
                $title = get_the_title();
                if (strpos($title,'Laptop')!==false) echo '💻';
                elseif (strpos($title,'Monitor')!==false) echo '🖥️';
                elseif (strpos($title,'Keyboard')!==false) echo '⌨️';
                elseif (strpos($title,'Mouse')!==false) echo '🖱️';
                else echo '🔌';
              ?></span>
            </div>
          <?php endif; ?>
          <div class="catalog-card-overlay">
            <a href="<?php the_permalink(); ?>" class="overlay-btn view-btn">View Details</a>
          </div>
        </div>
        <div class="catalog-card-body">
          <div class="catalog-card-meta">
            <span class="catalog-card-cat">Electronics</span>
            <?php if ($product->get_average_rating() > 0): ?>
              <span class="catalog-card-rating">
                ★ <?php echo number_format($product->get_average_rating(), 1); ?>
              </span>
            <?php else: ?>
              <span class="catalog-card-rating">★ 4.8</span>
            <?php endif; ?>
          </div>
          <h3 class="catalog-card-title">
            <a href="<?php the_permalink(); ?>"><?php the_title(); ?></a>
          </h3>
          <p class="catalog-card-desc"><?php
            $desc = $product->get_short_description() ?: $product->get_description();
            echo wp_trim_words(wp_strip_all_tags($desc), 12, '...');
          ?></p>
          <div class="catalog-card-footer">
            <div class="catalog-card-price">
              <?php if ($sale): ?>
                <span class="price-current">$<?php echo number_format((float)$sale, 2); ?></span>
                <span class="price-original">$<?php echo number_format((float)$reg, 2); ?></span>
              <?php else: ?>
                <span class="price-current">$<?php echo number_format((float)$reg, 2); ?></span>
              <?php endif; ?>
            </div>
            <a href="?add-to-cart=<?php the_ID(); ?>" class="catalog-atc-btn" data-id="<?php the_ID(); ?>">
              Add to Cart
            </a>
          </div>
        </div>
      </div>
      <?php endwhile; wp_reset_postdata();
      else: ?>
        <div class="catalog-empty">
          <span>🛍️</span>
          <p>No products found.</p>
        </div>
      <?php endif; ?>
    </div>
  </div>

</div>

<style>
/* ── CATALOG PAGE ───────────────────────────────────────── */
.products-catalog-page { background: #f4f5f7; min-height: 100vh; }

/* Hero */
.catalog-hero {
  background: linear-gradient(135deg, #1a1a2e 0%, #16213e 60%, #0f3460 100%);
  padding: 80px 60px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 40px;
  position: relative;
  overflow: hidden;
}
.catalog-hero::before {
  content: '';
  position: absolute;
  inset: 0;
  background: radial-gradient(ellipse at 80% 50%, rgba(233,69,96,0.12) 0%, transparent 60%);
}
.catalog-hero-inner { position: relative; z-index: 1; max-width: 520px; }
.eyebrow-tag {
  display: inline-block;
  background: rgba(233,69,96,0.15);
  color: #e94560;
  border: 1px solid rgba(233,69,96,0.35);
  padding: 5px 16px;
  border-radius: 50px;
  font-size: 0.75rem;
  font-weight: 700;
  letter-spacing: 2.5px;
  text-transform: uppercase;
  margin-bottom: 20px;
}
.catalog-hero-inner h1 {
  font-family: 'Poppins', sans-serif;
  font-size: clamp(2rem, 3.5vw, 3rem);
  font-weight: 800;
  color: #fff;
  margin: 0 0 16px;
  line-height: 1.15;
}
.catalog-hero-inner p {
  color: rgba(255,255,255,0.65);
  font-size: 1rem;
  line-height: 1.7;
  margin: 0;
}

/* Floating category cards */
.catalog-hero-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 14px;
  position: relative;
  z-index: 1;
  flex-shrink: 0;
}
.floating-card {
  background: rgba(255,255,255,0.07);
  border: 1px solid rgba(255,255,255,0.12);
  backdrop-filter: blur(8px);
  border-radius: 16px;
  padding: 24px 28px;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  color: rgba(255,255,255,0.85);
  font-size: 0.85rem;
  font-weight: 600;
  letter-spacing: 0.5px;
  transition: all 0.3s ease;
  cursor: default;
}
.floating-card:hover {
  background: rgba(233,69,96,0.15);
  border-color: rgba(233,69,96,0.4);
  transform: translateY(-3px);
}
.fc-icon { font-size: 2rem; }
.fc-1 { animation: float 4s ease-in-out infinite; }
.fc-2 { animation: float 4s ease-in-out infinite 1s; }
.fc-3 { animation: float 4s ease-in-out infinite 2s; }
.fc-4 { animation: float 4s ease-in-out infinite 3s; }
@keyframes float {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-6px); }
}

/* Toolbar */
.catalog-toolbar {
  background: #fff;
  border-bottom: 1px solid #e5e7eb;
  padding: 0;
  position: sticky;
  top: 72px;
  z-index: 100;
  box-shadow: 0 2px 8px rgba(0,0,0,0.06);
}
.catalog-toolbar-inner {
  max-width: 1400px;
  margin: 0 auto;
  padding: 14px 60px;
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.results-count {
  font-size: 0.9rem;
  color: #6b7280;
  font-weight: 500;
}
.results-count strong { color: #1a1a2e; }
.toolbar-right {
  display: flex;
  align-items: center;
  gap: 12px;
}
.sort-label {
  font-size: 0.85rem;
  color: #9ca3af;
  font-weight: 500;
}
.sort-pills { display: flex; gap: 6px; }
.sort-pill {
  padding: 6px 16px;
  border-radius: 50px;
  font-size: 0.8rem;
  font-weight: 600;
  color: #6b7280;
  background: #f4f5f7;
  border: 1px solid #e5e7eb;
  text-decoration: none;
  transition: all 0.2s;
}
.sort-pill:hover, .sort-pill.active {
  background: #1a1a2e;
  color: #fff !important;
  border-color: #1a1a2e;
}

/* Grid */
.catalog-products-wrap {
  max-width: 1400px;
  margin: 0 auto;
  padding: 48px 60px 80px;
}
.catalog-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 28px;
}

/* Card */
.catalog-card {
  background: #fff;
  border-radius: 16px;
  overflow: hidden;
  border: 1px solid #e5e7eb;
  box-shadow: 0 2px 10px rgba(0,0,0,0.06);
  transition: all 0.35s cubic-bezier(0.4,0,0.2,1);
  display: flex;
  flex-direction: column;
}
.catalog-card:hover {
  transform: translateY(-8px);
  box-shadow: 0 20px 60px rgba(0,0,0,0.13);
  border-color: rgba(233,69,96,0.25);
}

/* Card image */
.catalog-card-image {
  position: relative;
  overflow: hidden;
  height: 260px;
  background: #f8f9fa;
}
.catalog-card-image img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.5s cubic-bezier(0.4,0,0.2,1);
  display: block;
}
.catalog-card:hover .catalog-card-image img {
  transform: scale(1.06);
}
.catalog-card-placeholder {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #f4f5f7, #e9ecef);
  font-size: 5rem;
}

/* Overlay */
.catalog-card-overlay {
  position: absolute;
  inset: 0;
  background: rgba(26,26,46,0.55);
  display: flex;
  align-items: center;
  justify-content: center;
  opacity: 0;
  transition: opacity 0.3s ease;
  backdrop-filter: blur(2px);
}
.catalog-card:hover .catalog-card-overlay { opacity: 1; }
.overlay-btn {
  background: #fff;
  color: #1a1a2e !important;
  padding: 12px 28px;
  border-radius: 50px;
  font-size: 0.875rem;
  font-weight: 700;
  text-decoration: none;
  transition: all 0.2s;
  letter-spacing: 0.3px;
}
.overlay-btn:hover {
  background: #e94560;
  color: #fff !important;
}

/* Badges */
.catalog-badge {
  position: absolute;
  top: 14px;
  font-size: 0.7rem;
  font-weight: 800;
  padding: 4px 10px;
  border-radius: 4px;
  letter-spacing: 1px;
  text-transform: uppercase;
  z-index: 2;
}
.sale-badge { left: 14px; background: #e94560; color: #fff; }
.stock-badge { right: 14px; background: #f5a623; color: #fff; }

/* Card body */
.catalog-card-body {
  padding: 22px 24px 24px;
  display: flex;
  flex-direction: column;
  flex: 1;
}
.catalog-card-meta {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 10px;
}
.catalog-card-cat {
  font-size: 0.72rem;
  font-weight: 700;
  letter-spacing: 1.5px;
  text-transform: uppercase;
  color: #e94560;
}
.catalog-card-rating {
  font-size: 0.78rem;
  color: #f5a623;
  font-weight: 700;
}
.catalog-card-title {
  font-family: 'Poppins', sans-serif;
  font-size: 1.05rem;
  font-weight: 700;
  margin: 0 0 8px;
  line-height: 1.35;
}
.catalog-card-title a {
  color: #1a1a2e !important;
  text-decoration: none;
  transition: color 0.2s;
}
.catalog-card-title a:hover { color: #e94560 !important; }
.catalog-card-desc {
  font-size: 0.85rem;
  color: #6b7280;
  margin: 0 0 20px;
  line-height: 1.6;
  flex: 1;
}

/* Card footer */
.catalog-card-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding-top: 18px;
  border-top: 1px solid #f0f0f0;
}
.catalog-card-price { display: flex; flex-direction: column; gap: 2px; }
.price-current {
  font-family: 'Poppins', sans-serif;
  font-size: 1.25rem;
  font-weight: 800;
  color: #1a1a2e;
}
.price-original {
  font-size: 0.82rem;
  color: #9ca3af;
  text-decoration: line-through;
}

/* Add to cart button */
.catalog-atc-btn {
  background: linear-gradient(135deg, #e94560, #c73652);
  color: #fff !important;
  padding: 11px 22px;
  border-radius: 50px;
  font-size: 0.82rem;
  font-weight: 700;
  text-decoration: none !important;
  white-space: nowrap;
  transition: all 0.3s ease;
  box-shadow: 0 4px 14px rgba(233,69,96,0.3);
  display: inline-flex;
  align-items: center;
  gap: 6px;
}
.catalog-atc-btn:hover {
  transform: translateY(-1px);
  box-shadow: 0 6px 20px rgba(233,69,96,0.45);
}
.catalog-atc-btn::before { content: '+'; font-size: 1rem; font-weight: 800; }

/* Empty */
.catalog-empty {
  grid-column: 1/-1;
  text-align: center;
  padding: 80px 20px;
  color: #9ca3af;
}
.catalog-empty span { font-size: 4rem; display: block; margin-bottom: 16px; }

@media (max-width: 768px) {
  .catalog-hero { flex-direction: column; padding: 50px 24px; }
  .catalog-hero-grid { width: 100%; }
  .catalog-toolbar-inner { padding: 12px 24px; flex-wrap: wrap; gap: 10px; }
  .catalog-products-wrap { padding: 32px 24px 60px; }
  .catalog-grid { grid-template-columns: repeat(auto-fill, minmax(260px, 1fr)); gap: 20px; }
}
</style>

<?php get_footer(); ?>
ENDPHP

echo "  ✓ Products page template created"

# Assign the template to the Products (cart) page
wp post meta update "$CART_PAGE_ID" _wp_page_template "templates/products-page.php"
echo "  ✓ Template assigned to Products page (ID: $CART_PAGE_ID)"

# ─────────────────────────────────────────────────────────────
# 4. COMPLETELY REWRITE HOMEPAGE
# ─────────────────────────────────────────────────────────────
echo "[4/5] Rewriting sophisticated homepage..."

cat > "$THEME_DIR/templates/homepage-content.php" << 'ENDHOME'
<?php
$products_url = get_permalink(get_option('woocommerce_cart_page_id'));

// Get product data for spotlight
$spotlight_args = [
    'post_type'      => 'product',
    'posts_per_page' => 3,
    'post_status'    => 'publish',
    'orderby'        => 'date',
    'order'          => 'DESC',
];
$spotlight_q = new WP_Query($spotlight_args);
$spotlight_products = $spotlight_q->posts;
wp_reset_postdata();
?>

<!-- ══════════════════════════════════════════════ -->
<!-- HERO — SPLIT LAYOUT                           -->
<!-- ══════════════════════════════════════════════ -->
<section class="ts-hero">
  <div class="ts-hero-left">
    <div class="ts-hero-content">
      <div class="ts-pill-badge">
        <span class="ts-pill-dot"></span>
        New Arrivals · Summer 2025
      </div>
      <h1 class="ts-hero-title">
        Tech That
        <span class="ts-title-gradient">Elevates</span>
        Your Work
      </h1>
      <p class="ts-hero-sub">
        Discover our curated collection of premium laptops, monitors, and peripherals — engineered for professionals who demand the best.
      </p>
      <div class="ts-hero-actions">
        <a href="<?php echo esc_url($products_url); ?>" class="ts-btn-primary">
          <span>Explore Products</span>
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M5 12h14M12 5l7 7-7 7"/></svg>
        </a>
        <a href="#ts-featured" class="ts-btn-ghost">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><path d="M10 15l5-3-5-3v6z" fill="currentColor" stroke="none"/></svg>
          See Featured
        </a>
      </div>
      <div class="ts-hero-trust">
        <div class="ts-trust-pill">✓ Free Shipping $50+</div>
        <div class="ts-trust-pill">✓ 2-Year Warranty</div>
        <div class="ts-trust-pill">✓ 30-Day Returns</div>
      </div>
    </div>
  </div>

  <div class="ts-hero-right">
    <div class="ts-hero-visual">
      <!-- Main product highlight -->
      <?php
      $hero_product = null;
      if (!empty($spotlight_products)) {
          $hero_product = wc_get_product($spotlight_products[0]->ID);
          $hero_img = get_the_post_thumbnail_url($spotlight_products[0]->ID, 'large');
      }
      ?>
      <div class="ts-hero-card">
        <div class="ts-hero-card-img">
          <?php if (!empty($hero_img)): ?>
            <img src="<?php echo esc_url($hero_img); ?>" alt="<?php echo esc_attr($spotlight_products[0]->post_title); ?>">
          <?php else: ?>
            <div class="ts-hero-placeholder">💻</div>
          <?php endif; ?>
        </div>
        <?php if ($hero_product): ?>
        <div class="ts-hero-card-info">
          <div class="ts-hero-card-tag">⚡ Best Seller</div>
          <div class="ts-hero-card-name"><?php echo esc_html($hero_product->get_name()); ?></div>
          <div class="ts-hero-card-price">
            <?php
            $sale = $hero_product->get_sale_price();
            $reg  = $hero_product->get_regular_price();
            if ($sale):
            ?><span class="ts-price-now">$<?php echo number_format((float)$sale,2); ?></span>
              <span class="ts-price-was">$<?php echo number_format((float)$reg,2); ?></span>
            <?php else: ?>
              <span class="ts-price-now">$<?php echo number_format((float)$reg,2); ?></span>
            <?php endif; ?>
          </div>
          <a href="<?php echo esc_url($products_url); ?>" class="ts-hero-card-btn">View All →</a>
        </div>
        <?php endif; ?>
      </div>

      <!-- Floating stat bubbles -->
      <div class="ts-bubble ts-bubble-1">
        <span class="ts-bubble-num">4.9</span>
        <span class="ts-bubble-lbl">Rating</span>
        <div class="ts-stars">★★★★★</div>
      </div>
      <div class="ts-bubble ts-bubble-2">
        <span class="ts-bubble-num">500+</span>
        <span class="ts-bubble-lbl">Products</span>
      </div>
      <div class="ts-bubble ts-bubble-3">
        <span class="ts-bubble-num">24/7</span>
        <span class="ts-bubble-lbl">Support</span>
      </div>

      <!-- Background blobs -->
      <div class="ts-blob ts-blob-1"></div>
      <div class="ts-blob ts-blob-2"></div>
    </div>
  </div>
</section>

<!-- ══════════════════════════════════════════════ -->
<!-- MARQUEE TRUST BAR                             -->
<!-- ══════════════════════════════════════════════ -->
<div class="ts-marquee-bar">
  <div class="ts-marquee-track">
    <?php
    $items = [
      '🚚 Free Shipping on orders $50+',
      '🔒 256-bit SSL Security',
      '↩️ 30-Day Free Returns',
      '🏆 2-Year Warranty',
      '⚡ Same-Day Dispatch',
      '💬 24/7 Expert Support',
      '🎯 Best Price Guarantee',
      '📦 Over 500 Products',
    ];
    $repeated = array_merge($items, $items, $items);
    foreach ($repeated as $item): ?>
      <span class="ts-marquee-item"><?php echo $item; ?></span>
      <span class="ts-marquee-sep">·</span>
    <?php endforeach; ?>
  </div>
</div>

<!-- ══════════════════════════════════════════════ -->
<!-- CATEGORY SHOWCASE — BENTO GRID               -->
<!-- ══════════════════════════════════════════════ -->
<section class="ts-bento-section">
  <div class="ts-container">
    <div class="ts-section-header">
      <div>
        <span class="ts-eyebrow">Browse Categories</span>
        <h2 class="ts-section-title">Everything You Need</h2>
      </div>
      <a href="<?php echo esc_url($products_url); ?>" class="ts-link-arrow">All Products →</a>
    </div>

    <div class="ts-bento-grid">
      <a href="<?php echo esc_url($products_url); ?>" class="ts-bento-card ts-bento-large">
        <div class="ts-bento-bg" style="background:linear-gradient(135deg,#1a1a2e 0%,#0f3460 100%)"></div>
        <div class="ts-bento-body">
          <span class="ts-bento-icon">💻</span>
          <h3>Laptops & Notebooks</h3>
          <p>Ultrabooks, workstations & gaming laptops for every workflow</p>
          <span class="ts-bento-link">Shop Now →</span>
        </div>
      </a>
      <a href="<?php echo esc_url($products_url); ?>" class="ts-bento-card ts-bento-med">
        <div class="ts-bento-bg" style="background:linear-gradient(135deg,#16213e 0%,#533483 100%)"></div>
        <div class="ts-bento-body">
          <span class="ts-bento-icon">🖥️</span>
          <h3>Monitors</h3>
          <p>4K, Ultrawide & curved displays</p>
          <span class="ts-bento-link">Explore →</span>
        </div>
      </a>
      <a href="<?php echo esc_url($products_url); ?>" class="ts-bento-card ts-bento-med">
        <div class="ts-bento-bg" style="background:linear-gradient(135deg,#0f3460 0%,#e94560 100%)"></div>
        <div class="ts-bento-body">
          <span class="ts-bento-icon">⌨️</span>
          <h3>Keyboards</h3>
          <p>Mechanical, wireless & silent</p>
          <span class="ts-bento-link">Explore →</span>
        </div>
      </a>
      <a href="<?php echo esc_url($products_url); ?>" class="ts-bento-card ts-bento-small">
        <div class="ts-bento-bg" style="background:linear-gradient(135deg,#533483 0%,#e94560 100%)"></div>
        <div class="ts-bento-body">
          <span class="ts-bento-icon">🖱️</span>
          <h3>Mice</h3>
          <span class="ts-bento-link">Shop →</span>
        </div>
      </a>
      <a href="<?php echo esc_url($products_url); ?>" class="ts-bento-card ts-bento-small">
        <div class="ts-bento-bg" style="background:linear-gradient(135deg,#1a1a2e 0%,#f5a623 100%)"></div>
        <div class="ts-bento-body">
          <span class="ts-bento-icon">🔌</span>
          <h3>Accessories</h3>
          <span class="ts-bento-link">Shop →</span>
        </div>
      </a>
    </div>
  </div>
</section>

<!-- ══════════════════════════════════════════════ -->
<!-- FEATURED PRODUCTS — MAGAZINE LAYOUT          -->
<!-- ══════════════════════════════════════════════ -->
<section class="ts-featured-section" id="ts-featured">
  <div class="ts-container">
    <div class="ts-section-header">
      <div>
        <span class="ts-eyebrow">Hand-Picked</span>
        <h2 class="ts-section-title">Featured This Week</h2>
      </div>
    </div>

    <div class="ts-featured-grid">
      <?php
      $feat_args = [
          'post_type'      => 'product',
          'posts_per_page' => 5,
          'post_status'    => 'publish',
          'orderby'        => 'date',
          'order'          => 'DESC',
      ];
      $feat_q = new WP_Query($feat_args);
      $feat_idx = 0;
      while ($feat_q->have_posts()): $feat_q->the_post();
          global $product;
          $product = wc_get_product(get_the_ID());
          $img     = get_the_post_thumbnail_url(get_the_ID(), 'medium_large');
          $sale    = $product->get_sale_price();
          $reg     = $product->get_regular_price();
          $class   = ($feat_idx === 0) ? 'ts-feat-hero' : 'ts-feat-card';
      ?>
      <div class="<?php echo $class; ?>">
        <div class="ts-feat-img-wrap">
          <?php if ($sale): ?><span class="ts-feat-badge">SALE</span><?php endif; ?>
          <?php if ($img): ?>
            <img src="<?php echo esc_url($img); ?>" alt="<?php the_title_attribute(); ?>" loading="lazy">
          <?php else: ?>
            <div class="ts-feat-placeholder">
              <?php
                $t = get_the_title();
                if (strpos($t,'Laptop')!==false) echo '💻';
                elseif (strpos($t,'Monitor')!==false) echo '🖥️';
                elseif (strpos($t,'Keyboard')!==false) echo '⌨️';
                elseif (strpos($t,'Mouse')!==false) echo '🖱️';
                else echo '🔌';
              ?>
            </div>
          <?php endif; ?>
        </div>
        <div class="ts-feat-info">
          <div class="ts-feat-rating">★★★★★ <span>4.9</span></div>
          <h3 class="ts-feat-title"><a href="<?php the_permalink(); ?>"><?php the_title(); ?></a></h3>
          <?php if ($feat_idx === 0): ?>
          <p class="ts-feat-desc"><?php
            $desc = $product->get_short_description() ?: $product->get_description();
            echo wp_trim_words(wp_strip_all_tags($desc), 18, '...');
          ?></p>
          <?php endif; ?>
          <div class="ts-feat-foot">
            <div class="ts-feat-price">
              <?php if ($sale): ?>
                <strong>$<?php echo number_format((float)$sale,2); ?></strong>
                <s>$<?php echo number_format((float)$reg,2); ?></s>
              <?php else: ?>
                <strong>$<?php echo number_format((float)$reg,2); ?></strong>
              <?php endif; ?>
            </div>
            <a href="?add-to-cart=<?php the_ID(); ?>" class="ts-feat-atc">+ Add</a>
          </div>
        </div>
      </div>
      <?php $feat_idx++; endwhile; wp_reset_postdata(); ?>
    </div>

    <div class="ts-featured-cta">
      <a href="<?php echo esc_url($products_url); ?>" class="ts-btn-primary">
        Browse All Products
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M5 12h14M12 5l7 7-7 7"/></svg>
      </a>
    </div>
  </div>
</section>

<!-- ══════════════════════════════════════════════ -->
<!-- SOCIAL PROOF STRIP                            -->
<!-- ══════════════════════════════════════════════ -->
<section class="ts-proof-section">
  <div class="ts-container">
    <div class="ts-proof-grid">
      <div class="ts-proof-stat">
        <span class="ts-proof-num">12,400+</span>
        <span class="ts-proof-lbl">Happy Customers</span>
      </div>
      <div class="ts-proof-divider"></div>
      <div class="ts-proof-stat">
        <span class="ts-proof-num">4.9 ★</span>
        <span class="ts-proof-lbl">Average Rating</span>
      </div>
      <div class="ts-proof-divider"></div>
      <div class="ts-proof-stat">
        <span class="ts-proof-num">98%</span>
        <span class="ts-proof-lbl">On-Time Delivery</span>
      </div>
      <div class="ts-proof-divider"></div>
      <div class="ts-proof-stat">
        <span class="ts-proof-num">500+</span>
        <span class="ts-proof-lbl">Premium Products</span>
      </div>
    </div>
  </div>
</section>

<!-- ══════════════════════════════════════════════ -->
<!-- VALUE PROPS — GLASSMORPHISM CARDS            -->
<!-- ══════════════════════════════════════════════ -->
<section class="ts-values-section">
  <div class="ts-values-bg"></div>
  <div class="ts-container ts-values-inner">
    <div class="ts-section-header ts-section-header--light">
      <div>
        <span class="ts-eyebrow ts-eyebrow--light">Why TechStore Pro</span>
        <h2 class="ts-section-title ts-section-title--light">The Smart Choice</h2>
      </div>
    </div>
    <div class="ts-values-grid">
      <div class="ts-value-card">
        <div class="ts-value-icon-wrap"><span>🎯</span></div>
        <h3>Expert Curation</h3>
        <p>Every product is personally tested by our team of engineers before we list it.</p>
      </div>
      <div class="ts-value-card">
        <div class="ts-value-icon-wrap"><span>💰</span></div>
        <h3>Price Match</h3>
        <p>Found it cheaper? We'll beat any verified price — guaranteed, no hassle.</p>
      </div>
      <div class="ts-value-card">
        <div class="ts-value-icon-wrap"><span>⚡</span></div>
        <h3>Fast Dispatch</h3>
        <p>Orders placed before 2pm ship the same day. Most arrive within 48 hours.</p>
      </div>
      <div class="ts-value-card">
        <div class="ts-value-icon-wrap"><span>🛡️</span></div>
        <h3>Buyer Guarantee</h3>
        <p>Not happy? Return it within 30 days. No questions, no complications.</p>
      </div>
    </div>
  </div>
</section>


<style>
/* ═══════════════════════════════════════════════════════
   HOMEPAGE STYLES
═══════════════════════════════════════════════════════ */

/* Container */
.ts-container {
  max-width: 1320px;
  margin: 0 auto;
  padding: 0 60px;
}

/* ── HERO ────────────────────────────────────────────── */
.ts-hero {
  min-height: 92vh;
  display: grid;
  grid-template-columns: 1fr 1fr;
  background: linear-gradient(150deg, #1a1a2e 0%, #16213e 100%);
  overflow: hidden;
}

.ts-hero-left {
  display: flex;
  align-items: center;
  padding: 80px 60px 80px 80px;
}

.ts-hero-content { max-width: 520px; }

/* Pill badge */
.ts-pill-badge {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  background: rgba(233,69,96,0.12);
  border: 1px solid rgba(233,69,96,0.3);
  color: #ff8ca0;
  font-size: 0.78rem;
  font-weight: 600;
  letter-spacing: 1.5px;
  text-transform: uppercase;
  padding: 7px 18px;
  border-radius: 50px;
  margin-bottom: 28px;
}
.ts-pill-dot {
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: #e94560;
  animation: blink 1.5s ease-in-out infinite;
}
@keyframes blink { 0%,100%{opacity:1} 50%{opacity:0.3} }

/* Title */
.ts-hero-title {
  font-family: 'Poppins', sans-serif !important;
  font-size: clamp(2.8rem, 4vw, 4.2rem) !important;
  font-weight: 800 !important;
  color: #fff !important;
  line-height: 1.1 !important;
  margin: 0 0 24px !important;
  letter-spacing: -1px;
}
.ts-title-gradient {
  background: linear-gradient(135deg, #e94560, #f5a623);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  display: block;
}

.ts-hero-sub {
  font-size: 1.1rem !important;
  color: rgba(255,255,255,0.65) !important;
  line-height: 1.75 !important;
  margin: 0 0 36px !important;
}

/* Action buttons */
.ts-hero-actions {
  display: flex;
  gap: 16px;
  align-items: center;
  margin-bottom: 36px;
  flex-wrap: wrap;
}
.ts-btn-primary {
  display: inline-flex;
  align-items: center;
  gap: 10px;
  background: linear-gradient(135deg, #e94560, #c73652);
  color: #fff !important;
  font-size: 0.95rem;
  font-weight: 700;
  padding: 15px 32px;
  border-radius: 50px;
  text-decoration: none !important;
  transition: all 0.3s ease;
  box-shadow: 0 8px 28px rgba(233,69,96,0.4);
  letter-spacing: 0.3px;
}
.ts-btn-primary:hover {
  transform: translateY(-2px);
  box-shadow: 0 12px 36px rgba(233,69,96,0.55);
  color: #fff !important;
}
.ts-btn-large { padding: 18px 44px; font-size: 1.05rem; }

.ts-btn-ghost {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  color: rgba(255,255,255,0.8) !important;
  font-size: 0.9rem;
  font-weight: 600;
  text-decoration: none !important;
  transition: color 0.2s;
}
.ts-btn-ghost:hover { color: #fff !important; }

/* Trust pills */
.ts-hero-trust {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
}
.ts-trust-pill {
  background: rgba(255,255,255,0.07);
  border: 1px solid rgba(255,255,255,0.12);
  color: rgba(255,255,255,0.65);
  font-size: 0.78rem;
  font-weight: 500;
  padding: 6px 14px;
  border-radius: 50px;
}

/* ── HERO RIGHT ────────────────────────────────────── */
.ts-hero-right {
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 60px;
  position: relative;
}
.ts-hero-visual { position: relative; width: 100%; max-width: 480px; }

/* Main card */
.ts-hero-card {
  background: rgba(255,255,255,0.05);
  border: 1px solid rgba(255,255,255,0.1);
  border-radius: 24px;
  overflow: hidden;
  backdrop-filter: blur(10px);
  box-shadow: 0 32px 80px rgba(0,0,0,0.4);
  position: relative;
  z-index: 2;
}
.ts-hero-card-img {
  height: 300px;
  overflow: hidden;
  background: rgba(255,255,255,0.03);
}
.ts-hero-card-img img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.6s ease;
}
.ts-hero-card:hover .ts-hero-card-img img { transform: scale(1.04); }
.ts-hero-placeholder {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 5rem;
}
.ts-hero-card-info {
  padding: 24px 28px 28px;
}
.ts-hero-card-tag {
  font-size: 0.72rem;
  font-weight: 800;
  letter-spacing: 2px;
  text-transform: uppercase;
  color: #f5a623;
  margin-bottom: 8px;
}
.ts-hero-card-name {
  font-family: 'Poppins', sans-serif;
  font-size: 1.15rem;
  font-weight: 700;
  color: #fff;
  margin-bottom: 12px;
  line-height: 1.3;
}
.ts-hero-card-price {
  display: flex;
  align-items: baseline;
  gap: 10px;
  margin-bottom: 18px;
}
.ts-price-now {
  font-family: 'Poppins', sans-serif;
  font-size: 1.6rem;
  font-weight: 800;
  color: #e94560;
}
.ts-price-was {
  font-size: 1rem;
  color: rgba(255,255,255,0.35);
  text-decoration: line-through;
}
.ts-hero-card-btn {
  display: inline-block;
  background: #e94560;
  color: #fff !important;
  font-size: 0.85rem;
  font-weight: 700;
  padding: 10px 24px;
  border-radius: 50px;
  text-decoration: none !important;
  transition: all 0.3s;
}
.ts-hero-card-btn:hover { background: #c73652; }

/* Floating bubbles */
.ts-bubble {
  position: absolute;
  background: #fff;
  border-radius: 16px;
  padding: 14px 18px;
  box-shadow: 0 12px 40px rgba(0,0,0,0.25);
  z-index: 3;
  text-align: center;
  animation: floatBubble 4s ease-in-out infinite;
}
.ts-bubble-num {
  display: block;
  font-family: 'Poppins', sans-serif;
  font-size: 1.3rem;
  font-weight: 800;
  color: #1a1a2e;
  line-height: 1;
}
.ts-bubble-lbl {
  font-size: 0.7rem;
  color: #9ca3af;
  font-weight: 500;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}
.ts-stars { color: #f5a623; font-size: 0.7rem; margin-top: 3px; }
.ts-bubble-1 { top: -20px; right: -20px; animation-delay: 0s; }
.ts-bubble-2 { bottom: 120px; left: -30px; animation-delay: 1.3s; }
.ts-bubble-3 { bottom: -20px; right: 40px; animation-delay: 2.6s; }

@keyframes floatBubble {
  0%,100%{transform:translateY(0)} 50%{transform:translateY(-10px)}
}

/* Background blobs */
.ts-blob {
  position: absolute;
  border-radius: 50%;
  filter: blur(60px);
  opacity: 0.18;
  z-index: 1;
}
.ts-blob-1 {
  width: 350px; height: 350px;
  background: #e94560;
  top: -80px; right: -60px;
}
.ts-blob-2 {
  width: 250px; height: 250px;
  background: #f5a623;
  bottom: -40px; left: -40px;
}

/* ── MARQUEE BAR ─────────────────────────────────── */
.ts-marquee-bar {
  background: #e94560;
  padding: 14px 0;
  overflow: hidden;
  white-space: nowrap;
}
.ts-marquee-track {
  display: inline-block;
  animation: marqueeScroll 35s linear infinite;
}
.ts-marquee-item {
  display: inline-block;
  font-size: 0.82rem;
  font-weight: 700;
  color: rgba(255,255,255,0.92);
  letter-spacing: 0.5px;
  text-transform: uppercase;
  padding: 0 6px;
}
.ts-marquee-sep {
  display: inline-block;
  color: rgba(255,255,255,0.4);
  margin: 0 12px;
}
@keyframes marqueeScroll {
  from { transform: translateX(0); }
  to   { transform: translateX(-33.333%); }
}

/* ── SECTION HEADERS ─────────────────────────────── */
.ts-section-header {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  margin-bottom: 40px;
  gap: 20px;
}
.ts-eyebrow {
  display: block;
  font-size: 0.75rem;
  font-weight: 800;
  letter-spacing: 3px;
  text-transform: uppercase;
  color: #e94560;
  margin-bottom: 8px;
}
.ts-eyebrow--light { color: rgba(233,69,96,0.8); }
.ts-section-title {
  font-family: 'Poppins', sans-serif !important;
  font-size: clamp(1.7rem, 2.5vw, 2.3rem) !important;
  font-weight: 800 !important;
  color: #1a1a2e !important;
  margin: 0 !important;
  line-height: 1.2 !important;
}
.ts-section-title--light { color: #fff !important; }
.ts-link-arrow {
  font-size: 0.9rem;
  font-weight: 700;
  color: #e94560 !important;
  text-decoration: none;
  white-space: nowrap;
  transition: gap 0.2s;
}
.ts-link-arrow:hover { color: #c73652 !important; }

/* ── BENTO GRID ──────────────────────────────────── */
.ts-bento-section {
  background: #f4f5f7;
  padding: 90px 0;
}
.ts-bento-grid {
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  grid-template-rows: auto auto;
  gap: 16px;
  height: 480px;
}
.ts-bento-card {
  position: relative;
  border-radius: 20px;
  overflow: hidden;
  text-decoration: none !important;
  transition: transform 0.35s ease, box-shadow 0.35s ease;
  cursor: pointer;
}
.ts-bento-card:hover { transform: translateY(-6px); box-shadow: 0 24px 60px rgba(0,0,0,0.22); }
.ts-bento-large { grid-column: span 3; grid-row: span 2; }
.ts-bento-med   { grid-column: span 2; }
.ts-bento-small { grid-column: span 1; }

.ts-bento-bg {
  position: absolute;
  inset: 0;
  transition: transform 0.4s ease;
}
.ts-bento-card:hover .ts-bento-bg { transform: scale(1.03); }

.ts-bento-body {
  position: absolute;
  inset: 0;
  padding: 32px;
  display: flex;
  flex-direction: column;
  justify-content: flex-end;
  background: linear-gradient(to top, rgba(0,0,0,0.55) 0%, transparent 60%);
}
.ts-bento-large .ts-bento-body { padding: 40px; }
.ts-bento-icon { font-size: 2.2rem; margin-bottom: 10px; display: block; }
.ts-bento-large .ts-bento-icon { font-size: 3rem; }
.ts-bento-body h3 {
  font-family: 'Poppins', sans-serif;
  color: #fff !important;
  font-size: 1.1rem;
  font-weight: 700;
  margin: 0 0 6px;
}
.ts-bento-large .ts-bento-body h3 { font-size: 1.7rem; }
.ts-bento-body p {
  color: rgba(255,255,255,0.7);
  font-size: 0.85rem;
  margin: 0 0 14px;
  line-height: 1.5;
}
.ts-bento-link {
  font-size: 0.8rem;
  font-weight: 700;
  color: #fff;
  letter-spacing: 0.5px;
  opacity: 0.8;
  transition: opacity 0.2s;
}
.ts-bento-card:hover .ts-bento-link { opacity: 1; }

/* ── FEATURED PRODUCTS GRID ──────────────────────── */
.ts-featured-section { background: #fff; padding: 90px 0; }
.ts-featured-grid {
  display: grid;
  grid-template-columns: 1.5fr 1fr 1fr;
  grid-template-rows: 1fr 1fr;
  gap: 20px;
  min-height: 600px;
  margin-bottom: 50px;
}
.ts-feat-hero {
  grid-column: 1;
  grid-row: 1 / 3;
  border-radius: 20px;
  overflow: hidden;
  border: 1px solid #e5e7eb;
  display: flex;
  flex-direction: column;
  background: #fff;
  box-shadow: 0 4px 20px rgba(0,0,0,0.07);
  transition: all 0.35s ease;
}
.ts-feat-hero:hover { transform: translateY(-6px); box-shadow: 0 16px 50px rgba(0,0,0,0.13); }
.ts-feat-card {
  border-radius: 20px;
  overflow: hidden;
  border: 1px solid #e5e7eb;
  display: flex;
  gap: 0;
  background: #fff;
  box-shadow: 0 4px 20px rgba(0,0,0,0.07);
  transition: all 0.35s ease;
  flex-direction: row;
  align-items: stretch;
}
.ts-feat-card:hover { transform: translateX(4px); box-shadow: 0 8px 30px rgba(0,0,0,0.12); border-color: rgba(233,69,96,0.3); }

.ts-feat-img-wrap {
  position: relative;
  overflow: hidden;
  background: #f8f9fa;
  flex-shrink: 0;
}
.ts-feat-hero .ts-feat-img-wrap {
  height: 320px;
  width: 100%;
}
.ts-feat-card .ts-feat-img-wrap {
  width: 130px;
  min-height: 100%;
}
.ts-feat-img-wrap img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.4s ease;
  display: block;
}
.ts-feat-hero:hover .ts-feat-img-wrap img,
.ts-feat-card:hover .ts-feat-img-wrap img { transform: scale(1.05); }
.ts-feat-placeholder {
  width: 100%;
  height: 100%;
  min-height: 120px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 3.5rem;
  background: linear-gradient(135deg, #f4f5f7, #e9ecef);
}
.ts-feat-badge {
  position: absolute;
  top: 12px;
  left: 12px;
  background: #e94560;
  color: #fff;
  font-size: 0.65rem;
  font-weight: 800;
  padding: 3px 9px;
  border-radius: 4px;
  letter-spacing: 1.5px;
  text-transform: uppercase;
  z-index: 2;
}

.ts-feat-info {
  padding: 24px;
  display: flex;
  flex-direction: column;
  flex: 1;
}
.ts-feat-rating {
  font-size: 0.75rem;
  color: #f5a623;
  font-weight: 700;
  margin-bottom: 8px;
}
.ts-feat-rating span { color: #9ca3af; font-weight: 500; }
.ts-feat-title {
  font-family: 'Poppins', sans-serif;
  font-size: 1rem;
  font-weight: 700;
  margin: 0 0 8px;
  line-height: 1.35;
  flex: 1;
}
.ts-feat-hero .ts-feat-title { font-size: 1.3rem; margin-bottom: 12px; }
.ts-feat-title a { color: #1a1a2e !important; text-decoration: none; transition: color 0.2s; }
.ts-feat-title a:hover { color: #e94560 !important; }
.ts-feat-desc {
  font-size: 0.88rem;
  color: #6b7280;
  line-height: 1.65;
  margin: 0 0 20px;
  flex: 1;
}
.ts-feat-foot {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  margin-top: auto;
  padding-top: 16px;
  border-top: 1px solid #f0f0f0;
}
.ts-feat-price strong {
  font-family: 'Poppins', sans-serif;
  font-size: 1.2rem;
  font-weight: 800;
  color: #1a1a2e;
}
.ts-feat-price s { font-size: 0.85rem; color: #9ca3af; margin-left: 6px; }
.ts-feat-atc {
  background: #1a1a2e;
  color: #fff !important;
  font-size: 0.78rem;
  font-weight: 700;
  padding: 9px 18px;
  border-radius: 50px;
  text-decoration: none !important;
  white-space: nowrap;
  transition: all 0.25s;
}
.ts-feat-atc:hover { background: #e94560; }

.ts-featured-cta { text-align: center; }

/* ── PROOF SECTION ───────────────────────────────── */
.ts-proof-section { background: #f4f5f7; padding: 60px 0; }
.ts-proof-grid {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0;
  max-width: 900px;
  margin: 0 auto;
}
.ts-proof-stat { text-align: center; flex: 1; }
.ts-proof-num {
  display: block;
  font-family: 'Poppins', sans-serif;
  font-size: 2.5rem;
  font-weight: 800;
  color: #1a1a2e;
  line-height: 1;
  margin-bottom: 6px;
}
.ts-proof-lbl {
  font-size: 0.82rem;
  color: #6b7280;
  font-weight: 500;
  text-transform: uppercase;
  letter-spacing: 1px;
}
.ts-proof-divider {
  width: 1px;
  height: 60px;
  background: #d1d5db;
  flex-shrink: 0;
}

/* ── VALUES SECTION ──────────────────────────────── */
.ts-values-section {
  position: relative;
  padding: 100px 0;
  overflow: hidden;
}
.ts-values-bg {
  position: absolute;
  inset: 0;
  background: linear-gradient(150deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
}
.ts-values-section::before {
  content: '';
  position: absolute;
  inset: 0;
  background: radial-gradient(ellipse at 30% 70%, rgba(233,69,96,0.12) 0%, transparent 50%),
              radial-gradient(ellipse at 80% 20%, rgba(245,166,35,0.08) 0%, transparent 40%);
}
.ts-values-inner { position: relative; z-index: 1; }
.ts-values-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 24px;
  margin-top: 48px;
}
.ts-value-card {
  background: rgba(255,255,255,0.05);
  border: 1px solid rgba(255,255,255,0.1);
  border-radius: 20px;
  padding: 36px 28px;
  backdrop-filter: blur(8px);
  transition: all 0.3s ease;
}
.ts-value-card:hover {
  background: rgba(255,255,255,0.09);
  border-color: rgba(233,69,96,0.35);
  transform: translateY(-4px);
}
.ts-value-icon-wrap {
  width: 56px;
  height: 56px;
  background: rgba(233,69,96,0.15);
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.6rem;
  margin-bottom: 20px;
}
.ts-value-card h3 {
  font-family: 'Poppins', sans-serif;
  font-size: 1.05rem;
  font-weight: 700;
  color: #fff !important;
  margin: 0 0 10px;
}
.ts-value-card p {
  font-size: 0.88rem;
  color: rgba(255,255,255,0.55);
  line-height: 1.65;
  margin: 0;
}

/* ── CTA BAND ────────────────────────────────────── */
.ts-cta-band {
  background: linear-gradient(135deg, #e94560, #c73652);
  padding: 70px 0;
}
.ts-cta-inner {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 32px;
  flex-wrap: wrap;
}
.ts-cta-text h2 {
  font-family: 'Poppins', sans-serif !important;
  font-size: clamp(1.5rem, 2.5vw, 2rem) !important;
  font-weight: 800 !important;
  color: #fff !important;
  margin: 0 0 8px !important;
}
.ts-cta-text p {
  color: rgba(255,255,255,0.75) !important;
  font-size: 1rem !important;
  margin: 0 !important;
}
.ts-cta-band .ts-btn-primary {
  background: #fff;
  color: #e94560 !important;
  box-shadow: 0 8px 30px rgba(0,0,0,0.2);
  flex-shrink: 0;
}
.ts-cta-band .ts-btn-primary:hover {
  background: #fff;
  transform: translateY(-2px);
  box-shadow: 0 14px 40px rgba(0,0,0,0.25);
  color: #c73652 !important;
}

/* ── RESPONSIVE ──────────────────────────────────── */
@media (max-width: 1024px) {
  .ts-hero { grid-template-columns: 1fr; min-height: auto; }
  .ts-hero-right { display: none; }
  .ts-hero-left { padding: 80px 40px; }
  .ts-bento-grid { height: auto; grid-template-columns: 1fr 1fr; }
  .ts-bento-large { grid-column: span 2; height: 280px; }
  .ts-bento-med,.ts-bento-small { height: 200px; grid-column: span 1; }
  .ts-values-grid { grid-template-columns: 1fr 1fr; }
  .ts-featured-grid { grid-template-columns: 1fr 1fr; }
  .ts-feat-hero { grid-column: span 2; flex-direction: row; }
  .ts-feat-hero .ts-feat-img-wrap { width: 240px; height: auto; }
}
@media (max-width: 768px) {
  .ts-container { padding: 0 24px; }
  .ts-hero-left { padding: 60px 24px; }
  .ts-bento-grid { grid-template-columns: 1fr; height: auto; }
  .ts-bento-large,.ts-bento-med,.ts-bento-small { grid-column: span 1; height: 200px; }
  .ts-values-grid { grid-template-columns: 1fr; }
  .ts-featured-grid { grid-template-columns: 1fr; }
  .ts-feat-hero { grid-column: span 1; flex-direction: column; }
  .ts-feat-hero .ts-feat-img-wrap { width: 100%; height: 220px; }
  .ts-feat-card { flex-direction: column; }
  .ts-feat-card .ts-feat-img-wrap { width: 100%; height: 160px; }
  .ts-proof-grid { flex-wrap: wrap; gap: 24px; }
  .ts-proof-divider { display: none; }
  .ts-cta-inner { flex-direction: column; text-align: center; }
  .ts-section-header { flex-direction: column; align-items: flex-start; }
}
</style>
ENDHOME

echo "  ✓ Sophisticated homepage written"

# ─────────────────────────────────────────────────────────────
# 5. UPDATE FOOTER + FUNCTIONS
# ─────────────────────────────────────────────────────────────
echo "[5/5] Updating footer and functions..."

# Update footer links to say "Products" instead of Cart/Shop
cat > "$THEME_DIR/footer.php" << 'ENDFOOTER'
<?php
/**
 * TechStore Pro Footer
 */
$products_url = get_permalink(get_option('woocommerce_cart_page_id'));
$home_url     = home_url('/');
?>
</div><!-- .col-full -->
</div><!-- .container -->

<footer id="colophon" class="site-footer" role="contentinfo">
  <div class="col-full">
    <div class="footer-widgets-grid">
      <div class="footer-brand">
        <h2 style="color:#fff;font-size:1.6rem;font-family:'Poppins',sans-serif;font-weight:800;margin:0 0 4px;">⚡ TechStore Pro</h2>
        <p style="color:rgba(255,255,255,0.45);font-size:0.72rem;letter-spacing:2px;text-transform:uppercase;margin:0 0 16px;">Premium Tech · Unbeatable Prices</p>
        <p>Your one-stop destination for premium technology products — laptops, monitors, keyboards, and peripherals at the best prices.</p>
        <div class="footer-social">
          <a href="#" title="Twitter">🐦</a>
          <a href="#" title="Facebook">📘</a>
          <a href="#" title="Instagram">📸</a>
          <a href="#" title="YouTube">▶️</a>
        </div>
      </div>
      <div class="footer-col">
        <h4>Navigate</h4>
        <ul>
          <li><a href="<?php echo esc_url($home_url); ?>">Home</a></li>
          <li><a href="<?php echo esc_url($products_url); ?>">Products</a></li>
        </ul>
      </div>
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
      <div class="footer-col">
        <h4>Contact</h4>
        <ul>
          <li style="color:rgba(255,255,255,0.6);font-size:0.9rem;">📍 123 Tech Boulevard, San Francisco</li>
          <li style="color:rgba(255,255,255,0.6);font-size:0.9rem;">📞 +1 (555) 123-4567</li>
          <li style="color:rgba(255,255,255,0.6);font-size:0.9rem;">✉️ support@techstore.pro</li>
          <li style="color:rgba(255,255,255,0.6);font-size:0.9rem;margin-top:12px;">Mon–Fri: 9am–6pm PST</li>
        </ul>
      </div>
    </div>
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

# Update functions.php — removes all Storefront default homepage sections
cat > "$THEME_DIR/functions.php" << 'ENDPHP'
<?php
/**
 * TechStore Pro — Child Theme Functions
 */

// ── STYLES ─────────────────────────────────────────────────
add_action('wp_enqueue_scripts', 'techstore_enqueue_styles', 20);
function techstore_enqueue_styles() {
    wp_enqueue_style('storefront-style', get_template_directory_uri() . '/style.css');
    wp_enqueue_style('google-fonts',
        'https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Poppins:wght@600;700;800&display=swap',
        [], null
    );
    wp_enqueue_style('techstore-style', get_stylesheet_uri(), ['storefront-style', 'google-fonts'], '2.0.0');
}

// ── KILL ALL STOREFRONT DEFAULT HOMEPAGE SECTIONS ──────────
// Bare remove_action (child loads after parent top-level requires)
remove_action('homepage', 'storefront_homepage_content',                    10);
remove_action('homepage', 'storefront_product_categories',                  20);
remove_action('homepage', 'storefront_recent_products',                     30);
remove_action('homepage', 'storefront_featured_products',                   40);
remove_action('homepage', 'storefront_popular_products',                    50);
remove_action('homepage', 'storefront_on_sale_products',                    60);
remove_action('homepage', 'storefront_best_selling_products',               70);
remove_action('homepage', 'storefront_woocommerce_brands_homepage_section', 80);

// Belt-and-suspenders: also inside after_setup_theme and wp
add_action('after_setup_theme', function () {
    remove_action('homepage', 'storefront_homepage_content',                    10);
    remove_action('homepage', 'storefront_product_categories',                  20);
    remove_action('homepage', 'storefront_recent_products',                     30);
    remove_action('homepage', 'storefront_featured_products',                   40);
    remove_action('homepage', 'storefront_popular_products',                    50);
    remove_action('homepage', 'storefront_on_sale_products',                    60);
    remove_action('homepage', 'storefront_best_selling_products',               70);
    remove_action('homepage', 'storefront_woocommerce_brands_homepage_section', 80);
}, 999);

add_action('wp', function () {
    remove_action('homepage', 'storefront_homepage_content',                    10);
    remove_action('homepage', 'storefront_product_categories',                  20);
    remove_action('homepage', 'storefront_recent_products',                     30);
    remove_action('homepage', 'storefront_featured_products',                   40);
    remove_action('homepage', 'storefront_popular_products',                    50);
    remove_action('homepage', 'storefront_on_sale_products',                    60);
    remove_action('homepage', 'storefront_best_selling_products',               70);
    remove_action('homepage', 'storefront_woocommerce_brands_homepage_section', 80);
});

// ── OUR HOMEPAGE CONTENT ───────────────────────────────────
add_action('homepage', 'techstore_homepage_sections', 10);
function techstore_homepage_sections() {
    include get_stylesheet_directory() . '/templates/homepage-content.php';
}

// ── PRODUCTS PAGE TEMPLATE ─────────────────────────────────
add_filter('theme_page_templates', function ($templates) {
    $templates['templates/products-page.php'] = 'Products Catalog';
    return $templates;
});

add_filter('template_include', function ($template) {
    if (is_page()) {
        $custom = get_post_meta(get_the_ID(), '_wp_page_template', true);
        if ($custom && $custom !== 'default') {
            $file = get_stylesheet_directory() . '/' . $custom;
            if (file_exists($file)) return $file;
        }
    }
    return $template;
});

// ── LAYOUT & UX ────────────────────────────────────────────
add_filter('body_class', function ($c) { $c[] = 'techstore-pro'; return $c; });
add_filter('storefront_sticky_header', '__return_false');

add_filter('storefront_sidebar_enabled', function ($enabled) {
    if (is_front_page() || is_page(get_option('woocommerce_cart_page_id'))) return false;
    return $enabled;
});

add_filter('storefront_content_width', function ($width) {
    if (is_front_page() || is_page(get_option('woocommerce_cart_page_id'))) return '100%';
    return $width;
});

add_filter('woocommerce_add_to_cart_redirect', function ($url) {
    $id = get_option('woocommerce_cart_page_id');
    return $id ? get_permalink($id) . '?added=1' : $url;
});

add_filter('excerpt_length', fn () => 15);
ENDPHP

wp rewrite flush --hard 2>/dev/null || true

# Append related products CSS to style.css
cat >> "$THEME_DIR/style.css" << 'ENDCSS'

/* ═══════════════════════════════════════════════════════════
   RELATED PRODUCTS — Complete Redesign
═══════════════════════════════════════════════════════════ */
section.related.products { background:#f4f5f7; margin:0 -9999px !important; padding:70px 9999px !important; clear:both; }
section.related.products > h2 { font-family:'Poppins',sans-serif !important; font-size:1.6rem !important; font-weight:800 !important; color:var(--primary) !important; margin:0 0 40px !important; padding:0 !important; display:flex; align-items:center; gap:14px; }
section.related.products > h2::before { content:''; display:inline-block; width:4px; height:1.4em; background:linear-gradient(180deg,var(--accent),#f5a623); border-radius:4px; flex-shrink:0; }
section.related.products > h2::after { content:''; flex:1; height:1px; background:linear-gradient(to right,var(--border),transparent); margin-left:8px; }
section.related.products ul.products { display:grid !important; grid-template-columns:repeat(3,1fr) !important; gap:24px !important; list-style:none !important; margin:0 !important; padding:0 !important; float:none !important; width:100% !important; }
section.related.products ul.products li.product { background:var(--white) !important; border:1px solid var(--border) !important; border-radius:16px !important; overflow:hidden !important; box-shadow:0 2px 12px rgba(0,0,0,.06) !important; transition:all .3s cubic-bezier(.4,0,.2,1) !important; margin:0 !important; padding:0 !important; float:none !important; width:auto !important; display:flex !important; flex-direction:column !important; position:relative; }
section.related.products ul.products li.product:hover { transform:translateY(-6px) !important; box-shadow:0 16px 48px rgba(0,0,0,.13) !important; border-color:rgba(233,69,96,.25) !important; }
section.related.products ul.products li.product a img { width:100% !important; height:220px !important; object-fit:cover !important; display:block !important; transition:transform .45s cubic-bezier(.4,0,.2,1) !important; border-radius:0 !important; }
section.related.products ul.products li.product:hover a img { transform:scale(1.05) !important; }
section.related.products ul.products li.product .onsale { position:absolute !important; top:12px !important; left:12px !important; background:var(--accent) !important; color:#fff !important; font-size:.68rem !important; font-weight:800 !important; letter-spacing:1.5px !important; text-transform:uppercase !important; padding:4px 10px !important; border-radius:5px !important; z-index:2 !important; min-height:auto !important; line-height:1 !important; }
section.related.products ul.products li.product .woocommerce-loop-product__title, section.related.products ul.products li.product h2 { font-family:'Poppins',sans-serif !important; font-size:.95rem !important; font-weight:700 !important; color:var(--primary) !important; line-height:1.4 !important; padding:16px 18px 4px !important; margin:0 !important; transition:color .2s !important; }
section.related.products ul.products li.product:hover .woocommerce-loop-product__title { color:var(--accent) !important; }
section.related.products ul.products li.product .price { display:flex !important; align-items:baseline !important; gap:8px !important; padding:4px 18px 12px !important; margin:0 !important; }
section.related.products ul.products li.product .price ins { text-decoration:none !important; }
section.related.products ul.products li.product .price .woocommerce-Price-amount { font-family:'Poppins',sans-serif !important; font-weight:800 !important; color:var(--primary) !important; font-size:1.1rem !important; }
section.related.products ul.products li.product .price del .woocommerce-Price-amount { font-weight:400 !important; color:#9ca3af !important; font-size:.85rem !important; }
section.related.products ul.products li.product .price ins .woocommerce-Price-amount { color:var(--accent) !important; }
section.related.products ul.products li.product .button, section.related.products ul.products li.product .add_to_cart_button { display:block !important; margin:auto 18px 18px !important; padding:11px 18px !important; background:var(--primary) !important; color:#fff !important; border:none !important; border-radius:50px !important; font-size:.82rem !important; font-weight:700 !important; text-align:center !important; cursor:pointer !important; text-decoration:none !important; transition:all .25s ease !important; box-shadow:none !important; }
section.related.products ul.products li.product .button:hover { background:var(--accent) !important; box-shadow:0 6px 20px rgba(233,69,96,.35) !important; transform:none !important; }
section.related.products ul.products li.product .button.added { background:#16a34a !important; }
.storefront-product-pagination { display:flex !important; gap:16px !important; margin:40px 0 20px !important; padding:24px !important; background:var(--white) !important; border-radius:16px !important; border:1px solid var(--border) !important; box-shadow:0 2px 10px rgba(0,0,0,.05) !important; }
.storefront-product-pagination a { display:flex !important; align-items:center !important; gap:16px !important; flex:1 !important; text-decoration:none !important; padding:12px 16px !important; border-radius:12px !important; transition:all .25s ease !important; border:1px solid transparent !important; }
.storefront-product-pagination a:hover { background:#f4f5f7 !important; border-color:var(--border) !important; }
.storefront-product-pagination a[rel="next"] { flex-direction:row-reverse !important; text-align:right !important; margin-left:auto !important; }
.storefront-product-pagination a img { width:56px !important; height:56px !important; object-fit:cover !important; border-radius:10px !important; flex-shrink:0 !important; border:1px solid var(--border) !important; }
.storefront-product-pagination .storefront-product-pagination__title { font-family:'Poppins',sans-serif !important; font-size:.88rem !important; font-weight:600 !important; color:var(--primary) !important; line-height:1.4 !important; }
.storefront-product-pagination a::before, .storefront-product-pagination a::after { display:none !important; }
@media(max-width:768px){ section.related.products ul.products { grid-template-columns:repeat(2,1fr) !important; } .storefront-product-pagination { flex-direction:column !important; } }
@media(max-width:480px){ section.related.products ul.products { grid-template-columns:1fr !important; } }
ENDCSS

echo "  ✓ Related products CSS added"

echo ""
echo "╔═══════════════════════════════════════════════════╗"
echo "║        ✅ Redesign Complete!                      ║"
echo "╠═══════════════════════════════════════════════════╣"
echo "║  🏠 Home:     http://localhost:8081               ║"
echo "║  🛍️  Products: http://localhost:8081/products/    ║"
echo "╚═══════════════════════════════════════════════════╝"
