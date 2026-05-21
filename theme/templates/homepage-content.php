<?php
$products_url = get_permalink(get_option('woocommerce_cart_page_id'));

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

<!-- HERO — SPLIT LAYOUT -->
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
            if ($sale): ?>
              <span class="ts-price-now">$<?php echo number_format((float)$sale, 2); ?></span>
              <span class="ts-price-was">$<?php echo number_format((float)$reg, 2); ?></span>
            <?php else: ?>
              <span class="ts-price-now">$<?php echo number_format((float)$reg, 2); ?></span>
            <?php endif; ?>
          </div>
          <a href="<?php echo esc_url($products_url); ?>" class="ts-hero-card-btn">View All →</a>
        </div>
        <?php endif; ?>
      </div>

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

      <div class="ts-blob ts-blob-1"></div>
      <div class="ts-blob ts-blob-2"></div>
    </div>
  </div>
</section>

<!-- MARQUEE TRUST BAR -->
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

<!-- CATEGORY SHOWCASE — BENTO GRID -->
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

<!-- FEATURED PRODUCTS -->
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

<!-- SOCIAL PROOF -->
<section class="ts-proof-section">
  <div class="ts-container">
    <div class="ts-proof-grid">
      <div class="ts-proof-stat"><span class="ts-proof-num">12,400+</span><span class="ts-proof-lbl">Happy Customers</span></div>
      <div class="ts-proof-divider"></div>
      <div class="ts-proof-stat"><span class="ts-proof-num">4.9 ★</span><span class="ts-proof-lbl">Average Rating</span></div>
      <div class="ts-proof-divider"></div>
      <div class="ts-proof-stat"><span class="ts-proof-num">98%</span><span class="ts-proof-lbl">On-Time Delivery</span></div>
      <div class="ts-proof-divider"></div>
      <div class="ts-proof-stat"><span class="ts-proof-num">500+</span><span class="ts-proof-lbl">Premium Products</span></div>
    </div>
  </div>
</section>

<!-- VALUE PROPS -->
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
