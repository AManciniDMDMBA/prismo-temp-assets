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
