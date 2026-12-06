# Topic 1 theme edit for "PREVIEW 2" (Dawn 15.4). Run check-theme.sh first; run this only if it prints ALL ANCHORS OK.
S=sections/main-product.liquid
mkdir -p assets snippets
cat > assets/mobile-buy-bar.css <<'CSS_EOF'
/* Mobile product page: gold Add to cart, sticky buy bar, collapsible description. Desktop unchanged. */
mobile-buy-bar { display: none; }

@media screen and (max-width: 749px) {
  .product-form__submit {
    --color-button: 212, 144, 10;
    --color-button-text: 255, 255, 255;
    background: linear-gradient(135deg, #d4900a, #e8a500);
    color: #fff;
    border: 0;
    border-radius: 5rem;
    font-weight: 600;
    box-shadow: 0 0.4rem 1.4rem rgba(0, 0, 0, 0.12);
  }
  .product-form__submit::before,
  .product-form__submit::after {
    box-shadow: none;
    border-radius: 5rem;
  }
  .product-form__submit:not([disabled]):hover::after { box-shadow: none; }

  mobile-buy-bar {
    position: fixed;
    left: 0;
    right: 0;
    bottom: 0;
    z-index: 4;
    display: flex;
    align-items: center;
    gap: 0.8rem;
    padding: 1rem 1.2rem calc(1rem + env(safe-area-inset-bottom));
    background: rgb(var(--color-background));
    border-top: 0.1rem solid rgba(var(--color-foreground), 0.08);
    box-shadow: 0 -0.6rem 2rem rgba(0, 0, 0, 0.08);
    transition: transform 0.25s ease;
  }
  mobile-buy-bar.mobile-buy-bar--hidden { transform: translateY(110%); }
  body:has(mobile-buy-bar) { padding-bottom: 7.6rem; }

  .mobile-buy-bar__image {
    flex: none;
    width: 4.4rem;
    height: 4.4rem;
    object-fit: cover;
    border-radius: 0.8rem;
    border: 0.1rem solid rgba(var(--color-foreground), 0.08);
  }
  .mobile-buy-bar__text { flex: 1; min-width: 0; line-height: 1.25; }
  .mobile-buy-bar__price { font-weight: 700; font-size: 1.6rem; color: rgb(var(--color-foreground)); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  .mobile-buy-bar__unit { font-weight: 400; font-size: 1.2rem; color: rgba(var(--color-foreground), 0.6); }
  .mobile-buy-bar__status {
    font-size: 1.25rem;
    color: rgba(var(--color-foreground), 0.7);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .mobile-buy-bar__change {
    font: inherit;
    color: #6b2fbf;
    background: none;
    border: 0;
    padding: 0;
    text-decoration: underline;
    cursor: pointer;
  }
  .mobile-buy-bar__button {
    flex: none;
    min-height: 4.4rem;
    padding: 1.2rem 1.4rem;
    border: 0;
    border-radius: 5rem;
    background: linear-gradient(135deg, #d4900a, #e8a500);
    color: #fff;
    font: 600 1.4rem var(--font-body-family);
    white-space: nowrap;
    cursor: pointer;
  }
  .mobile-buy-bar__button[disabled] { opacity: 0.5; cursor: not-allowed; }
  .mobile-buy-bar__button:focus-visible,
  .mobile-buy-bar__change:focus-visible { outline: 0.2rem solid rgb(var(--color-foreground)); outline-offset: 0.3rem; }

  .product__description--collapsible.is-collapsed {
    max-height: 8.4em;
    overflow: hidden;
    position: relative;
    margin-bottom: 0;
  }
  .product__description--collapsible.is-collapsed::after {
    content: '';
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    height: 3.2em;
    background: linear-gradient(rgba(var(--color-background), 0), rgb(var(--color-background)));
    pointer-events: none;
  }
  .product__description-toggle {
    display: inline-block;
    margin: 0.8rem 0 1.6rem;
    padding: 0;
    border: 0;
    background: none;
    font: 600 1.5rem var(--font-body-family);
    color: #6b2fbf;
    text-decoration: underline;
    cursor: pointer;
  }
  .product__description-toggle[hidden] { display: none; }
}

@media screen and (min-width: 750px) {
  .product__description-toggle { display: none; }
}

@media (prefers-reduced-motion: reduce) {
  mobile-buy-bar { transition: none; }
}
CSS_EOF
cat > assets/mobile-buy-bar.js <<'JS_EOF'
/* Mobile buy bar + collapsible description (product page, <750px only). */
(() => {
  const mobile = window.matchMedia('(max-width: 749px)');
  const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)');

  function scrollToEl(el) {
    if (!el) return;
    const header = document.querySelector('.section-header');
    const headerBottom = header ? Math.max(0, header.getBoundingClientRect().bottom) : 0;
    const top = el.getBoundingClientRect().top + window.scrollY - headerBottom - 16;
    window.scrollTo({ top, behavior: reduceMotion.matches ? 'auto' : 'smooth' });
  }

  if (!customElements.get('mobile-buy-bar')) {
    customElements.define(
      'mobile-buy-bar',
      class MobileBuyBar extends HTMLElement {
        connectedCallback() {
          this.sectionId = this.dataset.section;
          this.priceEl = this.querySelector('[data-bar-price]');
          this.statusEl = this.querySelector('[data-bar-status]');
          this.button = this.querySelector('[data-bar-button]');
          this.submit = document.getElementById(`ProductSubmitButton-${this.sectionId}`);
          // A shopper who arrives on a specific variant link (ads, Google Shopping) has already chosen.
          this.picked = new URLSearchParams(window.location.search).has('variant');

          this.button.addEventListener('click', () => this.onButton());
          this.addEventListener('click', (e) => {
            if (e.target.closest('[data-bar-change]')) this.goToPicker();
          });
          document.addEventListener('change', (e) => {
            if (e.target.closest(`#variant-selects-${this.sectionId}`)) {
              this.picked = true;
              this.render();
            }
          });
          if (typeof subscribe === 'function' && window.PUB_SUB_EVENTS) {
            this.unsubscribe = subscribe(PUB_SUB_EVENTS.variantChange, (event) => {
              if (event.data.sectionId === this.sectionId) this.render();
            });
          }
          // Mirror sold out / unavailable states set on the real button.
          if (this.submit) {
            this.submitObserver = new MutationObserver(() => this.render());
            this.submitObserver.observe(this.submit, { attributes: true, attributeFilter: ['disabled'], childList: true, subtree: true, characterData: true });
          }
          // Hide while the real Add to cart button is on screen.
          const buttons = this.submit && this.submit.closest('.product-form__buttons');
          if (buttons) {
            this.io = new IntersectionObserver(([entry]) => this.setHidden(entry.isIntersecting));
            this.io.observe(buttons);
          }
          this.render();
        }

        disconnectedCallback() {
          this.unsubscribe?.();
          this.submitObserver?.disconnect();
          this.io?.disconnect();
        }

        setHidden(hidden) {
          this.classList.toggle('mobile-buy-bar--hidden', hidden);
          this.toggleAttribute('inert', hidden);
          this.setAttribute('aria-hidden', hidden ? 'true' : 'false');
        }

        selectedSummary() {
          const picker = document.getElementById(`variant-selects-${this.sectionId}`);
          if (!picker) return '';
          return Array.from(picker.querySelectorAll('.product-form__input'))
            .map((group, index) => {
              const checked = group.querySelector('input:checked');
              const select = group.querySelector('select');
              const value = checked ? checked.value : select ? select.value : '';
              if (!value || index === 0) return value;
              // "Refill Size" -> "Size 3"
              const label = (group.querySelector('legend, label.form__label')?.textContent || '').trim().split(/\s+/).pop();
              return label ? `${label} ${value}` : value;
            })
            .filter(Boolean)
            .join(' · ');
        }

        render() {
          const price = document.querySelector(`#price-${this.sectionId} .price`);
          if (price && this.priceEl) {
            const el = price.classList.contains('price--on-sale')
              ? price.querySelector('.price__sale .price-item--sale')
              : price.querySelector('.price__regular .price-item--regular');
            if (el) this.priceEl.textContent = el.textContent.trim().replace(/\s+[A-Z]{3}$/, '');
          }

          if (!this.picked) {
            this.statusEl.textContent = this.dataset.prompt;
            this.button.textContent = this.dataset.choose;
            this.button.disabled = false;
            return;
          }

          this.statusEl.textContent = `${this.selectedSummary()} · `;
          const change = document.createElement('button');
          change.type = 'button';
          change.className = 'mobile-buy-bar__change link';
          change.setAttribute('data-bar-change', '');
          change.textContent = this.dataset.change;
          this.statusEl.append(change);

          const label = this.submit?.querySelector('span')?.textContent.trim();
          this.button.textContent = label || this.dataset.add;
          this.button.disabled = !!this.submit?.disabled;
        }

        goToPicker() {
          const picker = document.getElementById(`variant-selects-${this.sectionId}`);
          scrollToEl(picker);
          const first = picker?.querySelector('input:checked, select');
          first?.focus({ preventScroll: true });
        }

        onButton() {
          if (!this.picked) return this.goToPicker();
          if (this.submit && !this.submit.disabled) this.submit.click();
        }
      }
    );
  }

  // Collapsible description: ~3 lines on phones, full text stays in the page.
  function initDescription(desc) {
    const toggle = document.querySelector(`[aria-controls="${desc.id}"]`);
    if (!toggle || desc.dataset.collapsibleReady) return;
    desc.dataset.collapsibleReady = 'true';
    const setExpanded = (expanded) => {
      desc.classList.toggle('is-collapsed', !expanded);
      toggle.setAttribute('aria-expanded', String(expanded));
      toggle.textContent = expanded ? toggle.dataset.less : toggle.dataset.more;
    };
    const measure = () => {
      if (!mobile.matches) {
        desc.classList.remove('is-collapsed');
        toggle.hidden = true;
        return;
      }
      setExpanded(false);
      const overflows = desc.scrollHeight > desc.clientHeight + 4;
      toggle.hidden = !overflows;
      if (!overflows) desc.classList.remove('is-collapsed');
    };
    toggle.addEventListener('click', () => {
      const expanded = toggle.getAttribute('aria-expanded') !== 'true';
      setExpanded(expanded);
      if (!expanded) scrollToEl(desc);
    });
    mobile.addEventListener('change', measure);
    measure();
  }

  const initAll = () => document.querySelectorAll('.product__description--collapsible').forEach(initDescription);
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', initAll);
  else initAll();
})();
JS_EOF
cat > snippets/mobile-buy-bar.liquid <<'LIQ_EOF'
{%- comment -%}
  Sticky buy bar for phones. Renders inside main-product.
  Accepts: product, section_id, unit_label (e.g. "/ pack of 5")
{%- endcomment -%}
{%- if product.has_only_default_variant == false -%}
  <mobile-buy-bar
    class="mobile-buy-bar"
    data-section="{{ section_id }}"
    data-prompt="{{ 'products.product.mobile_buy_bar.prompt' | t | escape }}"
    data-choose="{{ 'products.product.mobile_buy_bar.choose' | t | escape }}"
    data-change="{{ 'products.product.mobile_buy_bar.change' | t | escape }}"
    data-add="{{ 'products.product.add_to_cart' | t | escape }}"
  >
    {%- if product.featured_media -%}
      {{ product.featured_media | image_url: width: 120 | image_tag: class: 'mobile-buy-bar__image', alt: '', width: 44, height: 44, loading: 'lazy' }}
    {%- endif -%}
    <div class="mobile-buy-bar__text">
      <div class="mobile-buy-bar__price">
        <span data-bar-price>{{ product.selected_or_first_available_variant.price | money }}</span>
        {%- if unit_label != blank %} <span class="mobile-buy-bar__unit">{{ unit_label | escape }}</span>{%- endif -%}
      </div>
      <div class="mobile-buy-bar__status" data-bar-status aria-live="polite">
        {{- 'products.product.mobile_buy_bar.prompt' | t -}}
      </div>
    </div>
    <button type="button" class="mobile-buy-bar__button" data-bar-button>
      {{- 'products.product.mobile_buy_bar.choose' | t -}}
    </button>
  </mobile-buy-bar>
{%- endif -%}

LIQ_EOF
# 1) Load CSS + JS after product-form.js
awk '{print} index($0, "<script src=\"{{ '"'"'product-form.js'"'"' | asset_url }}\" defer=\"defer\"></script>") {print "  {{ '"'"'mobile-buy-bar.css'"'"' | asset_url | stylesheet_tag }}"; print "  <script src=\"{{ '"'"'mobile-buy-bar.js'"'"' | asset_url }}\" defer=\"defer\"></script>"}' $S > /tmp/s1 && mv /tmp/s1 $S
# 2) Collapsible description + Read more toggle (hidden until JS measures, so no-JS shows full text)
awk '
index($0, "<div class=\"product__description rte quick-add-hidden\" {{ block.shopify_attributes }}>") {
  print "                  <div id=\"ProductDescription-{{ section.id }}\" class=\"product__description product__description--collapsible rte quick-add-hidden\" {{ block.shopify_attributes }}>"
  getline; print
  getline; print
  print "                  <button"
  print "                    type=\"button\""
  print "                    class=\"product__description-toggle quick-add-hidden\""
  print "                    aria-controls=\"ProductDescription-{{ section.id }}\""
  print "                    aria-expanded=\"true\""
  print "                    data-more=\"{{ '"'"'products.product.description_read_more'"'"' | t | escape }}\""
  print "                    data-less=\"{{ '"'"'products.product.description_read_less'"'"' | t | escape }}\""
  print "                    hidden"
  print "                  >"
  print "                    {{- '"'"'products.product.description_read_more'"'"' | t -}}"
  print "                  </button>"
  next
}
{print}' $S > /tmp/s2 && mv /tmp/s2 $S
# 3) Render the bar after </product-info> (outside it, so quick-add modals never pick it up)
awk '{print} /^<\/product-info>/ {print ""; print "{%- render '"'"'mobile-buy-bar'"'"', product: product, section_id: section.id, unit_label: section.settings.mobile_buy_bar_unit -%}"}' $S > /tmp/s3 && mv /tmp/s3 $S
# 4) Section setting for the unit label (blank by default; set per template below)
awk '{print} /^  "settings": \[/ && !done {print "    {"; print "      \"type\": \"text\","; print "      \"id\": \"mobile_buy_bar_unit\","; print "      \"label\": \"t:sections.main-product.settings.mobile_buy_bar_unit.label\","; print "      \"info\": \"t:sections.main-product.settings.mobile_buy_bar_unit.info\""; print "    },"; done=1}' $S > /tmp/s4 && mv /tmp/s4 $S
# 5) Locale keys (keep the /* */ header Shopify puts on locale files)
addkeys() {
  f=$1
  filter=$2
  awk '/^\/\*/,/\*\//' $f > /tmp/hdr
  sed '/^\/\*/,/\*\//d' $f | jq --indent 2 "$filter" > /tmp/body && cat /tmp/hdr /tmp/body > $f
}
addkeys locales/en.default.json '.products.product.mobile_buy_bar = {"prompt": "Pick tooth & size", "choose": "Choose tooth & size", "change": "Change"} | .products.product.description_read_more = "Read more" | .products.product.description_read_less = "Read less"'
addkeys locales/en.default.schema.json '.sections["main-product"].settings.mobile_buy_bar_unit = {"label": "Mobile buy bar: text after price", "info": "Shown after the price in the sticky bar on phones, e.g. / pack of 5. Leave blank to show nothing."}'
# 6) Verify
grep -n "mobile-buy-bar\|ProductDescription-\|description-toggle\|mobile_buy_bar_unit" $S
sed '/^\/\*/,/\*\//d' locales/en.default.json | jq '.products.product | {mobile_buy_bar, description_read_more, description_read_less}'
sed '/^\/\*/,/\*\//d' locales/en.default.schema.json | jq '.sections["main-product"].settings.mobile_buy_bar_unit'
sed -n '/{% schema %}/,/{% endschema %}/p' $S | sed '1d;$d' | jq empty && echo "schema JSON ok"
