# Asset Download Rules

## Rule: Reuse Existing Assets

**NEVER download the same asset twice. Always check if an asset already exists before downloading.**

## Rule: CRITICAL - Always Download Icons as SVG

**MANDATORY RULE:**
- **ALWAYS** download icons from Figma as SVG format (use `?format=svg` in the URL)
- **NEVER** use Material Icons or system icons as replacements for Figma design icons
- **NEVER** use PNG icons when SVG is available from Figma
- **ALWAYS** use `flutter_svg` package's `SvgPicture.asset()` to display SVG icons
- **ALWAYS** apply `ColorFilter.mode(Colors.white, BlendMode.srcIn)` for white icons
- **Exception**: Only use Material Icons if the SVG download fails completely and there's no alternative

**Format Preferences:**
- **Icons**: SVG (MANDATORY) - Always download as SVG from Figma
- **Photos/Illustrations**: PNG or JPG
- **Logos**: SVG (scalable) or PNG
- **Divider lines**: Programmatic Container widgets (most efficient)

### Asset Management Rules

1. **Check First**: Before downloading any asset, check if it already exists in:
   - `assets/images/`
   - `assets/icons/`
   - `assets/fonts/`

2. **Asset Naming Convention**:
   - Use descriptive names: `logo_ellipse.png`, `background_gradient.png`
   - Use snake_case for file names
   - Keep original Figma asset names when possible

3. **Asset Reuse**:
   - If an asset with the same content exists, reuse it
   - If an asset has a different name but same content, use the existing one
   - Document asset usage in this file

4. **Asset Organization**:
   ```
   assets/
   ├── images/          # PNG, JPG images
   ├── icons/           # SVG icons
   ├── fonts/           # Font files
   └── animations/      # Lottie/animations
   ```

