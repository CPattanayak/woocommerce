#!/bin/sh
set -e

SENTINEL="/var/www/html/wp-content/.techstore-setup-done"

echo ""
echo "╔══════════════════════════════════════════════╗"
echo "║   TechStore Pro - WooCommerce Setup          ║"
echo "╚══════════════════════════════════════════════╝"
echo ""

# ── ALREADY DONE? ────────────────────────────────────────────
if [ -f "$SENTINEL" ]; then
  echo "✅ Setup already complete (sentinel found). Skipping."
  echo "   Delete $SENTINEL to force re-run."
  exit 0
fi

# ── WAIT FOR WORDPRESS FILES ──────────────────────────────────
echo "Waiting for WordPress files..."
WAIT=0
until [ -f /var/www/html/wp-includes/version.php ]; do
  WAIT=$((WAIT+1))
  [ $WAIT -gt 60 ] && echo "ERROR: WordPress not ready after 120s" && exit 1
  sleep 2
done
echo "WordPress files ready."

# ─────────────────────────────────────────────
# 1. WORDPRESS CORE
# ─────────────────────────────────────────────
echo "[1/12] WordPress core..."
if wp core is-installed 2>/dev/null; then
  echo "  Already installed."
else
  wp core install \
    --url=http://localhost:8081 \
    --title="TechStore Pro" \
    --admin_user=admin \
    --admin_password=admin123 \
    --admin_email=admin@teststore.local
  echo "  ✓ Installed."
fi
wp user update admin --user_pass=admin123 --user_email=admin@teststore.local 2>/dev/null || true

# ─────────────────────────────────────────────
# 2. WOOCOMMERCE PLUGIN
# ─────────────────────────────────────────────
echo "[2/12] WooCommerce plugin..."
if wp plugin is-installed woocommerce 2>/dev/null; then
  echo "  Already installed."
else
  wp plugin install woocommerce --version=9.4.3 --activate
  echo "  ✓ Installed."
fi
wp plugin activate woocommerce 2>/dev/null || true

# ─────────────────────────────────────────────
# 3. THEMES
# ─────────────────────────────────────────────
echo "[3/12] Themes..."
wp theme is-installed storefront 2>/dev/null || wp theme install storefront
if wp theme is-installed techstore-pro 2>/dev/null; then
  wp theme activate techstore-pro
  echo "  ✓ TechStore Pro activated."
else
  echo "  ERROR: techstore-pro not found — check bind mount"
  exit 1
fi

# ─────────────────────────────────────────────
# 4. STORE SETTINGS
# ─────────────────────────────────────────────
echo "[4/12] Store settings..."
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
wp option update woocommerce_default_catalog_orderby "popularity"
wp option update woocommerce_catalog_columns "4"
wp option update woocommerce_catalog_rows "4"
wp option update woocommerce_onboarding_profile '{"skipped":true}' --format=json
echo "  ✓ Done."

# ─────────────────────────────────────────────
# 5. WOOCOMMERCE PAGES (keep all intact for functionality)
# ─────────────────────────────────────────────
echo "[5/12] WooCommerce pages..."
SHOP_PAGE=$(wp option get woocommerce_shop_page_id 2>/dev/null || echo "0")
if [ -z "$SHOP_PAGE" ] || [ "$SHOP_PAGE" = "0" ]; then
  wp wc --user=admin tool run install_pages
  echo "  ✓ WooCommerce pages created."
else
  echo "  Already exist."
fi

# ─────────────────────────────────────────────
# 6. PAYMENT GATEWAYS
# ─────────────────────────────────────────────
echo "[6/12] Payment gateways..."
wp option update woocommerce_bacs_settings \
  '{"enabled":"yes","title":"Direct Bank Transfer","description":"Make your payment directly into our bank account. Please use your Order ID as the payment reference. Your order will not be shipped until the funds have cleared in our account.","instructions":"Make your payment directly into our bank account. Please use your Order ID as the payment reference."}' \
  --format=json
wp option update woocommerce_cod_settings \
  '{"enabled":"yes","title":"Cash on Delivery","description":"Pay with cash upon delivery.","instructions":"Pay with cash upon delivery."}' \
  --format=json
