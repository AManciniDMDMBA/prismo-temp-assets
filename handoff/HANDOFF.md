# Handoff: Prismo Crowns store improvements (Dec 6, 2026)

Read this first in a new session. Previous session lost Shopify theme access after a reconnect.

## Task in progress: mobile product page (topic 1)
Live theme: "PREVIEW 2 — blog titles + product page polish" — gid://shopify/OnlineStoreTheme/195048636692 (Dawn 15.4).
Work as UNPUBLISHED edits on that theme (theme_bash + theme_commit). Do NOT publish until the owner says "publish".
Applies to all refill product pages (Assorted, Blue, Gold, Purple, Unicorn). Mobile only (<750px); desktop unchanged.

Approved by owner (see handoff/mobile-mockup-v2.png; prototype CSS/JS in handoff/mobile-mockup-inject.js):
1. Sticky bottom bar (mobile): thumbnail, price "/ pack of 5", status line, gold button.
   - Before shopper picks tooth & size: text "Pick tooth & size", button "Choose tooth & size" -> scrolls to selectors.
     (Every page preselects A-55 / size 2 by default; don't let a blind tap add that.)
   - After shopper changes the selection: "B-54 · Size 3 · Change", button "Add to cart" -> submits the product form.
   - Bar hides while the real Add to cart button is on screen.
2. Solid gold Add to cart (gradient #D4900A -> #E8A500, white text, pill radius 50px, matches header "Order Now").
   Currently outlined because Dawn gives it button--secondary when dynamic checkout is on.
3. Description collapsed on mobile only: ~3 lines with fade + purple "Read more" / "Read less" (site font). Full text stays in DOM (SEO).
Measured on iPhone: price moves from ~1913px to ~997px down; Add to cart from ~2549px to ~1633px.

Open decision: replace Shopify's dynamic "Buy with Shop" button with a plain "Buy it now" (outline, adds item and goes to /checkout,
where Shop Pay/Apple Pay/Google Pay still show). Owner leaned yes; asked to see a mockup first.

Follow theme rules: translations via locales + `t`, merchant-editable settings where sensible, review on mobile+desktop screenshots.

## Evidence (from inbox + store data)
- Shopify Pulse Insights (Dec 4): mobile 756 sessions / 19 add-to-carts vs desktop 483 / 45. 
- ~half of web orders contain 3-20+ different variants -> Add to cart is the main path.

## Full topic list (tackle one at a time)
Shopify 5 tips: 1 mobile sticky ATC (in progress) · 2 size chart on refill pages · 3 quantity presets on all refills + make Bulk20 an automatic tiered discount · 4 two-color offer (Gold+Unicorn $20.4K/yr pair) · 5 EU/UK market (+ Managed Markets?)
Store issues: 6 kit pricing (Intro $10.99/crown, Pro $9.99 vs refills $8.99 — intentional?) · 7 "." placeholder option values on refills (maybe tied to Merchant Center disapprovals) · 8 clean up draft/archived products
Merchant Center: 9 fix 29 disapproved / 658 limited · 10 CTR fell to 0.7% · 11 store quality gaps (shipping cost, return window Fair; return cost, images per offer Incomplete) · 12 validate customer service info · 13 native checkout on Google
Search Console: 14 confirm indexing fixes passed (failed Oct 12, revalidating Nov 1) · 15 grow non-brand search
Content: 16 next blog post (recommended: "Zirconia vs Stainless Steel vs Colored SSC", side-by-side product flat-lay hero) · 17 international shipping/FAQ page
Security: 18 phishing email from admins-myshopifiy.com (Nov 23) — don't click

Rule (CLAUDE.md): never send email without explicit approval of the exact final text.

## Update (session 2, Dec 6): topic 1 code ready, NOT yet in the theme
Shopify connector needed re-sign-in, so nothing was written to the theme. Prepared files in handoff/topic1/:
- assets/mobile-buy-bar.css, assets/mobile-buy-bar.js, snippets/mobile-buy-bar.liquid
- preview.js: Playwright script that injects them into the live Unicorn page (iPhone 13) and screenshots each state.
Verified there: blind tap scrolls to selectors and adds nothing; after picking, the bar reads "B-54 · Size 3 · Change" / "Add to cart";
bar hides when the real button is on screen; nothing shows on desktop. A ?variant= link counts as already picked.
Still to do in theme: render snippet + load CSS/JS in sections/main-product.liquid; description block gets
id="ProductDescription-{{ section.id }}", class product__description--collapsible and a toggle button
(class product__description-toggle, aria-controls, data-more/data-less from t); add locale keys
products.product.mobile_buy_bar.{prompt,choose,change} and products.product.description_read_more / description_read_less;
"/ pack of 5" as a section setting (check kits don't share the refill template). Then screenshot, commit, and do not publish.
Buy it now mockup sent (white, gold outline, dark gold text for contrast); waiting on owner's decision.

## Update (session 3, Dec 6): theme edit scripted and tested, still NOT in the theme
Both Shopify connectors (main + small-business plugin) asked for a fresh sign-in, so nothing was written to the theme again.
New in handoff/topic1/:
- check-theme.sh: read-only. Run it in ONE theme_bash call. It must print "ALL ANCHORS OK" (the section still matches stock Dawn 15.4
  and the patch isn't applied yet). It also lists every product template with its main-product key, mobile_buy_bar_unit and dynamic checkout setting.
- apply-theme.sh: run it in ONE theme_bash call (369 lines, well under the 64 KB limit). It writes the 3 files, loads CSS/JS after product-form.js,
  makes the description collapsible with a hidden-until-measured "Read more" button, renders the bar after </product-info> (outside it, so
  quick-add modals don't pick it up), adds the section setting mobile_buy_bar_unit (blank by default) and the en locale + schema keys, then checks the schema JSON.
Tested on stock Dawn v15.4.0 files: applies cleanly, schema JSON valid, written assets match the reviewed files.
Next once signed in: check-theme.sh -> if refill products have their own template, set "/ pack of 5" in that template's main section with jq
(sections.<key>.settings.mobile_buy_bar_unit); if kits share it, make a product.refill template first and ask the owner before reassigning products
-> apply-theme.sh -> theme_screenshot mobile + desktop on a refill page and a kit page -> theme_commit -> do NOT publish.
Buy it now replacement: still waiting on the owner.
