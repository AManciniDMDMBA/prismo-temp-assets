# Read-only. Run in theme_bash before apply-theme.sh.
S=sections/main-product.liquid
grep -c "<script src=\"{{ 'product-form.js' | asset_url }}\" defer=\"defer\"></script>" $S
grep -c '<div class="product__description rte quick-add-hidden" {{ block.shopify_attributes }}>' $S
grep -c '^</product-info>' $S
grep -c '^  "settings": \[' $S
grep -c 'mobile-buy-bar' $S
grep -q "<script src=\"{{ 'product-form.js' | asset_url }}\" defer=\"defer\"></script>" $S && grep -q '<div class="product__description rte quick-add-hidden" {{ block.shopify_attributes }}>' $S && test "$(grep -c '^</product-info>' $S)" = "1" && test "$(grep -c '^  "settings": \[' $S)" = "1" && test "$(grep -c 'mobile-buy-bar' $S)" = "0" && echo "ALL ANCHORS OK"
ls snippets/mobile-buy-bar.liquid assets/mobile-buy-bar.css assets/mobile-buy-bar.js 2>&1
echo "--- product templates: main-product key, unit setting, dynamic checkout"
for f in templates/product*.json
do
echo "$f: $(sed '/^\/\*/,/\*\//d' $f | jq -c '[.sections | to_entries[] | select(.value.type=="main-product") | {key, unit: .value.settings.mobile_buy_bar_unit, dyn: ([.value.blocks[]? | select(.type=="buy_buttons") | .settings.show_dynamic_checkout])}]')"
done