## Shopping - Home & Kitchen Products (2025-01-XX)
- `shopping/prestige_sandwich_maker_black.png` - Prestige Sandwich Maker Black product image (Figma: https://www.figma.com/api/mcp/asset/dc4310ed-1dfe-437e-9c79-498454b74250) ✅ DOWNLOADED
- `shopping/wonderchef_knife_set.png` - Wonderchef Knife Set product image (Figma: https://www.figma.com/api/mcp/asset/cec06647-3461-48b9-8986-a77444a76b35) ✅ DOWNLOADED
- `shopping/milton_tiffin_box.png` - Milton Tiffin Box product image (Figma: https://www.figma.com/api/mcp/asset/88fe1d23-060d-448e-9b18-5cb209ec61de) ✅ DOWNLOADED
- `shopping/pigeon_electric_kettle.png` - Pigeon Electric Kettle product image (Figma: https://www.figma.com/api/mcp/asset/ae85aa45-945a-4c54-98a1-aeda662914c8) ✅ DOWNLOADED
- `shopping/scotch_brite_scrubber.png` - Scotch-Brite Scrubber product image (Figma: https://www.figma.com/api/mcp/asset/09ceac7a-4175-49d2-92c0-4589643ce5b6) ✅ DOWNLOADED
- `shopping/cello_spice_box.png` - Cello Spice Box product image (Figma: https://www.figma.com/api/mcp/asset/c8dda55f-b416-496b-920c-e7c550bf4593) ✅ DOWNLOADED
- Usage: YourCartPage product listing view (isProduct=true)

## Shopping - Footwear Products (2025-01-XX)
- `shopping/footwear_air_jordan_nike.png` - Footwear Air Jordan Nike product image (Figma: https://www.figma.com/api/mcp/asset/9f7952a7-1e3c-41ce-b29a-cb6005499789) ✅ DOWNLOADED
- `shopping/footwear_adidas_sneakers.png` - Footwear Adidas Sneakers product image (Figma: https://www.figma.com/api/mcp/asset/e9065fcd-ced8-4fa2-9dfd-b7b615beb940) ✅ DOWNLOADED
- `shopping/footwear_all_star_sneakers.png` - Footwear All Star Sneakers product image (Figma: https://www.figma.com/api/mcp/asset/f2aa6027-e30c-4b7c-af93-790078711dcd) ✅ DOWNLOADED
- `shopping/footwear_new_balance_shoe.png` - Footwear New Balance Shoe product image (Figma: https://www.figma.com/api/mcp/asset/f50bc3c2-161d-48a9-bf8b-1070af6d2df9) ✅ DOWNLOADED
- `shopping/footwear_men_shoes_brown.png` - Footwear Men Shoes Brown product image (Figma: https://www.figma.com/api/mcp/asset/3aafafd5-8453-4ff4-b0a7-c151d19454e8) ✅ DOWNLOADED
- Usage: Shopping Deals Page - Footwear category products grid

## Shopping - Fashion Products (2025-01-XX)
- `shopping/fashion_blue_denim_jacket.png` - Fashion Blue Denim Jacket product image (Figma: https://www.figma.com/api/mcp/asset/9e254ffe-021f-4ae7-a3db-793b9a862fd3) ✅ DOWNLOADED
- `shopping/fashion_symbol_men_sleeve.png` - Fashion Symbol Men Sleeve product image (Figma: https://www.figma.com/api/mcp/asset/fe9145d4-916e-4f3d-9abe-2c1859d091b7) ✅ DOWNLOADED
- `shopping/fashion_tshirt_crew_neck.png` - Fashion T-shirt Crew Neck product image (Figma: https://www.figma.com/api/mcp/asset/bec8c082-3dc8-42c9-ad24-5a7debc36be7) ✅ DOWNLOADED
- `shopping/fashion_khaki_cargo_pants.png` - Fashion Khaki Cargo Pants product image (Figma: https://www.figma.com/api/mcp/asset/f05db790-1884-48b0-8f9b-f6a5884f4a44) ✅ DOWNLOADED
- `shopping/fashion_bermuda_shorts.png` - Fashion Bermuda Shorts product image (Figma: https://www.figma.com/api/mcp/asset/15d8ab99-79f9-4d81-bd5a-641103566950) ✅ DOWNLOADED
- Usage: Shopping Deals Page - Fashion category products grid

## Shopping - Home & Kitchen Products (2025-01-XX)
- `shopping/home_kitchen_mixer.png` - Home Kitchen Mixer product image (Figma: https://www.figma.com/api/mcp/asset/ec9a6091-ffee-4cfc-94ee-3bf7e91c197c) ✅ DOWNLOADED
- `shopping/home_kitchen_utensils.png` - Home Kitchen Utensils product image (Figma: https://www.figma.com/api/mcp/asset/b1ecc264-fad0-49b1-a459-babbbf8921e0) ✅ DOWNLOADED
- `shopping/home_kitchen_cookware.png` - Home Kitchen Cookware product image (Figma: https://www.figma.com/api/mcp/asset/a42c4737-8b84-4a48-aedf-c34bad5909eb) ✅ DOWNLOADED
- `shopping/home_kitchen_dinnerware.png` - Home Kitchen Dinnerware product image (Figma: https://www.figma.com/api/mcp/asset/45728547-665a-4f1d-8622-e7e815f99ea7) ✅ DOWNLOADED
- `shopping/home_kitchen_appliance.png` - Home Kitchen Appliance product image (Figma: https://www.figma.com/api/mcp/asset/3cc0a9c2-0c3e-47da-b54f-41286fbcde4f) ✅ DOWNLOADED
- `shopping/home_kitchen_storage.png` - Home Kitchen Storage product image (Figma: https://www.figma.com/api/mcp/asset/76daecab-4f23-4546-a0b8-d7999ee684a7) ✅ DOWNLOADED
- Usage: Shopping Deals Page - Home & Kitchen category products grid

## Food Category Images (2025-01-XX) - Updated with Latest Figma URLs
- `food/categories/pizzas.png` - Pizzas category image (Figma: https://www.figma.com/api/mcp/asset/9c558b7a-5735-4f9a-ad9c-44c21857ed7c) ✅ DOWNLOADED
- `food/categories/burgers.png` - Burgers category image (Figma: https://www.figma.com/api/mcp/asset/cb7e41a4-9648-4df5-b814-b4583ce5e6ef) ✅ DOWNLOADED
- `food/categories/tacos.png` - Tacos category image (Figma: https://www.figma.com/api/mcp/asset/48df73b1-16a9-4613-a44d-80c9197169ac) ✅ DOWNLOADED
- `food/categories/tandoori.png` - Tandoori category image (Figma: https://www.figma.com/api/mcp/asset/010cdf49-3cc3-4fee-a20a-71301bab1528) ✅ DOWNLOADED
- `food/categories/chinese.png` - Chinese category image (Figma: https://www.figma.com/api/mcp/asset/3740437a-365a-4d24-b652-686354efeddb) ✅ DOWNLOADED
- `food/categories/salads.png` - Salads category image (Figma: https://www.figma.com/api/mcp/asset/055aac90-3063-41ac-9fc5-7d4e51ec8b79) ✅ DOWNLOADED
- `food/categories/south_indian.png` - South Indian category image (Figma: https://www.figma.com/api/mcp/asset/9c719bf3-e2a2-4096-bbc5-6bd36df64114) ✅ DOWNLOADED
- `food/categories/north_indian.png` - North Indian category image (Figma: https://www.figma.com/api/mcp/asset/df14d67c-89ca-4c6d-9e50-7dfbc911d055) ✅ DOWNLOADED
- `food/categories/sandwiches_wraps.png` - Sandwiches & Wraps category image (Figma: https://www.figma.com/api/mcp/asset/d464467f-39d3-4de2-bff5-85e364704e48) ✅ DOWNLOADED
- `food/categories/momos.png` - Momos category image (Figma: https://www.figma.com/api/mcp/asset/9657e74e-006d-478e-ad08-6ed69fa69b4d) ✅ DOWNLOADED
- `food/categories/biryani.png` - Biryani category image (Figma: https://www.figma.com/api/mcp/asset/18833534-026e-48ba-b6c8-9a6abfb9de1d) ✅ DOWNLOADED
- `food/categories/dessert.png` - Dessert category image (Figma: https://www.figma.com/api/mcp/asset/319a2030-42e5-4b34-971a-fb8ec45d1293) ✅ DOWNLOADED
- `food/categories/juices.png` - Juices category image (Figma: https://www.figma.com/api/mcp/asset/791d0e71-5ead-4e46-b3ea-bd673a038b00) ✅ DOWNLOADED
- `food/categories/cakes.png` - Cakes category image (Figma: https://www.figma.com/api/mcp/asset/63b30629-06f7-4a69-83a5-70b6e158fc1c) ✅ DOWNLOADED
- `food/categories/ice_cream.png` - Ice Cream category image (Figma: https://www.figma.com/api/mcp/asset/38663549-fdfb-4ce8-bc49-b7c85cbbb532) ✅ DOWNLOADED
- `food/categories/tea_coffee.png` - Tea, Coffee category image (Figma: https://www.figma.com/api/mcp/asset/df8275ab-a968-481d-8d3e-8990616d5a7f) ✅ DOWNLOADED
- Usage: AllCategoriesPage - Grid of food categories displayed when "Add Item" is clicked on food carts
- All images updated with latest Figma URLs (2025-01-XX)

## Track Order Page Assets (2024-12-02)

### Map and Background Images
- **track_order_map_background.png** - Map background for track order page
  - Path: `assets/images/map/track_order_map_background.png`
  - Source: Figma node 138-19259 (img0F4QsnZtYhzXEo2P1: b055eaac-7bb0-4d97-8e80-eef4e457c791)
  - Usage: Track order page - Map background
  - Size: 937KB

### Restaurant/Store Images
- **restaurant_abc_stores.png** - ABC Stores restaurant image
  - Path: `assets/images/orders/restaurant_abc_stores.png`
  - Source: Figma node 138-19259 (imgChef258579119202: 098b65c2-d5c1-42ab-99a4-1e3e6f135bbd)
  - Usage: Track order page - Restaurant summary in bottom sheet
  - Size: 48KB

### Courier Images
- **courier_robert.png** - Courier Robert profile image
  - Path: `assets/images/orders/courier_robert.png`
  - Source: Figma node 138-19259 (imgImage2182: ee424fe8-0395-41c3-9f14-d3d6a4b98002)
  - Usage: Track order page - Courier card in bottom sheet
  - Size: 359KB

### Delivery Vehicle Images
- **delivery_vehicle.png** - Delivery vehicle icon
  - Path: `assets/images/orders/delivery_vehicle.png`
  - Source: Figma node 138-19259 (imgDelivery1: 3168503d-b181-4cc5-8b0c-b26a6f1f9266)
  - Usage: Track order page - Courier marker on map
  - Size: 24KB

### Icons (SVG)
- **back_icon.svg** - Back button icon
  - Path: `assets/icons/orders/back_icon.svg`
  - Source: Figma node 138-19259 (imgBack: 561d640b-fce4-45dd-92f3-6c586aafd6ca)
  - Usage: Track order page - Header back button
  - Format: SVG

- **home_icon.svg** - Home button icon
  - Path: `assets/icons/orders/home_icon.svg`
  - Source: Figma node 138-19259 (imgMaterialSymbolsHomeRounded: 459e0b64-5af3-4307-b763-dd152bc9455f)
  - Usage: Track order page - Header home button
  - Format: SVG

- **call_icon.svg** - Call button icon
  - Path: `assets/icons/orders/call_icon.svg`
  - Source: Figma node 138-19259 (imgCallIcon: bb48237b-3ea5-4613-8de0-735e76b64906)
  - Usage: Track order page - Courier card call button
  - Format: SVG

- **chat_icon.svg** - Chat button icon
  - Path: `assets/icons/orders/chat_icon.svg`
  - Source: Figma node 138-19259 (imgChatIcon: d9a4c20e-91e0-4607-84a1-4ee84279df0b)
  - Usage: Track order page - Courier card chat button
  - Format: SVG

- **check_icon.svg** - Check mark icon
  - Path: `assets/icons/orders/check_icon.svg`
  - Source: Figma node 138-19259 (imgCheck: 56e8d161-cb7e-48a6-8238-a20fde85ce3f)
  - Usage: Track order page - Tracking timeline completed/pending checked status
  - Format: SVG

- **loader_icon.svg** - Loader/spinner icon
  - Path: `assets/icons/orders/loader_icon.svg`
  - Source: Figma node 138-19259 (imgLoader: 6d777e51-d4d9-4ab2-a256-329db085da94)
  - Usage: Track order page - Tracking timeline in-progress status
  - Format: SVG

- **location_icon.svg** - Location pin icon
  - Path: `assets/icons/orders/location_icon.svg`
  - Source: Figma node 138-19259 (imgIconSetFilled: 1f249222-f92a-4258-a35a-c848e850eab8)
  - Usage: Track order page - Destination and pickup markers on map
  - Format: SVG

## Grocery Essentials Page Assets (2024-12-02)

### Product Images
- **grocery_apple_royal_gala.png** - Apple Royal Gala product image
  - Path: `assets/images/food/grocery_apple_royal_gala.png`
  - Source: Figma node 140-14934
  - Usage: Grocery essentials page - Fruits category products
  - Size: 913KB

- **grocery_banana_yelakki.png** - Banana Yelakki product image
  - Path: `assets/images/food/grocery_banana_yelakki.png`
  - Source: Figma node 140-14934
  - Usage: Grocery essentials page - Fruits category products
  - Size: 563KB

- **grocery_black_grapes.png** - Black Grapes product image
  - Path: `assets/images/food/grocery_black_grapes.png`
  - Source: Figma node 140-14934
  - Usage: Grocery essentials page - Fruits category products
  - Size: 1236KB

- **grocery_mango_alphonso.png** - Mango Alphonso product image
  - Path: `assets/images/food/grocery_mango_alphonso.png`
  - Source: Figma node 140-14934
  - Usage: Grocery essentials page - Fruits category products
  - Size: 1127KB

- **grocery_watermelon_kiran.png** - Watermelon Kiran product image
  - Path: `assets/images/food/grocery_watermelon_kiran.png`
  - Source: Figma node 140-14934
  - Usage: Grocery essentials page - Fruits category products
  - Size: 676KB

- **grocery_pineapple.png** - Pineapple product image
  - Path: `assets/images/food/grocery_pineapple.png`
  - Source: Figma node 140-14934
  - Usage: Grocery essentials page - Fruits category products
  - Size: 718KB

## Grocery Favorites Page Assets (2025-01-XX)
- **grocery_oranges.png** - Oranges product image for favorites page
  - Path: `assets/images/food/grocery_oranges.png`
  - Source: Figma node 149-34350 (imgRectangle3463292: 6815239e-612c-4434-890a-3171547f1fe1)
  - Usage: Favorites page - Grocery tab product card
  - Size: 82KB

- **grocery_watermelon.png** - Watermelon product image for favorites page
  - Path: `assets/images/food/grocery_watermelon.png`
  - Source: Figma node 149-34350 (imgRectangle3463293: 01cc3227-8f76-4141-899f-f5c5e9e235cc)
  - Usage: Favorites page - Grocery tab product card
  - Size: 168KB

- **grocery_cherry.png** - Cherry product image for favorites page
  - Path: `assets/images/food/grocery_cherry.png`
  - Source: Figma node 149-34350 (imgRectangle3463294: ffb60b60-b192-4908-921c-1b2990d21087)
  - Usage: Favorites page - Grocery tab product card
  - Size: 406KB

- **grocery_avocado.png** - Avocado product image for favorites page
  - Path: `assets/images/food/grocery_avocado.png`
  - Source: Figma node 149-34350 (imgRectangle3463295: 45cb9b8f-c837-456f-aad5-a96ea4063cef)
  - Usage: Favorites page - Grocery tab product card
  - Size: 348KB

- **grocery_broccoli.png** - Broccoli product image for favorites page
  - Path: `assets/images/food/grocery_broccoli.png`
  - Source: Figma node 149-34350 (imgRectangle3463296: 44d7a081-7de6-4067-889d-f6414d26f557)
  - Usage: Favorites page - Grocery tab product card
  - Size: 1.1MB

- **grocery_phenyl.png** - Phenyl product image for favorites page
  - Path: `assets/images/food/grocery_phenyl.png`
  - Source: Figma node 149-34350 (imgRectangle3463297: ca7db2c4-103d-465a-85b9-be2eaaedd352)
  - Usage: Favorites page - Grocery tab product card
  - Size: 34KB

- **grocery_cucumber.png** - Cucumber product image for favorites page
  - Path: `assets/images/food/grocery_cucumber.png`
  - Source: Figma node 149-34350 (imgRectangle3463299: a6ad6d30-b4e6-4d4a-acaf-908db124ba2c)
  - Usage: Favorites page - Grocery tab product card
  - Size: 861KB

- **grocery_category_fruits.png** - Fruits category icon
  - Path: `assets/images/food/grocery_category_fruits.png`
  - Source: Figma node 54933-41384 (imgNotif)
  - Usage: Grocery essentials page - Category carousel
  - Size: 144KB

### Category Icons (2024-12-02)
- **grocery_category_fruits.png** - Fruits category icon (updated from Figma)
  - Path: `assets/images/food/grocery_category_fruits.png`
  - Source: Figma node 54933-41384 (imgNotif: 72475b1b-35a3-40db-b589-00b1052f8d98)
  - Usage: Grocery essentials page - Category carousel
  - Size: 144KB

- **grocery_category_household.png** - Household category icon
  - Path: `assets/images/food/grocery_category_household.png`
  - Source: Figma node 54933-41384 (imgNotif1: db0fd803-d377-477d-a0cb-1dbb9db54d53)
  - Usage: Grocery essentials page - Category carousel
  - Size: 15.1MB

- **grocery_category_baby.png** - Baby Needs category icon
  - Path: `assets/images/food/grocery_category_baby.png`
  - Source: Figma node 54933-41384 (imgNotif2: 98744786-55b4-469d-a97b-db6d17a6578b)
  - Usage: Grocery essentials page - Category carousel
  - Size: 87KB

- **grocery_category_vegetables.png** - Vegetables category icon
  - Path: `assets/images/food/grocery_category_vegetables.png`
  - Source: Figma node 54933-41384 (imgNotif3: dd10b143-b6f5-4367-b40f-72acc46d677a)
  - Usage: Grocery essentials page - Category carousel
  - Size: 5.2MB

### Category Icons (Updated 2024-12-02 from Figma node 55050-53458)
- **grocery_category_fruits_new.png** - Fruits category icon
  - Path: `assets/images/food/grocery_category_fruits_new.png`
  - Source: Figma node 55050-53458 (imgNotif: af5e352c-54a9-4c05-b9d7-403ae741a158)
  - Usage: Grocery store detail page - Category carousel
  - Size: 148KB

- **grocery_category_household_new.png** - Household category icon
  - Path: `assets/images/food/grocery_category_household_new.png`
  - Source: Figma node 55050-53458 (imgNotif1: 22309333-cdca-4351-a1d4-3beaf58e9b72)
  - Usage: Grocery store detail page - Category carousel
  - Size: 15.1MB

- **grocery_category_vegetables_new.png** - Vegetables category icon
  - Path: `assets/images/food/grocery_category_vegetables_new.png`
  - Source: Figma node 55050-53458 (imgNotif2: 094a8036-f65a-4253-baf7-7a6ace5af37c)
  - Usage: Grocery store detail page - Category carousel
  - Size: 5.2MB

- **grocery_category_pet_care.png** - Pet Care category icon
  - Path: `assets/images/food/grocery_category_pet_care.png`
  - Source: Figma node 55050-53458 (imgNotif4: 93a4ed3d-c784-4d42-a47c-eb19131c3064)
  - Usage: Grocery store detail page - Category carousel
  - Background color: #794A38
  - Size: 3.2MB

- **grocery_category_beverages.png** - Beverages category icon
  - Path: `assets/images/food/grocery_category_beverages.png`
  - Source: Figma node 55050-53458 (imgNotif5: a943fe2a-3901-4b62-ba68-fc2c5ef69067)
  - Usage: Grocery store detail page - Category carousel
  - Size: 780KB

- **grocery_category_snacks_new.png** - Snacks category icon
  - Path: `assets/images/food/grocery_category_snacks_new.png`
  - Source: Figma node 55050-53458 (imgNotif6: 67c4b198-6f1b-499f-9255-141aba987f38)
  - Usage: Grocery store detail page - Category carousel
  - Size: 1.1MB

- **grocery_category_staples.png** - Staples & Grains category icon
  - Path: `assets/images/food/grocery_category_staples.png`
  - Source: Figma node 55050-53458 (imgNotif7: a2c5501d-37b1-4828-bb61-8d2a1d434cb1)
  - Usage: Grocery store detail page - Category carousel
  - Background color: #794A38
  - Size: 1.6MB

- **grocery_category_personal_care.png** - Personal Care category icon
  - Path: `assets/images/food/grocery_category_personal_care.png`
  - Source: Figma node 55050-53458 (imgNotif8: 9a2dc81c-1e26-4a0e-8c6c-4f2c79ebaf7c)
  - Usage: Grocery store detail page - Category carousel
  - Size: 277KB

- **grocery_category_baby_new.png** - Baby Needs category icon
  - Path: `assets/images/food/grocery_category_baby_new.png`
  - Source: Figma node 55050-53458 (imgNotif9: 686c5373-2076-4904-8dd3-618dee282fe3)
  - Usage: Grocery store detail page - Category carousel
  - Size: 367KB

- **grocery_category_dairy_bakery.png** - Dairy & Bakery category icon
  - Path: `assets/images/food/grocery_category_dairy_bakery.png`
  - Source: Figma node 55050-53458 (imgNotif10: 09e07bdb-f254-4a45-b909-4328a17c7b15)
  - Usage: Grocery store detail page - Category carousel
  - Background color: #828A92
  - Size: 87KB

- **grocery_category_ready_to_cook.png** - Ready to Cook category icon
  - Path: `assets/images/food/grocery_category_ready_to_cook.png`
  - Source: Figma node 55050-53458 (imgNotif11: a3731a1c-c2b7-4f1e-b521-cf553988e092)
  - Usage: Grocery store detail page - Category carousel
  - Size: 188KB

- **grocery_category_kitchen_essentials.png** - Kitchen Essentials category icon
  - Path: `assets/images/food/grocery_category_kitchen_essentials.png`
  - Source: Figma node 55050-53458 (imgNotif12: 73f25ae1-94ef-4d90-96c2-6aa6f3eb4f14)
  - Usage: Grocery store detail page - Category carousel
  - Size: 1.2MB

- **grocery_category_drinks.png** - Drinks category icon
  - Path: `assets/images/food/grocery_category_drinks.png`
  - Source: Figma node 54933-41384 (imgNotif6: 599ce590-316d-4a42-83a0-1146cf0d130c)
  - Usage: Grocery essentials page - Category carousel
  - Size: 1.1MB

- **grocery_category_snacks.png** - Snacks category icon
  - Path: `assets/images/food/grocery_category_snacks.png`
  - Source: Figma node 54933-41384 (imgNotif7: 71a7b450-bcd6-4dbc-b04d-0a0f0c040bbb)
  - Usage: Grocery essentials page - Category carousel
  - Size: 1.6MB

## Current Assets

### Splash Screen Assets:
- `ellipse_background.png` - Background ellipse shape
- `logo_ellipse.png` - Logo circle/ellipse

### Asset URLs from Figma:
- Ellipse1523: https://www.figma.com/api/mcp/asset/fc2d3e9e-ffe5-4bba-9dfe-e9a74d732dbc
- Ellipse2: https://www.figma.com/api/mcp/asset/abedc90e-cc3e-4ead-9582-f0e6a5fd010e
- Image2: https://www.figma.com/api/mcp/asset/3c17332e-acae-40b2-be82-b28cb51fc617

### Onboarding Screen Assets:
- **Loaded from API** - Images, titles, and descriptions are fetched from `GET api/v2/SliderApi/getAll`. No local assets required.

### Auth/Welcome Screen Assets:
- `auth_welcome_illustration.png` - Main welcome illustration (old design)
- `auth_welcome_shopping_illustration.png` - Shopping cart illustration (new design - woman with cart)
- `auth_ellipse_background.png` - Background ellipse shape
- `google_icon.svg` - Google social login icon ✨ USING SVG
- `facebook_icon.svg` - Facebook social login icon ✨ USING SVG
- `apple_icon.svg` - Apple social login icon ✨ USING SVG
- `twitter_icon.svg` - Twitter social login icon ✨ USING SVG
- `divider_line.png` - Divider line for "or" separator (using programmatic widget)

### Auth/Welcome Asset URLs from Figma (Old Design):
- Welcome Illustration: https://www.figma.com/api/mcp/asset/7a555554-99e1-4853-b9af-ba19fc35a160
- Ellipse Background: https://www.figma.com/api/mcp/asset/7df2ed4b-f9b9-4e0c-9fb5-9eadf0b48b2f (small file, using programmatic widget instead)

### Auth/Welcome Asset URLs from Figma (New Design - Node 3:2723):
- Shopping Cart Illustration (PNG, 70KB): https://www.figma.com/api/mcp/asset/a5f5a704-f4c5-45cf-b273-26e98f300668 -> `auth_welcome_shopping_illustration.png`
- Ellipse Background (White): https://www.figma.com/api/mcp/asset/6e336549-d489-4784-bec8-2de29de356fd (using programmatic widget instead)
- Google Icon (PNG, 1.6KB): https://www.figma.com/api/mcp/asset/fd2a1e34-273f-4026-9b3e-33046edd1b60 -> `google_icon.png`
- Facebook Icon (PNG, 1.1KB): https://www.figma.com/api/mcp/asset/55cd9853-646b-492b-bd9b-388ee06fad39 -> `facebook_icon.png`
- Apple Icon (PNG, 1.3KB): https://www.figma.com/api/mcp/asset/f05e694a-2bc2-4286-ae43-3aa43594b3a5 -> `apple_icon.png`
- Twitter/X Icon (PNG, 557 bytes - small but valid): https://www.figma.com/api/mcp/asset/639d63e8-42ea-409f-90ba-8faa4b96a0f9 -> `twitter_icon.png`
- Divider Line 1: https://www.figma.com/api/mcp/asset/d50008a9-0ae4-4e6b-b745-62fee438e36b (using programmatic container instead)
- Divider Line 2: https://www.figma.com/api/mcp/asset/a0ddb0c0-84f1-4afc-9eef-82fa1da1e57f (using programmatic container instead)

### Social Login Icon Asset URLs from Figma (Old URLs):
- Google Icon: https://www.figma.com/api/mcp/asset/9a97a167-eaaa-45a3-8acb-8a815923ab35
- Facebook Icon: https://www.figma.com/api/mcp/asset/58a1afbc-ef81-4f29-b700-0867cbbe265b
- Apple Icon: https://www.figma.com/api/mcp/asset/222c2379-7796-4d1f-a533-1d839038c4bd
- Twitter/X Icon: https://www.figma.com/api/mcp/asset/8f9fb503-790b-4fa9-9c5e-55760b50a796

### Bottom Navigation Icons (Node 335:8742):
- `bottom_nav_home.svg` - Home tab icon (Figma: https://www.figma.com/api/mcp/asset/124ff22f-c221-426b-bff3-13d94ffcfe78?format=svg)
- `bottom_nav_messages.svg` - Messages tab icon (Figma: https://www.figma.com/api/mcp/asset/54209231-af43-4c04-9d2b-3ba5882d0fb4?format=svg)
- `bottom_nav_pro_biz.svg` - Pro Biz tab icon (Figma: https://www.figma.com/api/mcp/asset/be7f60a9-a35f-4e76-b22d-36e40b6a90c7?format=svg)
- `bottom_nav_order.svg` - Order tab icon (Figma: https://www.figma.com/api/mcp/asset/a8b5375f-e367-4b9b-9fd3-ea547cf697ea?format=svg)
- `bottom_nav_promotion.svg` - Promotion tab icon (Figma: https://www.figma.com/api/mcp/asset/e9eb1b76-774d-4705-aef5-80c76772175c?format=svg)

### Login Page Assets (Node 1:649):
- `logo_ellipse.png` - Logo circle/ellipse (reused from splash screen)
- Email icon - Using Material Icons (Icons.email_outlined)
- Password icon - Using Material Icons (Icons.lock_outline)
- Eye icon - Using Material Icons (Icons.visibility_outlined / visibility_off_outlined)
- Divider lines - Using programmatic Container widgets
- Social login icons - Reusing existing assets:
  - `google_icon.svg`
  - `facebook_icon.svg`
  - `apple_icon.svg`
  - `twitter_icon.svg`

### Login Page Asset URLs from Figma (Node 1:649):
- Logo Image: https://www.figma.com/api/mcp/asset/9f1f0732-5e26-401b-8bd2-4b6200091a5e (reusing logo_ellipse.png instead)
- Google Icon: https://www.figma.com/api/mcp/asset/23f03264-edbf-4cff-bc07-d11bbf0b4382 (reusing existing)
- Facebook Icon: https://www.figma.com/api/mcp/asset/f2d9f909-d729-48f0-b263-26a84a0deef2 (reusing existing)
- Apple Icon: https://www.figma.com/api/mcp/asset/da6e78c6-447a-4a97-88b7-689c4ed4aee6 (reusing existing)
- Twitter/X Icon: https://www.figma.com/api/mcp/asset/bbee26d9-563a-4698-8361-26182eb903a3 (reusing existing)
- Line dividers: https://www.figma.com/api/mcp/asset/3dd8acb8-f80a-4ccc-b83f-3f755b976363 (using programmatic widgets)
- Icons (email, password, eye): Using Material Icons instead of downloading

### Register Page Assets (Node 1:897):
- `flag_india.png` - India flag for country code selector (with errorBuilder fallback)
- User icon - Using Material Icons (Icons.person_outline)
- Calendar icon - Using Material Icons (Icons.calendar_today_outlined)
- Camera icon - Using Material Icons (Icons.camera_alt)
- Arrow down icon - Using Material Icons (Icons.arrow_drop_down)

### Register Page Asset URLs from Figma (Node 1:897):
- User Icon (PNG, 567 bytes - CORRUPTED): https://www.figma.com/api/mcp/asset/246c5929-8795-4596-bd5c-45907b32982c (using Material Icons instead)
- Calendar Icon (PNG, 577 bytes - CORRUPTED): https://www.figma.com/api/mcp/asset/5ccb37a2-6f47-44b5-9d31-a269368946c8 (using Material Icons instead)
- Camera Icon (PNG, 1923 bytes - CORRUPTED): https://www.figma.com/api/mcp/asset/2ea7f3e1-7b70-430b-9c34-5cbebacc7acd (using Material Icons instead)
- Arrow Down Icon (PNG, 460 bytes - CORRUPTED): https://www.figma.com/api/mcp/asset/6ecd44cf-d841-41a2-91a9-18a0dabf8b6f (using Material Icons instead)
- India Flag (PNG, 15110 bytes): https://www.figma.com/api/mcp/asset/bc1eb870-b57e-4cfa-92e1-e4554f101181 -> `flag_india.png` (with errorBuilder fallback to Material Icons)

### OTP Verification Page Assets (Node 1:843):
- `otp_logo.png` - Logo for OTP page (reused from existing assets)
- Logo overlay - Red overlay with 85% opacity (programmatic)
- Status bar icons - Using Figma provided assets (battery, wifi, cellular)

### OTP Verification Page Asset URLs from Figma (Node 1:843):
- Logo Image: https://www.figma.com/api/mcp/asset/9aa3287b-8ca7-45e5-9c00-c8cdf81a4cc7 -> `otp_logo.png` (already exists)
- Battery Icon: https://www.figma.com/api/mcp/asset/e51641a7-cb80-4904-86e3-e8a782eb0ca4 (status bar, not needed for UI)
- Wifi Icon: https://www.figma.com/api/mcp/asset/5a9f1f94-febe-4118-82cb-10a5b05e5bdd (status bar, not needed for UI)
- Cellular Icon: https://www.figma.com/api/mcp/asset/939a27e6-a810-4351-a193-430f1c154ec8 (status bar, not needed for UI)

### New Password Page Assets (Node 1:1160):
- Background ellipse - White gradient (programmatic)
- Eye icons - Using Material Icons (Icons.visibility / Icons.visibility_off)
- No asset downloads needed - All UI elements are programmatic

### New Password Page Asset URLs from Figma (Node 1:1160):
- Background Ellipse: https://www.figma.com/api/mcp/asset/f8d9759e-ea1f-4cec-8616-60ef92bed820 (using programmatic gradient instead)
- Eye Icon: https://www.figma.com/api/mcp/asset/d5a2b3c1-7ebd-46c0-87ab-ddd5d72e67fc (using Material Icons instead)
- Status bar icons - Not needed for UI implementation

### Dashboard Page Assets (Node 138:15383):
- All images/videos - Using placeholder URLs (Network images)
- User avatars - Using placeholder URLs (Network images)
- Icons - Using Material Icons
- No asset downloads needed - All UI elements are programmatic or use network images

### Dashboard Page Asset URLs from Figma (Node 138:15383):

### Social Create Page Assets (Node 56588:64626):
- `social_create_background.png` - Background image for social create page (PNG, 1.1MB)
- `social_create_video_background.png` - Background image for video mode (PNG, 76KB) ✅ DOWNLOADED (2025-01-22)
  - Location: `assets/images/social/social_create_video_background.webp`
  - Usage:  also SocialCreatePage - background image when video mode is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d5776ef4-e4bc-4269-9d51-e755afb300b7
- `social_create_stop_button.png` - Stop button icon for video recording (PNG, 692 bytes - very small, using programmatic implementation instead) ✅ DOWNLOADED (2025-01-22)
  - Location: `assets/images/social/social_create_stop_button.png`
  - Usage: SocialCreatePage - stop button when recording in video mode (currently using programmatic gradient square instead)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3ac6e46a-f50b-4c05-badd-962a9a68fc74
- `social_create_effects.png` - Effects button image (PNG, 1.6MB)
- `social_create_upload.png` - Upload button preview image (PNG, 1.0MB)
- `social_create_dismiss.png` - Dismiss/close button icon (PNG, 875 bytes - small, using Material Icons as fallback)
- `social_create_capture_button.png` - Main capture button icon (PNG, 598 bytes - small, using Material Icons as fallback)
- `social_create_camera_switch.png` - Camera switch icon (PNG, 959 bytes - small, using Material Icons as fallback)
- `social_create_flash.png` - Flash control icon (PNG, 1.5KB)
- `social_create_text.png` - Text overlay icon (PNG, 1.0KB)
- `social_create_music.png` - Music control icon (PNG, 808 bytes - small, using Material Icons as fallback)

### Social Create Page Asset URLs from Figma (Node 56959:78641):
- Background Image: https://www.figma.com/api/mcp/asset/7a973cba-b4c3-4286-aeb4-b7c7f9ef21f0 -> `assets/images/social/social_create_background.webp` (PNG, 1.1MB) ✅ DOWNLOADED
- Effects Image: https://www.figma.com/api/mcp/asset/e9364e2d-ae0a-481e-95f7-d064ded76550 -> `assets/images/social/social_create_effects.png` (PNG, 1.6MB) ✅ DOWNLOADED
- Upload Image: https://www.figma.com/api/mcp/asset/198ef0ca-c9e7-42e2-a285-d0fd3ea41402 -> `assets/images/social/social_create_upload.png` (PNG, 1.0MB) ✅ DOWNLOADED
- Record Button Icon (SVG, before recording in video mode): https://www.figma.com/api/mcp/asset/d2970fd3-ac2d-479f-b777-e0263dc1eae7?format=svg -> `assets/icons/social/social_create_record_button.svg` (SVG, 702 bytes) ✅ DOWNLOADED (2025-01-22)
  - Usage: SocialCreatePage - record button for video mode before recording starts
  - Location: `_RecordButton` widget - shows white circle with gradient circle inside
- Dismiss Button (SVG): https://www.figma.com/api/mcp/asset/ea7f9643-cf72-49c8-bf41-a33bf4aad145?format=svg -> `assets/icons/social/social_create_dismiss.svg` (SVG, 875 bytes) ✅ DOWNLOADED
- Capture Button: https://www.figma.com/api/mcp/asset/3ad62c5e-4e2f-4482-a439-54099c66dae1 -> `assets/icons/social/social_create_capture_button.png` (PNG, 598 bytes) ✅ DOWNLOADED
- Camera Switch (SVG): https://www.figma.com/api/mcp/asset/7f6360c7-df9b-4063-b95b-909a03220723?format=svg -> `assets/icons/social/social_create_camera_switch.svg` (SVG, 959 bytes) ✅ DOWNLOADED
- Flash Icon (SVG): https://www.figma.com/api/mcp/asset/94401b83-9e5e-4919-b9d4-6c104444834d?format=svg -> `assets/icons/social/social_create_flash.svg` (SVG, 1.5KB) ✅ DOWNLOADED
- Text Icon (SVG): https://www.figma.com/api/mcp/asset/4c6884fb-db02-4d41-ab69-8071cc7d7a6a?format=svg -> `assets/icons/social/social_create_text.svg` (SVG, 1.0KB) ✅ DOWNLOADED
- Music Icon (SVG): https://www.figma.com/api/mcp/asset/14d9b93d-2574-4389-bef5-d83eca5cc76b?format=svg -> `assets/icons/social/social_create_music.svg` (SVG, 808 bytes) ✅ DOWNLOADED
- Music Note Icon (SVG, for banner): https://www.figma.com/api/mcp/asset/f413c61f-1c26-4879-b968-23796aa3927a?format=svg -> `assets/icons/social/social_create_music_note.svg` (SVG, 1.9KB) ✅ DOWNLOADED
- Close Icon (SVG, for banner): https://www.figma.com/api/mcp/asset/8801b997-c945-452c-9206-678f25223bde?format=svg -> `assets/icons/social/social_create_close.svg` (SVG, 1.5KB) ✅ DOWNLOADED
- Mic Icon (SVG, for slider): https://www.figma.com/api/mcp/asset/2c0f9667-167b-4315-bb9a-a2cd511f117f?format=svg -> `assets/icons/social/social_create_mic.svg` (SVG, 893 bytes) ✅ DOWNLOADED
- Arrow Icon (SVG, for slider): https://www.figma.com/api/mcp/asset/70897edc-e60c-43ce-9566-f3c985fa1af6?format=svg -> `assets/icons/social/social_create_arrow.svg` (SVG, 497 bytes) ✅ DOWNLOADED

### Map Page Assets (Node 56588:63573):
- `assets/images/map/map_background.png` - Map background image (PNG, 317KB) ✅ DOWNLOADED
  - Location: `assets/images/map/map_background.png`
  - Usage: MapPage - rotated map background image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/8488e392-5b63-4ced-a68b-447ddfcf78e5
- `assets/icons/map/dismiss_button.png` - Dismiss/close button icon (PNG, 876 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/map/dismiss_button.png`
  - Usage: MapPage - top right dismiss button
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d0b9e9e4-b34c-4fea-bbf6-2f725fbe4772
- `assets/icons/map/location_icon.png` - Location pin icon (PNG, 1.1KB) ✅ DOWNLOADED
  - Location: `assets/icons/map/location_icon.png`
  - Usage: MapPage - location search bar and bottom sheet icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/7f549520-aabe-4861-a3e1-f025d7e9d592
- `assets/icons/map/location_pin.png` - Location pin marker icon (PNG, 708 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/map/location_pin.png`
  - Usage: MapPage - location pin marker on map
  - Original Figma URL: https://www.figma.com/api/mcp/asset/e71b1f39-8cef-4521-9507-93897efb1efc
- `assets/images/map/user_avatar_1.png` - User avatar 1 (PNG, 1.0MB) ✅ DOWNLOADED
  - Location: `assets/images/map/user_avatar_1.png`
  - Usage: MapPage - user marker and bottom sheet avatar
  - Original Figma URL: https://www.figma.com/api/mcp/asset/a32050fd-f3a3-4dcd-97e8-654b87c541c5
- `assets/images/map/user_avatar_2.png` - User avatar 2 (PNG, 73KB) ✅ DOWNLOADED
  - Location: `assets/images/map/user_avatar_2.png`
  - Usage: MapPage - user marker and bottom sheet avatar
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f734c132-7db5-4fe5-a34d-8fa75c4a76e0
- `assets/images/map/user_avatar_3.png` - User avatar 3 (PNG, 76KB) ✅ DOWNLOADED
  - Location: `assets/images/map/user_avatar_3.png`
  - Usage: MapPage - user marker and bottom sheet avatar
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3436958e-e2dd-4910-9e39-da533e94ebd6
- `assets/images/map/user_avatar_4.png` - User avatar 4 (PNG, 775KB) ✅ DOWNLOADED
  - Location: `assets/images/map/user_avatar_4.png`
  - Usage: MapPage - bottom sheet avatar
  - Original Figma URL: https://www.figma.com/api/mcp/asset/226050dd-82a7-43cc-a930-6115307cc58e
- `assets/images/map/user_avatar_5.png` - User avatar 5 (PNG, 1.3MB) ✅ DOWNLOADED
  - Location: `assets/images/map/user_avatar_5.png`
  - Usage: MapPage - bottom sheet avatar
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2750a8cc-0f0b-4b64-9236-1bc5b6ade30a
- `assets/images/map/user_avatar_6.png` - User avatar 6 (PNG, 1.3MB) ✅ DOWNLOADED
  - Location: `assets/images/map/user_avatar_6.png`
  - Usage: MapPage - bottom sheet avatar
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2780ee24-2815-40bf-9ad4-82216999b8b4

### Social Create Page - AR Effect Assets (Node 56588:65182):
- `ar_effect_background.png` - Background image for AR effect mode (PNG, 9.7MB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_effect_background.png`
  - Usage: SocialCreatePage - background image when AR effect is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/e13018e0-6e9d-4c46-9b40-3fdc5467640c
- `ar_effect_overlay.png` - AR overlay image (red car on grass) (PNG, 749KB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_effect_overlay.webp`
  - Usage: SocialCreatePage - AR overlay image positioned in lower-middle section when AR effect is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b5b35a3d-c2b1-4213-b727-c7733a74f2e6
- `ar_effect_holographic.png` - AR holographic image for AR effect post page (PNG, 749KB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_effect_holographic.webp`
  - Usage: SocialArEffectPostPage - AR holographic image displayed in center of the page (fallback)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/9d1e002d-0bf2-4133-8ce2-824c1a2cb52a
- `ar_effect_car.png` - AR effect car image for AR effect post page (PNG, 749KB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_effect_car.webp`
  - Usage: SocialArEffectPostPage - AR car image displayed in center of the page
  - Original Figma URL: https://www.figma.com/api/mcp/asset/af1f9f3c-a0a2-49f8-96b8-280792fb990f
- `ar_effect_captured_background.png` - AR effect captured background image (PNG, 9.7MB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_effect_captured_background.png`
  - Usage: SocialCreatePage - background image when AR effect is captured (after clicking capture button)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/24ccc43d-40fe-4369-bc95-5f171fa93b9d
- `ar_effect_captured_overlay.png` - AR effect captured overlay image (PNG, 200KB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_effect_captured_overlay.png`
  - Usage: SocialCreatePage - overlay image shown when AR effect is captured (rotated and scaled)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/db0b1f58-c38e-4805-81e8-c35e7f99b562

### Social Personal Profile Setup - Upload Bottom Sheet Icons (Node 57174:94054):
- Camera Icon (solar:camera-bold): https://www.figma.com/api/mcp/asset/aedbdc49-0320-4640-8d0b-36951a041d57 -> `assets/icons/social/solar_camera_bold.webp` ✅ DOWNLOADED
- File Icon (solar:file-bold): https://www.figma.com/api/mcp/asset/8b12057e-2f1a-4902-9391-1943298dc5e1 -> `assets/icons/social/solar_file_bold.webp` ✅ DOWNLOADED

### Dashboard Page Asset URLs from Figma (Node 138:15383):
- This is a complex social media feed with multiple images and videos
- All content is dynamic and loaded from network sources
- UI uses Material Icons for interaction buttons (like, comment, share, etc.)
- No static assets needed for implementation

### Dashboard Header Icons (Node 56588:64263)
- `assets/icons/dashboard/dashboard_search_icon.svg` - Search icon used in dashboard header tabs (Figma: https://www.figma.com/api/mcp/asset/9bac3b0a-3f0c-4afa-9cdf-bafc2857f70f?format=svg)
- `assets/icons/dashboard/dashboard_live_stream_icon.svg` - Live streaming indicator icon in header (Figma: https://www.figma.com/api/mcp/asset/0bb4e17f-f34b-4995-98ff-67b41f194ee1?format=svg)
- `assets/icons/dashboard/dashboard_users_icon.svg` - Community/users icon in header (Figma: https://www.figma.com/api/mcp/asset/90db42bb-7af1-429a-bb64-455e34701ae0?format=svg)
- `assets/icons/dashboard/dashboard_notification_icon.svg` - Notification bell icon in header (Figma: https://www.figma.com/api/mcp/asset/a518b98a-81eb-4e77-a336-ce646c69f50a?format=svg)
- `assets/icons/dashboard/dashboard_location_icon.svg` - Location icon in header (Figma: https://www.figma.com/api/mcp/asset/f4b975dd-6725-460a-b984-b22488593706?format=svg)

### Services Dashboard Page - Food Section Assets (Node 56520:61880):
- `food_chicken_over_rice.png` - Chicken over rice dish image (58KB)
- `food_fish_over_rice.png` - Fish over rice dish image (50KB)
- `food_chicken_biryani.png` - Chicken biryani dish image (41KB)
- `food_chicken_burger.png` - Chicken burger dish image (33KB)
- Star icon - Using Material Icons (Icons.star)
- Location pin - Using emoji or Material Icons
- Heart/Like icon - Using Material Icons (Icons.favorite / Icons.favorite_border)

### Services Dashboard Food Section Asset URLs from Figma (Node 56520:61880):
- Chicken Over Rice Image (PNG, 58079 bytes): https://www.figma.com/api/mcp/asset/894ebab1-1e8e-4126-9eb2-de33b607ff53 -> `food_chicken_over_rice.png` ✅ DOWNLOADED
- Fish Over Rice Image (PNG, 50001 bytes): https://www.figma.com/api/mcp/asset/e1c117e9-f992-4760-ae34-22034d9f98f1 -> `food_fish_over_rice.png` ✅ DOWNLOADED
- Chicken Biryani Image (PNG, 41266 bytes): https://www.figma.com/api/mcp/asset/8d05e048-3c2a-42ac-a433-7f213a7d85e2 -> `food_chicken_biryani.png` ✅ DOWNLOADED
- Chicken Burger Image (PNG, 32814 bytes): https://www.figma.com/api/mcp/asset/d209141a-0eeb-4cd8-906e-8dcbdde5e38a -> `food_chicken_burger.png` ✅ DOWNLOADED
- Star Icon: https://www.figma.com/api/mcp/asset/117bc3df-af8e-4bbd-ace7-646926a02b04 (using Material Icons instead)
- Dot Separator: https://www.figma.com/api/mcp/asset/c7744d70-372d-47b8-82dd-69c5685830af (using programmatic circle widget)

### Services Dashboard - Deals Section Assets (Required):
- `deals/deals_fresh_fruits.png` - Fresh fruits product image (Required) ✅ DOWNLOADED
- `deals/deals_household_products.png` - Household products image (Required) ✅ DOWNLOADED
- `deals/deals_fresh_vegetables.png` - Fresh vegetables image (Required) ✅ DOWNLOADED
- `deals/deals_fresh_fruits2.png` - Additional fresh fruits image (Required) ✅ DOWNLOADED
- `deals/deals_fresh_fruits_wawa.png` - Fresh fruits image (Wawa deal card) (Required) ✅ DOWNLOADED

### Services Dashboard - Featured Products Section Assets (Required):
- `featured/product_iphone15.png` - iPhone 15 product image (Required) ✅ DOWNLOADED
- `featured/product_airpods_pro.png` - AirPods Pro product image (Required) ✅ DOWNLOADED
- `featured/product_sony_dslr.png` - Sony DSLR camera image (Required) ✅ DOWNLOADED
- `featured/product_tshirt.png` - T-shirt product image (Required) ✅ DOWNLOADED

### Services Dashboard - IT Services Section Assets (Required):
- `it_services/it_web_developers.png` - Web developers service image (Required) ✅ DOWNLOADED
- `it_services/it_bug_fixers.png` - Software bug fixers service image (Required) ✅ DOWNLOADED
- `it_services/it_wordpress_experts.png` - WordPress experts service image (Required) ✅ DOWNLOADED
- `it_services/it_tech_consultants.png` - Tech consultants service image (Required) ✅ DOWNLOADED
- `it_services/it_app_developers.png` - App developers service image (Required) ✅ DOWNLOADED
- `it_services/it_uiux_designers.png` - UI/UX designers service image (Required) ✅ DOWNLOADED

### Invite & Refer Page Assets:
- `illustrations/invite_reward.svg` - Invite & Refer reward illustration (vector) (Figma: https://www.figma.com/api/mcp/asset/83b305d0-a80d-4752-93e7-cb33536b172c?format=svg) ✅ DOWNLOADED (2025-11-12)

### Food Services Page Assets (Order Food):
- `food/services/category_order_now.png` - Order Now category illustration (Figma: https://www.figma.com/api/mcp/asset/90f686a6-98d4-483c-b7c1-21e7e50fa7cc) ✅ DOWNLOADED (2025-11-12)
- `food/services/category_catering.png` - Catering category illustration (Figma: https://www.figma.com/api/mcp/asset/a88a8138-bb5b-47d3-a459-93415f6fb180) ✅ DOWNLOADED (2025-11-12)
- `food/services/category_food_truck.png` - Food truck category illustration (Figma: https://www.figma.com/api/mcp/asset/663ea703-4b8e-463c-93a1-b99cfcde5f05) ✅ DOWNLOADED (2025-11-12)
- `food/services/food_item_pizzas.png` - Pizzas food item icon (Figma: https://www.figma.com/api/mcp/asset/3538aa19-57a3-4a45-8f70-4558f548aa79) ✅ DOWNLOADED (2025-11-12)
- `food/services/food_item_burgers.png` - Burgers food item icon (Figma: https://www.figma.com/api/mcp/asset/cfd0ed3d-9676-4c5f-b13e-794f1e3217a0) ✅ DOWNLOADED (2025-11-12)
- `food/services/food_item_alcohol.png` - Alcohol food item icon (Figma: https://www.figma.com/api/mcp/asset/3f63c485-73ac-4ff1-ae12-e59c2e08eec4) ✅ DOWNLOADED (2025-11-12)
- `food/services/food_item_chinese.png` - Chinese food item icon (Figma: https://www.figma.com/api/mcp/asset/56e0954c-025f-4dde-9aef-1f8c9accdfcf) ✅ DOWNLOADED (2025-11-12)
- `food/services/food_item_drinks.png` - Drinks food item icon (Figma: https://www.figma.com/api/mcp/asset/3d34b024-a29e-4b16-8d34-169da8b2aa85) ✅ DOWNLOADED (2025-11-12)
- `food/services/food_item_dessert.png` - Dessert food item icon (Figma: https://www.figma.com/api/mcp/asset/7aaa658a-5140-4d7a-b3de-a9719f70ff71) ✅ DOWNLOADED (2025-11-12)
- `food/services/store_logo_burger_badge.png` - Burger badge store logo (Figma: https://www.figma.com/api/mcp/asset/6ad8718f-0aed-4f9e-939f-93626feaf4d9) ✅ DOWNLOADED (2025-11-12)
- `food/services/store_logo_pizza_slice.png` - Pizza slice store logo (Figma: https://www.figma.com/api/mcp/asset/7759a03e-24a6-42ef-ba24-3b0d658d7fa1) ✅ DOWNLOADED (2025-11-12)
- `food/services/store_logo_veggie_bowl.png` - Veggie bowl store logo (Figma: https://www.figma.com/api/mcp/asset/e33230ba-fa90-4f25-a71e-136953d4347a) ✅ DOWNLOADED (2025-11-12)
- `food/services/store_logo_green_leaf.png` - Green leaf store logo (Figma: https://www.figma.com/api/mcp/asset/fe789550-d55f-4320-81c5-c9db1623878f) ✅ DOWNLOADED (2025-11-12)
- `food/services/store_logo_beer_mug.png` - Beer mug store logo (Figma: https://www.figma.com/api/mcp/asset/8172682f-8d05-4940-8302-4ab53f7b5880) ✅ DOWNLOADED (2025-11-12)
- `food/services/store_logo_green_seal.png` - Green seal store logo (Figma: https://www.figma.com/api/mcp/asset/fcf442fa-fc3b-4299-9b68-4425eed7f7e2) ✅ DOWNLOADED (2025-11-12)
- `food/services/store_logo_brown_badge.png` - Brown badge store logo (Figma: https://www.figma.com/api/mcp/asset/f60bde15-f9f7-4332-81b7-bb70699409b8) ✅ DOWNLOADED (2025-11-12)

### Food Services Page Assets (Catering):
- `food/services/cuisines/filter_indian.png` - Indian cuisine filter icon (Figma: https://www.figma.com/api/mcp/asset/b8138008-f077-4ebd-937e-11d0a0ab7113) ✅ DOWNLOADED (2025-11-12)
- `food/services/cuisines/filter_mexican.png` - Mexican cuisine filter icon (Figma: https://www.figma.com/api/mcp/asset/2420a6d1-7b6c-4ba0-97ba-72f1826732ee) ✅ DOWNLOADED (2025-11-12)
- `food/services/cuisines/filter_italian.png` - Italian cuisine filter icon (Figma: https://www.figma.com/api/mcp/asset/a7f0b932-af37-4dc8-857d-002dd74646df) ✅ DOWNLOADED (2025-11-12)
- `food/services/cuisines/filter_asian.png` - Asian cuisine filter icon (Figma: https://www.figma.com/api/mcp/asset/2f2231cd-617b-4af4-8ddc-63fbf9d752a4) ✅ DOWNLOADED (2025-11-12)
- `food/services/cuisines/filter_american.png` - American cuisine filter icon (Figma: https://www.figma.com/api/mcp/asset/965232d6-69fb-4893-8d59-e5cc125f0839) ✅ DOWNLOADED (2025-11-12)
- `food/services/cuisines/filter_healthy.png` - Healthy cuisine filter icon (Figma: https://www.figma.com/api/mcp/asset/009468e8-54d6-4592-8494-31b69ad46115) ✅ DOWNLOADED (2025-11-12)
- `food/services/cuisines/filter_desserts.png` - Desserts cuisine filter icon (Figma: https://www.figma.com/api/mcp/asset/9cd61f17-a97d-4461-9564-898accc62029) ✅ DOWNLOADED (2025-11-12)

### Food Store Filter Dialog Assets (Node 138:12686):
- `icons/food/filter_star_01.png` - Filter dialog star rating icon 1 (PNG, 1070 bytes) ✅ DOWNLOADED (2025-01-22)
  - Location: `assets/icons/food/filter_star_01.png`
  - Usage: FoodStoreDetailPage - Filter dialog rating section, first star icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/843e8fb0-6033-4772-a81e-c6a40d073820
- `icons/food/filter_star_02.png` - Filter dialog star rating icon 2 (PNG, 1069 bytes) ✅ DOWNLOADED (2025-01-22)
  - Location: `assets/icons/food/filter_star_02.png`
  - Usage: FoodStoreDetailPage - Filter dialog rating section, second star icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3e98edc0-f969-44ed-be32-0d29111c3314
- `icons/food/filter_star_04.png` - Filter dialog star rating icon 4 (PNG, 1075 bytes) ✅ DOWNLOADED (2025-01-22)
  - Location: `assets/icons/food/filter_star_04.png`
  - Usage: FoodStoreDetailPage - Filter dialog rating section, fourth star icon (also used as fallback for star 3)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/6c064444-82c3-45d9-a523-d43925c59669
- `icons/food/filter_star_05.png` - Filter dialog star rating icon 5 (PNG, 1075 bytes) ✅ DOWNLOADED (2025-01-22)
  - Location: `assets/icons/food/filter_star_05.png`
  - Usage: FoodStoreDetailPage - Filter dialog rating section, fifth star icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3ab400ec-0381-4e5a-bb95-b569a442bfc0
- `icons/food/filter_close.png` - Filter dialog close button icon (PNG, 671 bytes - very small, using Material Icons as fallback) ✅ DOWNLOADED (2025-01-22)
  - Location: `assets/icons/food/filter_close.png`
  - Usage: FoodStoreDetailPage - Filter dialog close button (currently using Material Icons Icons.close instead)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/da1e3ad8-f27b-4f6a-9e6b-66a12dc8d2e9
- `food/services/stores/store_spice_villa.png` - Spice Villa catering image (Figma: https://www.figma.com/api/mcp/asset/46eb0779-5ed9-468b-a26b-bceae7b4d357) ✅ DOWNLOADED (2025-11-12)
- `food/services/stores/store_el_rancho.png` - El Rancho catering image (Figma: https://www.figma.com/api/mcp/asset/9dece3a5-b973-4185-8916-08af04a8e272) ✅ DOWNLOADED (2025-11-12)
- `food/services/stores/store_trattoria_roma.png` - Trattoria Roma catering image (Figma: https://www.figma.com/api/mcp/asset/6d22da0e-fb70-4f14-bcb6-99f19cf48b8a) ✅ DOWNLOADED (2025-11-12)
- `food/services/stores/store_fresh_fit.png` - Fresh & Fit catering image (Figma: https://www.figma.com/api/mcp/asset/3459a04d-7927-40f2-ae1c-f3cd4916be78) ✅ DOWNLOADED (2025-11-12)
- `food/services/stores/store_yin_yang.png` - Yin & Yang catering image (Figma: https://www.figma.com/api/mcp/asset/4d20d2d7-0a2f-433b-aa8c-b035f52d558f) ✅ DOWNLOADED (2025-11-12)
- `food/services/stores/store_burger_boss.png` - Burger Boss catering image (Figma: https://www.figma.com/api/mcp/asset/631a7172-a49a-40ed-bf9e-513b62c4e9b6) ✅ DOWNLOADED (2025-11-12)
- `food/services/food_truck_catering.png` - Food truck dialog catering illustration (Figma: https://www.figma.com/api/mcp/asset/e89fed26-03a9-42a4-a50e-a9ebb377953f) ✅ DOWNLOADED (2025-11-12)
- `food/services/food_truck_vending.png` - Food truck dialog vending illustration (Figma: https://www.figma.com/api/mcp/asset/9b373981-cb07-474f-9585-91b4c3f39c27) ✅ DOWNLOADED (2025-11-12)
- `food/services/wizard/cuisine_header.png` - Cuisine wizard header overlay (Figma: https://www.figma.com/api/mcp/asset/a3560ff8-94ed-4ab8-b8c8-e4f07d868b1a) ✅ DOWNLOADED (2025-11-12)
- `food/services/wizard/cuisine_header_bg.png` - Cuisine wizard header background (Figma: https://www.figma.com/api/mcp/asset/8370322c-04d6-46dc-8c89-585019c35367) ⚠️ DOWNLOADED (2025-11-12) very small (likely placeholder)
- `food/services/wizard/cuisine_header_decoration.png` - Cuisine wizard decoration (Figma: https://www.figma.com/api/mcp/asset/bf02df92-8a2f-417c-91c8-e077ff459190) ⚠️ DOWNLOADED (2025-11-12) very small (likely placeholder)
- `food/services/wizard/foods_header_decoration.png` - Foods wizard decoration (Figma: https://www.figma.com/api/mcp/asset/eddb0659-ba35-4f0f-a009-324b6182f4bb) ⚠️ DOWNLOADED (2025-11-12) very small (likely placeholder)
- `food/services/wizard/guest_header_decoration.png` - Guest count wizard decoration (Figma: https://www.figma.com/api/mcp/asset/8a180b88-5ba7-49c9-be49-0700e18b025b) ⚠️ DOWNLOADED (2025-11-12) very small (likely placeholder)
- `food/services/wizard/btn_next_red.png` - Wizard next button cap (Figma: https://www.figma.com/api/mcp/asset/72d16c93-f7f2-4d26-af00-49dad995249c) ⚠️ DOWNLOADED (2025-11-12) very small (likely placeholder)

### Food Services Page Assets (Our Partners Section):
- `food/services/partner_allneeda.png` - Allneeda partner logo (PNG, 633114 bytes) ✅ DOWNLOADED (2025-12-02)
  - Location: `assets/images/food/services/partner_allneeda.png`
  - Usage: FoodServicesPage - Our Partners section (first partner, active state)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/584cb380-f854-4df4-a3b2-f5e1cbf3c383
  - Figma Node ID: 242:13881 (Component2)
  - Format: PNG image
- `food/services/partner_doordash.png` - DoorDash partner logo (PNG, 66441 bytes) ✅ DOWNLOADED (2025-12-02)
  - Location: `assets/images/food/services/partner_doordash.png`
  - Usage: FoodServicesPage - Our Partners section
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b8b79371-ceee-4874-a8e5-2b5834cc10ef
  - Figma Node ID: 242:13881 (Component3)
  - Format: PNG image
- `food/services/partner_grubhub.png` - Grubhub partner logo (PNG, 225154 bytes) ✅ DOWNLOADED (2025-12-02)
  - Location: `assets/images/food/services/partner_grubhub.png`
  - Usage: FoodServicesPage - Our Partners section
  - Original Figma URL: https://www.figma.com/api/mcp/asset/dc1f07f2-8ad6-47d5-8c92-a80d9ffa5007
  - Figma Node ID: 242:13881 (Component4)
  - Format: PNG image
- `food/services/partner_uber_eats.png` - Uber Eats partner logo (PNG, 12860 bytes) ✅ DOWNLOADED (2025-12-02)
  - Location: `assets/images/food/services/partner_uber_eats.png`
  - Usage: FoodServicesPage - Our Partners section
  - Original Figma URL: https://www.figma.com/api/mcp/asset/5ec187e3-2ed9-4a08-b31c-4b6ed70637b1
  - Figma Node ID: 242:13881 (Component5)
  - Format: PNG image

### Pro Biz Merchant Dialog Assets:
- `images/dialogs/merchant_check.png` - 3D check badge illustration ✅ DOWNLOADED
- `icons/dialogs/merchant_app_store.svg` - App Store badge (SVG) ✅ DOWNLOADED
- `icons/dialogs/merchant_google_play.svg` - Google Play badge (SVG) ✅ DOWNLOADED

### Change Password Success Assets:
- `images/password/password_reset_success.png` - Success check illustration (Figma: https://www.figma.com/api/mcp/asset/148c0efd-6e55-49b9-aba8-e61cc975ebb4`) ✅ DOWNLOADED

### Services Dashboard - Home Services Section Assets (Required):
- `home_services/home_electricians.png` - Electricians service image (Required) ✅ DOWNLOADED
- `home_services/home_plumbers.png` - Plumbers service image (Required) ✅ DOWNLOADED
- `home_services/home_deep_cleaning.png` - Deep cleaning service image (Required) ✅ DOWNLOADED
- `home_services/home_pest_control.png` - Pest control service image (Required) ✅ DOWNLOADED
- `home_services/home_appliance_repairs.png` - Appliance repairs service image (Required) ✅ DOWNLOADED
- `home_services/home_painting.png` - Painting service image (Required) ✅ DOWNLOADED
- `home_services/home_carpentry.png` - Carpentry service image (Required) ✅ DOWNLOADED

### Services Dashboard - Category Icons (Node 56452:62487):
- `icons/dashboard/category_order_food.png` - Order Food category icon (PNG, 112KB) (Figma: https://www.figma.com/api/mcp/asset/add8397e-3d31-411e-bc64-11eda25507e5) ✅ DOWNLOADED
- `icons/dashboard/category_grocery_essentials.png` - Grocery Essentials category icon (PNG, 40KB) (Figma: https://www.figma.com/api/mcp/asset/1c2a9c4b-7d3a-406b-86cf-048d0bd13604) ✅ DOWNLOADED
- `icons/dashboard/category_shopping_deals.png` - Shopping Deals category icon (PNG, 16KB) (Figma: https://www.figma.com/api/mcp/asset/25bbf7ea-1b7b-4987-a9d7-9b144fe513a2) ✅ DOWNLOADED
- `icons/dashboard/category_it_services.png` - IT Services category icon (PNG, 53KB) (Figma: https://www.figma.com/api/mcp/asset/d57bffa7-a861-46f0-9a05-854e37ff6225) ✅ DOWNLOADED
- `icons/dashboard/category_home_services.png` - Home Services category icon (PNG, 28KB) (Figma: https://www.figma.com/api/mcp/asset/ffcffd45-45df-463c-98e5-af5d24386f7c) ✅ DOWNLOADED
- `icons/dashboard/category_jobs.png` - Jobs category icon (PNG, 15KB) (Figma: https://www.figma.com/api/mcp/asset/e50ea1b7-0580-4170-82a6-897ddda35795) ✅ DOWNLOADED

### Services Dashboard - Banner & UI Elements (Required):
- `banner_viral.png` - "Almando viral" banner image (Required)
- Search bar - Using Material Icons (Icons.search)
- Filter icon - Using Material Icons (Icons.tune)

### Profile Page Assets:
- `profile/profile_abhishek_raj.png` - Profile avatar image (Figma: https://www.figma.com/api/mcp/asset/ecda804c-15aa-4bd0-bf5c-e8611e037ceb)
- `profile/profile_steak_house.png` - Steak House profile logo/avatar (PNG, 5.9KB) (Figma: https://www.figma.com/api/mcp/asset/289cef2f-c06a-4b17-b209-365bdbe2c335) ✅ DOWNLOADED

### Call Page Assets (Node 54754:16687):
- `call/call_fullscreen.png` - Full-screen call UI composite (Figma: https://www.figma.com/api/mcp/asset/708f7604-6832-4c5c-b4e7-7c610c869511)

### Privacy Policy Page Assets (Node 56588:63959):
- `privacy_policy_background.png` - Background image with warm festive colors (PNG, 1.0MB) (Figma: https://www.figma.com/api/mcp/asset/78e172f2-31da-43c9-92d1-90c493e58c9c) ✅ DOWNLOADED
- `privacy_policy_logo.png` - App logo at top center (PNG, 1.4MB) (Figma: https://www.figma.com/api/mcp/asset/8ed3dc96-f674-4bf8-8cf2-79e382fd6f49) ✅ DOWNLOADED

### Social Earnings Details Page Assets (Node 56946:82272):
- `social/social_earnings_chart.png` - Revenue chart/graph image for post earnings cards (PNG, 45KB) (Figma: https://www.figma.com/api/mcp/asset/1b5f15b7-c48c-424c-8c27-9b16ead4ae89) ✅ DOWNLOADED (2025-01-22)
- `social/social_earnings_post_1.png` - Post thumbnail image 1 (PNG, 1.0MB) (Figma: https://www.figma.com/api/mcp/asset/21e300ce-59c9-44a8-aa70-9a176c3021fd) ✅ DOWNLOADED (2025-01-22)
- `social/social_earnings_post_2.png` - Post thumbnail image 2 (PNG, 200KB) (Figma: https://www.figma.com/api/mcp/asset/31addc4b-806a-436a-a4bc-52618e3c1103) ✅ DOWNLOADED (2025-01-22)
- `social/social_earnings_post_3.png` - Post thumbnail image 3 (PNG, 328KB) (Figma: https://www.figma.com/api/mcp/asset/57182d55-ab9d-4a87-b7f8-ef2f2f7cc417) ✅ DOWNLOADED (2025-01-22)
- `social/social_earnings_post_4.png` - Post thumbnail image 4 (PNG, 193KB) (Figma: https://www.figma.com/api/mcp/asset/5af9607e-5f7b-4ce3-8f69-f8faa2266fee) ✅ DOWNLOADED (2025-01-22)
- `social/social_earnings_post_5.png` - Post thumbnail image 5 (PNG, 301KB) (Figma: https://www.figma.com/api/mcp/asset/6ca2604e-7439-4ea5-80f8-79b1678493b5) ✅ DOWNLOADED (2025-01-22)
- `social/social_earnings_post_6.png` - Post thumbnail image 6 (PNG, 258KB) (Figma: https://www.figma.com/api/mcp/asset/41cadd40-40d7-4613-9dd6-654b4470e205) ✅ DOWNLOADED (2025-01-22)

### Social Earnings Details Page - Brand Deals Tab Assets (Node 56946:82340):
- `social/brand_nike_logo.png` - Nike brand logo for brand deals transaction cards (PNG, 86KB) (Figma: https://www.figma.com/api/mcp/asset/c02fcebe-777e-42a5-8937-258a5bdbc764) ✅ DOWNLOADED (2025-01-22)

### Social Transaction Detail Page Assets (Node 56946:82371):
- `social/brand_nike_avatar.png` - Nike brand avatar for transaction detail page (PNG, 84KB) (Figma: https://www.figma.com/api/mcp/asset/e1804967-bf30-40ba-9ed2-b25cde9c2029) ✅ DOWNLOADED (2025-01-22)
- `icons/social/share_icon.png` - Share receipt icon (PNG, 1.8KB) (Figma: https://www.figma.com/api/mcp/asset/c469b2b0-8413-4cb2-af44-630d9e421507) ✅ DOWNLOADED (2025-01-22)
- Success checkmark icon - Using Material Icons (Icons.check) instead of downloaded asset (transaction_success_check.png was too small/corrupted)

### Social Analytics & Insights Page Assets (Node 56952:82823):
- `social/analytics_graph.png` - Analytics line graph chart (PNG, 943 bytes - very small, using Material Icons as fallback) (Figma: https://www.figma.com/api/mcp/asset/f3456d88-dd8b-4811-91e9-b91afa577494) ✅ DOWNLOADED (2025-01-22)

### Social Challenge Completed Page Assets (Node 56959:85936):
- `social/music_album_art.png` - Music album art image for the circular music player (PNG, 5.4MB) (Figma: https://www.figma.com/api/mcp/asset/fca4f1a7-3c2f-42bb-8ee7-8a26a08236f9) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_challenge_completed_page.dart` (lines 426-453)
  - Location: Right side action buttons, bottom of the column (circular image with white border)
  - Fallback: Material Icons music_note icon if image not found

### Social Sound Detail Page Assets (Node 56959:81239):
- `social/social_sound_thumbnail.png` - Thumbnail image for Original Sound section (PNG, 5.4MB) (Figma: https://www.figma.com/api/mcp/asset/015a139c-0ab9-4fe1-ab4f-3989ecb8a1a5) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_sound_detail_page.dart` (lines 122-137)
  - Location: Original Sound section thumbnail with play icon overlay
  - Fallback: Material Icons music_note icon if image not found
- `social/social_sound_post_1.png` - Related post image 1 (PNG, 5.4MB) (Figma: https://www.figma.com/api/mcp/asset/015a139c-0ab9-4fe1-ab4f-3989ecb8a1a5) ✅ DOWNLOADED (2025-01-22)
- `social/social_sound_post_2.png` - Related post image 2 (PNG, 45KB) (Figma: https://www.figma.com/api/mcp/asset/a4657174-af41-44d9-822c-70cbaa845ca0) ✅ DOWNLOADED (2025-01-22)
- `social/social_sound_post_3.png` - Related post image 3 (PNG, 50KB) (Figma: https://www.figma.com/api/mcp/asset/6c7b4fa6-e004-488a-a2ac-0d8655c223f4) ✅ DOWNLOADED (2025-01-22)
- `social/social_sound_post_4.png` - Related post image 4 (PNG, 37KB) (Figma: https://www.figma.com/api/mcp/asset/bfeb12c9-c393-48cd-aa3b-6a6b8c6f4fcd) ✅ DOWNLOADED (2025-01-22)
- `social/social_sound_post_5.png` - Related post image 5 (PNG, 38KB) (Figma: https://www.figma.com/api/mcp/asset/5ee73c2f-a966-4610-892e-fbf2d945c2be) ✅ DOWNLOADED (2025-01-22)
- `social/social_sound_post_6.png` - Related post image 6 (PNG, 41KB) (Figma: https://www.figma.com/api/mcp/asset/c5591067-184a-4ab8-9992-cbb910d8239d) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_sound_detail_page.dart` (lines 272-297)
  - Location: Related Posts grid (3 columns, 2 rows)
  - Fallback: Material Icons image icon if image not found

### Chat Support Page Assets (Node 57184:96367):
- `support/chat_background_pattern.png` - Repeating background pattern with communication icons (PNG, 1.0MB) (Figma: https://www.figma.com/api/mcp/asset/f0adc939-dd59-4e58-a69f-5d9224ea97a5) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/support/chat_support_page.dart`
  - Location: Background pattern overlay with soft-light blend mode
  - Fallback: Solid color background if image not found
- `support/customer_care_avatar.png` - Customer care agent profile avatar (PNG, 25KB) (Figma: https://www.figma.com/api/mcp/asset/8b9a04e2-1e7f-422c-806b-8c04d8e88fbb) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/support/chat_support_page.dart`
  - Location: Header section profile picture
  - Fallback: Material Icons headset_mic icon if image not found

### Camera Page Assets (Node 57179:94842):
- `support/camera_preview.png` - Camera preview background image (PNG, 10.4MB) (Figma: https://www.figma.com/api/mcp/asset/63b244f7-3281-4f7e-9ca3-18600b2f9598) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/support/camera_page.dart`
  - Location: Full-screen camera preview background
  - Fallback: Dark gray container with camera icon if image not found
- `support/gallery_thumb_1.png` - Gallery thumbnail image 1 (PNG, 353KB) (Figma: https://www.figma.com/api/mcp/asset/6d24ddcc-5c69-4fbe-bdc1-f5aa4a2b5118) ✅ DOWNLOADED (2025-01-22)
- `support/gallery_thumb_2.png` - Gallery thumbnail image 2 (PNG, 636KB) (Figma: https://www.figma.com/api/mcp/asset/147aa780-8564-4dbc-95f2-3b593bbc1ad7) ✅ DOWNLOADED (2025-01-22)
- `support/gallery_thumb_3.png` - Gallery thumbnail image 3 (PNG, 886KB) (Figma: https://www.figma.com/api/mcp/asset/f4ff1802-2aab-4816-b0ad-dfec8affdf6e) ✅ DOWNLOADED (2025-01-22)
- `support/gallery_thumb_4.png` - Gallery thumbnail image 4 (PNG, 653KB) (Figma: https://www.figma.com/api/mcp/asset/180fa05e-3dc8-466f-a138-955f4b8ca931) ✅ DOWNLOADED (2025-01-22)
- `support/gallery_thumb_5.png` - Gallery thumbnail image 5 (PNG, 829KB) (Figma: https://www.figma.com/api/mcp/asset/73be05d4-aa69-4516-8a47-d6271dacf7bb) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/support/camera_page.dart` (lines 140-189)
  - Location: Gallery thumbnails strip (horizontal row of 5 images)
  - Fallback: Dark gray container with image icon if image not found
- `icons/support/camera_capture_button.png` - Capture button icon (PNG, 417 bytes - very small, may be SVG) (Figma: https://www.figma.com/api/mcp/asset/1ee09f80-5855-4d61-983e-f42c28385437) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/support/camera_page.dart`
  - Location: Center capture button (white circle with black border)
  - Fallback: Empty container if icon not found
- `icons/support/camera_gallery_button.png` - Gallery button background (PNG, 911 bytes - very small) (Figma: https://www.figma.com/api/mcp/asset/dbbe4f1d-7f1a-4833-b0a5-a6cc87a5bf2b) ✅ DOWNLOADED (2025-01-22)
  - Note: Not currently used, using programmatic circle container instead
- `icons/support/camera_gallery_icon.png` - Gallery icon (PNG, 1.0KB) (Figma: https://www.figma.com/api/mcp/asset/e0f96d2d-1d9e-486f-be91-39fc0b2a7762) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/support/camera_page.dart`
  - Location: Left gallery button icon
  - Fallback: Material Icons photo_library_outlined if icon not found
- `icons/support/camera_flip_icon.png` - Camera flip icon (PNG, 1.2KB) (Figma: https://www.figma.com/api/mcp/asset/c8d86c22-ac2b-4822-92ab-a570db5cff08) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/support/camera_page.dart`
  - Location: Right flip camera button icon
  - Fallback: Material Icons flip_camera_ios_outlined if icon not found

### Social Audio Call Page Assets (Node 56831:72756):
- `social/social_audio_call_background.png` - Background pattern with communication icons (PNG, 1.0MB) (Figma: https://www.figma.com/api/mcp/asset/fef9e4c8-7328-4eda-88ae-782f11c92e39) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_audio_call_page.dart`
  - Location: Full-screen background with soft-light blend mode
  - Fallback: Solid dark background if image not found
- `social/social_audio_call_avatar.png` - Default avatar image for audio call (PNG, 148KB) (Figma: https://www.figma.com/api/mcp/asset/dde043a5-430b-473e-af82-2aa53865c758) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_audio_call_page.dart`
  - Location: Center circular avatar (174x174)
  - Fallback: Gray container with person icon if image not found

### Social Video Call Page Assets (Node 56831:73277, 56831:73390):
- `social/social_video_call_main.png` - Main video call background (PNG, 188KB) (Figma: https://www.figma.com/api/mcp/asset/f235999f-00f4-46fb-b228-b0d7d932263b) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_video_call_page.dart`
  - Location: Full-screen background (shows main caller - man with glasses)
  - Fallback: Dark container with person icon if image not found
- `social/social_video_call_pip.png` - PIP video call background (PNG, 177KB) (Figma: https://www.figma.com/api/mcp/asset/645c9cec-f1ab-4bf0-ace6-bd149bdb5e8c) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_video_call_page.dart`
  - Location: Picture-in-picture video feed (140x200) in bottom right corner (shows woman)
  - Position: left: calc(50% + 107px), top: calc(50% + 194px)
  - Fallback: Dark container with person icon if image not found
- `icons/social/social_call_maximize.png` - Maximize button icon for PIP (PNG, 1.6KB) (Figma: https://www.figma.com/api/mcp/asset/b671c39c-ba8a-4160-9ac4-26fc3f1815cb) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_video_call_page.dart`
  - Location: Top left corner of PIP video feed (27x27 circle button)
  - Fallback: Material Icons open_in_full if icon not found
- Control icons (reusing existing assets):
  - `icons/social/social_call_close.png` - Close button icon
  - `icons/social/social_call_add_user.png` - Add user button icon
  - `icons/social/social_create_camera_switch.png` - Camera flip button icon
  - `icons/social/social_call_video.png` - Video off button icon (disabled state)
  - `icons/social/social_call_speaker.png` - Speaker button icon (active state)
  - `icons/social/social_call_mic_off.png` - Mic off button icon
  - `icons/social/social_call_end.png` - End call button icon
- `icons/social/social_call_close.png` - Close button icon (PNG, 379 bytes - small, using Material Icons as fallback) (Figma: https://www.figma.com/api/mcp/asset/9e5c85e5-74ad-49a9-b494-fb4fbca6338c) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_audio_call_page.dart`
  - Location: Top left close button
  - Fallback: Material Icons close if icon not found
- `icons/social/social_call_add_user.png` - Add user button icon (PNG, 1.5KB) (Figma: https://www.figma.com/api/mcp/asset/34a16df3-d285-46ad-afe4-1f41161a95ad) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_audio_call_page.dart`
  - Location: Top right add user button
  - Fallback: Material Icons person_add if icon not found
- `icons/social/social_call_video.png` - Video control button icon (PNG, 810 bytes - small, using Material Icons as fallback) (Figma: https://www.figma.com/api/mcp/asset/7a9957a9-466c-4680-a686-d6672e38d97e) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_audio_call_page.dart`
  - Location: Bottom control bar, first button
  - Fallback: Material Icons videocam_outlined if icon not found
- `icons/social/social_call_speaker.png` - Speaker control button icon (PNG, 2.3KB) (Figma: https://www.figma.com/api/mcp/asset/bcf169d6-6ade-4944-9553-283833c33543) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_audio_call_page.dart`
  - Location: Bottom control bar, second button
  - Fallback: Material Icons volume_up if icon not found
- `icons/social/social_call_mic_off.png` - Mic off control button icon (PNG, 1.3KB) (Figma: https://www.figma.com/api/mcp/asset/822ee0db-3d1b-4238-902d-4bbb35eee8f9) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_audio_call_page.dart`
  - Location: Bottom control bar, third button
  - Fallback: Material Icons mic_off if icon not found
- `icons/social/social_call_end.png` - End call button icon (PNG, 978 bytes - small, using Material Icons as fallback) (Figma: https://www.figma.com/api/mcp/asset/ede785f6-d818-414f-9aac-c5165d9d7b41) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_audio_call_page.dart`
  - Location: Bottom control bar, fourth button (red background)
  - Fallback: Material Icons call_end if icon not found

### Social Contact Info Page Assets (Node 57078:101176):
- `icons/social/contact_back_arrow.svg` - Back arrow icon in header (SVG, 443 bytes) (Figma: https://www.figma.com/api/mcp/asset/804ac086-0f57-426e-aeb4-e7b31f9ee432?format=svg) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_contact_info_page.dart`
  - Location: Header back button
  - Fallback: Material Icons arrow_back_ios_new_rounded if icon not found
- `icons/social/contact_audio.png` - Audio call button icon (PNG, 554 bytes - small, using Material Icons as fallback) (Figma: https://www.figma.com/api/mcp/asset/10954783-b306-4496-aafb-a3f06e2217e9) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_contact_info_page.dart`
  - Location: Action buttons section (Audio button)
  - Fallback: Material Icons phone_outlined (currently using Material Icons due to small file size)
- `icons/social/contact_video.png` - Video call button icon (PNG, 367 bytes - small, using Material Icons as fallback) (Figma: https://www.figma.com/api/mcp/asset/801355b3-061d-4354-b078-a0dc161fb129) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_contact_info_page.dart`
  - Location: Action buttons section (Video button)
  - Fallback: Material Icons videocam_outlined (currently using Material Icons due to small file size)
- `icons/social/contact_search.png` - Search button icon (PNG, 711 bytes - small, using Material Icons as fallback) (Figma: https://www.figma.com/api/mcp/asset/966c3412-22e9-4e1d-a4b0-8ddd40412191) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_contact_info_page.dart`
  - Location: Action buttons section (Search button)
  - Fallback: Material Icons search (currently using Material Icons due to small file size)
- `icons/social/contact_mail_unread.svg` - Mail unread icon for Unread toggle (SVG, 1735 bytes) (Figma: https://www.figma.com/api/mcp/asset/533457aa-bb36-4dbb-996d-ed5f9e36dd66?format=svg) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_contact_info_page.dart`
  - Location: Chat settings section (Unread toggle)
- `icons/social/contact_archive.svg` - Archive icon for Archive toggle (SVG, 750 bytes) (Figma: https://www.figma.com/api/mcp/asset/45c3243f-7d64-40c4-8c00-67f31e3bbb39?format=svg) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_contact_info_page.dart`
  - Location: Chat settings section (Archive toggle)
- `icons/social/contact_lock.svg` - Lock icon for Lock chat toggle (SVG, 1089 bytes) (Figma: https://www.figma.com/api/mcp/asset/4d4011fa-707c-4e66-9bf5-4900faabf3ef?format=svg) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_contact_info_page.dart`
  - Location: Chat settings section (Lock chat toggle)
- `icons/social/contact_clock.svg` - Clock icon for Disappearing messages (SVG, 666 bytes) (Figma: https://www.figma.com/api/mcp/asset/a27d789c-0942-4c23-bede-d0898d048163?format=svg) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_contact_info_page.dart`
  - Location: More settings section (Disappearing messages)
- `icons/social/contact_bell_notification.svg` - Bell notification icon for Mute notification (SVG, 1165 bytes) (Figma: https://www.figma.com/api/mcp/asset/9642d8b6-75d2-425a-bf9e-3fe23c1e786f?format=svg) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_contact_info_page.dart`
  - Location: More settings section (Mute notification)
- `icons/social/contact_arrow.svg` - Arrow icon for navigation items (SVG, 567 bytes) (Figma: https://www.figma.com/api/mcp/asset/326e442b-b5de-40f0-9782-d1c7645c20c4?format=svg) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_contact_info_page.dart`
  - Location: More settings section (right arrow for navigation items)
- `icons/social/contact_create_group.svg` - Create group icon (SVG, 1013 bytes) (Figma: https://www.figma.com/api/mcp/asset/e468adfb-b589-4c3b-a81c-a4621703081f?format=svg) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_contact_info_page.dart`
  - Location: Groups section (Create group button)
- `icons/social/contact_warning.svg` - Warning icon for block/report bottom sheets (SVG, 1549 bytes) (Figma: https://www.figma.com/api/mcp/asset/372c9735-7df0-47e2-b67c-cb9bde1fb36b) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_contact_info_page.dart`
  - Location: Block and Report bottom sheets (warning icon at bottom right)
- `images/social/chat_backup_icon.png` - Chat backup icon/image (PNG, 24291 bytes) (Figma: https://www.figma.com/api/mcp/asset/7f6cd8b3-445f-4c34-8f8b-7fce66883bf8) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_chat_backup_page.dart`
  - Location: Chat backup info card (backup icon display)
- `icons/social/chat_backup_cloud.svg` - Cloud backup icon (SVG, 397 bytes) (Figma: https://www.figma.com/api/mcp/asset/1ca869a0-2513-4064-97bc-fc6059dcf286) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_chat_backup_page.dart`
  - Location: Chat backup info card (cloud icon background)
- `icons/social/chat_backup_arrow.svg` - Arrow icon for settings navigation (SVG, 567 bytes) (Figma: https://www.figma.com/api/mcp/asset/9b8ee076-9a16-43ef-b2b7-56853e7230f1) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_chat_backup_page.dart`
  - Location: Chat Backup settings item (right arrow indicator)
- `icons/social/chat_backup_check.svg` - Checkmark icon for selected backup frequency (SVG, 998 bytes) (Figma: https://www.figma.com/api/mcp/asset/b4f1c135-3601-4586-bfca-cec3ce1f8d4f) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_chat_backup_page.dart`
  - Location: Auto Backup bottom sheet (checkmark for selected frequency option)
- `icons/social/chat_backup_close.svg` - Close button icon for bottom sheet (SVG, 777 bytes) (Figma: https://www.figma.com/api/mcp/asset/f5250239-77d7-4736-a91e-867878883e10) ✅ DOWNLOADED (2025-01-22)
  - Used in: `lib/core/presentation/pages/social/social_chat_backup_page.dart`
  - Location: Auto Backup bottom sheet (close button in header)

### Group Permissions Bottom Sheet Assets (Node 57075:100535):
- `icons/social/group_permissions_edit.svg` - Edit icon for group permissions (SVG, 859 bytes) (Figma: https://www.figma.com/api/mcp/asset/2bc2e5e3-776d-4f72-aa6a-dc792f276a8c?format=svg) ✅ DOWNLOADED (2025-01-22)
- `icons/social/group_permissions_message.svg` - Message icon for group permissions (SVG, 685 bytes) (Figma: https://www.figma.com/api/mcp/asset/25523e07-a440-4abb-81fe-ea145620e9bc?format=svg) ✅ DOWNLOADED (2025-01-22)
- `icons/social/group_permissions_user_add.svg` - User add icon for group permissions (SVG, 798 bytes) (Figma: https://www.figma.com/api/mcp/asset/6496eafd-c0f7-405b-bb92-bd8bae3e54f0?format=svg) ✅ DOWNLOADED (2025-01-22)
- `icons/social/group_permissions_link.svg` - Link icon for group permissions (SVG, 3357 bytes) (Figma: https://www.figma.com/api/mcp/asset/4b4102dc-ad0-420f-8341-98874792b716?format=svg) ✅ DOWNLOADED (2025-01-22)
- `icons/social/group_permissions_user_cog.svg` - User cog icon for group permissions (SVG, 2992 bytes) (Figma: https://www.figma.com/api/mcp/asset/6f268fa4-33d8-477d-997e-3e0a1ff39681?format=svg) ✅ DOWNLOADED (2025-01-22)

## IMPORTANT NOTES:
1. **Food section images** are already downloaded and available ✅
2. **All other section images** need to be extracted from Figma design and added manually
3. **To download missing images**: Use Figma export feature or get images from the design team
4. **Placeholder approach**: Current implementation uses image paths - app will show broken image icons until real images are added
5. **Material Icons**: UI icons (search, favorite, settings, etc.) are using Flutter's built-in Material Icons - no download needed

## How to Add Missing Images:
1. Export images from Figma design (File > Export or use Figma API)
2. Save images to `assets/images/` directory with the exact filenames listed above
3. Run `flutter pub get` if you made changes to pubspec.yaml
4. Hot reload/restart the app to see the images

### Social Chat Profile Edit Page Assets (Node 57169-95073):
- `profile_edit_avatar.png` - Profile avatar image for edit page (PNG, 56731 bytes)
- Profile image downloaded from Figma design
- Location: `assets/images/profile/profile_edit_avatar.webp`
- Usage: SocialChatProfileEditPage - profile picture section
- Original Figma URL: https://www.figma.com/api/mcp/asset/767432ad-8284-44f1-abff-42b194ff644d

### Social Chat Wallpaper Page Assets (Node 57152:93917, 57152:93994):
- `chat_wallpaper_pattern.png` - Chat wallpaper repeating pattern image (PNG, 277467 bytes) ✅ DOWNLOADED
- Location: `assets/images/social/chat_wallpaper_pattern.webp`
- Usage: SocialChatWallpaperPage - wallpaper background pattern in chat preview
- Original Figma URL (Node 57152:93994): https://www.figma.com/api/mcp/asset/45536f6d-ae5d-4656-8494-fc12eff4b93b
- Applied with 40% opacity and ImageRepeat.repeat for seamless tiling
- `social_chat_wallpaper_phone_preview.png` - Phone chat preview image used in chat wallpaper card (PNG, from Node 57152:93994)
- Location: `assets/images/social/social_chat_wallpaper_phone_preview.png`
- Usage: SocialChatWallpaperPage - phone preview image at top of card (fallback to pattern if missing)
- Original Figma URL (Node 57152:93994): https://www.figma.com/api/mcp/asset/ae11c8bb-c418-473d-aacc-35c2e716c803
- `chat_wallpaper_brightness_low.svg` - Brightness slider low icon (left icon, low brightness) (SVG)
  - Location: `assets/icons/social/chat_wallpaper_brightness_low.svg`
  - Usage: SocialChatWallpaperPage - brightness slider left icon (low brightness)
  - Original Figma URL (Node 57152:93999): https://www.figma.com/api/mcp/asset/3684a5f5-96ba-465f-ade1-407dad6517ef?format=svg
- `chat_wallpaper_brightness_high.svg` - Brightness slider high icon (right icon, high brightness) (SVG)
  - Location: `assets/icons/social/chat_wallpaper_brightness_high.svg`
  - Usage: SocialChatWallpaperPage - brightness slider right icon (high brightness)
  - Original Figma URL (Node 57152:93998): https://www.figma.com/api/mcp/asset/7941a522-b887-4b10-97b3-a9ca49b10d48?format=svg

### Social Choose Wallpaper Gallery Assets (Node 57152:94244):
- `chat_wallpaper_ocean.png` - Ocean beach wallpaper option (top-left item)
  - Location: `assets/images/social/chat_wallpaper_ocean.png`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/dc9d577a-bc0e-4732-9b0a-40a5ee47f391
- `chat_wallpaper_road.png` - Night highway wallpaper option (top-middle item)
  - Location: `assets/images/social/chat_wallpaper_road.webp`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/0c396293-e752-480e-bd37-28fa6d494358
- `chat_wallpaper_mountains.png` - Blue mountains wallpaper option (top-right item)
  - Location: `assets/images/social/chat_wallpaper_mountains.webp`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/eb1d9d33-ea83-49e6-a90b-b998517f828c
- `chat_wallpaper_flowers.png` - Light floral wallpaper option (middle-left item)
  - Location: `assets/images/social/chat_wallpaper_flowers.webp`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/7c7cda9c-1a15-46cb-b7f7-46ad8dd48615
- `chat_wallpaper_space.png` - Purple galaxy wallpaper option (middle-center item)
  - Location: `assets/images/social/chat_wallpaper_space.webp`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/57abd5a8-c8f2-48a3-8c1a-0837696e2f37
- `chat_wallpaper_waves.png` - Purple abstract waves wallpaper option (middle-right / bottom-left items)
  - Location: `assets/images/social/chat_wallpaper_waves.webp`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/eda4958a-c195-4775-8f20-fa91c358e26b
- `chat_wallpaper_pattern_grid.png` - Dark icon pattern wallpaper option (bottom-center item)
  - Location: `assets/images/social/chat_wallpaper_pattern_grid.png`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/7d518fb2-7194-407d-a9c7-e71a4b345af6

### Social Deactivate Account Page Assets (Node 57165-93939):
- `deactivate_shield.png` - Shield icon for deactivate account page (PNG, 15857 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/deactivate_shield.webp`
  - Usage: SocialDeactivateAccountPage - warning icon displayed above description text
  - Original Figma URL: https://www.figma.com/api/mcp/asset/de8b0b33-6c74-4dc9-838e-0ad4f3e119fe
- `flag_us.png` - United States flag icon for country selector (PNG, 24631 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/flag_us.png`
  - Usage: SocialDeactivateAccountPage - country selector in phone input section
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c4b984a2-956d-41d7-a74d-896c020111ec

### Country Selection Bottom Sheet Flag Assets (Node 57165-98157):
- `flag_us.svg` - United States flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_us.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/8b7dddbd-b336-48ed-b8ed-84e568fac6e8?format=svg
- `flag_india.svg` - India flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_india.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2b91d22c-0aa5-423a-a54a-5ce2110e58a0?format=svg
- `flag_south_africa.svg` - South Africa flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_south_africa.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/0b506802-94e3-4244-b1a3-b2718bf64a24?format=svg
- `flag_uk.svg` - United Kingdom flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_uk.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3aaeb961-c8bb-4bea-8529-2adbb0f248ec?format=svg
- `flag_afghanistan.svg` - Afghanistan flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_afghanistan.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f67678d1-956a-495d-9f49-7848ef1d789a?format=svg
- `flag_bangladesh.svg` - Bangladesh flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_bangladesh.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/a9bf351e-03bd-4e26-aca3-14b2621bdf7b?format=svg
- `flag_japan.svg` - Japan flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_japan.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/034ea912-d97f-41d3-b7c3-1eeb48c35d60?format=svg
- `flag_hong_kong.svg` - Hong Kong flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_hong_kong.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/9ddc8787-19b3-4326-8ec4-eedda3ff5880?format=svg
- `flag_china.svg` - China flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_china.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/8a5faccf-0497-4897-8b3f-3114b5cf1570?format=svg
- `flag_sri_lanka.svg` - Sri Lanka flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_sri_lanka.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/13c17a89-ad4a-4ef2-a01f-ecd3f41f13ee?format=svg
- `flag_brazil.svg` - Brazil flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_brazil.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/4fa67413-97c5-41e8-a0a9-c9918d8a6364?format=svg
- `flag_malaysia.svg` - Malaysia flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_malaysia.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/17e716a4-c152-4c29-b3c5-0d87b0f19b88?format=svg
- `flag_nepal.svg` - Nepal flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_nepal.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/cf543662-ccc3-4431-8782-de05c84afc2d?format=svg
- `flag_netherlands.svg` - Netherlands flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_netherlands.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2b04b26a-6cd0-4f4e-a6b4-c4e87749495f?format=svg
- `flag_bhutan.svg` - Bhutan flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_bhutan.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/180b61c1-891c-4a7a-9a86-f4912f3d2e8c?format=svg
- `flag_israel.svg` - Israel flag (SVG) ✅ DOWNLOADED & FIXED
  - Location: `assets/icons/flag_israel.svg`
  - Original Figma URL: https://www.figma.com/api/mcp/asset/fe450e13-5125-458c-a524-ab061b415f1c?format=svg
- **Note**: All flag SVG files have been fixed to remove CSS variables and use proper SVG format with actual color values. Flags are now using SVG format for better scalability.

### Social Music Hour Page - Music Room Images (Node 56588-68572):
- `music_room_riya.png` - Riya Music room image (PNG, 280273 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/music_room_riya.webp`
  - Usage: SocialMusicRoomPage - room card image for "Riya Music"
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c5f07063-c843-4bce-9d81-e99c1340f2e4
- `music_room_rishabh.png` - Rishabh Sharma Music room image (PNG, 4281268 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/music_room_rishabh.webp`
  - Usage: SocialMusicRoomPage - room card image for "Rishabh Sharma Music"
  - Original Figma URL: https://www.figma.com/api/mcp/asset/9a9817d7-4b1d-412b-9185-4ffac19f2887
- `music_room_shreya.png` - Shreya Music room image (PNG, 526315 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/music_room_shreya.webp`
  - Usage: SocialMusicRoomPage - room card image for "Shreya Music"
  - Original Figma URL: https://www.figma.com/api/mcp/asset/9df2249e-adff-4b90-b1ef-826ad838bc49
- `music_room_diksha.png` - Diksha Music room image (PNG, 497698 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/music_room_diksha.webp`
  - Usage: SocialMusicRoomPage - room card image for "Diksha Music"
  - Original Figma URL: https://www.figma.com/api/mcp/asset/045f9f50-bac6-425a-98fe-d178d257776a
- `viewer_avatar_1.png` - Viewer avatar 1 (PNG, 3308 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/viewer_avatar_1.webp`
  - Usage: SocialMusicRoomPage - viewer avatars in room cards
  - Original Figma URL: https://www.figma.com/api/mcp/asset/83cbc0b1-a811-4a2c-ae63-2540871ffc54
- `viewer_avatar_2.png` - Viewer avatar 2 (PNG, 3277 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/viewer_avatar_2.webp`
  - Usage: SocialMusicRoomPage - viewer avatars in room cards
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3f2b66a3-02eb-4aaf-8c0b-d12dd6000954
- `viewer_avatar_3.png` - Viewer avatar 3 (PNG, 3372 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/viewer_avatar_3.webp`
  - Usage: SocialMusicRoomPage - viewer avatars in room cards
  - Original Figma URL: https://www.figma.com/api/mcp/asset/24303176-18e6-42ec-83e4-c75dabaa4ef3

### Social Music Room Page - Bollywood Live Rooms (Node 56588-67360):
- `bollywood_room_1.png` - Bollywood Tadka room image (PNG, 359648 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/bollywood_room_1.png`
  - Usage: SocialMusicRoomPage - room card image for "Bollywood Tadka"
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2a3b699a-53c1-4957-a41e-2baafdb268cf
- `bollywood_room_2.png` - Bollywood Mirchi room image (PNG, 1762952 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/bollywood_room_2.png`
  - Usage: SocialMusicRoomPage - room card image for "Bollywood Mirchi"
  - Original Figma URL: https://www.figma.com/api/mcp/asset/5bd7c3e6-4e04-4ac5-a9e2-af0518550760
- `bollywood_room_3.png` - Bollywood News room image (PNG, 2882529 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/bollywood_room_3.png`
  - Usage: SocialMusicRoomPage - room card image for "Bollywood News"
  - Original Figma URL: https://www.figma.com/api/mcp/asset/e1d584c1-8e1e-4abd-b685-8f055964cf09
- `bollywood_room_4.png` - Bollywood Movies room image (PNG, 98785 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/bollywood_room_4.png`
  - Usage: SocialMusicRoomPage - room card image for "Bollywood Movies"
  - Original Figma URL: https://www.figma.com/api/mcp/asset/23144da0-0160-47fa-932f-479df345747a
- `user_avatar_1.png` - User avatar for viewers count (PNG, 3308 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/user_avatar_1.png`
  - Usage: SocialMusicRoomPage - viewer avatar in room cards
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2095b97b-fba6-4459-8486-cfd558fdb036
- `user_avatar_2.png` - User avatar for viewers count (PNG, 3277 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/user_avatar_2.png`
  - Usage: SocialMusicRoomPage - viewer avatar in room cards
  - Original Figma URL: https://www.figma.com/api/mcp/asset/451d3978-d115-49d4-ab88-2ddae1885cfc
- `user_avatar_3.png` - User avatar for viewers count (PNG, 3372 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/user_avatar_3.png`
  - Usage: SocialMusicRoomPage - viewer avatar in room cards
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3cc5887e-9efa-4f9a-8679-dcea61f475d9

### Social Tag Business Bottom Sheet Assets (Node 56889:73914):
- `tag_business_pizza.png` - Pizza thumbnail for Dominos (PNG)
  - Location: `assets/images/social/tag_business_pizza.png`
  - Usage: TagBusinessBottomSheet - Dominos row thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/43dfafc3-904c-4642-a75d-92fcd68f63bb
- `tag_business_veggie_burger.png` - Veggie burger thumbnail for Pizza Hut (PNG)
  - Location: `assets/images/social/tag_business_veggie_burger.png`
  - Usage: TagBusinessBottomSheet - Pizza Hut row thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/346e685f-b145-479b-ac63-748ca805c1ec
- `tag_business_sushi.png` - Sushi thumbnail for Papa John’s (PNG)
  - Location: `assets/images/social/tag_business_sushi.png`
  - Usage: TagBusinessBottomSheet - Papa John’s row thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2d078b46-825a-490d-9c09-1772dac8c5db
- `tag_business_momos.png` - Momos thumbnail for Marco’s Pizza (PNG)
  - Location: `assets/images/social/tag_business_momos.png`
  - Usage: TagBusinessBottomSheet - Marco’s Pizza row thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f440727b-0fdf-4d06-9cdd-493b21a31635
- `tag_business_ramen.png` - Ramen bowl thumbnail for McDonald’s (PNG)
  - Location: `assets/images/social/tag_business_ramen.png`
  - Usage: TagBusinessBottomSheet - McDonald’s row thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/066563c6-98ce-4222-b637-449c4969ad56
- `tag_business_pasta.png` - Pasta thumbnail for Burger King (PNG)
  - Location: `assets/images/social/tag_business_pasta.png`
  - Usage: TagBusinessBottomSheet - Burger King row thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/adffd276-89a8-43d1-a2d6-d6402c35fe89
- `tag_business_dosa.png` - Dosa thumbnail for Wendy’s (PNG)
  - Location: `assets/images/social/tag_business_dosa.png`
  - Usage: TagBusinessBottomSheet - Wendy’s row thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/e6592378-e934-4429-b183-547fa2bb9e71
- `tag_business_ice_cream.png` - Ice cream thumbnail for Whataburger (PNG)
  - Location: `assets/images/social/tag_business_ice_cream.png`
  - Usage: TagBusinessBottomSheet - Whataburger row thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/5c8c0ea1-8049-4541-a123-3aecbd19ecbb
- `tag_business_cake.png` - Cake thumbnail for Smashburger (PNG)
  - Location: `assets/images/social/tag_business_cake.png`
  - Usage: TagBusinessBottomSheet - Smashburger row thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d934eb76-baad-42cc-8151-ef37e9782ec7
- `tag_business_pudding.png` - Pudding thumbnail for Shake Shack (PNG)
  - Location: `assets/images/social/tag_business_pudding.png`
  - Usage: TagBusinessBottomSheet - Shake Shack row thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/6bf67e64-fe6e-4f1d-a610-ce0df4f3eea8
- `tag_business_milk_shake.png` - Milkshake thumbnail for Johnny Rockets (PNG)
  - Location: `assets/images/social/tag_business_milk_shake.png`
  - Usage: TagBusinessBottomSheet - Johnny Rockets row thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/70472eb5-1aa9-49a0-ba80-72b964228316
- `tag_business_search.svg` - Search icon for Tag Business search field (SVG)
  - Location: `assets/icons/social/tag_business_search.svg`
  - Usage: TagBusinessBottomSheet - search field prefix icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f8799bc1-2d8d-41bd-85ca-0078515d6203?format=svg
- `tag_business_close.svg` - Close icon for Tag Business header (SVG)
  - Location: `assets/icons/social/tag_business_close.svg`
  - Usage: TagBusinessBottomSheet - top-right close button
  - Original Figma URL: https://www.figma.com/api/mcp/asset/00cadd96-12b2-4f1c-9719-05931ed8e22f?format=svg
- `tag_business_check.svg` - Selection frame/check icon (SVG)
  - Location: `assets/icons/social/tag_business_check.svg`
  - Usage: TagBusinessBottomSheet - selected business indicator icon (right side)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2125fc0d-7360-486f-b5b3-799ddd584e41?format=svg

### Add Song Bottom Sheet Assets:
- `add_song_album_1.png` - Album art for "Fall in love with you" (PNG, 1009231 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/add_song_album_1.png`
  - Usage: AddSongBottomSheet - first song album art
  - Original Figma URL: https://www.figma.com/api/mcp/asset/05059015-3b1d-45cb-9c7b-085dfbfeaab4
- `add_song_album_1_overlay.png` - Album art overlay for "Fall in love with you" (PNG, 932218 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/add_song_album_1_overlay.png`
  - Usage: AddSongBottomSheet - first song album art overlay
  - Original Figma URL: https://www.figma.com/api/mcp/asset/266f835c-bd67-43f2-b129-fc1cd6a36436
- `add_song_album_2.png` - Album art for "Love You by Riyaaz" (PNG, 73105 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/add_song_album_2.png`
  - Usage: AddSongBottomSheet - second song album art
  - Original Figma URL: https://www.figma.com/api/mcp/asset/1c384136-ed38-4605-8c34-08c067264d87
- `add_song_album_2_overlay.png` - Album art overlay for "Love You by Riyaaz" (PNG, 139261 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/add_song_album_2_overlay.png`
  - Usage: AddSongBottomSheet - second song album art overlay
  - Original Figma URL: https://www.figma.com/api/mcp/asset/887ccbca-798f-4dde-9fd6-cb6b9a8cb9a1
- `add_song_album_3.png` - Album art for "Cant Help" (PNG, 76289 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/add_song_album_3.png`
  - Usage: AddSongBottomSheet - third song album art
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f2932f50-d920-49ff-a13d-33f373287ae0
- `add_song_album_3_overlay.png` - Album art overlay for "Cant Help" (PNG, 443892 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/add_song_album_3_overlay.png`
  - Usage: AddSongBottomSheet - third song album art overlay
  - Original Figma URL: https://www.figma.com/api/mcp/asset/8e4cbaae-6027-47ae-b374-05856df7b836
- `add_song_close.svg` - Close icon for Add Song bottom sheet (SVG, 461 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/add_song_close.svg`
  - Usage: AddSongBottomSheet - close button icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/fdb1a856-99e8-4b4c-8799-dcfe92b11e10
- `add_song_search.svg` - Search icon for Add Song bottom sheet (SVG, 723 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/add_song_search.svg`
  - Usage: AddSongBottomSheet - search field icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/5138d8a5-be21-4d35-9a56-4e71845a3022
- `add_song_add.svg` - Add icon for Add Song bottom sheet (SVG, 457 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/add_song_add.svg`
  - Usage: AddSongBottomSheet - add button icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d1ea3639-1c41-4b9e-9977-2fbf4f43721f

### Live Options Bottom Sheet Assets:
- `live_video_icon.svg` - Video icon for Live with Video option (SVG, 1102 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/live_video_icon.svg`
  - Usage: LiveOptionsBottomSheet - video icon for "Live with Video" option
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c0368ca2-b6b8-43bd-bcd2-fa33226acf5d
- `live_audio_icon.svg` - Audio icon for Live with Audio option (SVG, 2656 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/live_audio_icon.svg`
  - Usage: LiveOptionsBottomSheet - audio icon for "Live with only Audio" option
  - Original Figma URL: https://www.figma.com/api/mcp/asset/cc0dc6d6-6ba4-4168-a0b6-bddcb6db1474

### Social Audio Record Page Assets:
- `social_create_send.svg` - Send icon for audio record page (SVG, 1114 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/social_create_send.svg`
  - Usage: SocialAudioRecordPage - send button icon in title input field
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d9f930d9-a734-4b58-b4f4-36c310f43781

### Social Create Post Page Assets (Node 56959:80675):
- `hashtag_icon.svg` - Hashtag icon for hashtag input field (SVG, 731 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/hashtag_icon.svg`
  - Usage: SocialCreatePostPage - hashtag input field icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ea9d9842-0dc2-44ae-b7e0-5624d376a038
- `add_image_plus_icon.svg` - Plus icon for add more images button (SVG, 1312 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/add_image_plus_icon.svg`
  - Usage: SocialCreatePostPage - add more images button icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/bd602b41-78ef-4763-b86a-41d22e04d2f5

### Add Image Bottom Sheet Assets (Node 56959:81588):
- `add_image_122.png` - Image thumbnail 1 (PNG, 1.4MB) ✅ DOWNLOADED
  - Location: `assets/images/social/add_image_122.png`
  - Usage: AddImageBottomSheet - image grid thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/eed75393-b920-48dd-b304-56d45874c3ea
- `add_image_123.png` - Image thumbnail 2 (PNG, 1.0MB) ✅ DOWNLOADED
  - Location: `assets/images/social/add_image_123.png`
  - Usage: AddImageBottomSheet - image grid thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/fef13be4-7a2b-4bcf-9b60-9392962be98e
- `add_image_124.png` - Image thumbnail 3 (PNG, 1.4MB) ✅ DOWNLOADED
  - Location: `assets/images/social/add_image_124.png`
  - Usage: AddImageBottomSheet - image grid thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/edbe3366-6f76-4c2d-bd81-1adbb4d57ed2
- `add_image_125.png` - Image thumbnail 4 (PNG, 1.1MB) ✅ DOWNLOADED
  - Location: `assets/images/social/add_image_125.png`
  - Usage: AddImageBottomSheet - image grid thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f55657b8-9584-4ab9-bb89-350dc0057841
- `add_image_126.png` - Image thumbnail 5 (PNG, 838KB) ✅ DOWNLOADED
  - Location: `assets/images/social/add_image_126.png`
  - Usage: AddImageBottomSheet - image grid thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/a446d471-7d0a-443f-abf2-85a86763a87a
- `add_image_127.png` - Image thumbnail 6 (PNG, 1.5MB) ✅ DOWNLOADED
  - Location: `assets/images/social/add_image_127.png`
  - Usage: AddImageBottomSheet - image grid thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c2481222-a7f2-4720-ad10-f313de528249
- `add_image_128.png` - Image thumbnail 7 (PNG, 917KB) ✅ DOWNLOADED
  - Location: `assets/images/social/add_image_128.png`
  - Usage: AddImageBottomSheet - image grid thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/4e7c29e6-fb28-421d-9fc8-22a237fbb154
- `add_image_129.png` - Image thumbnail 8 (PNG, 1.1MB) ✅ DOWNLOADED
  - Location: `assets/images/social/add_image_129.png`
  - Usage: AddImageBottomSheet - image grid thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/29f17177-dae9-447a-ab30-68a0f1f412a1
- `add_image_130.png` - Image thumbnail 9 (PNG, 1.3MB) ✅ DOWNLOADED
  - Location: `assets/images/social/add_image_130.png`
  - Usage: AddImageBottomSheet - image grid thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d35355ad-a5e5-4f6d-8b38-21cd48b0ce9f
- `add_image_131.png` - Image thumbnail 10 (PNG, 1.3MB) ✅ DOWNLOADED
  - Location: `assets/images/social/add_image_131.png`
  - Usage: AddImageBottomSheet - image grid thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ccf8a070-ba82-488f-8e67-28cd94803ef3
- `add_image_132.png` - Image thumbnail 11 (PNG, 1.0MB) ✅ DOWNLOADED
  - Location: `assets/images/social/add_image_132.png`
  - Usage: AddImageBottomSheet - image grid thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/89d0e99a-a6f2-4156-87aa-a7614e517709
- `add_image_133.png` - Image thumbnail 12 (PNG, 955KB) ✅ DOWNLOADED
  - Location: `assets/images/social/add_image_133.png`
  - Usage: AddImageBottomSheet - image grid thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/1ddc7c5b-d4a0-4280-af6c-e353a792003e
- `add_image_close.svg` - Close icon for Add Image bottom sheet (SVG, 461 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/add_image_close.svg`
  - Usage: AddImageBottomSheet - close button icon in header
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c6383b67-235e-4b29-a84f-04f553c257d0?format=svg
- `add_image_checkmark.svg` - Checkmark icon for selected images (SVG, 1240 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/add_image_checkmark.svg`
  - Usage: AddImageBottomSheet - checkmark overlay for selected image thumbnails
  - Original Figma URL: https://www.figma.com/api/mcp/asset/0661dfd9-8126-46b2-b227-9c9de5c98b63?format=svg

### Effects Bottom Sheet Assets (Node 56959:81548):
- `effect_collaboration.png` - Collaboration effect thumbnail (PNG, 891KB) ✅ DOWNLOADED
  - Location: `assets/images/social/effect_collaboration.png`
  - Usage: EffectsBottomSheet - collaboration effect thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/4bba51d4-dd31-4bb2-87a2-dfd2370da85e
- `effect_vote.png` - Vote effect thumbnail (PNG, 60KB) ✅ DOWNLOADED
  - Location: `assets/images/social/effect_vote.webp`
  - Usage: EffectsBottomSheet - vote effect thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b83c4ad4-a974-4cd6-9334-b1ed97927797
- `effect_ar.png` - AR effect thumbnail (PNG, 192KB) ✅ DOWNLOADED
  - Location: `assets/images/social/effect_ar.png`
  - Usage: EffectsBottomSheet - AR effect thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b400b414-4eef-4182-a769-17e9e01b3cda
- `effect_puppy.png` - Puppy effect thumbnail (PNG, 1.3MB) ✅ DOWNLOADED
  - Location: `assets/images/social/effect_puppy.webp`
  - Usage: EffectsBottomSheet - puppy effect thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/7c00a0ba-ae64-4c3b-9226-0b8b45208b9c
- `effect_beauty.png` - Beauty effect thumbnail (PNG, 751KB) ✅ DOWNLOADED
  - Location: `assets/images/social/effect_beauty.png`
  - Usage: EffectsBottomSheet - beauty effect thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/9eab5f53-a33e-4c7a-80d5-9dcf0e1d6f46
- `effect_rainy.png` - Rainy effect thumbnail (PNG, 209KB) ✅ DOWNLOADED
  - Location: `assets/images/social/effect_rainy.png`
  - Usage: EffectsBottomSheet - rainy effect thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/82920d7f-4f72-4dc1-8655-11a5f30a19aa
- `effect_challenge.png` - Challenge effect thumbnail (PNG, 108KB) ✅ DOWNLOADED
  - Location: `assets/images/social/effect_challenge.webp`
  - Usage: EffectsBottomSheet - challenge effect thumbnail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b3a1d409-717a-4c0a-8430-1d7c045dde4d
- `effect_emotions.png` - Emotions effect thumbnail (PNG, 59KB) ✅ DOWNLOADED
  - Location: `assets/images/social/effect_emotions.webp`
  - Usage: EffectsBottomSheet - emotions effect thumbnail
- `emotions_faces.png` - Emotions faces image with three emoji faces (PNG, 2.7MB) ✅ DOWNLOADED
  - Location: `assets/images/social/emotions_faces.png`
  - Usage: SocialEmotionsPage - analyzing mood section with circular emoji faces
  - Figma URL: https://www.figma.com/api/mcp/asset/0b039179-2dfb-4659-8e2a-55ce1567b260
- `text_icon.svg` - Text input method icon (SVG, 1.8KB) ✅ DOWNLOADED
  - Location: `assets/icons/social/text_icon.svg`
  - Usage: SocialEmotionsPage - Text input method button icon
  - Figma URL: https://www.figma.com/api/mcp/asset/ab0109e2-65da-4502-9e94-8affd975a46f
- `face_icon.svg` - Face input method icon (SVG, 1.5KB) ✅ DOWNLOADED
  - Location: `assets/icons/social/face_icon.svg`
  - Usage: SocialEmotionsPage - Face input method button icon
  - Figma URL: https://www.figma.com/api/mcp/asset/208d86c7-3cef-4dcc-ae1a-4954204ec81e
- `voice_icon.svg` - Voice input method icon (SVG, 1.7KB) ✅ DOWNLOADED
  - Location: `assets/icons/social/voice_icon.svg`
  - Usage: SocialEmotionsPage - Voice input method button icon
  - Figma URL: https://www.figma.com/api/mcp/asset/dc91acd2-79e6-452c-b621-f501339cd752
  - Original Figma URL: https://www.figma.com/api/mcp/asset/bf4007e4-5bc2-43f4-993f-639244419d26
- `effects_close.svg` - Close button icon for effects bottom sheet (SVG, 461 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/effects_close.svg`
  - Usage: EffectsBottomSheet - close button icon in header
  - Original Figma URL: https://www.figma.com/api/mcp/asset/fc073d39-b5d9-42c4-a9a4-3da1dbe55cf1?format=svg
- `effect_vote_filter.svg` - Vote effect filter overlay icon (SVG, 15.6KB) ✅ DOWNLOADED
  - Location: `assets/icons/social/effect_vote_filter.svg`
  - Usage: SocialCreatePage, SocialCreatePostPage - vote effect filter overlay display
  - Original Figma URL: https://www.figma.com/api/mcp/asset/e3817a15-92d5-4cfb-9bc7-5f63224b523f?format=svg
- `beauty_effect_background.png` - Beauty effect full-screen background image (PNG, ~1.1MB) ✅ DOWNLOADED
  - Location: `assets/images/social/beauty_effect_background.png`
  - Usage: SocialCreatePage - full-screen beauty effect background when beauty effect is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/22bf4975-acc0-4b09-a589-96a7629be04d
- `beauty_effect_overlay.png` - Beauty effect full-screen overlay image with filter effects (PNG, ~130KB) ✅ DOWNLOADED
  - Location: `assets/images/social/beauty_effect_overlay.webp`
  - Usage: SocialCreatePage - full-screen beauty effect overlay when beauty effect is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/7fecdd46-9ad9-4a60-b2d1-3dbd4323f3b3
- `location_map.png` - Location selection map background (PNG, ~625KB) ✅ DOWNLOADED
  - Location: `assets/images/social/location_map.png`
  - Usage: SocialLocationSelectPage - full-screen map background for location selection
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ccb13521-0199-40bd-93ca-305390845413
- `location_map_small.png` - Small location map for location card (PNG, ~625KB) ✅ DOWNLOADED
  - Location: `assets/images/social/location_map_small.png`
  - Usage: SocialArEffectPostPage - location card map display after location selection
  - Original Figma URL: https://www.figma.com/api/mcp/asset/83de1158-be84-4001-8bff-7d8d617d54d5
- `location_map_card.png` - Location card map background (PNG, ~625KB) ✅ DOWNLOADED
  - Location: `assets/images/social/location_map_card.webp`
  - Usage: SocialArEffectPostPage - location card full map background
  - Original Figma URL: https://www.figma.com/api/mcp/asset/a15385e5-6bab-4b08-b70d-9fc23365c4f5
- `ar_preview_background.png` - AR preview blurred background (PNG, ~9.7MB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_preview_background.png`
  - Usage: SocialPostPreviewPage - AR preview full-screen blurred background
  - Original Figma URL: https://www.figma.com/api/mcp/asset/62df9fbe-1f48-4bb8-b2df-545e2d7cbe4b
- `ar_preview_car.png` - AR preview car image (PNG, ~748KB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_preview_car.png`
  - Usage: SocialPostPreviewPage - AR preview car image overlay
  - Original Figma URL: https://www.figma.com/api/mcp/asset/fc5bbbd2-0d98-4bb8-8da9-ff61151998dc
- `ar_challenge_background.png` - AR challenge blurred background (PNG, ~9.7MB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_challenge_background.png`
  - Usage: SocialChallengePreviewPage - AR challenge full-screen blurred background
  - Original Figma URL: https://www.figma.com/api/mcp/asset/a59cd711-b944-4fb3-8aea-bf232e49394d
- `ar_challenge_car.png` - AR challenge car image (PNG, ~748KB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_challenge_car.png`
  - Usage: SocialChallengePreviewPage - AR challenge car image overlay
  - Original Figma URL: https://www.figma.com/api/mcp/asset/65ccebcb-db62-413d-a111-29cbc226a9d9
- `ar_holographic_overlay.svg` - AR holographic overlay effect (SVG, ~1.6KB) ✅ DOWNLOADED
  - Location: `assets/icons/social/ar_holographic_overlay.svg`
  - Usage: SocialChallengePreviewPage - AR holographic overlay effect
  - Original Figma URL: https://www.figma.com/api/mcp/asset/7e2d9575-6f4a-421e-9d9e-e6acdabdd139
- `puppy_effect_background.png` - Puppy effect full-screen background image (PNG, ~1.1MB) ✅ DOWNLOADED
  - Location: `assets/images/social/puppy_effect_background.png`
  - Usage: SocialCreatePage - full-screen puppy effect background when puppy effect is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c8266a98-de62-4642-b35d-1c81f1454108
- `puppy_effect_image_1.png` - Puppy effect rotated image 1 (PNG, ~121KB) ✅ DOWNLOADED
  - Location: `assets/images/social/puppy_effect_image_1.png`
  - Usage: SocialCreatePage - rotated puppy image overlay (top-left and middle-left positions) when puppy effect is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/7d42d141-f217-4826-a476-37dff950068b
- `puppy_effect_image_2.png` - Puppy effect rotated image 2 (PNG, ~283KB) ✅ DOWNLOADED
  - Location: `assets/images/social/puppy_effect_image_2.png`
  - Usage: SocialCreatePage - rotated puppy image overlay (center position) when puppy effect is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/87049da9-ad5e-40e1-a1bc-3f7b6311c807
- `ar_effect_preview.png` - AR effect preview circular image (PNG, ~1.1KB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_effect_preview.png`
  - Usage: SocialPostPreviewPage - circular AR effect preview image shown in right side action buttons when AR effect is available
  - Original Figma URL: https://www.figma.com/api/mcp/asset/df43ded0-6fc5-443f-b326-6caff36ddcb5
- `ar_effect_post_background.png` - AR effect post background image (PNG, ~9.7MB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_effect_post_background.webp`
  - Usage: SocialPostPreviewPage - static background image when AR effect is active
  - Original Figma URL: https://www.figma.com/api/mcp/asset/6079fe3b-e4ea-40f0-89d5-26d56885494a
- `ar_effect_overlay.png` - AR effect overlay image (PNG, ~749KB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_effect_overlay.webp`
  - Usage: SocialPostPreviewPage - AR effect overlay positioned on top of background when AR effect is active
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f6f11d96-aa46-4008-9672-bcc43dfc8517
- `ar_effect_vector_overlay.png` - AR effect vector overlay (PNG, ~1.6KB) ✅ DOWNLOADED
  - Location: `assets/images/social/ar_effect_vector_overlay.svg`
  - Usage: SocialPostPreviewPage - AR effect vector overlay positioned on top of AR overlay when AR effect is active
  - Original Figma URL: https://www.figma.com/api/mcp/asset/de8b8955-77d0-4373-84a5-4ff09bada8ce
- `tag_business_close.svg` - Tag business bottom sheet close icon (SVG, ~404 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/tag_business_close.svg`
  - Usage: TagBusinessBottomSheet - close button icon in header
  - Original Figma URL: https://www.figma.com/api/mcp/asset/841c89f4-f3d4-40ca-93c7-0086e227c5a3
- `tag_business_search.svg` - Tag business bottom sheet search icon (SVG, ~949 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/tag_business_search.svg`
  - Usage: TagBusinessBottomSheet - search field prefix icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/5b20210b-b7dd-4109-b956-0b9918f7425a
- `tag_business_check.svg` - Tag business bottom sheet check icon (SVG, ~378 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/tag_business_check.svg`
  - Usage: TagBusinessBottomSheet - checkmark icon for selected business items
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b38fdb93-0c01-48e2-9061-3ffcde8720b1
- `tag_business_pizza.png` - Tag business pizza image (PNG, ~111KB) ✅ DOWNLOADED
  - Location: `assets/images/social/tag_business_pizza.png`
  - Usage: TagBusinessBottomSheet - Dominos business image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f6c5ea20-98a9-4b21-8c97-44a9764d1490
- `tag_business_veggie_burger.png` - Tag business veggie burger image (PNG, ~99KB) ✅ DOWNLOADED
  - Location: `assets/images/social/tag_business_veggie_burger.png`
  - Usage: TagBusinessBottomSheet - Pizza Hut business image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/6db6726e-5f61-47d4-bded-b06c5d2ed3e2
- `tag_business_sushi.png` - Tag business sushi image (PNG, ~157KB) ✅ DOWNLOADED
  - Location: `assets/images/social/tag_business_sushi.png`
  - Usage: TagBusinessBottomSheet - Papa John's business image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/1f4cf989-e75e-4c9d-a93b-ecd12e2a7ee1
- `tag_business_momos.png` - Tag business momos image (PNG, ~139KB) ✅ DOWNLOADED
  - Location: `assets/images/social/tag_business_momos.png`
  - Usage: TagBusinessBottomSheet - Marco's Pizza business image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/fc1ea18f-cb83-4eb9-8b98-75ec8660bc75
- `tag_business_pasta.png` - Tag business pasta image (PNG, ~147KB) ✅ DOWNLOADED
  - Location: `assets/images/social/tag_business_pasta.png`
  - Usage: TagBusinessBottomSheet - Burger King business image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/016f7f1d-cd1a-4294-9db9-ab6e7cdf523a
- `tag_business_ramen.png` - Tag business ramen image (PNG, ~29KB) ✅ DOWNLOADED
  - Location: `assets/images/social/tag_business_ramen.png`
  - Usage: TagBusinessBottomSheet - McDonald's business image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/5bd5afef-4d67-4092-8cf6-d0a4a1d52456
- `tag_business_dosa.png` - Tag business dosa image (PNG, ~218KB) ✅ DOWNLOADED
  - Location: `assets/images/social/tag_business_dosa.png`
  - Usage: TagBusinessBottomSheet - Wendy's business image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/eeccd47d-9488-4eb1-aec8-e82f928e6d59
- `tag_business_pudding.png` - Tag business pudding image (PNG, ~134KB) ✅ DOWNLOADED
  - Location: `assets/images/social/tag_business_pudding.png`
  - Usage: TagBusinessBottomSheet - Shake Shack business image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3b7ad00f-195e-4600-8cd1-31040b67b745
- `tag_business_cake.png` - Tag business cake image (PNG, ~69KB) ✅ DOWNLOADED
  - Location: `assets/images/social/tag_business_cake.png`
  - Usage: TagBusinessBottomSheet - Smashburger business image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/8163690d-4be9-4f7b-8671-bf0c9c31e429
- `tag_business_ice_cream.png` - Tag business ice cream image (PNG, ~645KB) ✅ DOWNLOADED
  - Location: `assets/images/social/tag_business_ice_cream.png`
  - Usage: TagBusinessBottomSheet - Whataburger business image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/38b5566b-7c29-4ff1-8f6f-4a9d74b84984
- `tag_business_milk_shake.png` - Tag business milkshake image (PNG, ~214KB) ✅ DOWNLOADED
  - Location: `assets/images/social/tag_business_milk_shake.png`
  - Usage: TagBusinessBottomSheet - Johnny Rockets business image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ea92e516-1b6f-4d6e-b1bd-82187c35ebc7
- `tag_business_google.png` - Google icon for search button (PNG, ~26KB) ✅ DOWNLOADED
  - Location: `assets/icons/social/tag_business_google.png`
  - Usage: TagBusinessBottomSheet - Google Search button icon in no results view
  - Original Figma URL: https://www.figma.com/api/mcp/asset/11c1dd2b-2500-46f9-8b35-d39139163c5a

## Live with Audio Assets (Downloaded 2024-12-19)

- `live_audio_background.png` - Pink/red gradient background for Live with Audio mode (PNG, 51445 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/live_audio_background.png`
  - Usage: Background image for Live with Audio view
  - Figma URL: https://www.figma.com/api/mcp/asset/6d467ee0-9c04-4c7a-bc11-7c2f6d9bd1b5

- `live_audio_profile.png` - Circular profile picture for Live with Audio mode (PNG, 121766 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/live_audio_profile.png`
  - Usage: Large circular profile picture displayed in center of Live with Audio view
  - Figma URL: https://www.figma.com/api/mcp/asset/651ceeb6-8c38-4559-8775-8b0006aafe3d

- `bring_friends.png` - Bring Friends button icon for Live with Audio mode (PNG, 945 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/bring_friends.png`
- `bring_friends_profile_1.png` - Bring Friends bottom sheet profile image 1 (PNG, ~21KB) ✅ DOWNLOADED
  - Location: `assets/images/social/bring_friends_profile_1.webp`
  - Usage: BringFriendsBottomSheet - Emery Rosser profile image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/032568eb-2989-4bbe-bccf-24667006eeee
- `bring_friends_profile_2.png` - Bring Friends bottom sheet profile image 2 (PNG, ~25KB) ✅ DOWNLOADED
  - Location: `assets/images/social/bring_friends_profile_2.webp`
  - Usage: BringFriendsBottomSheet - Mira Schleifer profile image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b41ffd48-18a1-4674-8b27-88e68b749595
- `bring_friends_profile_3.png` - Bring Friends bottom sheet profile image 3 (PNG, ~24KB) ✅ DOWNLOADED
  - Location: `assets/images/social/bring_friends_profile_3.webp`
  - Usage: BringFriendsBottomSheet - John Smith profile image 1
  - Original Figma URL: https://www.figma.com/api/mcp/asset/99c69850-f50d-4ac8-98b7-eb37ac9b0d32
- `bring_friends_profile_4.png` - Bring Friends bottom sheet profile image 4 (PNG, ~12KB) ✅ DOWNLOADED
  - Location: `assets/images/social/bring_friends_profile_4.webp`
  - Usage: BringFriendsBottomSheet - John Smith profile image 2
  - Original Figma URL: https://www.figma.com/api/mcp/asset/0c1c7a73-19ef-4705-97e5-d9477ffbef33
- `bring_friends_profile_5.png` - Bring Friends bottom sheet profile image 5 (PNG, ~13KB) ✅ DOWNLOADED
  - Location: `assets/images/social/bring_friends_profile_5.webp`
  - Usage: BringFriendsBottomSheet - John Smith profile image 3
  - Original Figma URL: https://www.figma.com/api/mcp/asset/427ef827-6ece-477b-bdcf-5416c068bf81
- `bring_friends_profile_6.png` - Bring Friends bottom sheet profile image 6 (PNG, ~15KB) ✅ DOWNLOADED
  - Location: `assets/images/social/bring_friends_profile_6.webp`
  - Usage: BringFriendsBottomSheet - John Smith profile image 4
  - Original Figma URL: https://www.figma.com/api/mcp/asset/1c355bf8-5658-400c-9ca3-ad167b17a678
- `bring_friends_profile_7.png` - Bring Friends bottom sheet profile image 7 (PNG, ~24KB) ✅ DOWNLOADED
  - Location: `assets/images/social/bring_friends_profile_7.png`
  - Usage: BringFriendsBottomSheet - John Smith profile image 5
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2a31ff27-00c5-4375-816c-b063ae7fe7a2
- `bring_friends_profile_8.png` - Bring Friends bottom sheet profile image 8 (PNG, ~26KB) ✅ DOWNLOADED
  - Location: `assets/images/social/bring_friends_profile_8.png`
  - Usage: BringFriendsBottomSheet - John Smith profile image 6
  - Original Figma URL: https://www.figma.com/api/mcp/asset/73c45f62-6892-43ea-bea5-25296215bc72
- `bring_friends_profile_9.png` - Bring Friends bottom sheet profile image 9 (PNG, ~23KB) ✅ DOWNLOADED
  - Location: `assets/images/social/bring_friends_profile_9.png`
  - Usage: BringFriendsBottomSheet - John Smith profile image 7
  - Original Figma URL: https://www.figma.com/api/mcp/asset/8bd0b353-7dbe-4a06-9f4b-a9efa422b353
- `bring_friends_profile_10.png` - Bring Friends bottom sheet profile image 10 (PNG, ~13KB) ✅ DOWNLOADED
  - Location: `assets/images/social/bring_friends_profile_10.png`
  - Usage: BringFriendsBottomSheet - John Smith profile image 8
  - Original Figma URL: https://www.figma.com/api/mcp/asset/141246c9-b5c4-4831-b9d5-44c4bda3e75b
- `bring_friends_divider.png` - Bring Friends bottom sheet divider line (PNG, ~482 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/bring_friends_divider.png`
  - Usage: BringFriendsBottomSheet - divider line between friend items (note: using programmatic Container instead)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/85bd0e6d-9e06-471b-8080-fcccce1c5bd8
  - Usage: Button icon for bringing friends to live audio session
  - Figma URL: https://www.figma.com/api/mcp/asset/95914425-08fa-4451-b805-87a59d22b992

- `dismiss_button.png` - Dismiss button icon for Live with Audio mode (PNG, 875 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/dismiss_button.png`
  - Usage: Close/dismiss button in top right of Live with Audio view
  - Figma URL: https://www.figma.com/api/mcp/asset/ef5b13a3-b108-453d-b087-44770ebc1930

- `live_audio_play_button.svg` - Play button for Live with Audio mode (SVG, 943 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/live_audio_play_button.svg`
  - Usage: Record button in Live with Audio view when not recording (shows play icon)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/4cc846ea-03f6-441e-b085-ac6a601981f9
  - Figma Node ID: 56997-91336

- `live_audio_recording_button.svg` - Recording button for Live with Audio mode (SVG, 2677 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/live_audio_recording_button.svg`
  - Usage: Record button in Live with Audio view when recording (shows people/group icon)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/1348645a-9158-4bb3-857a-53a4a8b8b5d7
  - Figma Node ID: 56997-91649

- `codex_cross.svg` - Cross icon for removing friends in Live with Audio mode (SVG, 461 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/codex_cross.svg`
  - Usage: Remove button overlay on friend profile pictures in Live with Audio view
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f3aab330-713e-4923-8eb1-b4e7084f2441
  - Figma Node ID: 56997-91477

- `friend_profile_1.png` - Friend profile image 1 for Live with Audio mode (PNG, ~21KB) ✅ DOWNLOADED
  - Location: `assets/images/social/friend_profile_1.png`
  - Usage: Example friend profile picture in Live with Audio view (first friend)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/fe007054-73bb-4c3e-9fcd-899f93d00dfc
  - Figma Node ID: 56997-91475

- `friend_profile_2.png` - Friend profile image 2 for Live with Audio mode (PNG, ~25KB) ✅ DOWNLOADED
  - Location: `assets/images/social/friend_profile_2.png`
  - Usage: Example friend profile picture in Live with Audio view (second friend)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/57c312b6-8a30-45e7-9ec6-5b6e41ecebdf
  - Figma Node ID: 56997-91479

- `dismiss_button_panel_left.png` - Dismiss button for left panel during recording (PNG, 873 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/dismiss_button_panel_left.png`
  - Usage: Dismiss button in top-left corner of purple panel during Live with Audio recording
  - Original Figma URL: https://www.figma.com/api/mcp/asset/bdcbe1b0-e907-4094-ad42-dce32ef5e56d
  - Figma Node ID: 56997-91708

- `dismiss_button_panel_right.png` - Dismiss button for right panel during recording (PNG, 873 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/dismiss_button_panel_right.png`
  - Usage: Dismiss button in top-right corner of magenta panel during Live with Audio recording
  - Original Figma URL: https://www.figma.com/api/mcp/asset/18e59c3b-cc03-4acd-b8ac-e452764f3321
  - Figma Node ID: 56997-91712

- `title_dismiss_icon.svg` - Dismiss icon for title bar during recording (SVG, 1546 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/title_dismiss_icon.svg`
  - Usage: Dismiss button in title bar to clear title text during Live with Audio recording
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c177656c-e8db-445b-9e85-575084dc38cb
  - Figma Node ID: 56997-91699

- `recording_dot.png` - Red dot indicator for recording timer (PNG, 257 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/recording_dot.png`
  - Usage: Red dot indicator next to recording timer during Live with Audio recording
  - Original Figma URL: https://www.figma.com/api/mcp/asset/8dc99d22-d056-44fd-b097-031b16fb7c10
  - Figma Node ID: 56997-91701

## Allneeda Studio - Live Tab Assets (Figma Node 89-38362)

**Source:** Figma file `lvmX90hsofTniIFNR8sBfg`, node `89-38362` (Live tab)
**Usage:** `StudioLiveTabContent` - AS hero panels, Suggested creators grid

**Reused (no download needed):**
- `creator_academy_film_tv.png`, `creator_academy_creator_spotlight.png`, `creator_academy_monetization.png` - LIVE Academy cards
- `back_arrow.svg`, `settings_gear.svg`, `chevron_right.svg`, `video_solid.svg`, `video_badge.svg` - common icons
- `bring_friends_profile_1.png`–`bring_friends_profile_6.png` - fallbacks when Live-specific assets missing

**Live-specific assets to download:**

| Asset | Path | Description |
|-------|------|-------------|
| `live_as_letter_a.png` | `assets/images/social/studio/live_as_letter_a.webp` | AS hero - Letter A panel (people on sofa) |
| `live_as_letter_s.png` | `assets/images/social/studio/live_as_letter_s.webp` | AS hero - Letter S panel (chef in kitchen) |
| `live_creator_1.png` | `assets/images/social/studio/live_creator_1.png` | Suggested creator card 1 |
| `live_creator_2.png` | `assets/images/social/studio/live_creator_2.png` | Suggested creator card 2 |
| `live_creator_3.png` | `assets/images/social/studio/live_creator_3.png` | Suggested creator card 3 |
| `live_creator_4.png` | `assets/images/social/studio/live_creator_4.png` | Suggested creator card 4 |
| `live_creator_5.png` | `assets/images/social/studio/live_creator_5.png` | Suggested creator card 5 |
| `live_creator_6.png` | `assets/images/social/studio/live_creator_6.png` | Suggested creator card 6 |

**How to get asset URLs:**
1. **Figma MCP (Cursor):** Run `get_design_context` on node `89-38362` – the response includes a JSON of download URLs. Map each URL to the asset above and run `.\scripts\download_figma_assets.ps1` for each.
2. **Figma REST API:** Set `$env:FIGMA_ACCESS_TOKEN` and run `.\scripts\download_studio_live_assets.ps1` – the script exports images by node ID.

**Studio Settings (Node 97-43999):** No new assets – uses `back_arrow.svg` and `chevron_right.svg` only.

## Dashboard Feed Card Assets

- `dashboard_feed_background.png` - Main background image for dashboard feed cards (PNG, 1009231 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/dashboard_feed_background.png`
  - Usage: Background image for dashboard feed cards
  - Original Figma URL: https://www.figma.com/api/mcp/asset/815bfe96-810f-4b8a-b77c-f1b8aabf9665
  - Figma Node ID: 56997-85931

- `dashboard_feed_product_overlay.png` - Product overlay image in center of feed card (PNG, 1400494 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/dashboard_feed_product_overlay.png`
  - Usage: Product image overlay displayed in center of dashboard feed cards
  - Original Figma URL: https://www.figma.com/api/mcp/asset/94f02677-eb78-4e82-85e6-e51e8e2a3599
  - Figma Node ID: 56997-85931

- `dashboard_like_icon.png` - Like icon for action rail (PNG, 492 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/dashboard_like_icon.png`
  - Usage: Like button icon in dashboard feed card action rail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/0a4d8ba5-65c4-475d-87f0-c4cf09c67761
  - Figma Node ID: 56997-85931

- `dashboard_comment_icon.png` - Comment icon for action rail (PNG, 850 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/dashboard_comment_icon.png`
  - Usage: Comment button icon in dashboard feed card action rail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f39ffa19-7f67-4bb8-9c1b-168f8317deb2
  - Figma Node ID: 56997-85931

- `dashboard_gift_icon.png` - Gift icon for action rail (PNG, 1378 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/dashboard_gift_icon.png`
  - Usage: Gift button icon in dashboard feed card action rail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/6e5b1f05-09c1-46d3-86c8-267a2f8d5ded
  - Figma Node ID: 56997-85931

- `dashboard_share_icon.png` - Share icon for action rail (PNG, 2040 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/dashboard_share_icon.png`
  - Usage: Share button icon in dashboard feed card action rail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/5c276b52-5542-4730-a7ad-242b4feee7f3
  - Figma Node ID: 56997-85931

- `dashboard_more_icon.png` - More options icon for action rail (PNG, 1111 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/dashboard_more_icon.png`
  - Usage: More options button icon in dashboard feed card action rail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/9863c22d-2f44-4ebc-9333-0f10cb294784
  - Figma Node ID: 56997-85931

- `dashboard_cart_icon.png` - Shopping cart icon for product badge (PNG, 1198 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/dashboard_cart_icon.png`
  - Usage: Shopping cart icon in product highlight badge
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c3bf7a84-f6c8-4f92-8fc5-b635d3b3206d
  - Figma Node ID: 56997-85931

- `dashboard_challenge_icon.png` - Challenge icon for challenge badge (PNG, 1699 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/dashboard_challenge_icon.png`
  - Usage: Challenge icon in challenge badge
  - Original Figma URL: https://www.figma.com/api/mcp/asset/1ae77d53-6a41-401e-83e7-d9a84b321092
  - Figma Node ID: 56997-85931

- `dashboard_remix_icon.png` - Remix icon for action rail (PNG, 973 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/dashboard_remix_icon.png`
  - Usage: Remix button icon at top of dashboard feed card action rail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3b76b43e-1d8c-4da5-a2d4-ddc4cce016cb
  - Figma Node ID: 56997-85931

- `dashboard_gift_avatar.png` - Gift avatar image at bottom of action rail (PNG, 5410680 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/dashboard_gift_avatar.png`
  - Usage: Gift avatar displayed at bottom of dashboard feed card action rail
  - Original Figma URL: https://www.figma.com/api/mcp/asset/21c28f15-2043-4b1c-9e9e-6203c6ec4e84
  - Figma Node ID: 56997-85931

- `product_detail_image.png` - Product detail image for product bottom sheet (PNG, 44049 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/product_detail_image.webp`

- `product_detail_bottom_sheet_image.png` - Product detail bottom sheet image from Figma design (PNG, 17561 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/product_detail_bottom_sheet_image.png`
  - Usage: Product image displayed in ProductDetailBottomSheet when Buy button is tapped from live stream overlay card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/92fbe09f-8acd-4d20-95bf-b769c51808b5
  - Figma Node ID: 56724-71636

### Checkout Bottom Sheet Assets (Node 56724-71652):

- `checkout_product_image_1.png` - Checkout bottom sheet product image 1 (PNG, 6968 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/checkout_product_image_1.webp`
  - Usage: First product image displayed in CheckoutBottomSheet when Buy now button is tapped
  - Original Figma URL: https://www.figma.com/api/mcp/asset/90544b80-fdc6-4a0c-91aa-36c757b93f2a
  - Figma Node ID: 56724-71652

- `checkout_product_image_2.png` - Checkout bottom sheet product image 2 (PNG, 19174 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/checkout_product_image_2.webp`
  - Usage: Second product image displayed in CheckoutBottomSheet when Buy now button is tapped
  - Original Figma URL: https://www.figma.com/api/mcp/asset/1d7042e2-1281-4eb5-81a2-2bbaa4bb91a3
  - Figma Node ID: 56724-71652

- `checkout_product_image_3.png` - Checkout bottom sheet product image 3 (PNG, 15830 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/checkout_product_image_3.webp`
  - Usage: Third product image displayed in CheckoutBottomSheet when Buy now button is tapped
  - Original Figma URL: https://www.figma.com/api/mcp/asset/596bffa8-9967-46d7-a245-0872730034f1
  - Figma Node ID: 56724-71652

- `apple_pay_logo.svg` - Apple Pay logo icon for checkout (SVG, 5206 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/apple_pay_logo.svg`
  - Usage: Apple Pay logo displayed in Pay button in CheckoutBottomSheet
  - Original Figma URL: https://www.figma.com/api/mcp/asset/0093bf52-73d8-4675-af84-1b3f22f8435a
  - Figma Node ID: 56724-71652
  - Usage: Product image displayed at top of product detail bottom sheet
  - Original Figma URL: https://www.figma.com/api/mcp/asset/75871672-5268-4f02-a9b1-727aa67c2d68
  - Figma Node ID: 56997-101593

- `star_icon.svg` - Star icon for product rating (SVG, 365 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/star_icon.svg`
  - Usage: Star icon displayed next to product rating in product detail bottom sheet
  - Original Figma URL: https://www.figma.com/api/mcp/asset/6295da93-63f8-4e4d-a316-44bdf19b6d37
  - Figma Node ID: 56997-101593

- `product_image_1.png` - First product image for checkout bottom sheet (PNG, 90581 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/product_image_1.webp`
  - Usage: First product image displayed in checkout bottom sheet image gallery
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3e3269bd-c9b2-422e-af4a-3b90c04ee154
  - Figma Node ID: 56997-101891

- `product_image_2.png` - Second product image for checkout bottom sheet (PNG, 104186 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/product_image_2.webp`
  - Usage: Second product image displayed in checkout bottom sheet image gallery
  - Original Figma URL: https://www.figma.com/api/mcp/asset/a11fb1ba-15db-4a67-b0de-b51f7e6aac17
  - Figma Node ID: 56997-101891

- `product_image_3.png` - Third product image for checkout bottom sheet (PNG, 95149 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/product_image_3.webp`
  - Usage: Third product image displayed in checkout bottom sheet image gallery
  - Original Figma URL: https://www.figma.com/api/mcp/asset/7e4c63ce-1422-467a-961a-5a797dd1aabd
  - Figma Node ID: 56997-101891

- `apple_pay_logo.png` - Apple Pay logo for checkout bottom sheet (PNG, 5206 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/apple_pay_logo.webp`
  - Usage: Apple Pay logo displayed on Pay button in checkout bottom sheet
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3a570255-dc0f-4710-ad14-bc443ab6f4b6
  - Figma Node ID: 56997-101891

## Social Cart Page Assets

- `cart_sandwich_maker.png` - Prestige Sandwich Maker product image for cart (PNG, 40374 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/cart_sandwich_maker.webp`
  - Usage: Product image displayed in cart item card for Prestige Sandwich Maker
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d8adffda-0da8-46cd-a00c-0fd71580ff9d
  - Figma Node ID: 56997-105484

- `cart_iphone.png` - iPhone 15 product image for cart (PNG, 27952 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/cart_iphone.webp`
  - Usage: Product image displayed in cart item card for iPhone 15
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d9be7535-665c-4862-ac78-3c9d49804f2b
  - Figma Node ID: 56997-105484

- `cart_shirt.png` - ANNA MONNA Shirt product image for cart (PNG, 74287 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/cart_shirt.webp`
  - Usage: Product image displayed in cart item card for ANNA MONNA Women's Shirt
  - Original Figma URL: https://www.figma.com/api/mcp/asset/abb29fd4-748c-4af3-94f2-1216dbfc30c1
  - Figma Node ID: 56997-105484

- `cart_kettle.png` - Pigeon Electric Kettle product image for recommended section (PNG, 636162 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/cart_kettle.webp`
  - Usage: Product image displayed in "You may also Like" recommended products section
  - Original Figma URL: https://www.figma.com/api/mcp/asset/0d200008-a9f5-446b-9607-8845e9165243
  - Figma Node ID: 56997-105484

- `cart_phone.png` - OnePlus Nord CE 3 Lite product image for recommended section (PNG, 241978 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/cart_phone.webp`
  - Usage: Product image displayed in "You may also Like" recommended products section
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c43d5978-2686-47c6-aba3-b0fe7de70e12
  - Figma Node ID: 56997-105484

- `cart_tiffin.png` - Milton 3-Tier Tiffin Box product image for recommended section (PNG, 670544 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/cart_tiffin.webp`
  - Usage: Product image displayed in "You may also Like" recommended products section
  - Original Figma URL: https://www.figma.com/api/mcp/asset/20bf613a-0daf-49f8-a405-39e96b574d6d
  - Figma Node ID: 56997-105484

- `cart_knife_set.png` - Wonderchef Knife Set product image for recommended section (PNG, 422735 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/cart_knife_set.webp`
  - Usage: Product image displayed in "You may also Like" recommended products section
  - Original Figma URL: https://www.figma.com/api/mcp/asset/598c4e2d-f5db-4f88-89f5-c93c9e8b6615
  - Figma Node ID: 56997-105484

### Map Page Assets (Node 56588:63573):

- `map_background.png` - Map background satellite view image (PNG, 316958 bytes) ✅ DOWNLOADED
  - Location: `assets/images/map/map_background.png`
  - Usage: Rotated map background image displayed in SocialMapPage
  - Original Figma URL: https://www.figma.com/api/mcp/asset/5cf6c95c-37ea-411f-bdc8-be6c475bf317
  - Figma Node ID: 56588:63573

- `dismiss_button.svg` - Map dismiss/close button icon (SVG, 876 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/map/dismiss_button.svg`
  - Usage: Dismiss button icon in top right corner of SocialMapPage
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ac3bf373-1f0a-4766-8e2d-c2acfcd19a7e
  - Figma Node ID: 56588:63573

- `location_icon.svg` - Location pin icon for search bar (SVG, 1076 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/map/location_icon.svg`
  - Usage: Location icon in search bar and bottom navigation button
  - Original Figma URL: https://www.figma.com/api/mcp/asset/4e7ae287-1b40-4565-9feb-10aa5da43d8f
  - Figma Node ID: 56588:63573

### Social Live Streams Product Overlay Card Assets (Node 56668:73394):

- `live_stream_truck_icon.svg` - Truck icon for free shipping badge (SVG, 2002 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/live_stream_truck_icon.svg`
  - Usage: ProductOverlayCard - free shipping badge icon in product overlay card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/aa1688da-b9f3-4a08-8db1-b8ac2bd7b852
  - Figma Node ID: 56668:73394

- `live_stream_share_frame_icon.svg` - Share frame icon for live stream interactions (SVG, 2040 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/live_stream_share_frame_icon.svg`
  - Usage: SocialLiveStreamsPage - share button in interaction buttons row
  - Original Figma URL: https://www.figma.com/api/mcp/asset/28aaeecc-70d2-49d4-9e10-27a63e291469
  - Figma Node ID: 56668:73417

- `live_stream_heart_icon.svg` - Heart/like icon for live stream interactions (SVG, 470 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/live_stream_heart_icon.svg`
  - Usage: SocialLiveStreamsPage - like button in interaction buttons row (unliked state)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/564e40c7-4c86-4f80-84a1-73786fc2857b
  - Figma Node ID: 56668:73417

- `live_stream_heart_filled_icon.svg` - Filled heart/like icon for live stream interactions (SVG, 470 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/live_stream_heart_filled_icon.svg`
  - Usage: SocialLiveStreamsPage - like button in interaction buttons row (liked state)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/04ace483-2f0b-45e2-8605-c01848d49e7c
  - Figma Node ID: 56668:73429

- `location_pin.svg` - Location pin marker icon (SVG, 708 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/map/location_pin.svg`
  - Usage: Location pin marker displayed on map
  - Original Figma URL: https://www.figma.com/api/mcp/asset/660ac4d1-5679-4ed5-aad6-eef9bc366c54
  - Figma Node ID: 56588:63573

- `user_avatar_1.png` - User avatar image 1 (PNG, 1009231 bytes) ✅ DOWNLOADED
  - Location: `assets/images/map/user_avatar_1.png`
  - Usage: User marker avatar displayed on map and in bottom navigation
  - Original Figma URL: https://www.figma.com/api/mcp/asset/71bd37c3-b453-48fe-8c97-912aeca2abfb
  - Figma Node ID: 56588:63573

- `user_avatar_2.png` - User avatar image 2 (PNG, 73105 bytes) ✅ DOWNLOADED
  - Location: `assets/images/map/user_avatar_2.png`
  - Usage: User marker avatar displayed on map and in bottom navigation
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b4778599-ec16-4d83-83fa-dd0710a19931
  - Figma Node ID: 56588:63573

- `user_avatar_3.png` - User avatar image 3 (PNG, 76289 bytes) ✅ DOWNLOADED
  - Location: `assets/images/map/user_avatar_3.png`
  - Usage: User marker avatar displayed on map and in bottom navigation
  - Original Figma URL: https://www.figma.com/api/mcp/asset/cadc4e0c-151a-4a44-828a-3de6d76036b0
  - Figma Node ID: 56588:63573

- `user_avatar_4.png` - User avatar image 4 (PNG, 774763 bytes) ✅ DOWNLOADED
  - Location: `assets/images/map/user_avatar_4.png`
  - Usage: User marker avatar displayed in bottom navigation
  - Original Figma URL: https://www.figma.com/api/mcp/asset/dc140099-e9d3-4ccf-8a13-7ad80b50a96a
  - Figma Node ID: 56588:63573

- `user_avatar_5.png` - User avatar image 5 (PNG, 1310030 bytes) ✅ DOWNLOADED
  - Location: `assets/images/map/user_avatar_5.png`
  - Usage: User marker avatar displayed in bottom navigation
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b3516982-dca6-4d9c-9447-74be17fcfd55
  - Figma Node ID: 56588:63573

- `user_avatar_6.png` - User avatar image 6 (PNG, 1272442 bytes) ✅ DOWNLOADED
  - Location: `assets/images/map/user_avatar_6.png`
  - Usage: User marker avatar displayed in bottom navigation
  - Original Figma URL: https://www.figma.com/api/mcp/asset/908abcb0-1da9-48cc-98e8-0739815874e1
  - Figma Node ID: 56588:63573

### Payment Method Logo Assets (Social Payment Selection Page):
- `mastercard_logo.svg` - Mastercard logo icon ✨ USING SVG ✅ REUSED EXISTING
  - Location: `assets/icons/social/mastercard_logo.svg`
  - Usage: SocialPaymentSelectionPage - payment method selection cards and saved card display
  - Format: SVG (28x18 viewBox)
  - Note: Already existed, reused existing asset

- `visa_logo.svg` - Visa logo icon ✨ USING SVG ✅ DOWNLOADED (2025-01-22)
  - Location: `assets/icons/social/visa_logo.svg`
  - Usage: SocialPaymentSelectionPage - payment method selection cards
  - Format: SVG (43x14 viewBox)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c2bae097-66ec-462d-aab5-732cf425a0d7
  - Figma Node ID: 56997-88443

- `paypal_logo.svg` - PayPal logo icon ✨ USING SVG ✅ DOWNLOADED (2025-01-22)
  - Location: `assets/icons/social/paypal_logo.svg`
  - Usage: SocialPaymentSelectionPage - payment method selection cards
  - Format: SVG (85x72 viewBox, preserves brand colors)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/1a6ef6a1-c899-4e5e-a21e-b5aed97f09af
  - Figma Node ID: 56997-88443
  - Note: PayPal logo preserves original brand colors (no white color filter applied)

### Explore Page Assets (Dashboard Explore Tab):
- `explore_product_1.png` - Explore product image 1 (pizza preparation)
  - Figma URL: https://www.figma.com/api/mcp/asset/ccee1771-7e9a-4667-9a40-5c4dec3aeb9f
  - Location: `assets/images/social/explore_product_1.png`
  - Size: 26KB
- `explore_product_2.png` - Explore product image 2 (grilled meats)
  - Figma URL: https://www.figma.com/api/mcp/asset/f891f1e5-8675-48d0-9dc2-be1ecf010932
  - Location: `assets/images/social/explore_product_2.png`
  - Size: 44KB
- `explore_product_3.png` - Explore product image 3 (ladle with food)
  - Figma URL: https://www.figma.com/api/mcp/asset/e984a743-a73f-4bca-bb27-da594db03e8d
  - Location: `assets/images/social/explore_product_3.png`
  - Size: 84KB
- `explore_product_4.png` - Explore product image 4 (people toasting)
  - Figma URL: https://www.figma.com/api/mcp/asset/dd692950-a6e7-46fc-90f6-6d29fa52f67d
  - Location: `assets/images/social/explore_product_4.png`
  - Size: 59KB
- `explore_product_5.png` - Explore product image 5 (breakfast plate)
  - Figma URL: https://www.figma.com/api/mcp/asset/bfebc0bb-5e6c-4a4b-b3b5-dcbe612e98ec
  - Location: `assets/images/social/explore_product_5.png`
  - Size: 42KB
- `explore_product_6.png` - Explore product image 6 (hands with plates)
  - Figma URL: https://www.figma.com/api/mcp/asset/99d7c5f0-d41f-4df3-a40d-eb06d0a1dc4d
  - Location: `assets/images/social/explore_product_6.png`
  - Size: 34KB
- `explore_product_7.png` - Explore product image 7 (popcorn bowl)
  - Figma URL: https://www.figma.com/api/mcp/asset/08910f57-dedb-4bbe-a81e-a443284b1eb1
  - Location: `assets/images/social/explore_product_7.png`
  - Size: 43KB
- `explore_product_8.png` - Explore product image 8 (person with chopsticks)
  - Figma URL: https://www.figma.com/api/mcp/asset/fbb46a69-cd67-4934-bef1-019e5e0feab1
  - Location: `assets/images/social/explore_product_8.png`
  - Size: 24KB
- `explore_play_button_large.svg` - Play button icon for large product cards
  - Figma URL: https://www.figma.com/api/mcp/asset/1e1474fa-47dc-4481-8594-a7c8783e93d5
  - Location: `assets/icons/social/explore_play_button_large.svg`
  - Size: 561 bytes
  - Format: SVG (formatted according to project rules)
- `explore_play_button_small.svg` - Play button icon for small product cards
  - Figma URL: https://www.figma.com/api/mcp/asset/bc6e3ff6-228f-4bb6-95ed-d2781d1a2b8a
  - Location: `assets/icons/social/explore_play_button_small.svg`
  - Size: 563 bytes
  - Format: SVG (formatted according to project rules)
- `explore_detail_video.png` - Explore detail dialog video/image (pizza preparation scene) ✅ DOWNLOADED (2025-01-22)
  - Figma URL: https://www.figma.com/api/mcp/asset/b502d518-f07a-4945-bac8-17be634b6687
  - Location: `assets/images/social/explore_detail_video.png`
  - Size: 514840 bytes (502KB)

### Restaurant Profile Page Assets:
- `restaurant_profile_header_1.png` - Restaurant profile header image 1 (food dishes on plates)
  - Figma URL: https://www.figma.com/api/mcp/asset/78bdf089-4b5c-479d-bf89-285069a931e7
  - Location: `assets/images/social/restaurant_profile_header_1.png`
  - Size: 1035600 bytes (1011KB)
- `restaurant_profile_header_2.png` - Restaurant profile header image 2
  - Figma URL: https://www.figma.com/api/mcp/asset/d02d4889-591d-44cf-ac40-6ac0e2beb4bc
  - Location: `assets/images/social/restaurant_profile_header_2.png`
  - Size: 58079 bytes (57KB)
- `restaurant_post_1.png` through `restaurant_post_12.png` - Restaurant post grid images (12 images)
  - Figma URLs:
    - Post 1: https://www.figma.com/api/mcp/asset/eb3deab5-b082-483a-868c-a942dd77d1ea
    - Post 2: https://www.figma.com/api/mcp/asset/96f73a83-7ed7-42d0-884f-2cffa2d95c9d
    - Post 3: https://www.figma.com/api/mcp/asset/cccf04b4-8e0b-45e5-9983-a75d79d7b6ba
    - Post 4: https://www.figma.com/api/mcp/asset/233ff042-888a-46f8-be3a-a5c30b698bcf
    - Post 5: https://www.figma.com/api/mcp/asset/5f4e11a9-ecdc-4b63-9d62-31735fd2d93c
    - Post 6: https://www.figma.com/api/mcp/asset/048519b2-754e-41d4-b370-e62cac28c100
    - Post 7: https://www.figma.com/api/mcp/asset/92bc0994-d37f-45d1-8308-7750d3d14dc5
    - Post 8: https://www.figma.com/api/mcp/asset/664a0a77-84e4-4921-8e43-df252f09010f
    - Post 9: https://www.figma.com/api/mcp/asset/46003571-7b30-4e9c-85db-f0860d3e3fe3
    - Post 10: https://www.figma.com/api/mcp/asset/3bd4511e-cd55-4b79-873e-be361da3a859
    - Post 11: https://www.figma.com/api/mcp/asset/749d912c-7bab-40d9-8860-42ec90fd0104
    - Post 12: https://www.figma.com/api/mcp/asset/789c33f9-3114-4dcd-9a87-5d032f5f3fa2
  - Location: `assets/images/social/restaurant_post_*.png`
  - Sizes: ~30-64KB each
- `restaurant_profile_slide_indicator.svg` - Slide indicator dots for header carousel
  - Figma URL: https://www.figma.com/api/mcp/asset/a9504781-5037-4517-8f3e-2e5efc1e97c9
  - Location: `assets/icons/social/restaurant_profile_slide_indicator.svg`
  - Size: 998 bytes
  - Format: SVG (formatted according to project rules)
- `restaurant_profile_rating_icon.svg` - Rating/star icon
  - Figma URL: https://www.figma.com/api/mcp/asset/c39ec9cb-8f62-46da-bc91-648f71bd3869
  - Location: `assets/icons/social/restaurant_profile_rating_icon.svg`
  - Size: 1151 bytes
  - Format: SVG (formatted according to project rules)
- `restaurant_profile_location_icon.svg` - Location pin icon
  - Figma URL: https://www.figma.com/api/mcp/asset/464a81f0-b400-4785-bc35-7cfc18b16e4b
  - Location: `assets/icons/social/restaurant_profile_location_icon.svg`
  - Size: 1390 bytes
  - Format: SVG (formatted according to project rules)
- `restaurant_profile_clock_icon.svg` - Clock/delivery time icon
  - Figma URL: https://www.figma.com/api/mcp/asset/62b18995-a30c-474e-97f3-054318bbf418
  - Location: `assets/icons/social/restaurant_profile_clock_icon.svg`
  - Size: 1087 bytes
  - Format: SVG (formatted according to project rules)
- `restaurant_profile_play_icon.svg` - Play button icon for video posts
  - Figma URL: https://www.figma.com/api/mcp/asset/ef27b4bb-6112-409e-b15b-bed3512c3c29
  - Location: `assets/icons/social/restaurant_profile_play_icon.svg`
  - Size: 448 bytes
  - Format: SVG (formatted according to project rules)
- `restaurant_profile_back_arrow.svg` - Back navigation arrow icon
  - Figma URL: https://www.figma.com/api/mcp/asset/ef62d9f8-a0f2-4322-9ee1-fee43df01326
  - Location: `assets/icons/social/restaurant_profile_back_arrow.svg`
  - Size: 443 bytes
  - Format: SVG (formatted according to project rules)
- `restaurant_profile_store_icon.svg` - Store icon for Restaurant Posts tab (active)
  - Figma URL: https://www.figma.com/api/mcp/asset/571f71d1-e5dc-4ccb-bc6a-82706db7db7f
  - Location: `assets/icons/social/restaurant_profile_store_icon.svg`
  - Size: 2920 bytes
  - Format: SVG (formatted according to project rules)
- `restaurant_profile_store_icon_off.svg` - Store icon for Restaurant Posts tab (inactive)
  - Figma URL: https://www.figma.com/api/mcp/asset/2c46cdd7-f52f-4857-b2ef-2187dae7c3aa
  - Location: `assets/icons/social/restaurant_profile_store_icon_off.svg`
  - Size: 3316 bytes
  - Format: SVG (formatted according to project rules)
- `restaurant_profile_user_icon.svg` - User icon for Customer Posts tab (active)
  - Figma URL: https://www.figma.com/api/mcp/asset/545f3bd3-603a-4fb0-8c18-da5cf962144d
  - Location: `assets/icons/social/restaurant_profile_user_icon.svg`
  - Size: 2922 bytes
  - Format: SVG (formatted according to project rules)
- `restaurant_profile_user_icon_off.svg` - User icon for Customer Posts tab (inactive)
  - Figma URL: https://www.figma.com/api/mcp/asset/048bb1e9-6e89-4177-96f6-e7b72e749f63
  - Location: `assets/icons/social/restaurant_profile_user_icon_off.svg`
  - Size: 1148 bytes
  - Format: SVG (formatted according to project rules)
  - Format: PNG
  - Figma Node ID: 56972:101924
  - Usage: ExploreDetailDialog - main video/image background showing pizza preparation
- Figma Node ID: 56668-71713
- Usage: Dashboard Explore tab grid layout with product cards

### Explore Product Detail Page Assets (Node 56975:82572):
- `explore_detail_product_pizza.png` - Main product pizza image (PNG, 632840 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/explore_detail_product_pizza.webp`
  - Usage: ExploreProductDetailPage - main product image display
  - Original Figma URL: https://www.figma.com/api/mcp/asset/0c04d7e8-c13c-470b-a8e4-b3f1758e990c
  - Figma Node ID: 56975:82087

- `explore_detail_suggested_burger_1.png` - Suggested item burger image 1 (PNG, 122243 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/explore_detail_suggested_burger_1.webp`
  - Usage: ExploreProductDetailPage - suggested items carousel
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c8bd8f9f-bd44-4e1a-9c08-51dbbbc2bac9
  - Figma Node ID: 56975:82115

- `explore_detail_suggested_burger_2.png` - Suggested item burger image 2 (PNG, 1524929 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/explore_detail_suggested_burger_2.webp`
  - Usage: ExploreProductDetailPage - suggested items carousel
  - Original Figma URL: https://www.figma.com/api/mcp/asset/1ecf0ef4-9814-4adc-b2f7-d99db9f51ef5
  - Figma Node ID: 56975:82124

### Explore Detail Dialog Action Icons (Node 56972:101955, 56972:101960):
- `explore_detail_like_icon.svg` - Like icon (heart shape) (SVG, 516 bytes) ✅ DOWNLOADED (UPDATED 2025-01-22)
  - Location: `assets/icons/social/explore_detail_like_icon.svg`
  - Usage: ExploreDetailDialog - like action button
  - Original Figma URL: https://www.figma.com/api/mcp/asset/fbeb4c69-6e8c-4cf5-b840-04d655af303b
  - Figma Node ID: 56972:101956
  - Format: SVG with white stroke, 22x20 viewBox (formatted according to project rules)

- `explore_detail_dislike_icon.svg` - Dislike icon (thumbs down shape) (SVG, 1148 bytes) ✅ DOWNLOADED (UPDATED)
  - Location: `assets/icons/social/explore_detail_dislike_icon.svg`
  - Usage: ExploreDetailDialog - dislike action button
  - Original Figma URL: https://www.figma.com/api/mcp/asset/1f896413-7be5-48ee-af75-d7b0498cf46d
  - Figma Node ID: 56972:101961
  - Format: SVG with white stroke, 19x20 viewBox

- `explore_detail_suggested_burger_3.png` - Suggested item burger image 3 (PNG, 2344440 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/explore_detail_suggested_burger_3.webp`
  - Usage: ExploreProductDetailPage - suggested items carousel
  - Original Figma URL: https://www.figma.com/api/mcp/asset/fb08dbc7-5aac-47d1-a6b6-a7a4f0420ef3
  - Figma Node ID: 56975:82133

- `explore_detail_suggested_burger_4.png` - Suggested item burger image 4 (PNG, 403630 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/explore_detail_suggested_burger_4.webp`
  - Usage: ExploreProductDetailPage - suggested items carousel
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b36f7fdb-6db7-48b2-b9b4-e427871db1cb
  - Figma Node ID: 56975:82142

- `explore_detail_pagination_dots.png` - Pagination dots indicator (PNG, 648 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/explore_detail_pagination_dots.webp`
  - Usage: ExploreProductDetailPage - image carousel pagination indicator
  - Original Figma URL: https://www.figma.com/api/mcp/asset/695d4f57-7b9c-4bac-a19f-a3228a6ac12d
  - Figma Node ID: 56975:82088
  - Note: Small file size, fallback to programmatic widget if needed

- `explore_detail_suggested_arrow.svg` - Suggested items carousel arrow indicator (SVG, 717 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/explore_detail_suggested_arrow.svg`
  - Usage: ExploreProductDetailPage - suggested items section carousel indicator
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2ecbb473-5df8-483c-a031-227389b542f1
  - Figma Node ID: 56975:82105
  - Format: SVG (formatted according to project rules)
  - Note: Small file size, fallback to programmatic widget if needed

- `explore_detail_bottom_bg.png` - Bottom background gradient (PNG, 865 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/explore_detail_bottom_bg.webp`
  - Usage: ExploreProductDetailPage - bottom Buy Now button background
  - Original Figma URL: https://www.figma.com/api/mcp/asset/62fc424f-24b8-44c2-a44c-a25c1e83afa8
  - Figma Node ID: 56975:82187
  - Note: Small file size, fallback to programmatic gradient if needed

- `explore_detail_back_arrow.svg` - Back arrow icon (SVG, 443 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/explore_detail_back_arrow.svg`
  - Usage: ExploreProductDetailPage - back button in header
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d1e9fd61-ed90-4540-a126-f6ac06a82203
  - Figma Node ID: 56975:82579
  - Format: SVG (formatted according to project rules)

### Restaurant Profile Tab Icons (Node 56975:82405):
- `restaurant_profile_store_icon.svg` - Store icon (on state) (SVG, 2922 bytes) ✅ DOWNLOADED (2025-01-22)
  - Location: `assets/icons/social/restaurant_profile_store_icon.svg`
  - Usage: RestaurantProfilePage - Restaurant Posts tab (selected state)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f9fc47d9-64f0-46a1-9b3d-a02a817de9b0
  - Figma Node ID: 56076:56507
  - Format: SVG with white fill, 26x26 viewBox (formatted according to project rules)

- `restaurant_profile_store_icon_off.svg` - Store icon (off state) (SVG, 3316 bytes) ✅ DOWNLOADED (2025-01-22)
  - Location: `assets/icons/social/restaurant_profile_store_icon_off.svg`
  - Usage: RestaurantProfilePage - Restaurant Posts tab (unselected state)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/08032881-f88c-436a-9d7f-c032a75b6955
  - Figma Node ID: 56076:56514
  - Format: SVG with #9DB2CE stroke, 26x26 viewBox (formatted according to project rules)

- `restaurant_profile_user_icon.svg` - User icon (on state) (SVG, 847 bytes) ✅ DOWNLOADED (2025-01-22)
  - Location: `assets/icons/social/restaurant_profile_user_icon.svg`
  - Usage: RestaurantProfilePage - Customer Posts tab (selected state)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ff7fcd7b-72df-4907-af97-a3a648bce449
  - Figma Node ID: 56076:56509
  - Format: SVG with white fill, 18x25 viewBox (formatted according to project rules)

- `restaurant_profile_user_icon_off.svg` - User icon (off state) (SVG, 1148 bytes) ✅ DOWNLOADED (2025-01-22)
  - Location: `assets/icons/social/restaurant_profile_user_icon_off.svg`
  - Usage: RestaurantProfilePage - Customer Posts tab (unselected state)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/998fdecd-8a17-49e5-98b4-e55e73f37348
  - Figma Node ID: 56076:56516
  - Format: SVG with #9DB2CE stroke, 18x25 viewBox (formatted according to project rules)

- `remix_image_54.png` - Remix page main image (PNG, 1394787 bytes) ✅ DOWNLOADED (REDOWNLOADED)
  - Location: `assets/images/social/remix_image_54.webp`
  - Usage: SocialRemixPage - Main featured image showing woman on brick wall
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b3438231-76a5-4a27-b002-3b83c1e2e5d0
  - Figma Node ID: 56588:70076
  - Format: PNG image

- `remix_image_55.png` - Remix page bottom image (PNG, 1394787 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/remix_image_55.webp`
  - Usage: SocialRemixPage - Bottom image in filter view state showing woman with blonde hair
  - Original Figma URL: https://www.figma.com/api/mcp/asset/982442cf-b7e2-4264-90b2-da7b39e56ad8
  - Figma Node ID: 56588:70105
  - Format: PNG image

- `remix_image_56.png` - Remix filter editing background image (PNG, 75665 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/remix_image_56.png`
  - Usage: SocialRemixPage - Background image in filter editing view
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b36c7ea4-2b39-4298-af2c-3561ada8df07
  - Figma Node ID: 56588:70118
  - Format: PNG image

- `remix_composite_image.png` - Remix composite/split image (PNG, 75665 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/remix_composite_image.webp`
  - Usage: SocialRemixPage - Composite image showing the final remix result, passed to SocialPostPreviewPage
  - Original Figma URL: https://www.figma.com/api/mcp/asset/bb9a0ca9-d9ba-4fa0-bd15-5569124a42be
  - Figma Node ID: 56588:70116
  - Format: PNG image

- `remix_filter_text.svg` - Remix filter text icon (SVG, 1029 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/remix_filter_text.svg`
  - Usage: SocialRemixPage - Text filter button icon in filter editing view
  - Original Figma URL: https://www.figma.com/api/mcp/asset/a575c820-2d3a-4338-af69-efe6abd62700
  - Figma Node ID: 56588:70128
  - Format: SVG with white stroke, 24x24 viewBox (formatted according to project rules)

- `remix_filter_music.svg` - Remix filter music icon (SVG, 808 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/remix_filter_music.svg`
  - Usage: SocialRemixPage - Music filter button icon in filter editing view
  - Original Figma URL: https://www.figma.com/api/mcp/asset/eed9b587-88de-4e60-8088-9fd03cd2e4a7
  - Figma Node ID: 56588:70134
  - Format: SVG with white stroke, 24x24 viewBox (formatted according to project rules)

- `remix_filter_person_add.svg` - Remix filter person add icon (SVG, 976 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/remix_filter_person_add.svg`
  - Usage: SocialRemixPage - Person add filter button icon in filter editing view
  - Original Figma URL: https://www.figma.com/api/mcp/asset/357dfd1a-09ec-4a7c-a5cb-19abca94a4b2
  - Figma Node ID: 56588:70139
  - Format: SVG with white stroke, 24x24 viewBox (formatted according to project rules)

- `remix_filter_refresh.svg` - Remix filter refresh icon (SVG, 1390 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/remix_filter_refresh.svg`
  - Usage: SocialRemixPage - Refresh filter button icon in filter editing view
  - Original Figma URL: https://www.figma.com/api/mcp/asset/6861751f-9b7a-4ebf-91d2-9eb75978eb97
  - Figma Node ID: 56588:70145
  - Format: SVG with white stroke, 24x24 viewBox (formatted according to project rules)

- `remix_color_circle_1.svg` - Remix color filter circle 1 (SVG, 256 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/remix_color_circle_1.svg`
  - Usage: SocialRemixPage - First color filter option circle (light grey #D9D9D9)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c2028959-7298-4b70-9f03-58a5d5c90f58
  - Figma Node ID: 56588:70152
  - Format: SVG with fill #D9D9D9, 46x46 viewBox (formatted according to project rules)

- `remix_color_circle_2.svg` - Remix color filter circle 2 (SVG, 256 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/remix_color_circle_2.svg`
  - Usage: SocialRemixPage - Second color filter option circle (red #FF5959)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/e0a48ec7-aef8-4688-97f2-a7d733478b91
  - Figma Node ID: 56588:70153
  - Format: SVG with fill #FF5959, 46x46 viewBox (formatted according to project rules)

- `remix_color_circle_3.svg` - Remix color filter circle 3 (SVG, 256 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/remix_color_circle_3.svg`
  - Usage: SocialRemixPage - Third color filter option circle (yellow #FFE959)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/fcc85b25-a32b-4c3c-bd49-eb87bceac34c
  - Figma Node ID: 56588:70154
  - Format: SVG with fill #FFE959, 46x46 viewBox (formatted according to project rules)

- `remix_color_circle_4.svg` - Remix color filter circle 4 (SVG, 256 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/remix_color_circle_4.svg`
  - Usage: SocialRemixPage - Fourth color filter option circle (green #58A35A)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/bcae0299-7769-4a26-98a7-cff0c214e84d
  - Figma Node ID: 56588:70155
  - Format: SVG with fill #58A35A, 46x46 viewBox (formatted according to project rules)

- `remix_color_circle_5.svg` - Remix color filter circle 5 (SVG, 256 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/remix_color_circle_5.svg`
  - Usage: SocialRemixPage - Fifth color filter option circle (blue #5868A3)
  - Original Figma URL: https://www.figma.com/api/mcp/asset/9e95d645-cf1f-4770-9f7d-9628b96cf2e8
  - Figma Node ID: 56588:70156
  - Format: SVG with fill #5868A3, 46x46 viewBox (formatted according to project rules)

- `upload_icon.svg` - Upload Video/Photo icon (SVG, 843 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/social/upload_icon.svg`
  - Usage: SocialRemixPage - Upload button icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3cdc365e-a3e2-4735-abd9-206aca5c3df5
  - Figma Node ID: 56588:70087
  - Format: SVG with white stroke, 19x17 viewBox (formatted according to project rules)

- `remix_avatar_ellipse.png` - Remix avatar ellipse background (PNG, 255 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/remix_avatar_ellipse.svg`
  - Usage: SocialRemixPage - Upload button avatar circle background
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2b570a56-4b09-473b-9fc4-4332be00ae2f
  - Figma Node ID: 56588:70085
  - Format: PNG image

### Map Location Bottom Sheet Assets:
- `search_icon.svg` - Search icon for location bottom sheet (SVG, 723 bytes) ✅ DOWNLOADED
  - Location: `assets/icons/map/search_icon.svg`
  - Usage: SocialMapPage - Location bottom sheet search bar icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/86e6cb48-fc8b-42ed-a5cd-fd1054a3869d
  - Figma Node ID: 56588:72185
  - Format: SVG with white stroke, 24x24 viewBox (formatted according to project rules)

### Map User Profile Bottom Sheet Assets:
- `user_profile_avatar.png` - User profile avatar (Priya Tayra) (PNG, 73105 bytes) ✅ DOWNLOADED
  - Location: `assets/images/map/user_profile_avatar.png`
  - Usage: SocialMapPage - User profile bottom sheet avatar
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f5a30878-c416-4368-bba4-356a39bf793f
  - Figma Node ID: 56588:63615
  - Format: PNG image

### Dashboard Challenge Effect Stamp:
- `challenge_effect_stamp.png` - Challenge effect stamp image (PNG, 1400494 bytes) ✅ DOWNLOADED
  - Location: `assets/images/social/challenge_effect_stamp.png`
  - Usage: DashboardPage - Center effect image on posts in Local and Global tabs
  - Original Figma URL: https://www.figma.com/api/mcp/asset/967732ff-ecf2-4207-a77f-e8059efadbb0
  - Figma Node ID: 56889:74267
  - Format: PNG image
  - Description: Red circular stamp with "CHALLENGE" text, displayed in center of posts

### Jobs Coming Soon Page Assets:
- `jobs_coming_soon_calendar.png` - 3D calendar illustration for Jobs Coming Soon page (PNG, 794984 bytes) ✅ DOWNLOADED
  - Location: `assets/images/jobs/jobs_coming_soon_calendar.png`
  - Usage: JobsComingSoonPage - Main calendar illustration with orange/yellow circular borders
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d411f9b6-3488-42d4-877c-2b0a88dbe232
  - Figma Node ID: 56322:85488
  - Format: PNG image
  - Description: 3D calendar icon with orange circular border, yellow inner circle, white calendar with red top bar

### Burger Stores List Assets (Food Services Page):
- `store_burger_king.png` - Burger King store logo (PNG, 150354 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/store_burger_king.png`
  - Usage: FoodServicesPage - Burger stores list when "burgers" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/7357bb53-d4c6-4463-a3de-90c821d17331
  - Figma Node ID: 54933:41642
  - Format: PNG image

- `store_mcdonalds.png` - McDonald's store logo (PNG, 3365 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/store_mcdonalds.png`
  - Usage: FoodServicesPage - Burger stores list when "burgers" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/a96b253e-e3e9-4439-8213-ffee546c0b04
  - Figma Node ID: 54933:41651
  - Format: PNG image

- `store_subway.png` - Subway store logo (PNG, 94496 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/store_subway.png`
  - Usage: FoodServicesPage - Burger stores list when "burgers" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/af30c4bd-c5e0-4928-bf0f-ccc850a28cef
  - Figma Node ID: 54933:41687
  - Format: PNG image

- `store_tjs_burgers.png` - TJ's Burgers store logo (PNG, 2562042 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/store_tjs_burgers.png`
  - Usage: FoodServicesPage - Burger stores list when "burgers" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/770c8572-6fbf-4a82-971f-7ec4b2eda9b4
  - Figma Node ID: 54933:41660
  - Format: PNG image

- `store_grinders.png` - Grinders store logo (PNG, 168510 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/store_grinders.png`
  - Usage: FoodServicesPage - Burger stores list when "burgers" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/060844d0-8824-4498-9de2-92e4ffa7a548
  - Figma Node ID: 54933:41669
  - Format: PNG image

- `store_wham_burgers.png` - Wham! Burgers store logo (PNG, 134705 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/store_wham_burgers.png`
  - Usage: FoodServicesPage - Burger stores list when "burgers" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/e532c1ae-6869-4954-ba17-80096a3f19cb
  - Figma Node ID: 54933:41678
  - Format: PNG image

### Pizza Stores List Assets (Food Services Page):
- `store_pizza_chef.png` - Pizza Chef store logo (PNG, 292204 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/store_pizza_chef.png`
  - Usage: FoodServicesPage - Pizza stores list when "pizzas" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ed815c9d-d954-41df-945d-31772ddbc87f
  - Figma Node ID: 54933:41287
  - Format: PNG image

- `store_pizza_hut.png` - Pizza Hut store logo (PNG, 101183 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/store_pizza_hut.png`
  - Usage: FoodServicesPage - Pizza stores list when "pizzas" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/6479717e-e783-4417-bd24-ac4fd562c887
  - Figma Node ID: 54933:41309
  - Format: PNG image

- `store_pizza_slice.png` - Pizza Slice store logo (PNG, 47187 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/store_pizza_slice.png`
  - Usage: FoodServicesPage - Pizza stores list when "pizzas" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/9e5d35c9-bd6a-4226-ac75-e243e7d426c6
  - Figma Node ID: 54933:41374
  - Format: PNG image

- `store_dominos.png` - Domino's Pizza store logo (PNG, 346383 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/store_dominos.png`
  - Usage: FoodServicesPage - Pizza stores list when "pizzas" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/e196767f-002b-4348-b48d-9d4fc7a1c702
  - Figma Node ID: 54933:41341
  - Format: PNG image

- `store_pizza_fork_knife.png` - Pizza Fork Knife store logo (PNG, 43559 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/store_pizza_fork_knife.png`
  - Usage: FoodServicesPage - Pizza stores list when "pizzas" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/6fdfa05e-c131-4b12-80bd-59154453b02f
  - Figma Node ID: 54933:41330
  - Format: PNG image

- `store_pizza_green.png` - Pizza Green store logo (PNG, 816751 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/store_pizza_green.png`
  - Usage: FoodServicesPage - Pizza stores list when "pizzas" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/0bfa6ecf-f862-43d0-a63d-7194b1b95b15
  - Figma Node ID: 54933:41352
  - Format: PNG image

- `store_pizza_seventh.png` - Pizza Seventh store logo (PNG, 210552 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/store_pizza_seventh.png`
  - Usage: FoodServicesPage - Pizza stores list when "pizzas" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3f0d46f2-2d55-4c16-a315-f6be26efd458
  - Figma Node ID: 54933:41363
  - Format: PNG image

### Food Store Detail Page - Pizza Menu Item Images (Node 138:12137):
- `pizza_cheesy_margherita.png` - Cheesy Margherita Pizza image (PNG, 722374 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/pizza_cheesy_margherita.png`
  - Usage: FoodStoreDetailPage - Pizza menu item card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f2f3faa8-8ff0-47d5-9902-e22cf99b0e42
  - Figma Node ID: 138:12137
  - Format: PNG image

- `pizza_tandoori_paneer.png` - Tandoori Paneer Pizza image (PNG, 16103767 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/pizza_tandoori_paneer.png`
  - Usage: FoodStoreDetailPage - Pizza menu item card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/86f13c28-4723-4dcf-bae6-53b9f666add9
  - Figma Node ID: 138:12137
  - Format: PNG image

- `pizza_farmhouse_supreme.png` - Farmhouse Supreme Pizza image (PNG, 210258 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/pizza_farmhouse_supreme.png`
  - Usage: FoodStoreDetailPage - Pizza menu item card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/36133ef6-9964-41e0-bc42-87f57ef36c79
  - Figma Node ID: 138:12137
  - Format: PNG image

- `pizza_pepperoni_blast.png` - Pepperoni Blast Pizza image (PNG, 927915 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/pizza_pepperoni_blast.png`
  - Usage: FoodStoreDetailPage - Pizza menu item card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ff039888-3e70-42d6-b0a6-2e0478c21f47
  - Figma Node ID: 138:12137
  - Format: PNG image

- `pizza_chicken_tikka.png` - Chicken Tikka Pizza image (PNG, 2081661 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/pizza_chicken_tikka.png`
  - Usage: FoodStoreDetailPage - Pizza menu item card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/77c6fc33-2a40-4c3b-a4a5-71ceca42283e
  - Figma Node ID: 138:12137
  - Format: PNG image

- `pizza_mexican_green_wave.png` - Mexican Green Wave Pizza image (PNG, 730337 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/pizza_mexican_green_wave.png`
  - Usage: FoodStoreDetailPage - Pizza menu item card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f895368e-5904-4f48-b36d-3bcc33c16ed4
  - Figma Node ID: 138:12137
  - Format: PNG image

### Alcohol Age Verification Assets (Food Services Page):
- `alcohol_boy.png` - Alcohol age verification boy illustration (PNG, 26935 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/alcohol_boy.png`
  - Usage: FoodServicesPage - Age verification screen when "alcohol" category is selected
  - Original Figma URL: https://www.figma.com/api/mcp/asset/5ea690b1-872c-4212-8514-be6dcabfb6e7
  - Figma Node ID: 56728:71754
  - Format: PNG image

- `alcohol_check.png` - Alcohol age verification checkmark icon (PNG, 20460 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/alcohol_check.png`
  - Usage: FoodServicesPage - Age verification checklist items
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ec275480-932e-4d05-bef5-4b61d3521720
  - Figma Node ID: 56728:71757
  - Format: PNG image

- `alcohol_ellipse.png` - Alcohol age verification ellipse background (PNG, 258 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/services/alcohol_ellipse.png`
  - Usage: FoodServicesPage - Age verification illustration background (created programmatically instead)

### Order Now Dialog Assets (YourCartPage):
- `delivery_man.png` - Delivery man icon for pickup option (PNG, 18610 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/delivery_man.png`
  - Usage: OrderNowDialog - Pickup option icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b79aabc3-138a-48e5-bc43-090a4f01cdd9
  - Figma Node ID: 252:17247
  - Format: PNG image

- `delivery_bike.png` - Delivery bike icon for delivery option (PNG, 30710 bytes) ✅ DOWNLOADED

### Ecommerce Payment Success Page Assets:
- `ecommerce_payment_success_background.png` - Payment success background image with cart illustration (PNG, 3631493 bytes) ✅ DOWNLOADED
  - Location: `assets/images/payments/ecommerce_payment_success_background.png`
  - Usage: EcommercePaymentSuccessPage - Background with opacity overlay
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2857be54-532a-455a-ac0c-c0cd6307ac74
  - Figma Node ID: 252:18583
  - Format: PNG image

- `ecommerce_payment_success_illustration.png` - Payment success illustration with hot dog, confetti, and stars (PNG, 481283 bytes) ✅ DOWNLOADED
  - Location: `assets/images/payments/ecommerce_payment_success_illustration.png`
  - Usage: EcommercePaymentSuccessPage - Main success illustration
  - Original Figma URL: https://www.figma.com/api/mcp/asset/5aad3cd6-8e58-4db4-b14e-c6ddfecbe282
  - Figma Node ID: 252:18583
  - Format: PNG image

### Ecommerce Track Order Page Assets:
- `ecommerce_track_order_background.png` - Track order background image with cafe scene (PNG, 353161 bytes) ✅ DOWNLOADED
  - Location: `assets/images/payments/ecommerce_track_order_background.png`
  - Usage: EcommerceTrackOrderPage - Background image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c2bf7a75-a5ff-4f21-85c8-707aaa5f0189
  - Figma Node ID: 252:18766
  - Format: PNG image

- `siyaratan_cafe_1.png` - Siyaratan Cafe restaurant image 1 (PNG, 60784 bytes) ✅ DOWNLOADED
  - Location: `assets/images/payments/siyaratan_cafe_1.png`
  - Usage: EcommerceTrackOrderPage - Restaurant thumbnail image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/299b3e49-501f-465b-8280-5bd7a4fdb1cb
  - Figma Node ID: 252:18766
  - Format: PNG image

- `siyaratan_cafe_2.png` - Siyaratan Cafe restaurant image 2 (PNG, 36413 bytes) ✅ DOWNLOADED
  - Location: `assets/images/payments/siyaratan_cafe_2.png`
  - Usage: EcommerceTrackOrderPage - Restaurant image overlay
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2ad97efd-7291-4ffc-9cf6-9ed35b06a75f
  - Figma Node ID: 252:18766
  - Format: PNG image

- `vignesh_jain_profile.png` - Vignesh Jain profile image (PNG, 17910 bytes) ✅ DOWNLOADED
  - Location: `assets/images/payments/vignesh_jain_profile.png`
  - Usage: EcommerceTrackOrderPage - General Manager profile image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d58e44e9-6be3-46ec-9507-086c02e6d1e1
  - Figma Node ID: 252:18766
  - Format: PNG image
  - Location: `assets/images/food/delivery_bike.png`
  - Usage: OrderNowDialog - Delivery option icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/8c13b1f2-fb87-462b-9dd8-853d41890f85
  - Figma Node ID: 252:17242
  - Format: PNG image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/cb9a1a39-f3cd-4b55-b31b-ae3970fd38fa
  - Figma Node ID: 56727:73288
  - Format: PNG image (very small, using programmatic circle instead)

### Cart/Order Assets (YourCartPage):
- `cart_chicken_burger.png` - Chicken burger cart item image (PNG, 85277 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/cart_chicken_burger.png`
  - Usage: YourCartPage - Cart item card for "Chkn Ham Burger"
  - Original Figma URL: https://www.figma.com/api/mcp/asset/6cfde99f-1cbb-468c-bed1-7ccef4bde21f
  - Figma Node ID: 140:17219
  - Format: PNG image

- `cart_cheesy_pizza.png` - Cheesy Margherita Pizza cart item image (PNG, 127974 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/cart_cheesy_pizza.png`
  - Usage: YourCartPage - Cart item card for "Cheesy Margherita Pizza - 14""
  - Original Figma URL: https://www.figma.com/api/mcp/asset/367928a7-65af-4bbd-90f1-b78fe15c3578
  - Figma Node ID: 140:17238
  - Format: PNG image

- `cart_vanilla_milkshake.png` - Vanilla milkshake recently ordered item image (PNG, 4039492 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/cart_vanilla_milkshake.png`
  - Usage: YourCartPage - Recently Ordered section for "Vanilla Mik Shake"
  - Original Figma URL: https://www.figma.com/api/mcp/asset/088f141f-7b11-4671-9c61-d1a4baebc39e
  - Figma Node ID: 140:17269
  - Format: PNG image

- `cart_rainbow_cake.png` - Rainbow cake recently ordered item image (PNG, 9341934 bytes) ✅ DOWNLOADED
  - Location: `assets/images/food/cart_rainbow_cake.png`
  - Usage: YourCartPage - Recently Ordered section for "Rainbow Cake"
  - Original Figma URL: https://www.figma.com/api/mcp/asset/607ddc57-0944-4aab-85fd-948effbe6a25
  - Figma Node ID: 140:17374
  - Format: PNG image

## ProBiz Page Category Icons

- `category_food_beverages.svg` - Food & Beverages category icon (SVG) ✅ DOWNLOADED
  - Location: `assets/icons/pro_biz/category_food_beverages.svg`
  - Usage: ProBizPage - Food & Beverages category card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d060e611-c7c6-446d-8a7a-e68d07ebd6df
  - Figma Node ID: 353:10366 (Traced Image)
  - Format: SVG icon (formatted according to Rule 18)

- `category_grocery.svg` - Grocery category icon (SVG) ✅ DOWNLOADED
  - Location: `assets/icons/pro_biz/category_grocery.svg`
  - Usage: ProBizPage - Join Grocery category card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/a043a0a6-67d9-4b00-86c9-6166bc15bf7c
  - Figma Node ID: 353:10366 (Traced Image 1)
  - Format: SVG icon (formatted according to Rule 18)

- `category_shopping_store.svg` - Shopping Store category icon (SVG) ✅ DOWNLOADED
  - Location: `assets/icons/pro_biz/category_shopping_store.svg`
  - Usage: ProBizPage - Create Shopping Store category card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/4160ddde-011f-4eab-8a0f-8e71099efe4f
  - Figma Node ID: 353:10366 (Traced Image 5)
  - Format: SVG icon (formatted according to Rule 18)

- `category_it_service.svg` - IT Service Provider category icon (SVG) ✅ DOWNLOADED
  - Location: `assets/icons/pro_biz/category_it_service.svg`
  - Usage: ProBizPage - IT Service Provider category card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/dc449b3f-35ec-489d-ae61-4c7ad1fdc589
  - Figma Node ID: 353:10366 (Traced Image 2)
  - Format: SVG icon (formatted according to Rule 18)

- `category_home_service.svg` - Home Service Provider category icon (SVG) ✅ DOWNLOADED
  - Location: `assets/icons/pro_biz/category_home_service.svg`
  - Usage: ProBizPage - Home Service Provider category card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/44819e7d-c8d2-477a-a4ad-dcd5c80ef9a0
  - Figma Node ID: 353:10366 (Traced Image 4)
  - Format: SVG icon (formatted according to Rule 18)

- `category_job.svg` - Job Provider category icon (SVG) ✅ DOWNLOADED
  - Location: `assets/icons/pro_biz/category_job.svg`
  - Usage: ProBizPage - Job Provider category card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/86d1662d-7aca-4f30-a6b1-9d51e248ce57
  - Figma Node ID: 353:10366 (Traced Image 3)
  - Format: SVG icon (formatted according to Rule 18)

## Food Cuisine Menu Page Assets (2024-12-XX)

- `food_header_bg.png` - Food header background image ✅ DOWNLOADED
  - Location: `assets/images/food/food_header_bg.png`
  - Usage: FoodCuisineMenuPage - Header background
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2396e703-6bbe-459d-a5cb-f9988e09df95
  - Figma Node ID: 55134:53999
  - Format: PNG

- `menu_item_bg.png` - Menu item card background ✅ DOWNLOADED
  - Location: `assets/images/food/menu_item_bg.png`
  - Usage: FoodCuisineMenuPage - Menu item card background
  - Original Figma URL: https://www.figma.com/api/mcp/asset/9fb61c40-8302-4fef-b398-3b0ba61d0481
  - Figma Node ID: 487:10805
  - Format: PNG

- `menu_paneer_butter_masala.png` - Paneer Butter Masala dish image ✅ DOWNLOADED
  - Location: `assets/images/food/menu_paneer_butter_masala.png`
  - Usage: FoodCuisineMenuPage - Menu item image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/4871e5eb-eb61-4c98-8b6d-0990145b3301
  - Figma Node ID: 487:10800
  - Format: PNG

- `menu_veg_samosa.png` - Veg Samosa dish image ✅ DOWNLOADED
  - Location: `assets/images/food/menu_veg_samosa.png`
  - Usage: FoodCuisineMenuPage - Menu item image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/530f12da-4738-4e84-874f-4c8f892e0e80
  - Figma Node ID: 487:10809
  - Format: PNG

- `menu_gulab_jamun.png` - Gulab Jamun dish image ✅ DOWNLOADED
  - Location: `assets/images/food/menu_gulab_jamun.png`
  - Usage: FoodCuisineMenuPage - Menu item image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2022471e-579c-486d-a4a0-ab0b9d59c00d
  - Figma Node ID: 487:10827
  - Format: PNG

- `menu_jeera_rice.png` - Jeera Rice dish image ✅ DOWNLOADED
  - Location: `assets/images/food/menu_jeera_rice.png`
  - Usage: FoodCuisineMenuPage - Menu item image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/452d3983-3e1f-42ae-963e-37bf7dd23a83
  - Figma Node ID: 487:10818
  - Format: PNG

- `menu_roti_pack.png` - Roti Pack dish image ✅ DOWNLOADED
  - Location: `assets/images/food/menu_roti_pack.png`
  - Usage: FoodCuisineMenuPage - Menu item image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ab47d7c7-9087-45b9-9b7c-5448becc7703
  - Figma Node ID: 487:10836
  - Format: PNG

## Restaurant View Page Assets (2024-12-XX)

### Carousel Images
- `restaurant_carousel_1.png` - Restaurant carousel image 1 ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/restaurant_carousel_1.png`
  - Usage: FoodRestaurantViewPage - Carousel image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c6e4c1df-0e2a-496c-9de6-87d09eea7ada
  - Figma Node ID: 257:20127
  - Format: PNG
  - Size: 1035600 bytes

- `restaurant_carousel_2.png` - Restaurant carousel image 2 ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/restaurant_carousel_2.png`
  - Usage: FoodRestaurantViewPage - Carousel image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/8fe50980-067d-4f87-b3b7-e8c40d878d01
  - Figma Node ID: 257:20127
  - Format: PNG
  - Size: 58079 bytes

- `restaurant_carousel_3.png` - Restaurant carousel image 3 ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/restaurant_carousel_3.png`
  - Usage: FoodRestaurantViewPage - Carousel image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/14714f8c-1e5a-4e8e-82bd-8488c67e3489
  - Figma Node ID: 257:20127
  - Format: PNG
  - Size: 77077 bytes

### Menu Item Images
- `menu_paneer_butter_masala.png` - Paneer Butter Masala menu item ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_paneer_butter_masala.png`
  - Usage: FoodRestaurantViewPage - Menu item image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/f7589de3-c7be-4702-a483-b14bc08ba93c
  - Figma Node ID: 257:20231
  - Format: PNG
  - Size: 130870 bytes

- `menu_veg_samosa.png` - Veg Samosa menu item ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_veg_samosa.png`
  - Usage: FoodRestaurantViewPage - Menu item image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d11148f4-0860-4c23-b40f-5e79bed8739f
  - Figma Node ID: 257:20241
  - Format: PNG
  - Size: 2232357 bytes

- `menu_jeera_rice.png` - Jeera Rice menu item ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_jeera_rice.png`
  - Usage: FoodRestaurantViewPage - Menu item image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/bde08073-245b-4039-bf18-753c08a2e8d1
  - Figma Node ID: 257:20251
  - Format: PNG
  - Size: 1969435 bytes

- `menu_gulab_jamun.png` - Gulab Jamun menu item ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_gulab_jamun.png`
  - Usage: FoodRestaurantViewPage - Menu item image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/795914da-a6d6-46c5-8229-bd19d6ba14bf
  - Figma Node ID: 257:20260
  - Format: PNG
  - Size: 120757 bytes

- `menu_roti_pack.png` - Roti Pack menu item ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_roti_pack.png`
  - Usage: FoodRestaurantViewPage - Menu item image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/940b402a-277b-4c3a-a928-66287eb9bea0
  - Figma Node ID: 257:20269
  - Format: PNG
  - Size: 758086 bytes

### Menu Item Background
- `menu_item_bg.png` - Menu item background ✅ DOWNLOADED
  - Location: `assets/images/food/menu_item_bg.png`
  - Usage: FoodRestaurantViewPage - Menu item card background
  - Original Figma URL: https://www.figma.com/api/mcp/asset/68b8e7f0-0863-4472-8284-3ce512f35e26
  - Figma Node ID: 257:20230
  - Format: PNG
  - Size: 1087 bytes

## Food Truck Success Page Assets (2024-12-XX)

### Food Truck Image
- `food_truck_success_image.png` - Food truck success page image ✅ DOWNLOADED
  - Location: `assets/images/food/services/food_truck_success_image.png`
  - Usage: FoodTruckSuccessPage - Main food truck image and background
  - Original Figma URL: https://www.figma.com/api/mcp/asset/fc2458d8-409c-4364-9111-5fb4b3ed70e8
  - Figma Node ID: 279:23937
  - Format: PNG
  - Size: 389496 bytes

## Food Truck What Happens Next Page Assets (2024-12-XX)

### Background Image
- **Asset Name**: Food Truck What Happens Next Background
- **Local Path**: `assets/images/food/food_truck_what_happens_next_background.png`
- **Usage**: Background image for the "What Happens Next?" page after food truck booking
- **Original Figma URL**: https://www.figma.com/api/mcp/asset/8782edd5-6510-4281-952b-1fb0b625b6c0
- **Figma Node ID**: 279:23958
- **Format**: PNG
- **Size**: 3631493 bytes
- **Note**: Logo uses existing app logo (`assets/images/logo_ellipse.webp`) as per user request, not downloaded from Figma

## Restaurant Profile Page Assets (2025-01-XX)

### Hero Images
- `restaurant_header_image_1.png` - Restaurant profile header image 1 ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/restaurant_header_image_1.png`
  - Usage: RestaurantProfilePage - Header carousel image 1
  - Original Figma URL: https://www.figma.com/api/mcp/asset/42b84f66-0539-4e68-863f-199dc6f4b307
  - Figma Node ID: 55926:66828
  - Format: PNG
  - Size: 1035600 bytes

- `restaurant_header_image_2.png` - Restaurant profile header image 2 ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/restaurant_header_image_2.png`
  - Usage: RestaurantProfilePage - Header carousel image 2
  - Original Figma URL: https://www.figma.com/api/mcp/asset/1472f652-abe4-43fe-a082-1d342fa82622
  - Figma Node ID: 55926:66828
  - Format: PNG
  - Size: 58079 bytes

### Menu Item Images
- `menu_item_burger_1.png` - Burger Ferguson menu item ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_item_burger_1.png`
  - Usage: RestaurantProfilePage - Menu item card image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/514d018f-83f2-4d1e-9f1a-fb7322811b59
  - Format: PNG
  - Size: 1524929 bytes

- `menu_item_burger_2.png` - Rockin' Burgers menu item ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_item_burger_2.png`
  - Usage: RestaurantProfilePage - Menu item card image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ff7819a8-597c-4e02-8365-c06dc4fba305
  - Format: PNG
  - Size: 122243 bytes

- `menu_item_pizza_1.png` - Meat Pizza menu item 1 ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_item_pizza_1.png`
  - Usage: RestaurantProfilePage - Menu item card image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/8022912e-0e39-42f2-9eb4-3182302cd834
  - Format: PNG
  - Size: 403630 bytes

- `menu_item_pizza_2.png` - Meat Pizza menu item 2 ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_item_pizza_2.png`
  - Usage: RestaurantProfilePage - Menu item card image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ac026172-4348-4318-9c32-fbb2f9bc1c8f
  - Format: PNG
  - Size: 2344440 bytes

- `menu_item_sandwich_1.png` - Chkn Sandwich menu item ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_item_sandwich_1.png`
  - Usage: RestaurantProfilePage - Menu item card image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/54076a8e-6655-4f5b-8fd5-9784d7462950
  - Format: PNG
  - Size: 140914 bytes

- `menu_item_sandwich_2.png` - Veg Sandwich menu item ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_item_sandwich_2.png`
  - Usage: RestaurantProfilePage - Menu item card image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d4c784fd-1308-438e-8e8a-13562db9b3b1
  - Format: PNG
  - Size: 3436891 bytes

- `menu_item_sandwich_3.png` - Corn Sandwich menu item ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_item_sandwich_3.png`
  - Usage: RestaurantProfilePage - Menu item card image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/91165b9c-db09-46d7-9c82-16eedb0f3e87
  - Format: PNG
  - Size: 356157 bytes

- `menu_item_dal_makhani.png` - Dal Makhani menu item ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_item_dal_makhani.png`
  - Usage: RestaurantProfilePage - Menu item card image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/dd0d4142-6dbe-4fe2-a3cb-c506d8a48b31
  - Format: PNG
  - Size: 157448 bytes

- `menu_item_kadai_paneer.png` - Kadai Paneer menu item ✅ DOWNLOADED
  - Location: `assets/images/food/restaurant_view/menu_item_kadai_paneer.png`
  - Usage: RestaurantProfilePage - Menu item card image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/bcfca96a-fb5b-47fd-9bd4-31b9e32d261d
  - Format: PNG
  - Size: 43422 bytes

### Restaurant Profile Icons
- `restaurant_back_arrow.svg` - Back arrow icon ✅ DOWNLOADED
  - Location: `assets/icons/food/restaurant_back_arrow.svg`
  - Usage: RestaurantProfilePage - Back button icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/9ad13654-b0b1-4d6e-a9ce-8fc8e0ace748?format=svg
  - Format: SVG
  - Size: 495 bytes

- `restaurant_star_icon.svg` - Star rating icon ✅ DOWNLOADED
  - Location: `assets/icons/food/restaurant_star_icon.svg`
  - Usage: RestaurantProfilePage - Rating display icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/1a24bccb-c488-4cfd-84cb-157896ac21a5?format=svg
  - Format: SVG
  - Size: 910 bytes

- `restaurant_location_icon.svg` - Location icon ✅ DOWNLOADED
  - Location: `assets/icons/food/restaurant_location_icon.svg`
  - Usage: RestaurantProfilePage - Distance display icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/3dccc3dd-e71c-4512-a1ba-17ffde64e81c?format=svg
  - Format: SVG
  - Size: 969 bytes

- `restaurant_clock_icon.svg` - Clock icon ✅ DOWNLOADED
  - Location: `assets/icons/food/restaurant_clock_icon.svg`
  - Usage: RestaurantProfilePage - Delivery time display icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/be3a3e1b-abfd-4041-b045-88ba1426b474?format=svg
  - Format: SVG
  - Size: 657 bytes

- `restaurant_search_icon.svg` - Search icon ✅ DOWNLOADED
  - Location: `assets/icons/food/restaurant_search_icon.svg`
  - Usage: RestaurantProfilePage - Search bar icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/a3cd2134-73c8-472e-92c2-0f919ee936ed?format=svg
  - Format: SVG
  - Size: 944 bytes

- `restaurant_mic_icon.svg` - Microphone icon ✅ DOWNLOADED
  - Location: `assets/icons/food/restaurant_mic_icon.svg`
  - Usage: RestaurantProfilePage - Voice search icon
  - Original Figma URL: https://www.figma.com/api/mcp/asset/2686fe24-6d9d-4941-9764-ec72925b33c4?format=svg
  - Format: SVG
  - Size: 1596 bytes

## Open Cart Page Assets (2024-12-XX)

### Shopping Cart Icon
- **Asset Name**: Shopping Cart Icon
- **Local Path**: `assets/images/orders/shopping_cart_icon.png`
- **Usage**: OpenCartPage - Header background decorative icon
- **Original Figma URL**: https://www.figma.com/api/mcp/asset/13a6854f-8f71-48db-978d-7d854bc72e0a
- **Figma Node ID**: 264:20328
- **Format**: PNG
- **Size**: 11654 bytes

## Notifications Page Icons (2025-01-XX)

### Header Icons
- `notifications_back_arrow.svg` - Back arrow icon for notifications page header ✅ DOWNLOADED
  - Location: `assets/icons/notifications_back_arrow.svg`
  - Usage: NotificationsPage - Header back button
  - Original Figma URL: https://www.figma.com/api/mcp/asset/6c5e9167-d71e-453b-801b-f2b1be2b77d9
  - Format: SVG
  - Size: 336 bytes

- `notifications_settings.svg` - Settings icon for notifications page header ✅ DOWNLOADED
  - Location: `assets/icons/notifications_settings.svg`
  - Usage: NotificationsPage - Header settings button
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ac77ba73-ee25-47ab-b641-9dc64386c6f2
  - Format: SVG
  - Size: 2863 bytes

### Notification Type Icons
- `notifications_order.svg` - Order notification icon ✅ DOWNLOADED
  - Location: `assets/icons/notifications_order.svg`
  - Usage: NotificationsPage - Order notification items
  - Original Figma URL: https://www.figma.com/api/mcp/asset/58b2e038-8b22-47d0-ab51-d93d75895e87
  - Format: SVG
  - Size: 1172 bytes

- `notifications_offer.svg` - Offer notification icon ✅ DOWNLOADED
  - Location: `assets/icons/notifications_offer.svg`
  - Usage: NotificationsPage - Special offer notification items
  - Original Figma URL: https://www.figma.com/api/mcp/asset/80231e9d-e5f9-45e2-ab25-79e190ccb213
  - Format: SVG
  - Size: 1701 bytes

- `notifications_account.svg` - Account notification icon ✅ DOWNLOADED
  - Location: `assets/icons/notifications_account.svg`
  - Usage: NotificationsPage - Account update notification items
  - Original Figma URL: https://www.figma.com/api/mcp/asset/b331fca3-8531-45e4-b50d-6b4e0930f052
  - Format: SVG
  - Size: 1161 bytes

- `notifications_delivery.svg` - Delivery notification icon ✅ DOWNLOADED
  - Location: `assets/icons/notifications_delivery.svg`
  - Usage: NotificationsPage - Delivery notification items
  - Original Figma URL: https://www.figma.com/api/mcp/asset/c0c0aab9-1f53-4198-b5b4-461f7f3f1a9c
  - Format: SVG
  - Size: 1244 bytes

- `notifications_payment_error.svg` - Payment error notification icon ✅ DOWNLOADED
  - Location: `assets/icons/notifications_payment_error.svg`
  - Usage: NotificationsPage - Payment error notification items
  - Original Figma URL: https://www.figma.com/api/mcp/asset/e0609786-236d-4f6e-a323-d49a38a42bef
  - Format: SVG
  - Size: 1299 bytes

- `id_card_back_preview.png` - ID Card Back Preview Image ✅ DOWNLOADED
  - Location: `assets/images/food/services/id_card_back_preview.png`
  - Usage: IdCardReviewPage - Back side preview image
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d10bbb26-a36c-461d-9b3f-e5640490d28f
  - Format: PNG
  - Size: 172155 bytes

- `id_card_selfie_preview.png` - ID Card Selfie Preview Image ✅ DOWNLOADED
  - Location: `assets/images/food/services/id_card_selfie_preview.png`
  - Usage: IdCardSelfiePage - Selfie preview image in circular frame
  - Original Figma URL: https://www.figma.com/api/mcp/asset/bd1d03a3-14c7-4980-951f-1481a411f184
  - Format: PNG
  - Size: 45346 bytes

## Mobiles & Accessories Page Product Images (2025-01-XX)

- `iphone_15_128gb_blue.png` - iPhone 15 128GB Blue Product Image ✅ DOWNLOADED
  - Location: `assets/images/shopping/iphone_15_128gb_blue.png`
  - Usage: MobilesAccessoriesPage - iPhone 15 product card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/d0acad98-498f-41e0-8277-082d921ad64f
  - Format: PNG
  - Size: 155986 bytes

- `samsung_galaxy_s23_ultra.png` - Samsung Galaxy S23 Ultra Product Image ✅ DOWNLOADED
  - Location: `assets/images/shopping/samsung_galaxy_s23_ultra.png`
  - Usage: MobilesAccessoriesPage - Samsung Galaxy S23 Ultra product card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/0e5c0d66-f5c7-40b9-89bf-818bb2a93782
  - Format: PNG
  - Size: 676587 bytes

- `oneplus_nord_ce3_lite.png` - OnePlus Nord CE 3 Lite Product Image ✅ DOWNLOADED
  - Location: `assets/images/shopping/oneplus_nord_ce3_lite.png`
  - Usage: MobilesAccessoriesPage - OnePlus Nord CE 3 Lite product card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/8dbc02e3-dec8-424c-bf5f-29c64e4ed1a9
  - Format: PNG
  - Size: 241978 bytes

- `realme_buds_t300.png` - Realme Buds T300 Product Image ✅ DOWNLOADED
  - Location: `assets/images/shopping/realme_buds_t300.png`
  - Usage: MobilesAccessoriesPage - Realme Buds T300 product card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/a2ad2901-5683-4bec-b128-5239aba22fcf
  - Format: PNG
  - Size: 334762 bytes

- `mi_power_bank_10000mah.png` - Mi Power Bank 10000mAh Product Image ✅ DOWNLOADED
  - Location: `assets/images/shopping/mi_power_bank_10000mah.png`
  - Usage: MobilesAccessoriesPage - Mi Power Bank product card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/ea070941-7bd3-48d1-8aec-4a4799814863
  - Format: PNG
  - Size: 679384 bytes

- `spigen_tough_armor_case.png` - Spigen Tough Armor Case Product Image ✅ DOWNLOADED
  - Location: `assets/images/shopping/spigen_tough_armor_case.png`
  - Usage: MobilesAccessoriesPage - Spigen Tough Armor Case product card
  - Original Figma URL: https://www.figma.com/api/mcp/asset/27f1cccf-9faa-407f-bef8-f38ebad084a4
  - Format: PNG
  - Size: 1167198 bytes

