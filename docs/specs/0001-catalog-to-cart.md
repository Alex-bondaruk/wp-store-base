# Spec 0001: Catalog to cart

- Status: Implemented
- Owner (approver): project owner (baseline spec shipped with the base repository; adjust per project)
- Date: <set when the project is created>
- Related: `docs/lifecycle.md` phase 4

## Context
A visitor browses the shop, sees product cards, and puts a product in the cart. The header shows how many items
are in the cart.

## Goal
A visitor can go from the catalog to a cart containing the chosen product, and the header counter updates without
a page reload.

## Non-goals
Checkout, payment, delivery, filters, the product page, wishlist and compare (separate specs).

## Acceptance criteria

| ID | Criterion (Given / When / Then) | Verified by |
|---|---|---|
| S0001-AC1 | Given the demo catalog, when a visitor opens `/shop/`, then product cards are listed, each with a name | `tests/e2e/catalog-cart.spec.js` |
| S0001-AC2 | Given an empty cart, when the visitor clicks "Add to cart" on a card, then the header counter changes from 0 to 1 without a page reload | `tests/e2e/catalog-cart.spec.js` |
| S0001-AC3 | Given a product was added, when the visitor opens `/cart/`, then that product is listed | `tests/e2e/catalog-cart.spec.js` |

## Data, hooks and interfaces
The counter is refreshed through the WooCommerce cart fragment (`span.sb-cart__count`), implemented in
`inc/woocommerce.php` (`cart_count_fragment`).

## Security and privacy
No personal data. Output escaped in the theme.

## Change log
- Baseline spec; the E2E test is the executable form of the criteria.
