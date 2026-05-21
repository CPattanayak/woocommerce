<?php
/**
 * TechStore Pro — Homepage Template
 * Served for the static front page via template_include filter.
 */
get_header();
?>
<main id="main" class="site-main ts-homepage-main">
<?php include get_stylesheet_directory() . '/templates/homepage-content.php'; ?>
</main>
<?php
get_footer();
