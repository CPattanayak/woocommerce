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
      <div class="floating-card fc-1"><span class="fc-icon">💻</span><span>Laptops</span></div>
      <div class="floating-card fc-2"><span class="fc-icon">🖥️</span><span>Monitors</span></div>
      <div class="floating-card fc-3"><span class="fc-icon">⌨️</span><span>Keyboards</span></div>
      <div class="floating-card fc-4"><span class="fc-icon">🖱️</span><span>Mice</span></div>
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
    $orderby  = isset($_GET['orderby']) ? sanitize_text_field($_GET['orderby']) : 'date';
    $order    = 'ASC';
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
          $product  = wc_get_product(get_the_ID());
          $img_url  = get_the_post_thumbnail_url(get_the_ID(), 'medium_large');
          $reg      = $product->get_regular_price();
          $sale     = $product->get_sale_price();
          $stock    = $product->get_stock_quantity();
      ?>
      <div class="catalog-card">
        <div class="catalog-card-image">
          <?php if ($sale): ?><span class="catalog-badge sale-badge">SALE</span><?php endif; ?>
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
            <span class="catalog-card-rating">★ <?php echo $product->get_average_rating() > 0 ? number_format($product->get_average_rating(),1) : '4.8'; ?></span>
          </div>
          <h3 class="catalog-card-title"><a href="<?php the_permalink(); ?>"><?php the_title(); ?></a></h3>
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
            <a href="?add-to-cart=<?php the_ID(); ?>" class="catalog-atc-btn">Add to Cart</a>
          </div>
        </div>
      </div>
      <?php endwhile; wp_reset_postdata();
      else: ?>
        <div class="catalog-empty"><span>🛍️</span><p>No products found.</p></div>
      <?php endif; ?>
    </div>
  </div>

</div>

