<?php
/**
 * TechStore Pro — Child Theme Functions
 */

// ── STYLES ────────────────────────────────────────────────
add_action('wp_enqueue_scripts', 'techstore_enqueue_styles', 20);
function techstore_enqueue_styles() {
    wp_enqueue_style('storefront-style', get_template_directory_uri() . '/style.css');
    wp_enqueue_style('google-fonts',
        'https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Poppins:wght@600;700;800&display=swap',
        [], null
    );
    wp_enqueue_style('techstore-style', get_stylesheet_uri(), ['storefront-style', 'google-fonts'], '2.0.0');
    wp_enqueue_style('techstore-homepage', get_stylesheet_directory_uri() . '/homepage.css', ['techstore-style'], '2.0.0');
}

// ── HOMEPAGE TEMPLATE ─────────────────────────────────────
// Static front page: bypass Storefront's homepage action and serve our template directly.
add_filter('template_include', function ($template) {
    if (is_front_page() && !is_shop()) {
        $file = get_stylesheet_directory() . '/templates/homepage.php';
        if (file_exists($file)) return $file;
    }
    // Custom page templates (e.g. Products Catalog)
    if (is_page()) {
        $custom = get_post_meta(get_the_ID(), '_wp_page_template', true);
        if ($custom && $custom !== 'default') {
            $file = get_stylesheet_directory() . '/' . $custom;
            if (file_exists($file)) return $file;
        }
    }
    return $template;
});

// Register Products Catalog as a selectable page template
add_filter('theme_page_templates', function ($templates) {
    $templates['templates/products-page.php'] = 'Products Catalog';
    return $templates;
});

// ── NAV MENU — force exactly: Home, Products, Checkout ────
// Overrides wp_nav_menu() so the fallback page list never appears,
// even if no menu is assigned in Appearance → Menus.
add_filter('wp_nav_menu_items', function ($items, $args) {
    if (isset($args->theme_location) && $args->theme_location === 'primary') {
        $home_url     = home_url('/');
        $products_url = home_url('/products/');
        $checkout_url = function_exists('wc_get_checkout_url') ? wc_get_checkout_url() : home_url('/checkout/');

        $current_home     = is_front_page() ? ' class="current-menu-item"' : '';
        $current_products = is_page('products') ? ' class="current-menu-item"' : '';
        $current_checkout = is_page('checkout') ? ' class="current-menu-item"' : '';

        return '<li' . $current_home     . '><a href="' . esc_url($home_url)     . '">Home</a></li>'
             . '<li' . $current_products . '><a href="' . esc_url($products_url) . '">Products</a></li>'
             . '<li' . $current_checkout . '><a href="' . esc_url($checkout_url) . '">Checkout</a></li>';
    }
    return $items;
}, 10, 2);

add_filter('wp_page_menu', function ($menu) {
    // Suppress the fallback page list entirely — we handle nav above
    return '';
});

// ── LAYOUT & UX ───────────────────────────────────────────
add_filter('body_class', function ($c) {
    $c[] = 'techstore-pro';
    if (is_front_page()) $c[] = 'page-template-template-homepage';
    return $c;
});
add_filter('storefront_sticky_header', '__return_false');

add_filter('storefront_sidebar_enabled', function ($enabled) {
    if (is_front_page() || is_page('products') || is_page('shop')) return false;
    return $enabled;
});

add_filter('storefront_content_width', function ($width) {
    if (is_front_page() || is_page('products') || is_page('shop')) return '100%';
    return $width;
});

add_filter('excerpt_length', fn () => 15);

// Remove related products on single product pages
add_filter('woocommerce_related_products', '__return_empty_array', 99);

// Remove prev/next product pagination
add_action('after_setup_theme', function () {
    remove_action('woocommerce_after_single_product_summary', 'storefront_single_product_pagination', 30);
}, 20);