wp option update woocommerce_gateway_order '{"bacs":0,"cod":1}' --format=json
echo "  ✓ BACS + COD enabled."

# ─────────────────────────────────────────────
# 7. STATIC HOMEPAGE
# ─────────────────────────────────────────────
echo "[7/12] Homepage..."
HOME_ID=$(wp post list --post_type=page --name=home --field=ID --format=csv 2>/dev/null | head -1)
if [ -z "$HOME_ID" ]; then
  HOME_ID=$(wp post create \
    --post_type=page \
    --post_title="Home" \
    --post_name="home" \
    --post_status=publish \
    --post_content="" \
    --porcelain)
  echo "  Created (ID: $HOME_ID)."
else
  echo "  Already exists (ID: $HOME_ID)."
fi
wp option update show_on_front "page"
wp option update page_on_front "$HOME_ID"

# ─────────────────────────────────────────────
# 8. PRODUCTS PAGE (separate page, not cart)
# ─────────────────────────────────────────────
echo "[8/12] Products page..."
PRODUCTS_ID=$(wp post list --post_type=page --name=products --field=ID --format=csv 2>/dev/null | head -1)
if [ -z "$PRODUCTS_ID" ]; then
  PRODUCTS_ID=$(wp post create \
    --post_type=page \
    --post_title="Products" \
    --post_name="products" \
    --post_status=publish \
    --post_content="" \
    --porcelain)
  echo "  Created Products page (ID: $PRODUCTS_ID)."
else
  echo "  Already exists (ID: $PRODUCTS_ID)."
fi
wp post meta update "$PRODUCTS_ID" _wp_page_template "templates/products-page.php"
echo "  ✓ Products page template assigned."

# ─────────────────────────────────────────────
# 9. DELETE SAMPLE PAGE
# ─────────────────────────────────────────────
echo "[9/12] Cleaning up default pages..."
# Delete WordPress default "Sample Page"
SAMPLE_ID=$(wp post list --post_type=page --name=sample-page --field=ID --format=csv 2>/dev/null | head -1 || true)
[ -n "$SAMPLE_ID" ] && wp post delete "$SAMPLE_ID" --force 2>/dev/null && echo "  ✓ Sample Page deleted." || true
# Delete "Hello world!" default post if it exists
HELLO_ID=$(wp post list --post_type=post --name=hello-world --field=ID --format=csv 2>/dev/null | head -1 || true)
[ -n "$HELLO_ID" ] && wp post delete "$HELLO_ID" --force 2>/dev/null && echo "  ✓ Hello World post deleted." || true

# ─────────────────────────────────────────────
# 10. NAVIGATION MENU — Home + Products + Checkout
# ─────────────────────────────────────────────
echo "[10/12] Navigation menu..."

# Delete ALL existing menus
for MID in $(wp menu list --fields=term_id --format=csv 2>/dev/null | tail -n +2 | tr -d '\r'); do
  wp menu delete "$MID" 2>/dev/null || true
done

# Get WooCommerce checkout page ID
CHECKOUT_ID=$(wp option get woocommerce_checkout_page_id 2>/dev/null || echo "")

# Delete unwanted pages: shop, cart, my-account, sample-page (they still work via WC internally)
for SLUG in shop cart my-account sample-page; do
  PG_ID=$(wp post list --post_type=page --name="$SLUG" --field=ID --format=csv 2>/dev/null | head -1 || true)
  [ -n "$PG_ID" ] && wp post delete "$PG_ID" --force 2>/dev/null || true
done

# Create fresh menu: Home + Products + Checkout
MENU_ID=$(wp menu create "Main Menu" --porcelain)
wp menu item add-post "$MENU_ID" "$HOME_ID" --title="Home"
wp menu item add-post "$MENU_ID" "$PRODUCTS_ID" --title="Products"
[ -n "$CHECKOUT_ID" ] && wp menu item add-post "$MENU_ID" "$CHECKOUT_ID" --title="Checkout"
wp menu location assign "$MENU_ID" primary 2>/dev/null || true

# Disable auto-adding new pages to this menu
wp option update nav_menu_options '{"auto_add":[]}' --format=json 2>/dev/null || true

echo "  ✓ Menu: Home + Products + Checkout."

