<?php
/**
 * Site header: logo, menu, languages, cart.
 *
 * @package StoreBase
 */

?>
<!DOCTYPE html>
<html <?php language_attributes(); ?>>
<head>
	<meta charset="<?php bloginfo( 'charset' ); ?>">
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<?php wp_head(); ?>
</head>
<body <?php body_class(); ?>>
<?php wp_body_open(); ?>
<header class="sb-header">
	<div class="sb-container sb-header__inner">
		<a class="sb-header__logo" href="<?php echo esc_url( home_url( '/' ) ); ?>">
			<?php bloginfo( 'name' ); ?>
		</a>

		<nav class="sb-header__nav" aria-label="<?php esc_attr_e( 'Main menu', 'store-base' ); ?>">
			<?php
			wp_nav_menu(
				array(
					'theme_location' => 'primary',
					'container'      => '',
					'menu_class'     => 'sb-menu',
					'fallback_cb'    => false,
					'depth'          => 1,
				)
			);
			?>
		</nav>

		<div class="sb-header__tools">
			<?php if ( function_exists( 'pll_the_languages' ) ) : ?>
				<ul class="sb-lang">
					<?php
					pll_the_languages(
						array(
							'show_wrapper'  => false,
							'show_flags'    => false,
							'show_labels'   => 'codes',
							'hide_if_empty' => false,
						)
					);
					?>
				</ul>
			<?php endif; ?>

			<?php if ( function_exists( 'WC' ) ) : ?>
				<a class="sb-cart" href="<?php echo esc_url( wc_get_cart_url() ); ?>">
					<?php esc_html_e( 'Cart', 'store-base' ); ?>
					<span class="sb-cart__count"><?php echo esc_html( (string) WC()->cart->get_cart_contents_count() ); ?></span>
				</a>
			<?php endif; ?>
		</div>
	</div>
</header>