<style>
.products-catalog-page { background: #f4f5f7; min-height: 100vh; }

.catalog-hero {
  background: linear-gradient(135deg, #1a1a2e 0%, #16213e 60%, #0f3460 100%);
  padding: 80px 60px;
  display: flex; align-items: center; justify-content: space-between;
  gap: 40px; position: relative; overflow: hidden;
}
.catalog-hero::before {
  content: ''; position: absolute; inset: 0;
  background: radial-gradient(ellipse at 80% 50%, rgba(233,69,96,0.12) 0%, transparent 60%);
}
.catalog-hero-inner { position: relative; z-index: 1; max-width: 520px; }
.eyebrow-tag {
  display: inline-block; background: rgba(233,69,96,0.15); color: #e94560;
  border: 1px solid rgba(233,69,96,0.35); padding: 5px 16px; border-radius: 50px;
  font-size: 0.75rem; font-weight: 700; letter-spacing: 2.5px; text-transform: uppercase; margin-bottom: 20px;
}
.catalog-hero-inner h1 {
  font-family: 'Poppins', sans-serif; font-size: clamp(2rem, 3.5vw, 3rem);
  font-weight: 800; color: #fff; margin: 0 0 16px; line-height: 1.15;
}
.catalog-hero-inner p { color: rgba(255,255,255,0.65); font-size: 1rem; line-height: 1.7; margin: 0; }

.catalog-hero-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; position: relative; z-index: 1; flex-shrink: 0; }
.floating-card {
  background: rgba(255,255,255,0.07); border: 1px solid rgba(255,255,255,0.12);
  backdrop-filter: blur(8px); border-radius: 16px; padding: 24px 28px;
  display: flex; flex-direction: column; align-items: center; gap: 8px;
  color: rgba(255,255,255,0.85); font-size: 0.85rem; font-weight: 600;
  transition: all 0.3s ease; cursor: default;
}
.floating-card:hover { background: rgba(233,69,96,0.15); border-color: rgba(233,69,96,0.4); transform: translateY(-3px); }
.fc-icon { font-size: 2rem; }
.fc-1 { animation: float 4s ease-in-out infinite; }
.fc-2 { animation: float 4s ease-in-out infinite 1s; }
.fc-3 { animation: float 4s ease-in-out infinite 2s; }
.fc-4 { animation: float 4s ease-in-out infinite 3s; }
@keyframes float { 0%,100%{transform:translateY(0)} 50%{transform:translateY(-6px)} }

.catalog-toolbar { background:#fff; border-bottom:1px solid #e5e7eb; padding:0; position:sticky; top:72px; z-index:100; box-shadow:0 2px 8px rgba(0,0,0,0.06); }
.catalog-toolbar-inner { max-width:1400px; margin:0 auto; padding:14px 60px; display:flex; align-items:center; justify-content:space-between; }
.results-count { font-size:0.9rem; color:#6b7280; font-weight:500; }
.toolbar-right { display:flex; align-items:center; gap:12px; }
.sort-label { font-size:0.85rem; color:#9ca3af; font-weight:500; }
.sort-pills { display:flex; gap:6px; }
.sort-pill { padding:6px 16px; border-radius:50px; font-size:0.8rem; font-weight:600; color:#6b7280; background:#f4f5f7; border:1px solid #e5e7eb; text-decoration:none; transition:all 0.2s; }
.sort-pill:hover,.sort-pill.active { background:#1a1a2e; color:#fff !important; border-color:#1a1a2e; }

.catalog-products-wrap { max-width:1400px; margin:0 auto; padding:48px 60px 80px; }
.catalog-grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(300px,1fr)); gap:28px; }

.catalog-card { background:#fff; border-radius:16px; overflow:hidden; border:1px solid #e5e7eb; box-shadow:0 2px 10px rgba(0,0,0,0.06); transition:all 0.35s cubic-bezier(0.4,0,0.2,1); display:flex; flex-direction:column; }
.catalog-card:hover { transform:translateY(-8px); box-shadow:0 20px 60px rgba(0,0,0,0.13); border-color:rgba(233,69,96,0.25); }

.catalog-card-image { position:relative; overflow:hidden; height:260px; background:#f8f9fa; }
.catalog-card-image img { width:100%; height:100%; object-fit:cover; transition:transform 0.5s cubic-bezier(0.4,0,0.2,1); display:block; }
.catalog-card:hover .catalog-card-image img { transform:scale(1.06); }
.catalog-card-placeholder { width:100%; height:100%; display:flex; align-items:center; justify-content:center; background:linear-gradient(135deg,#f4f5f7,#e9ecef); font-size:5rem; }

.catalog-card-overlay { position:absolute; inset:0; background:rgba(26,26,46,0.55); display:flex; align-items:center; justify-content:center; opacity:0; transition:opacity 0.3s ease; backdrop-filter:blur(2px); }
.catalog-card:hover .catalog-card-overlay { opacity:1; }
.overlay-btn { background:#fff; color:#1a1a2e !important; padding:12px 28px; border-radius:50px; font-size:0.875rem; font-weight:700; text-decoration:none; transition:all 0.2s; }
.overlay-btn:hover { background:#e94560; color:#fff !important; }

.catalog-badge { position:absolute; top:14px; font-size:0.7rem; font-weight:800; padding:4px 10px; border-radius:4px; letter-spacing:1px; text-transform:uppercase; z-index:2; }
.sale-badge { left:14px; background:#e94560; color:#fff; }
.stock-badge { right:14px; background:#f5a623; color:#fff; }

.catalog-card-body { padding:22px 24px 24px; display:flex; flex-direction:column; flex:1; }
.catalog-card-meta { display:flex; align-items:center; justify-content:space-between; margin-bottom:10px; }
.catalog-card-cat { font-size:0.72rem; font-weight:700; letter-spacing:1.5px; text-transform:uppercase; color:#e94560; }
.catalog-card-rating { font-size:0.78rem; color:#f5a623; font-weight:700; }
.catalog-card-title { font-family:'Poppins',sans-serif; font-size:1.05rem; font-weight:700; margin:0 0 8px; line-height:1.35; }
.catalog-card-title a { color:#1a1a2e !important; text-decoration:none; transition:color 0.2s; }
.catalog-card-title a:hover { color:#e94560 !important; }
.catalog-card-desc { font-size:0.85rem; color:#6b7280; margin:0 0 20px; line-height:1.6; flex:1; }

.catalog-card-footer { display:flex; align-items:center; justify-content:space-between; gap:12px; padding-top:18px; border-top:1px solid #f0f0f0; }
.catalog-card-price { display:flex; flex-direction:column; gap:2px; }
.price-current { font-family:'Poppins',sans-serif; font-size:1.25rem; font-weight:800; color:#1a1a2e; }
.price-original { font-size:0.82rem; color:#9ca3af; text-decoration:line-through; }

.catalog-atc-btn { background:linear-gradient(135deg,#e94560,#c73652); color:#fff !important; padding:11px 22px; border-radius:50px; font-size:0.82rem; font-weight:700; text-decoration:none !important; white-space:nowrap; transition:all 0.3s ease; box-shadow:0 4px 14px rgba(233,69,96,0.3); display:inline-flex; align-items:center; gap:6px; }
.catalog-atc-btn:hover { transform:translateY(-1px); box-shadow:0 6px 20px rgba(233,69,96,0.45); }
.catalog-atc-btn::before { content:'+'; font-size:1rem; font-weight:800; }

.catalog-empty { grid-column:1/-1; text-align:center; padding:80px 20px; color:#9ca3af; }
.catalog-empty span { font-size:4rem; display:block; margin-bottom:16px; }

@media (max-width:768px) {
  .catalog-hero { flex-direction:column; padding:50px 24px; }
  .catalog-toolbar-inner { padding:12px 24px; flex-wrap:wrap; gap:10px; }
  .catalog-products-wrap { padding:32px 24px 60px; }
  .catalog-grid { grid-template-columns:repeat(auto-fill,minmax(260px,1fr)); gap:20px; }
}
</style>

<?php get_footer(); ?>
