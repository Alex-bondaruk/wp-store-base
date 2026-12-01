<?php
/**
 * Tests for WooCommerce compatibility declarations.
 *
 * @package StoreBaseCore
 */

namespace StoreBase\Core\Tests\Unit;

use StoreBase\Core\Compat;
use PHPUnit\Framework\Attributes\PreserveGlobalState;
use PHPUnit\Framework\Attributes\RunInSeparateProcess;

require_once dirname( __DIR__, 2 ) . '/wp-content/plugins/store-base-core/includes/class-compat.php';

final class CompatTest extends TestCase {

	// Separate process: the next test defines the WooCommerce class globally.
	#[RunInSeparateProcess]
	#[PreserveGlobalState( false )]
	public function test_declare_hpos_is_skipped_without_woocommerce(): void {
		$this->assertFalse( Compat::declare_hpos( '/plugin/store-base-core.php' ) );
	}

	#[RunInSeparateProcess]
	#[PreserveGlobalState( false )]
	public function test_declare_hpos_sends_declaration_to_woocommerce(): void {
		$util = \Mockery::mock( 'alias:Automattic\WooCommerce\Utilities\FeaturesUtil' );
		$util->shouldReceive( 'declare_compatibility' )
			->once()
			->with( 'custom_order_tables', '/plugin/store-base-core.php', true );

		$this->assertTrue( Compat::declare_hpos( '/plugin/store-base-core.php' ) );
	}

	public function test_init_hooks_declaration_to_before_woocommerce_init(): void {
		Compat::init( '/plugin/store-base-core.php' );

		$this->assertNotFalse( has_action( 'before_woocommerce_init' ) );
	}
}
