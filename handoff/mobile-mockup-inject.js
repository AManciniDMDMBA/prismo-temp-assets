window.__mock2 = () => {
  const grad = 'linear-gradient(135deg, #D4900A, #E8A500)';
  const st = document.createElement('style');
  st.textContent = `
  .product-form__submit.button--secondary{background:${grad}!important;color:#fff!important;border:none!important;border-radius:50px!important;font-weight:600;box-shadow:0 4px 14px rgba(0,0,0,.12)!important}
  .product-form__submit.button--secondary::before,.product-form__submit.button--secondary::after{box-shadow:none!important}
  #psb{position:fixed;left:0;right:0;bottom:0;z-index:50;background:#fff;border-top:1px solid #eee;box-shadow:0 -6px 20px rgba(0,0,0,.08);padding:10px 14px;display:flex;align-items:center;gap:10px;font-family:Outfit,sans-serif;transition:transform .25s ease}
  #psb.hide{transform:translateY(110%)}
  #psb img{width:44px;height:44px;object-fit:cover;border-radius:8px;border:1px solid #eee}
  #psb .t{flex:1;min-width:0;line-height:1.25}
  #psb .p{font-weight:700;font-size:16px;color:#111}
  #psb .s{font-size:12.5px;color:#666;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
  #psb button{border:none;border-radius:50px;padding:13px 16px;font:600 14.5px Outfit,sans-serif;color:#fff;background:${grad};white-space:nowrap}
  @media (max-width:749px){
    .product__description.pd-collapsed{max-height:8.4em;overflow:hidden;position:relative;margin-bottom:0 !important;padding-bottom:0 !important}
    .product__description.pd-collapsed::after{content:"";position:absolute;left:0;right:0;bottom:0;height:3.2em;background:linear-gradient(rgba(255,255,255,0),#fff)}
    .pd-toggle{font-family:var(--font-body-family),Outfit,sans-serif !important;font-size:15px !important;font-weight:600 !important;display:inline-block;margin:-1.6rem 0 1.6rem !important;position:relative;z-index:1;font:600 15px Outfit,sans-serif;color:#6B2FBF;text-decoration:underline;background:none;border:0;padding:0}
  }
  @media (min-width:750px){.pd-toggle{display:none}}`;
  document.head.appendChild(st);
  const d = document.querySelector('.product__description');
  d.classList.add('pd-collapsed');
  const t = document.createElement('button'); t.className='pd-toggle'; t.textContent='Read more';
  t.onclick=()=>{const c=d.classList.toggle('pd-collapsed'); t.textContent=c?'Read more':'Read less';};
  d.after(t);
  const bar = document.createElement('div'); bar.id='psb';
  bar.innerHTML = `<img src="${document.querySelector('.product__media img').src}"><div class="t"><div class="p">${document.querySelector('.price-item--regular').innerText.replace(' USD','')} <span style="font-weight:400;font-size:12px;color:#888">/ pack of 5</span></div><div class="s">Pick tooth &amp; size</div></div><button>Choose tooth &amp; size</button>`;
  document.body.appendChild(bar);
  new IntersectionObserver(([e]) => bar.classList.toggle('hide', e.isIntersecting)).observe(document.querySelector('.product-form__buttons'));
};
window.__wireBar = () => {
  const bar = document.getElementById('psb');
  document.addEventListener('change', e => {
    if (!e.target.closest('variant-selects')) return;
    setTimeout(() => {
      const sel = [...document.querySelectorAll('variant-selects input[type=radio]:checked')].map(r => r.value);
      bar.querySelector('.s').innerHTML = `${sel[0]} · Size ${sel[1]} · <u style="color:#6B2FBF">Change</u>`;
      bar.querySelector('button').textContent = 'Add to cart';
      const pr = document.querySelector('.price-item--regular');
      if (pr) bar.querySelector('.p').firstChild.textContent = pr.innerText.replace(' USD','') + ' ';
    }, 1200);
  });
};
