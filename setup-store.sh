#!/bin/bash

# WooCommerce Store Setup Script
# This script sets up test products and store configuration

echo "Starting WooCommerce store setup..."

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}Setting up WooCommerce store...${NC}"

# Create product categories
wp term create product_cat "Electronics" --description="Electronic devices and accessories" --allow-root
wp term create product_cat "Computers" --description="Computer equipment" --parent=$(wp term list product_cat --format=ids --name=Electronics --allow-root) --allow-root
wp term create product_cat "Peripherals" --description="Computer peripherals" --parent=$(wp term list product_cat --format=ids --name=Electronics --allow-root) --allow-root

# Create sample simple products
LAPTOP=$(wp product create \
  --name="Dell XPS 13 Laptop" \
  --type=simple \
  --regular_price=1299.99 \
  --sale_price=1099.99 \
  --description="Powerful 13-inch laptop with Intel i7 processor, 16GB RAM, and 512GB SSD. Perfect for professionals and developers." \
  --short_description="Premium ultrabook laptop" \
  --status=publish \
  --catalog_visibility=visible \
  --stock_quantity=10 \
  --manage_stock=true \
  --allow-root \
  --format=ids)

MOUSE=$(wp product create \
  --name="Logitech MX Master 3 Mouse" \
  --type=simple \
  --regular_price=99.99 \
  --description="Advanced wireless mouse with precision scrolling and customizable buttons. Compatible with Mac and Windows." \
  --short_description="Professional wireless mouse" \
  --status=publish \
  --catalog_visibility=visible \
  --stock_quantity=25 \
  --manage_stock=true \
  --allow-root \
  --format=ids)

KEYBOARD=$(wp product create \
  --name="Keychron K4 Mechanical Keyboard" \
  --type=simple \
  --regular_price=169.99 \
  --sale_price=149.99 \
  --description="Wireless mechanical keyboard with RGB backlighting. Hot-swappable switches and long battery life." \
  --short_description="RGB Mechanical Keyboard" \
  --status=publish \
  --catalog_visibility=visible \
  --stock_quantity=15 \
  --manage_stock=true \
  --allow-root \
  --format=ids)

MONITOR=$(wp product create \
  --name="LG 27UP550 4K Monitor" \
  --type=simple \
  --regular_price=699.99 \
  --description="27-inch 4K (3840x2160) IPS display with USB-C, Thunderbolt 3, and 96W power delivery. Ideal for content creators." \
  --short_description="4K Professional Monitor" \
  --status=publish \
  --catalog_visibility=visible \
  --stock_quantity=8 \
  --manage_stock=true \
  --allow-root \
  --format=ids)

CABLE=$(wp product create \
  --name="Anker USB-C Cable 6ft" \
  --type=simple \
  --regular_price=19.99 \
  --sale_price=14.99 \
  --description="Durable 6-foot USB-C to USB-C cable with 100W power delivery. Supports fast charging and data transfer up to 480Mbps." \
  --short_description="High-speed USB-C Cable" \
  --status=publish \
  --catalog_visibility=visible \
  --stock_quantity=50 \
  --manage_stock=true \
  --allow-root \
  --format=ids)

echo -e "${GREEN}✓ Simple products created${NC}"

# Configure store settings
wp option update woocommerce_shop_page_display "both" --allow-root
wp option update woocommerce_default_catalog_orderby "menu_order" --allow-root
wp option update woocommerce_front_page_catalog 1 --allow-root

# Configure payment methods
wp option update woocommerce_bacs_settings '{"enabled":"yes","title":"Direct Bank Transfer","description":"Make your payment directly into our bank account. Please use your Order ID as the payment reference. Your order will not be shipped until the funds have cleared in our account.","instructions":"Make your payment directly into our bank account. Please use your Order ID as the payment reference. Your order will not be shipped until the funds have cleared in our account."}' --format=json --allow-root
wp option update woocommerce_cod_settings '{"enabled":"yes","title":"Cash on Delivery","description":"Pay with cash upon delivery.","instructions":"Pay with cash upon delivery."}' --format=json --allow-root

# Configure shipping
wp option update woocommerce_enable_shipping_calc 1 --allow-root
wp option update woocommerce_ship_to_countries "" --allow-root

# Set currency
wp option update woocommerce_currency "USD" --allow-root
wp option update woocommerce_price_thousand_sep "," --allow-root
wp option update woocommerce_price_decimal_sep "." --allow-root

echo -e "${GREEN}✓ Store settings configured${NC}"
echo -e "${GREEN}✓ WooCommerce store setup completed!${NC}"
echo ""
echo -e "${BLUE}Store Details:${NC}"
echo "URL: http://localhost"
echo "Admin: http://localhost/wp-admin"
echo "Shop: http://localhost/shop"
echo "Admin Username: admin"
echo "Admin Password: admin123"
echo ""

