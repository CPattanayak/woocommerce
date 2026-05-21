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
          <li><a href="#">Returns &amp; Refunds</a></li>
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
