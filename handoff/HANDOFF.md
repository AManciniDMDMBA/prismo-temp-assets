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

## Update (end of first session): refined plan and order of work
Owner's original three asks: (a) act on the Shopify tips email, (b) act on the Google SEO / Merchant Center emails, (c) one more blog post (agree theme + picture first).

Suggested order, quickest payoff first:
1. Topic 1, mobile product page (approved design above). Also add the sticky bar to the Intro Kit and Pro Kit pages; they have only a Kit Color choice, so the bar can say "Add to cart" straight away.
2. Topics 7 + 9 together: inspect the "." option values on the refill products and the Merchant Center disapprovals (29 not approved, 658 limited). Report what is wrong before changing any product data; ask the owner first.
3. Topics 3 + 4 together: quantity selector with quick amounts on refill pages, and automatic discounts (tiered volume, and two-color). Needs the owner's discount levels.
4. Topic 2: size chart block on refill pages, linked to the sizing guide post.
5. Topic 16: blog post. Recommended theme "Zirconia vs Stainless Steel vs Colored SSC"; hero = side-by-side product photo. Owner has not confirmed theme or picture yet: ask.
6. Topics 5 + 17: EU and UK markets, plus an international shipping / customs page.
7. Topics 11-15 as cleanup.

Connector notes: in the first session the Shopify connector could read store data but refused theme tools ("requires additional permissions"); after the owner reconnected it, the session's sign-in was revoked. First thing in a new session: run a harmless theme_bash `ls` on the live theme. If it is refused, tell the owner at once which permission is missing rather than retrying.
The owner's computer "Blue-Lenovo" (folder Documents) is in the Remote Control list but was not offered to cloud sessions.
