<?php
/**
 * Site footer.
 *
 * @package StoreBase
 */

?>
<footer class="sb-footer">
	<div class="sb-container">
		<p class="sb-footer__copy">
			<?php
			/* translators: 1: year, 2: site name. */
			printf( esc_html__( '© %1$s %2$s', 'store-base' ), esc_html( wp_date( 'Y' ) ), esc_html( get_bloginfo( 'name' ) ) );
			?>
		</p>
	</div>
</footer>
<?php
wp_footer();
?>
</body>
</html>
