const { chromium, devices } = require('playwright');
const fs = require('fs');
const T = '/tmp/claude-0/s/464244220322/scratchpad/theme/assets/';
const css = fs.readFileSync(T + 'mobile-buy-bar.css', 'utf8');
const js = fs.readFileSync(T + 'mobile-buy-bar.js', 'utf8');
const OUT = '/tmp/claude-0/s/464244220322/scratchpad/shots/';
fs.mkdirSync(OUT, { recursive: true });
const URL = 'https://prismocrowns.com/products/pack-of-5-colored-stainless-steel-dental-crowns-unicorn';

// Emulate what the Liquid edits render: snippet markup + description wrapper/toggle.
async function applyTheme(page) {
  await page.evaluate(({ css, js }) => {
    const sid = document.querySelector('variant-selects').dataset.section;
    const st = document.createElement('style'); st.textContent = css; document.head.append(st);
    const d = document.querySelector('.product__description');
    d.id = 'ProductDescription-' + sid; d.classList.add('product__description--collapsible');
    const t = document.createElement('button');
    t.type = 'button'; t.className = 'product__description-toggle'; t.hidden = true;
    t.setAttribute('aria-expanded', 'false'); t.setAttribute('aria-controls', d.id);
    t.dataset.more = 'Read more'; t.dataset.less = 'Read less'; t.textContent = 'Read more';
    d.after(t);
    const img = document.querySelector('.product__media img').src;
    const price = document.querySelector('.price__regular .price-item--regular').textContent.trim().replace(/\s+[A-Z]{3}$/, '');
    const section = document.getElementById('MainProduct-' + sid) || document.querySelector('product-info');
    section.insertAdjacentHTML('beforeend', `<mobile-buy-bar class="mobile-buy-bar" data-section="${sid}" data-prompt="Pick tooth &amp; size" data-choose="Choose tooth &amp; size" data-change="Change" data-add="Add to cart"><img class="mobile-buy-bar__image" src="${img}" alt="" width="44" height="44"><div class="mobile-buy-bar__text"><div class="mobile-buy-bar__price"><span data-bar-price>${price}</span> <span class="mobile-buy-bar__unit">/ pack of 5</span></div><div class="mobile-buy-bar__status" data-bar-status aria-live="polite">Pick tooth &amp; size</div></div><button type="button" class="mobile-buy-bar__button" data-bar-button>Choose tooth &amp; size</button></mobile-buy-bar>`);
    const s = document.createElement('script'); s.textContent = js; document.body.append(s);
  }, { css, js });
}

(async () => {
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ ...devices['iPhone 13'] });
  const page = await ctx.newPage();
  await page.goto(URL, { waitUntil: 'networkidle' });
  await page.addStyleTag({ content: '.shopify-pc__banner__dialog, #shopify-pc__banner, .shopify-pc__prefs { display:none !important }' });
  // BEFORE
  await page.screenshot({ path: OUT + '0-before.png' });
  await applyTheme(page);
  await page.waitForTimeout(500);
  await page.screenshot({ path: OUT + '1-page-opens.png' });
  // blind tap on bar button: should scroll to selectors, not add
  const cartBefore = await page.evaluate(() => fetch('/cart.js').then(r => r.json()).then(c => c.item_count));
  await page.click('[data-bar-button]');
  await page.waitForTimeout(1200);
  const cartAfter = await page.evaluate(() => fetch('/cart.js').then(r => r.json()).then(c => c.item_count));
  console.log('blind tap: cart', cartBefore, '->', cartAfter);
  await page.screenshot({ path: OUT + '2-after-blind-tap.png' });
  // pick B-54 / size 3
  await page.locator('variant-selects fieldset').nth(0).locator('label', { hasText: /^\s*B-54/ }).first().click();
  await page.waitForTimeout(1500);
  await page.locator('variant-selects fieldset').nth(1).locator('label', { hasText: /^\s*3/ }).first().click();
  await page.waitForTimeout(1500);
  await page.evaluate(() => window.scrollTo(0, 0));
  await page.waitForTimeout(800);
  await page.screenshot({ path: OUT + '3-after-pick.png' });
  console.log('bar status:', await page.textContent('[data-bar-status]'), '| button:', await page.textContent('[data-bar-button]'));
  // Read more
  await page.click('.product__description-toggle');
  await page.waitForTimeout(500);
  await page.locator('.product__description').scrollIntoViewIfNeeded();
  await page.evaluate(() => window.scrollBy(0, 250));
  await page.waitForTimeout(500);
  await page.screenshot({ path: OUT + '4-read-more.png' });
  await page.click('.product__description-toggle');
  await page.waitForTimeout(800);
  // Real buttons on screen -> bar hidden, gold Add to cart
  await page.locator('.product-form__buttons').scrollIntoViewIfNeeded();
  await page.evaluate(() => window.scrollBy(0, 150));
  await page.waitForTimeout(800);
  console.log('bar hidden when real button visible:', await page.evaluate(() => document.querySelector('mobile-buy-bar').classList.contains('mobile-buy-bar--hidden')));
  await page.screenshot({ path: OUT + '5-gold-add-to-cart.png' });
  // Buy it now mockup
  await page.evaluate(() => {
    const spb = document.querySelector('.shopify-payment-button');
    const b = document.createElement('button');
    b.type = 'button'; b.className = 'button button--full-width buy-now-mock'; b.textContent = 'Buy it now';
    b.style.cssText = 'margin-top:1rem;background:#fff;color:#7a4e00;border:2px solid #D4900A;border-radius:50px;font-weight:600;min-height:4.6rem;box-shadow:none;--border-opacity:0';
    spb.replaceWith(b); const st=document.createElement('style'); st.textContent='.buy-now-mock::before,.buy-now-mock::after{box-shadow:none!important;display:none}'; document.head.append(st);
  });
  await page.waitForTimeout(400);
  await page.screenshot({ path: OUT + '6-mockup-buy-it-now.png' });
  // desktop unchanged check
  const d = await (await browser.newContext({ viewport: { width: 1440, height: 1000 } })).newPage();
  await d.goto(URL, { waitUntil: 'networkidle' });
  await applyTheme(d);
  await d.waitForTimeout(500);
  console.log('desktop: bar display =', await d.evaluate(() => getComputedStyle(document.querySelector('mobile-buy-bar')).display), '| toggle display =', await d.evaluate(() => getComputedStyle(document.querySelector('.product__description-toggle')).display));
  await browser.close();
})();