# ─────────────────────────────────────────────
# 11. THEME CUSTOMIZER
# ─────────────────────────────────────────────
echo "[11/12] Theme customizer..."
wp option update theme_mods_techstore-pro \
  '{"storefront_header_background_color":"#1a1a2e","storefront_header_text_color":"#ffffff","storefront_header_link_color":"#ffffff","storefront_footer_background_color":"#1a1a2e","storefront_footer_heading_color":"#ffffff","storefront_footer_text_color":"#9ca3af","storefront_footer_link_color":"#9ca3af","storefront_accent_color":"#e94560","storefront_button_background_color":"#e94560","storefront_button_text_color":"#ffffff","storefront_button_alt_background_color":"#1a1a2e","storefront_button_alt_text_color":"#ffffff","storefront_text_color":"#2d2d2d","storefront_heading_color":"#1a1a2e","storefront_layout":"right","storefront_homepage_control":1,"storefront_sticky_header":false}' \
  --format=json
echo "  ✓ Done."

# ─────────────────────────────────────────────
# 12. PRODUCTS + FLUSH + SENTINEL
# ─────────────────────────────────────────────
echo "[12/12] Sample products..."
PRODUCT_COUNT=$(wp post list --post_type=product --format=count 2>/dev/null || echo "0")
if [ "$PRODUCT_COUNT" = "0" ]; then
  wp wc --user=admin product create \
    --name="Dell XPS 13 Laptop" --type=simple \
    --regular_price=1299.99 --sale_price=1099.99 \
    --status=publish --catalog_visibility=visible \
    --description="Powerful 13-inch laptop with Intel i7 processor, 16GB RAM, and 512GB SSD." \
    --short_description="Premium ultrabook laptop" \
    --manage_stock=true --stock_quantity=10 --porcelain

  wp wc --user=admin product create \
    --name="Logitech MX Master 3 Mouse" --type=simple \
    --regular_price=99.99 \
    --status=publish --catalog_visibility=visible \
    --description="Advanced wireless mouse with precision scrolling and customizable buttons." \
    --short_description="Professional wireless mouse" \
    --manage_stock=true --stock_quantity=25 --porcelain

  wp wc --user=admin product create \
    --name="Keychron K4 Mechanical Keyboard" --type=simple \
    --regular_price=169.99 --sale_price=149.99 \
    --status=publish --catalog_visibility=visible \
    --description="Wireless mechanical keyboard with RGB backlighting. Hot-swappable switches." \
    --short_description="RGB Mechanical Keyboard" \
    --manage_stock=true --stock_quantity=15 --porcelain

  wp wc --user=admin product create \
    --name="LG 27UP550 4K Monitor" --type=simple \
    --regular_price=699.99 \
    --status=publish --catalog_visibility=visible \
    --description="27-inch 4K (3840x2160) IPS display with USB-C and 96W power delivery." \
    --short_description="4K Professional Monitor" \
    --manage_stock=true --stock_quantity=8 --porcelain

  wp wc --user=admin product create \
    --name="Anker USB-C Cable 6ft" --type=simple \
    --regular_price=19.99 --sale_price=14.99 \
    --status=publish --catalog_visibility=visible \
    --description="Durable 6-foot USB-C to USB-C cable with 100W power delivery." \
    --short_description="High-speed USB-C Cable" \
    --manage_stock=true --stock_quantity=50 --porcelain

  echo "  ✓ 5 products created."
else
  echo "  Already exist ($PRODUCT_COUNT), skipping."
fi

wp rewrite flush --hard 2>/dev/null || true
wp wc tool run clear_transients --user=admin 2>/dev/null || true

touch "$SENTINEL"

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║         ✅ TechStore Pro Setup Complete!             ║"
echo "╠══════════════════════════════════════════════════════╣"
echo "║  🌐 Store:    http://localhost:8081                  ║"
echo "║  🛒 Products: http://localhost:8081/products/        ║"
echo "║  ⚙️  Admin:   http://localhost:8081/wp-admin         ║"
echo "║  👤 Username: admin                                  ║"
echo "║  🔑 Password: admin123                               ║"
echo "╚══════════════════════════════════════════════════════╝"
echo ""
