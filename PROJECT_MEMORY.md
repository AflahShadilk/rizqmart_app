# Rizq Mart 2.0 — UI/UX Project Memory

> Permanent working instructions, module backlog and handover record for Claude, Codex, Cursor, or any other coding agent working on Rizq Mart. Keep this file in the repository root and update it as development progresses.

**Repository:** https://github.com/AflahShadilk/rizqmart_app  
**Scope:** Flutter customer application — UI, UX, navigation and related integration changes.  
**Baseline:** previously inspected `main` branch file tree and navigation sources. Confirm the actual working branch and file paths before modifying code.  
**Current status:** M01–M07 are MERGED (M05 interim flat-category scope; hierarchy BLOCKED on data/admin approval); M08 is VERIFIED on `ui/m08-payment-wallet` (PR pending merge into the integration branch). Android, live-service and release certification remain outstanding.
**AI backend:** Existing Gemini/Cook Tonight functionality must remain intact. New AI features belong to a separate implementation phase, unless an explicitly approved module requires them.

---

## 1. Instructions for every AI coding agent

Read this entire file first. Treat the progress table and handover log as the starting point, but verify them against Git and the actual code. This file is a living project memory, not a replacement for reading source code.

1. Run `git status --short --branch` and identify the correct branch. Check uncommitted user changes; never discard, stash, overwrite or reset them without permission.
2. Read the latest handover entry, active module, acceptance criteria and relevant source files. Inspect existing architecture, widgets, state management and dependencies before writing anything.
3. Work on **one module at a time**. Identify exact files to change, existing functionality to preserve, and any necessary cross-module dependencies. Implement the requested module instead of rewriting the whole app.
4. Reuse the existing code where practical. Do not repeat a completed module merely because a different AI agent is now working on the project.
5. Test the module, fix regressions, update this file with actual results, and follow the Git workflow below. Never claim a test passed if it was not run.
6. When the module is finished, report the changed files, functionality, verification results, outstanding issues and next module. If blocked, record why and what must happen next.

### Coding style (mandatory)

Write straightforward, maintainable code like a competent mid-level Flutter developer. Follow Dart conventions and the existing project's naming and formatting patterns.

- Prefer simple, readable code and meaningful identifiers over clever abstractions, excessive generics or unnecessarily complex patterns.
- Keep current Clean Architecture, BLoC/Cubit, GetIt dependency injection, repository/use-case/data-source layers, `Either`/failure handling where present, and Firebase integration. Do not introduce another state management library or competing navigation system without approval.
- Keep existing folder and file naming conventions, even where historical naming is inconsistent. Do not mass-rename files or reorganise the entire project for cosmetic reasons.
- Keep widgets small enough to understand; extract substantial repeated or logically independent UI into widgets. Do not create a class or file for every tiny visual element.
- Place new feature-specific widgets in that page's existing `widget/` or `widgets/` directory. If neither exists, create `widgets/` inside the feature folder. Do not create parallel widget folders for the same feature. Cross-feature reusable widgets belong in the existing shared presentation widgets directory.
- Preserve existing BLoC events, states, constructor parameters, use cases, data models and route contracts unless the current module explicitly requires a compatible change. Update every affected caller when changes are necessary.
- Use `const` where useful, safe null handling, proper controller/subscription disposal, mounted checks after asynchronous calls, and focused rebuilds.
- Add comments **only** where a non-obvious decision, constraint or business rule needs explanation. No comments restating code, decorative comment banners, AI-generated commentary, or excessive docstrings.
- Use existing theme tokens and component conventions; avoid hardcoded colours, repeated text styles and repeated layout constants. No unused imports, dead code, placeholder actions or mock data in production.
- Follow `dart format` and the project's analyzer/lint configuration. Do not silence diagnostics simply to make analysis appear clean.
- Avoid new packages unless clearly needed. Record the reason, compatibility impact and changed dependency files. Never upgrade all packages as part of a UI change.
- Never expose secrets, Gemini keys, payment credentials, personal information or signing configuration. Do not change app ID, Firebase project, release signing or production rules as an incidental UI task.

### Existing directory conventions

```text
lib/
  core/
    constant/
    error/
    theme/
  di/
  features/
    data/
      data_source/
      model/
      repository/
      error/
    domain/
      entities/
      repositories/
      usecase/
      utils/
    presentation/
      bloc/
      cubits/
      pages/
        auth/
        onboarding/
        main/
          dashboard/
          explore/
          navbar/
          product_details/
          wishlist/
          cart/
          address/
          payment/
          order/
          chat/
          profile/
          wallet/
          cook_tonight/
      routes/
      widgets/
```

Keep new code in the relevant existing location. New UI-only files should normally remain in presentation. Do not move business calculations into widgets.

---

## 2. Design direction (shared across modules)

**Brand:** Rizq Mart. Premium, modern grocery commerce with an AI-ready identity. Original design; borrow useful interaction patterns, not the exact visual identity of Amazon, Blinkit, Zepto or Instamart.

| Token | Proposed value |
|---|---|
| Primary / deep green | `#194D37` |
| Accent green | `#34A853` |
| Light background | `#F6F8F4` |
| Light surface | `#FFFFFF` |
| Offer accent | `#F5B942` |
| Light primary text | `#17231C` |
| Light secondary text | `#68766E` |
| Error | `#D64545` |
| Dark background | `#101713` |
| Dark surface | `#1C2921` |

These are proposed tokens, not a mandate to sacrifice contrast. Define dark-mode foregrounds, disabled states, outlines and semantic colours centrally. Choose one font (Plus Jakarta Sans or Manrope) after checking existing font assets and dependencies; use reliable bundled/fallback fonts. Keep existing logo unless explicitly redesigning it.

- Material 3, 8-point spacing rhythm (4/8/12/16/24/32), restrained corner radii (12–24), subtle borders, minimal shadows, consistent outlined icons.
- Compact product cards, real product photography, clear pricing, prominent action hierarchy, purposeful motion. Avoid excessive gradients, floating cards and decorative clutter.
- Mobile-first; adapt layouts to small devices, landscape, tablets and larger screens. Support text scaling, screen-reader labels, logical focus order, adequate contrast and touch targets (aim for 48 dp).
- Maintain light and dark mode, safe areas, keyboard behaviour, and readable loading/empty/error/offline/success states.
- Use one reusable product-card system, variant selector, quantity control, status chip and action styling across modules; do not duplicate them unnecessarily.
- Do not fabricate discounts, delivery time, ratings, inventory, product counts or order status. Display only real information or explicitly labelled estimates.

## 2A. Modern, classy and smooth design specification (v2.1 polish)

Added 2026-12-12 at the owner's request ("entire app looking modern and classy... and smoother"). This section is the reference for how every page must look and behave from now on. It refines section 2; where they differ, this section wins. It applies the same truth rules: no invented discounts, ratings, delivery times, stock, counts or claims.

> Owner's local work: the owner's own laptop clone has uncommitted design-system work on a local `redesign` branch (`lib/core/theme/design_tokens.dart`, `lib/features/presentation/widgets/core/`, edits to `app_colors.dart` and `theme_cubit.dart`). It is not on GitHub. Before starting M14, ask the owner whether to merge those tokens in, so two token systems are not created.

### 2A.1 Visual language: "quiet premium grocery"

The feel is calm, fresh and confident, like a premium neighbourhood grocer: plenty of white space, real product photos as the hero, one strong brand green, a warm gold reserved for offers, and very little decoration.

| Element | Rule |
|---|---|
| Colour | Deep green `#194D37` for primary actions and selected states only. Gold `#F5B942` only for genuine offers and the Rizq AI accent. Everything else is neutral surfaces and text. Never more than one filled primary button per screen area. |
| Backgrounds | Page background is the soft off-white (`#F6F8F4` light / `#101713` dark); content sits on white (or dark surface) cards. No gradients on content areas; one subtle gradient is allowed only on the Rizq AI hero and the Home welcome banner. |
| Cards | Radius 16, 1 px `outlineVariant` border, elevation 0. Shadows only on things that float (bottom bars, sheets, FAB): one soft shadow, blur 16, opacity ≤ 8%. |
| Typography | Manrope throughout. Page titles `headlineSmall` w700; section titles `titleLarge` w700; card titles `titleSmall` w600; prices `titleMedium` w700 with tabular figures; secondary text `bodySmall` in `onSurfaceVariant`. Maximum three text sizes per card. Since M15 the app bundles static Manrope files (Regular 400, Medium 500, SemiBold 600, Bold 700, ExtraBold 800). The old `Manrope.ttf` was a variable font, which Flutter drew at one thin weight, so every "bold" title looked thin. |
| Spacing | 4/8/12/16/24/32 only. Page padding 16 (phones), 24 (tablets). 24 between sections, 12 between cards, 8 inside dense rows. |
| Icons | Material Symbols "rounded" style everywhere, outlined when inactive and filled when selected, one size per context (20 in cards, 24 in bars). |
| Imagery | Real product photos on a light neutral tile, `BoxFit.cover`, square in grids, 96 px square in lists, 4:3 or square gallery on details. Initials fallback for missing photos (never a broken icon). |
| Buttons | Primary: filled, height 52, radius 14, full width in bottom bars. Secondary: tonal or outlined, height 44. Text buttons only for "See all" and inline links. Every icon-only button has a tooltip. |
| Chips | Filter and category chips 36 high, radius 18, outlined when off, tonal-green filled with a check when on. |
| Status | One `StatusChip` style: tonal background + coloured text (success green, warning amber, error red, info blue, neutral grey). Used for stock, order status, payment status and coupon validity. |
| Dark mode | Same layout; surfaces step up in lightness instead of using shadows; photos keep a light tile behind them so packaging does not disappear. |

### 2A.2 Motion and smoothness rules (apply to every page)

Smooth means 60 fps scrolling on a mid-range Android phone (the owner's OPPO CPH2707 is the reference device) and no visual jumps.

1. **Lazy lists only.** Any list that can exceed one screen uses `ListView.builder`, `SliverList` or `SliverGrid`; never build all items in a `Column`. Long pages (Home, product details, checkout) are a `CustomScrollView` of slivers.
2. **Images.** Always through `ProductImage` (cached, decoded at the drawn size in physical pixels, 150 ms fade-in, no fade-out, flat tinted placeholder; no shimmer per image). Hero photos on details use the same cache key as the card so opening a product shows the photo instantly.
3. **Preload.** Lists set `cacheExtent` ≈ one screen (800). Product details pre-caches the next gallery photo.
4. **Repaint isolation.** Each product card or row sits in a `RepaintBoundary`; animated widgets (loading indicators, AI animation, carousels) are isolated the same way.
5. **Narrow rebuilds.** Use `BlocSelector`/`buildWhen` so a cart change rebuilds only the affected card's button and the cart badge, not the page. Do not wrap whole scroll views in a `BlocBuilder`.
6. **Skeletons, not spinners,** for first page loads: one static skeleton of the real layout (cards/rows), shown at most once; refreshes keep the old content visible with a thin progress bar.
7. **Motion vocabulary:** 200 ms ease-out for state changes (selection, quantity, chip), 300 ms for page transitions (Material shared-axis horizontal for drill-down, fade-through between tabs), container transform for product card → details where supported. Respect "reduce motion" (`MediaQuery.disableAnimations`).
8. **Haptics:** light haptic on add to cart, quantity change and wishlist toggle.
9. **Performance check per module:** run `flutter run --profile` on the reference phone, scroll each changed list for 10 seconds with the performance overlay, and record worst frame times in the handover. Target: no frame over 16 ms during normal scrolling after images are cached.

### 2A.3 Shared components (build once, use everywhere)

| Component | Description |
|---|---|
| `ProductCard` (grid) | Done in M13. Square photo; offer badge top-left only for a real discount; wishlist bubble top-right; brand (muted), name (2 lines), pack size · rating (only real reviews), price + struck MRP, stock note only when it matters (Out of stock / Only N left / unavailable), full-width add control. Next step (M14): replace the outlined "Add" with the new `AddToCartControl` below. |
| `ProductListTile` (list) | Done in M13. 96 px photo left, details centre, wishlist right, add control under the price. |
| Grid / list toggle | Done in M13 (`ProductLayoutToggle`, saved on the device). M14 adds it to Explore and category product lists and the wishlist. |
| `AddToCartControl` (new, M14) | One control for cards, lists and details. Idle: compact filled pill "Add" with a plus icon (40 high on cards, 52 on details). After adding it morphs (200 ms) into a stepper `– 2 +` in the same pill, green filled, with the count animating. Disabled states read "Out of stock" / "Unavailable". Shows a small spinner inside the pill while the cart confirms; never reports success before the cart stream confirms. |
| `StickyPurchaseBar` (new, M14) | Bottom bar for product details: left side shows price for the chosen quantity and pack size, right side is the 52 px `AddToCartControl`; when the item is in the cart it shows "In cart · View cart". Elevated surface with one soft top shadow, safe-area padding. |
| `SectionHeader` | Title (`titleLarge`), optional subtitle, optional trailing action ("See all" or the layout toggle). Same on every page. |
| `PriceText` | Price with ₹, two decimals only when not whole (₹90 vs ₹89.50), struck MRP, "You save ₹X" only when a real discount exists. |
| `StatusChip`, `EmptyState`, `ErrorState`, `SkeletonList`, `SkeletonGrid` | One style each, used everywhere instead of ad-hoc text. |
| `AppBottomSheet` | Radius 24 top, drag handle, title row with close button, max 85% height, scrolls inside. Used for filters, sort, variant pickers, coupons and address pickers. |

### 2A.4 Page-by-page specification

Each page lists: layout, what makes it modern/classy, smoothness work, and states. "Keep" means existing behaviour verified in M01–M12 must not change.

**Splash** (`onboarding/splash_screen.dart`): centred logo on the brand green, wordmark fades in (300 ms), no spinner unless start-up takes over 1.5 s. Native splash colour must match, so there is no white flash. Keep the routing logic.

**Onboarding** (`onboarding/welcome1.dart`): full-bleed illustration or product photography on the top 55%, title (`headlineSmall`) and one-line text, animated page dots, Skip top-right, primary "Next / Get started" full width at the bottom. Slides: fresh groceries, fast checkout, Rizq AI. Swipe and button both work. No invented claims (no "10-minute delivery").

**Sign in / Sign up / Forgot password** (`auth/`): logo small at top, `headlineSmall` greeting, filled text fields (radius 14, no heavy borders, label above), inline validation messages, password show/hide, primary button full width, "Continue with Google" as an outlined button with the official G mark, secondary links as text buttons. Keyboard-safe scroll; the primary button stays visible above the keyboard. Keep existing validators and flows.

**Main shell / bottom navigation** (`navbar/`): Material 3 `NavigationBar`, 5 destinations (Home, Explore, Rizq AI, Cart, Account), outlined icons that fill when selected, green pill indicator, real cart count badge. Rizq AI uses a gold-accented sparkle icon but the same height as the others (no floating bump). Hide on focused flows (details, checkout, auth, order details, chat). Tab switches use fade-through and preserve scroll.

**Home** (`dashboard/`): `CustomScrollView` with slivers:
1. Collapsing top bar: delivery location (tap to change), wishlist and notification icons with real badges; search field pins under the status bar on scroll.
2. Welcome banner: one calm card ("Your everyday shop") with a product photo collage, not a gradient blob; one tonal button to Explore.
3. Category strip: horizontal circular photos with labels (from real categories), 72 px.
4. Rizq AI card: compact, gold sparkle, "What's for dinner?" with a "Try Cook Tonight" button.
5. Offers: horizontally scrolling coupon cards with snap, only real active coupons; hide the section when there are none.
6. "Shop groceries" `SectionHeader` with the grid/list toggle and See all, then the products as a `SliverGrid`/`SliverList` (M13 built the toggle, the cards and the image fixes; M14 moves Home to slivers and shows the full catalogue lazily instead of 8 items).
States: skeleton on first load; pull to refresh keeps old content; empty and offline states use `EmptyState`/`ErrorState`.

**All products / See all** (`see_all_page.dart`): app bar with title, count ("24 products") and the layout toggle; sort chip row (Relevance, Price low–high, Price high–low, Discount) using only real fields; lazy grid/list. Done in M13 except the sort row (M14).

**Notifications** (`notifications_page.dart`): grouped by Today / Earlier, unread rows have a green dot and slightly bolder title, swipe to mark read, tap opens the target. Empty state with a bell illustration.

**Explore** (`explore/`): search field at top; when not searching, a 3-column grid of category tiles (photo, name, product count only if real). Category page: left sidebar 84 px wide (photo + label, green selected bar), right side sticky header with category name and filter/sort chips, then lazy product grid/list with the same toggle. Filter bottom sheet uses `AppBottomSheet` with sections, "Clear" and "Show N products" (real count). Subcategory chips stay hidden until the data exists (M05 blocker).

**Product details** (`product_details/`): the owner said the Add to cart button does not look modern; this page gets the most attention.
- Layout: `CustomScrollView`. Full-width square photo gallery with page dots and pinch-to-zoom on tap (opens a full-screen viewer); back and wishlist/share icons float over the photo in 40 px circular surfaces.
- Content card overlaps the photo by 16 px with a 24 radius top: brand (muted), name (`headlineSmall`), rating row only with real reviews (tap scrolls to reviews), price block (`PriceText` large, struck MRP, "You save ₹X" chip when real), stock `StatusChip`.
- Pack sizes: horizontal selectable cards (unit, price, "Out of stock" greyed) instead of plain chips.
- Offers: real coupons that apply, collapsible.
- Description: first 4 lines with "Read more".
- Reviews: summary (average, count, bar chart from real reviews), 2 latest reviews, "See all N reviews".
- Bottom: `StickyPurchaseBar` (price for the selected quantity on the left, `AddToCartControl` on the right). When the item is already in the cart the control shows the stepper with the cart quantity plus a "View cart" text button. Remove the separate quantity stepper above the add button (current `ProductPurchaseBar` has both, which looks dated).
- Smoothness: hero photo shared with the card; gallery images decode at screen width; reviews built lazily.

**Reviews** (`reviews_page.dart`): summary header, filter chips by star rating (real counts), lazy list of review cards (avatar initials, name, stars, date, text, photo thumbnails if any).

**Wishlist** (`wishlist/`): same grid/list toggle and cards as Home with a filled heart; swipe-to-remove in list view with undo snackbar; empty state with "Explore products".

**Cart** (`cart/`): list of rows (80 px photo, name, pack, price, stepper on the right, remove via swipe with undo); problem rows (out of stock, price changed) show a `StatusChip` and are excluded from the total with a clear message; bill summary card (items, delivery fee from the real constants, coupon savings, total); sticky bottom bar "Total ₹X · Checkout" (52 px). Empty state with illustration and "Start shopping".

**Checkout** (`checkout/`): single scrolling page of section cards with numbered headers: 1 Delivery address (selected address card with "Change" opening `AppBottomSheet`), 2 Items (collapsed summary "6 items", expandable), 3 Coupon (applied coupon chip or "Apply coupon"), 4 Bill details. Sticky bottom bar "Pay ₹X" (or "Place order" for COD). Keep all M07 rules (bill accuracy, coupon validation).

**Payment selection / processing** (`payment/`): payment methods as large selectable cards (radio on the right, icon, name, subtitle such as wallet balance or card last 4); Add money stays hidden (owner decision). Processing page: centred animated check/spinner, plain status text, never fake success; failure shows retry and "Choose another method".

**Saved cards / add card** (`profile/payment/`): cards drawn as minimal card shapes (brand logo, •••• last 4, expiry), set-default and delete via a menu; add card uses Stripe's own fields only (no raw card storage).

**Wallet** (`wallet/`): balance hero card (large amount, muted "Rizq wallet"), transaction list grouped by month with + green / − red amounts and `StatusChip`; withdraw flow keeps existing rules.

**Orders** (`order/orders_page.dart`): segmented tabs Active / Completed / Cancelled with counts; order cards show status chip, short order id, date, first 3 product thumbnails + "+N", total, and one primary action (Track / Reorder only if supported / Rate). Lazy list.

**Order details / success** (`order/`): status header with a vertical progress timeline (real statuses only), delivery address card, items list, bill card, actions (Cancel while allowed, Invoice, Help). Success page: animated check (respect reduce-motion), order id, "View order" and "Continue shopping".

**Chat** (`chat/`): bubbles with radius 18 (own messages green, others surface), timestamps grouped, sending/failed state on the bubble, input bar with rounded field and send button; keyboard-safe.

**Account** (`profile/`): header card (photo, name, email/phone, edit icon), grouped menu cards (Shopping, Payments, Personal, Support) with leading icons in tonal circles and chevrons; log out as a red text row at the bottom with confirmation. Edit profile: photo with camera badge, filled fields, sticky Save.

**Address book / add–edit address** (`address/`): address cards with label chip (Home/Work/Other), default badge, menu for edit/delete; add/edit form with "Use current location" as an outlined button, filled fields, sticky Save.

**Settings / Help / About** (`profile/help&about&setting/`): grouped list cards; Help FAQ as expandable rows; About with logo, short description, version (add `package_info_plus` if the owner agrees) and links.

**Rizq AI / Cook Tonight** (`cook_tonight/`): hero with a soft green-to-gold gradient and sparkle, dish field with search icon, servings stepper, popular dish chips, primary "Get ingredients". Loading: calm animated sparkle with rotating real tips (no fake progress percentages). Results: M11 layout, restyled with the new cards, `AddToCartControl` and `StickyPurchaseBar`-style bottom bar.

### 2A.5 Implementation plan for the polish (new modules)

| ID | Scope | Notes |
|---|---|---|
| M13 | Home grid/list toggle, new product card and list row, image decoding and placeholder fix, lazy-list preloading | Done 2026-12-12 (this branch). |
| M14 | Shared components (`AddToCartControl`, `StickyPurchaseBar`, `SectionHeader`, `PriceText`, `StatusChip`, skeletons, `AppBottomSheet`), product details redesign, Home to slivers with the full lazy catalogue, toggle on Explore/category/wishlist, See all sort row | Highest visible impact; the owner asked for the details Add to cart first. |
| M15 | Wishlist grid/list, See all sort row, `StatusChip`, shared `QuantityStepper`, cart redesign, real font weights | Done 2026-12-12. |
| M15B | Checkout, payment method, saved cards and wallet restyle; shared `StickyTotalBar` | Done 2026-12-12. |
| M16 | Orders, order details, chat, notifications restyle | Done 2026-12-12. |
| M16B | Home header (collapsing search pill, category photo strip, bottom bar), `SectionHeader`, `PriceText`, skeletons, `AppBottomSheet` | Waiting on the owner's answer about the laptop session's versions of these. |
| M17 | Auth, onboarding, splash (native splash colour), account, address, settings/help/about, Rizq AI restyle | Done 2026-12-12 for sign-in controls, account, address cards and the Rizq AI hero; onboarding, splash, settings/help/about, add-address form and AI result page left for M18. |
| M18 | Motion pass (transitions, hero, haptics, reduce-motion), profile-mode performance check on the reference phone, dark-mode and 320 px/200% text audit of every page | Done 2026-12-12 for the pages left from M17, page and tab transitions, reduce-motion and a large-text/dark test of the restyled pages. Still open: card-to-details hero, haptics and the profile-mode frame-time check on the phone. |

Each module follows section 4 (branch from integration, PR, verify, merge under the standing approval) and the shared gate in section 7, plus a profile-mode scroll check on a real phone when one is connected.

## 3. Target navigation and user flows

### Main application shell

Proposed primary destinations: **Home | Explore | Rizq AI | Cart | Account**.

Rizq AI is the visually distinct centre destination, but remains accessible and clearly labelled. Wishlist moves to Home top bar and Account. Use real cart quantity badge and notification unread indicator. Preserve scroll, search and navigation history while switching tabs. Account is a full tab, not a disconnected root page.

Current implementation uses `NavigationCubit`, `NavigationBarPage`, `PageContainer`, `BottomNavigationBarWidget`, `AppRoutes` and `RouteGenerator` (`MaterialPageRoute`). The inspected `PageContainer` currently selects Dashboard, Explore, Favourite and Cart. Check actual bottom bar and `main.dart` on the active branch before migration.

**Routing decision:** keep and improve the existing named-route architecture if it meets the requirements. Consider GoRouter with stateful nested navigation only if the audit justifies the migration and the user approves the dependency/routing change. Do not mix two root routing systems. Use safe typed/validated route arguments, a real not-found state, and predictable Android back navigation. Preserve authentication redirects and notification/deep-link entry points if present.

Show bottom navigation on root tabs; hide it for focused flows such as product details, checkout/payment, authentication, order details, address forms and chat. Use nested stacks or another deliberate state-preserving approach. Back first pops the current tab's detail route; at a non-Home tab root, return to Home before normal app exit. Test against Android behaviour and existing app requirements. Avoid a duplicate navigation shell.

```text
Splash -> Onboarding / Sign-in -> Main Shell
  Home    -> Offers / Wishlist / Notifications / All Products / Product Details
  Explore -> Category Discovery -> Sidebar + Chips + Product Grid -> Product Details
  Rizq AI -> Cook Tonight -> Ingredient Results -> Cart Preview
           -> Future AI tools (hidden until functional)
  Cart    -> Checkout -> Select Address -> Select Payment -> Processing -> Order Result
  Account -> Orders -> Order Details / Tracking / Chat / Invoice / Reviews
           -> Profile / Address Book / Wallet / Saved Cards / Settings / Help / About
```

### Advanced category navigation (core feature)

Explore landing: global search, featured categories, compact category grid, genuine offers and relevant shortcuts. Category browsing: fixed-width responsive left vertical sidebar (images + category labels + selected indicator), independent right scrolling content, sticky heading, horizontal scrollable subcategory chips, optional product-type chips, sort/filter row, product grid.

Target hierarchy: `Main Category -> Subcategory -> optional Product Type -> Products`. For flat/legacy categories, show products directly and omit unnecessary chips. A category change resets incompatible subcategory/filter state while retaining appropriate search/selection state. Product details return restores the previous scroll and filters. Show a compact one-column layout or horizontal category navigation on very narrow screens if the sidebar makes product cards unusable. Filters and sorting must use real supported fields. Add to cart and wishlist changes must remain synchronised across Home, Explore, Details and Cart.

**Data dependency:** inspect the Firestore category/product schema and admin repository before adding hierarchical categories. Do not invent `parentId` or migrate production data without approval. A flat-category compatibility implementation is acceptable initially; a genuine hierarchy requires coordinated admin/data changes and explicit verification. Do not mark full hierarchy complete if only the sidebar UI works.

---

## 4. Git workflow (mandatory)

One integration branch for the entire UI update; one feature branch per module. Keep `main` stable throughout development. Do not create a branch from a dirty working tree without resolving it safely with the user.

### Initial setup — execute once, not on every module

```bash
git status --short --branch
git fetch origin
git switch main
git pull --ff-only origin main
git switch -c feature/rizqmart-v2-ui
git push -u origin feature/rizqmart-v2-ui
```

If the integration branch already exists, switch to it (or track the remote version) rather than recreating it. If local `main` diverges or the user has unfinished work, stop and resolve safely; never force reset.

### Start each module

Example for M01 (use the branch name in the module record):

```bash
git switch feature/rizqmart-v2-ui
git pull --ff-only origin feature/rizqmart-v2-ui
git switch -c ui/m01-design-foundation
```

If resuming, use the existing module branch, check its history and continue from the handover. Do not branch from `main` for later modules. Keep changes scoped to the current module.

### Complete each module

1. Run the shared verification gate and module-specific scenarios. Record actual outputs and blockers in this file. Check `git diff` for unrelated changes, secrets and accidental deletions.
2. Commit the implementation and updated memory on the module branch; push that branch. Prefer a PR targeting `feature/rizqmart-v2-ui`, not `main`.
3. Merge only after required tests pass and review is complete. If a required test cannot run, leave the branch unmerged and mark it BLOCKED unless the project owner explicitly accepts the risk.
4. After merge, verify the integration branch, update the status to MERGED and record its commit reference in this file. Commit the status update on the integration branch or through a small documentation PR according to repository policy. Do not overwrite another agent's progress.

Example for a reviewed local merge, if direct merging is permitted:

```bash
# On module branch after successful verification
git status --short
git diff --check
git add <reviewed-file-paths> PROJECT_MEMORY.md
git commit -m "feat(ui): complete design foundation"
git push -u origin ui/m01-design-foundation

# Integration only — never main at this stage
git switch feature/rizqmart-v2-ui
git pull --ff-only origin feature/rizqmart-v2-ui
git merge --no-ff ui/m01-design-foundation
# Re-run integration verification before pushing
git push origin feature/rizqmart-v2-ui
```

Replace `<reviewed-file-paths>` with explicit reviewed paths; do not copy the placeholder literally. Do not force-push, delete other branches, amend shared commits, bypass branch protection or silently resolve business-logic conflicts. Prefer normal commits and PRs. Do not push or merge when running in read-only/planning mode or when the user has not authorised the action.

### Final integration -> main

Only after all required UI modules are merged into the integration branch, the final release gate passes, and the owner approves, open one final PR from `feature/rizqmart-v2-ui` to `main`. Reconcile upstream changes safely, rerun tests, review the full diff and merge under the repository policy. Keep an auditable release commit. Do not publish to Play Store automatically.

---

## 5. Module index and status tracker

Allowed statuses: `NOT_STARTED`, `IN_PROGRESS`, `BLOCKED`, `IMPLEMENTED_UNVERIFIED`, `VERIFIED`, `MERGED`. `VERIFIED` means the required checks actually passed; `MERGED` additionally means integrated and verified on the integration branch. A skipped/unavailable check is not a pass. Future AI and admin work are separately scoped; no fictitious completion.

| ID | Module | Branch | Status | Verification / reference |
|---|---|---|---|---|
| M01 | Design foundation | `ui/m01-design-foundation` | MERGED | [PR #2](https://github.com/AflahShadilk/rizqmart_app/pull/2), merge 68e26f3; integration analysis clean and 33 tests pass. Android deferred by owner. |
| M02 | Main and nested navigation | `ui/m02-navigation` | MERGED | [PR #3](https://github.com/AflahShadilk/rizqmart_app/pull/3), merge fdab69c; integration analysis clean and all 75 tests pass. Android deferred by owner. |
| M03 | Splash, onboarding, authentication | `ui/m03-auth` | MERGED | [PR #4](https://github.com/AflahShadilk/rizqmart_app/pull/4), merge 05b469f; integration analysis clean and all 106 tests pass. Android/live-service checks unrun. |
| M04 | Home dashboard and notifications | `ui/m04-home` | MERGED | [PR #5](https://github.com/AflahShadilk/rizqmart_app/pull/5), merge e7f976c (owner approved 2026-12-11); integration analysis clean and all 133 tests pass. Android/live-service checks unrun. |
| M05 | Explore, category hierarchy, search & filters | `ui/m05-discovery` | MERGED (interim flat scope) | [PR #6](https://github.com/AflahShadilk/rizqmart_app/pull/6), merge 89c217b; integration analysis clean and all 154 tests pass. Hierarchy/subcategory chips BLOCKED: no subcategory data. Android/live-service checks unrun. |
| M06 | Product details, reviews, wishlist | `ui/m06-product` | MERGED | [PR #7](https://github.com/AflahShadilk/rizqmart_app/pull/7), merge c96a266; integration analysis clean and all 168 tests pass. Android/live-service checks unrun. |
| M07 | Cart, checkout, coupon, address | `ui/m07-checkout` | MERGED | [PR #8](https://github.com/AflahShadilk/rizqmart_app/pull/8), merge 1b85cb6; integration analysis clean and all 190 tests pass. Donation BLOCKED (no existing feature). Android/live-service checks unrun. |
| M08 | Payment, saved cards and wallet | `ui/m08-payment-wallet` | MERGED | [PR #9](https://github.com/AflahShadilk/rizqmart_app/pull/9), merge 1b183bc; integration analysis clean and all 210 tests pass. Wallet top-up hidden (owner decision); wallet ledger and Stripe/order atomicity need backend work. Live Stripe/Android unrun. |
| M09 | Orders, tracking and support chat | `ui/m09-orders` | MERGED | [PR #10](https://github.com/AflahShadilk/rizqmart_app/pull/10), merge 5028765; integration analysis clean and all 230 tests pass. Cancellation double-refund fixed; no fabricated delivery partner. Live Firestore/Android unrun. |
| M10 | Account, settings, help and about | `ui/m10-account` | MERGED | [PR #11](https://github.com/AflahShadilk/rizqmart_app/pull/11), merge c1a61c3; integration analysis clean and all 243 tests pass. Account deletion, privacy policy and verified support contacts are release blockers (no existing functionality/data). |
| M11 | Rizq AI interface and existing Cook Tonight | `ui/m11-rizq-ai` | MERGED | [PR #12](https://github.com/AflahShadilk/rizqmart_app/pull/12), merge 800cb2e; integration analysis clean and all 260 tests pass. Live Gemini call NOT_RUN (no key); future AI tools not built (deferred). |
| M12 | Integration, regression and release readiness | `ui/m12-release-qa` | BLOCKED | QA fixes verified (analysis clean, 261 tests, full web release compile). Android release build, device testing and owner review NOT_RUN; critical security and Play blockers listed in the M12 handover need owner/backend decisions. |
| M13 | Home grid/list view, product card, image and scroll smoothness | `ui/m13-home-grid-performance` | MERGED | [PR #14](https://github.com/AflahShadilk/rizqmart_app/pull/14), merge b8a438b; integration analysis clean and all 269 tests pass. Phone profile-mode check NOT_RUN. |
| M14 | Add to cart control, product details redesign, lazy Home catalogue, list view in Explore | `ui/m14-details-cart-control` | MERGED | [PR #15](https://github.com/AflahShadilk/rizqmart_app/pull/15), merge 3fa4421; integration analysis clean and all 270 tests pass. Phone check NOT_RUN. |
| M15 | Wishlist grid/list, All products sort, cart redesign, real bold fonts | `ui/m15-wishlist-sort-cart` | MERGED | [PR #16](https://github.com/AflahShadilk/rizqmart_app/pull/16), merge 62f26f7; integration analysis clean and all 274 tests pass. Phone check NOT_RUN. |
| M15B | Checkout, payment method, saved cards and wallet restyle | `ui/m15b-checkout-payment` | MERGED | [PR #17](https://github.com/AflahShadilk/rizqmart_app/pull/17), merge a523099; integration analysis clean and all 278 tests pass. Payment method page has no widget test (needs Firebase/GetIt); phone check NOT_RUN. |
| M16 | Orders, order details, support chat and notifications restyle | `ui/m16-orders-chat-notifications` | MERGED | PR #18, merge df75c61; integration analysis clean, 280 tests. Phone check NOT_RUN. |
| M16B | Home header (search pill, category photo strip), bottom bar, SectionHeader, PriceText, skeletons, AppBottomSheet | `ui/m16b-home-header` | NOT_STARTED | Waiting on the owner: whether to stop the laptop session and rebuild its Home header/bottom bar ideas here. |
| M17 | Sign-in controls, account, address cards, Rizq AI hero | `ui/m17-auth-account-ai` | MERGED | PR #19, merge c25193b; integration analysis clean, 283 tests. Phone check NOT_RUN. |
| M18 | Remaining pages, page/tab transitions, reduce-motion, large-text and dark audit | `ui/m18-polish-motion` | VERIFIED | Analysis clean and all 294 tests pass; PR into integration pending merge. Android/iOS build of the native launch colour, phone check and profile-mode frame times NOT_RUN. |

**Next module:** M16B (Home header, bottom bar, remaining shared components) once the owner answers about the laptop session; otherwise the open M18 items (card-to-details hero, haptics, phone frame-time check), then owner review of the whole redesign. Release blockers from M12 still stand before any main merge.
**Active module:** M18 — remaining pages, motion, large-text audit (`ui/m18-polish-motion`, from integration c25193b).
**Integration branch:** `feature/rizqmart-v2-ui`, M17 merge c25193b.
**Owner pace (2026-12-11 22:25 IST):** "do not wait, continue one after one" — run the remaining modules back to back.
**Owner merge policy (2026-12-11):** merge each verified module PR into the integration branch without asking, then continue with the next module. Never merge into main.
**Known blockers:** M01 source gate blockers are resolved. Android emulator startup requires a hypervisor driver; the Android debug build failed from insufficient disk space. Android runtime, authenticated service integration and release checks remain outstanding; Chrome validation does not certify Android.

Modules M01–M12 are the UI programme. M05 may be blocked on category data/admin changes; document an agreed split or compatible interim scope rather than pretending the new hierarchy is functional. M11 keeps future AI tools out of production until working. Dependency order is the default; adjust only with a recorded reason.

---

## 6. Module specifications

Path shorthand below: `P = lib/features/presentation/`, `D = lib/features/data/`, `E = lib/features/domain/`. These are **candidate existing paths**, identified from the previously inspected `main` tree, not instructions to edit every file. Check the current branch before working. Directories listed are scoped areas; edit only relevant files and record the actual paths in the handover. Proposed new files are explicitly labelled. Each module inherits all coding, Git and test rules above.

### M01 — Design foundation

**Goal:** establish a coherent UI system before redesigning pages.

**Work:** audit colours, typography, themes and shared components; implement central semantic tokens, theme extensions if useful, light/dark contrast, consistent buttons, inputs, cards, dialogs, chips, image placeholders, loading/empty/error states. Keep shared components backward-compatible as later modules migrate. Adopt the selected font and responsive spacing consistently; no page-wide redesign yet.

**Files to inspect/change:**
- `lib/core/theme/app_colors.dart`, `app_custom_colors.dart`, `color_getter.dart`, `context_theme.dart` (same directory).
- `P/cubits/theme/theme_cubit.dart`, `theme_state.dart`.
- `P/widgets/buttons/`, `P/widgets/common/`, `P/widgets/page_reusable_widgets/`, `P/widgets/bloc helper/`.
- `lib/main.dart` only for theme wiring; `pubspec.yaml`/lockfile only for necessary font/assets/dependency changes.
- Proposed new shared token/helper files inside `lib/core/theme/` only if existing files cannot accommodate them naturally.

**Done when:** light/dark rendering, typography, button/input states, contrast, image fallback, small-screen and large-text behaviour checked; existing screens still compile and basic navigation works.

### M02 — Main and nested navigation

**Goal:** implement the five-destination shell and reliable internal routing.

**Work:** audit existing routes and all navigation call sites; implement Home/Explore/Rizq AI/Cart/Account, cart badge, Wishlist access, preserved tab state, nested/detail navigation, back-button behaviour, safe route arguments, not-found behaviour and responsive bar. Preserve auth and notification entry points. Until M11, route Rizq AI to the working Cook Tonight experience rather than expose dead buttons. Preserve existing feature state lifetimes and avoid duplicate BLoC providers.

**Files to inspect/change:**
- `P/pages/main/navbar/navigation_bar.dart`, `widgets/bottom_navigation_bar_widget.dart`, `widgets/page_container.dart`.
- `P/cubits/navigation/navigation_cubit.dart`.
- `P/routes/app_routes.dart`, `rout_generator.dart`, `P/widgets/common/not_found_page.dart`.
- `lib/main.dart`, `lib/di/bloc_providers.dart`, `lib/di/register.dart` only where needed for routing/providers.
- `P/pages/main/dashboard/topbar_items.dart`, `P/pages/main/profile/profile_page.dart` and current navigation callers (targeted compatibility changes).

**Done when:** all five tabs work; Wishlist remains reachable; tab switching preserves intended state; cart badge reflects real quantities; product detail/payment/chat back paths work; no duplicate shells, missing routes or invalid argument crashes; auth and logout transitions work.

### M03 — Splash, onboarding and authentication

**Goal:** clean first-run and returning-user journeys.

**Work:** minimal splash preserving session restoration; three onboarding slides (fresh groceries, smart shopping, Rizq AI/Cook Tonight); login, signup and forgot-password UI with inline errors, password visibility, validation, keyboard/autofill, Google sign-in and accessible loading states. Respect onboarding persistence and avoid artificial delays.

**Files to inspect/change:**
- `P/pages/onboarding/splash_screen.dart`, `welcome1.dart`, `widget/onboarding_indicator.dart`, `widget/welcome_page_widget.dart`.
- `P/pages/auth/login_page.dart`, `sign_up_page.dart`, `forgot_password.dart`.
- `P/pages/validators/`, `P/cubits/auth/`, `P/bloc/auth/` (only if needed for presentation wiring).
- `P/widgets/common/auth_text_field.dart`, `auth_decoration_names.dart`, `app_logo.dart`, `P/widgets/buttons/google_sign_button.dart`.
- Route call sites if needed; no unapproved authentication backend changes.

**Done when:** first launch, skip/next, returning authenticated/unauthenticated launch, valid/invalid forms, password reset, Google sign-in success/cancel/failure, loading and duplicate-submit prevention verified using safe test accounts.

### M04 — Home dashboard and notifications

**Goal:** create a premium grocery storefront with useful shopping shortcuts.

**Work:** delivery address selector, wishlist, notification count, global search, compact promotional banner, category shortcuts, working Rizq AI/Cook Tonight card, genuine offers/coupons, products and See All. Reuse responsive product cards with real image/name/variant/price/MRP/discount/stock and quantity controls. Display repeat-purchase or popular sections only if supported. Redesign notification list/dropdown and unread/empty states. Coordinate category links with M05.

**Files to inspect/change:**
- `P/pages/main/dashboard/dashboard_page.dart`, `topbar_items.dart`, `product_card.dart`, `see_all_page.dart`, `notifications_page.dart`.
- `P/pages/main/dashboard/widgets/` (offer sections, coupons, search overlay, Cook Tonight card, notification widgets, quantity counter).
- `P/bloc/main/dashboard/`, `P/bloc/notification/`, `P/cubits/dashboard/`, `P/cubits/search_bar/` (targeted presentation state only).
- `P/widgets/search_helper/`, `P/widgets/page_reusable_widgets/offer_banner_widget.dart`.

**Done when:** real catalog and offers render, empty/loading/error states work, product/category/AI/notification links route correctly, cart/wishlist actions sync, no overflow and no fabricated product data.

### M05 — Advanced product discovery, category sidebar and chips

**Goal:** Amazon/Blinkit-style browsing patterns with an original Rizq Mart design and dynamic catalog.

**Work:** implement Explore landing category grid; category browser with independent left sidebar and right content, sticky search/header, horizontally scrollable subcategory chips, optional product-type chips, product count, sort and filter bottom sheet, filter badges, clear/reset and responsive product grid. Sidebar selection updates content without redundant route pushes; returning from Details restores state. Debounce search; distinguish empty category from zero filter results; keep quantity and wishlist synced. Add filters (brand, price, availability, offers, variants) and sorts (price, newest, discount, popularity) only when actual fields and query semantics support them. Handle paging/index requirements if supported; do not claim full-catalog filtering when filtering only a partial page.

**Files to inspect/change:**
- `P/pages/main/explore/explore_page.dart`, `product_by_category_page.dart`, `filter_bottom_sheet.dart`.
- `P/pages/main/explore/widgets/explore_category_grid.dart`, `explore_search_dropdown.dart`, `filtered_product_grid.dart`.
- Proposed feature widgets in `P/pages/main/explore/widgets/`: `category_sidebar.dart`, `subcategory_chips.dart`, `discovery_filter_bar.dart` (names may be adjusted to existing conventions).
- `P/bloc/main/explore/`, `P/cubits/productbycategory/`, `P/cubits/search_bar/`, `P/widgets/search_helper/`.
- `P/pages/main/dashboard/product_card.dart`, `P/routes/app_routes.dart`, `rout_generator.dart` as needed.
- Data-dependent inspection: `D/data_source/main/explore_data_source.dart`, `D/model/main/explore_model.dart`, `D/repository/main/explore_repository_imple.dart`, `E/entities/main/explore_entities.dart`, `E/entities/main/product_entities.dart`, `E/repositories/main/explore_repository.dart`, `E/usecase/main/explore/`.

**Schema gate:** before modifying data/domain files, document current category fields, product associations, Firestore query/index implications and admin compatibility. If new fields are required, propose additive migration and legacy fallback; get owner approval before modifying production schema or admin project. Do not hardcode subcategories or falsely label demo filters as functional.

**Done when:** actual categories and supported subcategories load; sidebar and chips work, selection/filter/sort/search combine correctly, state survives returning from details, legacy/empty data is safe, narrow-screen layout works. If hierarchy is unavailable, mark that acceptance criterion BLOCKED or obtain explicit revised scope.

### M06 — Product details, reviews and wishlist

**Goal:** cohesive product evaluation and quick purchase.

**Work:** image gallery/indicators, wishlist, product title, rating, variant selector, price/discount/stock, expandable description, applicable offers, reviews, sticky Add/quantity control. Related products only when backed by real data. Keep purchase-based review eligibility and real variant IDs. Redesign wishlist and review submission UI; share cards and quantity widgets.

**Files to inspect/change:**
- `P/pages/main/product_details/view_details_page.dart`, `reviews_page.dart`, `widgets/` (gallery, title, pricing, variant selector, description, offers, reviews/dialog).
- `P/pages/main/wishlist/wish_list_page.dart`, `widgets/`.
- `P/bloc/main/product/`, `review/`, `wishlist/` under `P/bloc/main/`; `P/cubits/variantselection/`, `product/`, `description/`, `image/`, `counter/`, `likebutton/` as needed.
- `P/pages/main/dashboard/product_card.dart`, `P/widgets/buttons/add_to_cart_button.dart`, `like_button.dart`, `E/utils/product/` for inspection.

**Done when:** variant change updates actual image, price and stock; quantity respects availability; cart/wishlist stay consistent; image fallback, no-review state, eligible/ineligible review paths and returning from detail work.

### M07 — Cart, checkout, coupons and addresses

**Goal:** clear shopping-to-checkout flow with transparent billing.

**Work:** compact cart item cards, quantity/remove controls, coupon savings and sticky checkout; distinct checkout experience with address, products, coupon, supported donation, delivery fee, discount and final total. Create dedicated checkout route/screen if appropriate without duplicating existing calculations. Coupon selection with eligibility/minimum/expiry and remove action; address management, default/select/add/edit/delete, location permission and validation. Preserve selected address and cart when navigating back.

**Files to inspect/change:**
- `P/pages/main/cart/cart_page.dart`, `widget/cart_item_card.dart`, `cart_quantity_counter.dart`, `cart_summary_button.dart`, `cart_checkout_helpers.dart`, `cart_empty_state.dart` (under `widget/`).
- `P/pages/main/address/address_display_page.dart`, `address_list_view_page.dart`, `add_edit_address_page.dart`, `widget/`.
- `P/bloc/main/cart/`, `address/`; `P/cubits/checkout/`, `coupon/`, `address/`.
- Proposed if justified: `P/pages/main/checkout/checkout_page.dart` and `widgets/`; update `P/routes/` accordingly. Otherwise reuse existing flow cleanly.
- Inspect `E/usecase/main/cart/`, `E/usecase/main/address/`, `E/usecase/main/coupon/` and existing order/payment interfaces; no duplicated financial logic.

**Done when:** quantity/remove and stock issues work; coupon eligibility and arithmetic are correct; address selection/edit/default and denied permissions work; subtotal/discount/fee/donation/total match existing business rules; empty cart and back navigation are safe.

### M08 — Payment, saved cards and wallet

**Goal:** trustworthy payment and wallet screens, preserving secure payment behaviour.

**Work:** payment selection (existing COD, Stripe, Wallet, saved methods), amount summary, processing/loading/success/failure/cancel/retry states; saved card listing with masked metadata and secure collection flow; wallet balance, transaction history, add-money and withdrawal UI. Prevent duplicate submissions. No raw card/CVV storage, no fake successful payments. Payment/order consistency and transaction idempotency are critical. Inspect current saved-card implementation; if insecure, stop and document the security issue for a separate approved fix.

**Files to inspect/change:**
- `P/pages/main/payment/payment_selection_page.dart`, `payment_processing_page.dart`, `widgets/`.
- `P/pages/main/profile/payment/saved_cards_page.dart`, `add_card_page.dart`, `widgets/`.
- `P/pages/main/wallet/wallet_screen.dart`, `withdraw_screen.dart`, `widgets/`.
- `P/bloc/main/payment/`, `P/bloc/payment/saved_cards/`, `P/bloc/wallet/`, `P/cubits/payment/`.
- Inspect existing `D/data_source/services/stripe_services.dart`, `D/data_source/main/payment_data_source.dart`, `saved_card_data_source.dart`, `wallet_remote_datasource.dart`; backend changes only when necessary and separately approved.
- `P/pages/main/order/success_page.dart` for result routing compatibility.

**Done when:** use test-mode Stripe and safe test data; success, failure, cancellation, retry, insufficient wallet, COD, double-tap, saved-card remove, add-money/withdraw validation verified. Failed Stripe payment must not produce a successful placed order; no production financial transactions during testing.

### M09 — Orders, delivery tracking and support

**Goal:** clear order lifecycle and support experience.

**Work:** order history segmented tabs (active/completed/cancelled using real statuses); status cards, details, delivery timeline, item list, actual address/partner/summary, invoice, eligible cancellation, review and support chat. Use existing tracking data rather than fake map/ETA. Redesign success/error screens and chat bubbles, dates, times and disabled-chat state. Reorder only if supported and revalidated against current catalog.

**Files to inspect/change:**
- `P/pages/main/order/orders_page.dart`, `order_details_page.dart`, `show_order_files.dart`, `success_page.dart`, `error_order.dart`, `widgets/`.
- `P/pages/main/chat/chat_page.dart`, `widgets/`.
- `P/bloc/main/order/`, `chat/`, `P/cubits/order/`, `delivery/`, `chat/`.
- `P/routes/`, `E/usecase/main/order/`, `E/usecase/main/chat/` for compatibility inspection.

**Done when:** all existing statuses display correctly; tracking reflects real state; cancellation is limited to eligible states (verify existing Placed/Processing rules); completed orders/reviews/invoice/chat entry points work; restricted/cancelled chat state works; no fabricated tracking information.

### M10 — Account, profile and settings

**Goal:** organise account management into clear, accessible sections.

**Work:** profile header, edit details/photo, orders, wallet, wishlist, addresses, payment methods, notifications, settings, help/about and logout. Group menu items by shopping, payment, personal and support. Preserve theme preferences and existing user profile fields. Use actual support details and legal links; surface privacy/account deletion only through genuine supported functionality. Missing compliance functionality is a release blocker, not a dummy button.

**Files to inspect/change:**
- `P/pages/main/profile/profile_page.dart`, `show_details_page.dart`, `edit_user_details_page.dart`, `widget/`.
- `P/pages/main/profile/help&about&setting/settings_page.dart`, `help_page.dart`, `about_us_page.dart`, `widgets/`.
- `P/bloc/main/profile/`, `P/bloc/auth/signout/`, `P/cubits/profile/`, `theme/` as needed.
- `P/widgets/dialogs/logout_dailog.dart`, `P/routes/` and shortcut targets.

**Done when:** menu links, profile save/error/photo permissions, theme changes and persistence, support details, logout/auth return and sensitive-data handling work. No fictional company claims or placeholders presented as finished features.

### M11 — Rizq AI UI and existing Cook Tonight

**Goal:** give AI a polished central experience without replacing working Gemini functionality.

**Work:** build a branded Rizq AI hub and redesign working Cook Tonight input/result pages: dish input, serving selector, popular dish chips, loading/retry, matched/unmatched ingredients, product selection/quantity, real price/availability, estimated total and user-confirmed cart action. Inspect and preserve existing matching logic; document any correctness gaps. Design future assistant/budget/scanner/voice layouts as optional design specs or development-only prototypes; hide or clearly disable unfinished actions in the production build. Do not implement the new AI backend during this UI module.

**Files to inspect/change:**
- `P/pages/main/cook_tonight/cook_tonight_page.dart`, `cook_tonight_result_page.dart`.
- `P/widgets/cook_tonight/` (existing shared feature widgets; retain and reuse; new page-local widgets may go in `P/pages/main/cook_tonight/widgets/` only where justified).
- `P/bloc/main/cook_tonight/`, `P/pages/main/dashboard/widgets/cook_tonight_dashboard_card.dart`, `P/routes/`, `P/pages/main/navbar/`.
- Proposed hub: `P/pages/main/rizq_ai/rizq_ai_page.dart` and `widgets/` if not already present.
- Inspect `D/data_source/services/gemini_service.dart`, `D/data_source/main/cook_tonight_remote_datasource.dart`, `cook_tonight_remote_datasource_impl.dart`, `D/repository/main/cook_tonight_repository_impl.dart`, `E/usecase/main/cook_tonight/` and ingredient/result entities. Avoid unrelated backend edits.

**Done when:** existing Cook Tonight works from Home and AI tab; real matched products and quantities are correctly displayed and confirmed before cart addition; unmatched/error/empty states work; no invented IDs/prices/stock, no automatic order placement, no nonfunctional future actions exposed. Test using mocked AI responses plus authorised integration checks where possible; do not leak prompts containing personal data or secrets.

### M12 — Integration, regression and release readiness

**Goal:** verify the complete UI branch before considering `main` merge or Play Store submission.

**Work:** full end-to-end regression, visual audit of all screens, route and state consistency, performance profiling, accessibility, device testing, privacy/security review, release build and Play Console readiness. Fix targeted regressions; do not bundle new features into QA. Audit real account deletion/privacy/data safety requirements, permissions and AI content reporting against current official Play policies at release time. Verify package identity, versioning, signing setup and testing track requirements without changing them silently.

**Files to inspect/change:**
- Existing `test/`, `integration_test/` if present; create scoped test files when justified.
- Targeted affected `lib/` files only, `pubspec.yaml`, Android release configuration only if a verified issue requires an approved change.
- `PROJECT_MEMORY.md`, any existing release/checklist documentation.

**Done when:** all mandatory M01–M11 checks and final gate pass; release candidate builds; outstanding critical defects resolved; Play compliance blockers documented/resolved; owner has reviewed the integration branch. No automatic publish or `main` merge.

### Deferred work (not part of this UI branch by default)

- **AI backend:** broader shopping assistant, budget planning, OCR shopping-list scanner, multilingual/voice shopping, structured responses and product matching, recommendations, secure API access, quotas and abuse prevention. Prepare a separate project-memory/branch plan after UI approval. Reuse existing Cook Tonight rather than duplicate it.
- **Admin upgrade:** inspect `https://github.com/AflahShadilk/rizqmart_admin` separately for hierarchical category CRUD, product mapping, migration, inventory and future analytics. Coordinate schema changes with M05 when necessary; do not treat the admin repo as audited by this document.
- **Play Store production:** final submission, declarations and testing-track requirements are a separately approved activity. Verify current policies and account-specific requirements at that time.

---

## 7. Shared verification gate (every module)

Run from repository root using the project's actual Flutter SDK and dependency constraints. First capture baseline issues before edits; do not attribute pre-existing failures to the new module or silently ignore them.

```bash
flutter --version
flutter pub get
# Format actual modified Dart paths, not unrelated files:
dart format <modified-dart-files>
flutter analyze
flutter test
git diff --check
git status --short --branch
```

Replace placeholder with actual paths. Run relevant widget/unit tests, integration tests if configured, and manual scenarios listed under the module. If no tests exist, add suitable regression tests for the changed behaviour. Use Firebase emulator/test project, mock external services and Stripe test mode where appropriate. Do not write to production data for tests.

Record for each check: command/scenario, PASS/FAIL/NOT_RUN, date, actual output summary, device/environment and reason for failures/skips. A command exit code alone is not sufficient if it ran zero relevant tests. Manual checks must actually be performed, not assumed from source review. If Flutter SDK, device, Firebase credentials or external test access is unavailable, mark NOT_RUN and explain. Do not invent screenshots, build results, logs or test counts. Any agreed exception to a required check must be recorded with explicit owner approval and risk; it is not a PASS.

### Final release gate (M12)

- [ ] All in-scope modules merged into integration branch; tracker and handover current.
- [ ] `flutter analyze`, `flutter test`, relevant integration tests and `git diff --check` pass.
- [ ] Run `flutter build appbundle --release` with authorised release configuration; verify actual result. Test APK/app bundle on supported devices/test track as appropriate.
- [ ] First launch, auth, theme, all navigation tabs/back/deep links as applicable.
- [ ] Category sidebar, chips, search, filters, sort, product variants, wishlist and cart state.
- [ ] Address, coupon, donation (if supported), bill accuracy and payment success/failure/cancel/retry.
- [ ] Order lifecycle, cancellation, tracking, invoice, chat, wallet, saved payment methods and profile.
- [ ] Cook Tonight success/failure/unmatched products; future AI tools not falsely presented as working.
- [ ] Small/large phones, landscape/tablet if supported, keyboard/insets, text scaling, light/dark contrast, slow/offline network, empty/error states.
- [ ] Image/scroll performance and memory/rebuild hotspots reviewed on a representative device.
- [ ] Security and privacy audit: no keys/secrets, no raw card storage, no production test transactions, account deletion/privacy/AI content controls as applicable.
- [ ] Current Play policy requirements and release signing/application ID/version verified; owner approves final PR.

All boxes are initially unchecked. Mark them only after actual verification and record evidence in the handover or a linked test record.

---

## 8. AI handover and progress records

At the end of **every** implementation session (including partial work), update the tracker, active/next module and append an entry below. Keep previous entries; do not replace history. The goal is that another AI can continue without guessing what happened or duplicating work.

### Handover template — copy for each session

```text
Date/time (IST): YYYY-MM-DD HH:mm
Module ID / title:
Status: NOT_STARTED | IN_PROGRESS | BLOCKED | IMPLEMENTED_UNVERIFIED | VERIFIED | MERGED
Branch:
Base commit (before work):
Implementation commit / PR (if available):
Integration merge commit (if available):

Completed work:
- What actually changed; important design decisions and reasons.

Changed files:
- exact/path.dart — what changed and why

Preserved functionality / affected contracts:
- Existing behaviour verified or still needing checks.

Verification evidence:
- flutter analyze: PASS / FAIL / NOT_RUN — actual exit/output summary
- flutter test: PASS / FAIL / NOT_RUN — actual test count and relevant tests
- Module scenarios: PASS / FAIL / NOT_RUN per scenario, device/environment
- git diff --check: PASS / FAIL / NOT_RUN
- Release build (if required): PASS / FAIL / NOT_RUN
- Baseline failures / approved exceptions:

Outstanding issues / blockers:
- Specific missing access, failing test, incomplete feature or known risk.

Next action:
- Exact module or file/task to resume; do not start another module if blocked.
```

### Initial handover — planning baseline

- **Module:** project setup / planning.
- **Status:** NOT_STARTED (all implementation modules).
- **Branch/commit:** previously inspected GitHub `main`; exact commit SHA and current local branch not verified.
- **Completed:** defined design direction, five-tab navigation, category sidebar/chips, architecture and coding conventions, 12 UI modules, Git workflow and testing/handover rules.
- **Changed files:** `PROJECT_MEMORY.md` only (this planning artifact; not yet committed to the repository).
- **Source inspection:** repository file tree, `AppRoutes`, `RouteGenerator`, `NavigationBarPage` and `PageContainer` were inspected previously. Individual page logic, current Firestore schema, admin source, baseline tests and release settings are not fully audited.
- **Verification:** `flutter analyze`, `flutter test`, device checks, build, Git branch creation/merge: NOT_RUN. No pass claims.
- **Next action:** put this file in the customer-app repository root. Verify working tree, create or reuse the integration branch, commit this memory there, then create M01 branch and audit design/theme/shared widgets. Follow the module workflow.

---

### 2026-12-11 — M01 implementation and verification handover

- **Date/time (IST):** 2026-12-11 09:57.
- **Module:** M01 — Design foundation.
- **Status:** BLOCKED. Implementation is present; mandatory verification is incomplete. This is not VERIFIED or MERGED.
- **Branch:** `ui/m01-design-foundation`, created from the clean, fetched integration branch before source edits.
- **Base commit:** `a8f9cf7ec520ff254e32b8422f54c9191880486e`.
- **Implementation commit / PR:** none; changes remain local and uncommitted for review while the gate is blocked. No push or merge performed.
- **Integration merge commit:** none. Local/remote integration refs remain at the base commit. Local/remote `main` remain at `b57ebe1c197ce36a1b632f699959b618274c810b`.

**Audit and completed work**

- Read this memory completely, checked clean Git state/history/remote branches and verified the actual Clean Architecture, BLoC/Cubit/GetIt, named routes, shared-widget folders and Flutter lint configuration. No AGENTS.md was found in the applicable parent paths or repository. All other module records remain NOT_STARTED.
- Replaced competing blue/orange and green theme definitions with a central Material 3 light/dark foundation. Existing AppColors names and ThemeCubit constants/static theme access/toggle API remain available; existing MaterialApp wiring already uses these themes, so main.dart and DI required no changes.
- Added semantic foregrounds, containers, outlines, error/success/warning/info colours and 4/8/12/16/24/32 spacing with responsive page padding. Used a darker light secondary-text/error foreground than the proposed decorative tokens so tested text contrast meets 4.5:1. Accent/offer tokens remain available centrally.
- Bundled Manrope locally with its SIL Open Font License, declared weights 400/500/600/700 and fallback fonts; no new dependency. Typography includes explicit Material 3 sizes. Font source: Google Fonts repository, `ofl/manrope/Manrope[wght].ttf` and `OFL.txt`, fetched 2026-12-11. TTF SHA-256: `3ae11c49db0455a3cc33e37d380f20fdb8c7f8b41dc07625c177e3d87a9d6ae6`.
- Themed buttons, inputs, cards, dialogs and chips; primary buttons support optional loading and prevent loading submissions, inherit disabled foregrounds and wrap long labels. Existing constructor calls remain compatible. Fixed the shared back icon's dark-mode foreground and added its localized tooltip.
- Shared inputs retain controllers/validators/password state, inherit theme borders/states, add visibility tooltips and an optional enabled flag. Shared loading uses the brand theme; shimmer uses theme surfaces and respects reduced-motion settings.
- Unified missing/failed-image rendering with readable theme colours and grapheme-safe initials. Added a reusable scrollable empty/error state and adopted it in existing empty-product/not-found components. Dashboard change only supplies context to the existing error-snackbar helper; the rest of that file's diff is dart-format output.
- No page-wide redesign, routing migration, data/domain/backend edits, business-rule changes, package upgrades, Firebase/signing/app-ID changes or production operations. Page-specific GoogleFonts calls and visual overrides remain for their respective modules; this module establishes shared defaults.

**Changed files (exact repository paths)**

- `lib/core/theme/app_colors.dart` — central brand and semantic tokens; legacy names retained.
- `lib/core/theme/app_custom_colors.dart` — legacy error aliases use central tokens.
- `lib/core/theme/color_getter.dart` — brightness-aware semantic colour getters.
- `lib/core/theme/context_theme.dart` — responsive page-padding access.
- `lib/core/theme/app_spacing.dart` — new spacing, radius and touch-target constants.
- `lib/core/theme/app_theme.dart` — new Material 3 theme/typography/component definitions.
- `lib/features/presentation/cubits/theme/theme_cubit.dart` — delegates theme construction, preserves public APIs.
- `lib/features/presentation/pages/main/dashboard/dashboard_page.dart` — error snackbar context wiring and formatting.
- `lib/features/presentation/widgets/buttons/reusable_main_button.dart` — themed/wrapping/loading/disabled primary action.
- `lib/features/presentation/widgets/buttons/elevated_buttons.dart` — compatibility wrapper over the primary action.
- `lib/features/presentation/widgets/buttons/text_button.dart` — themed text-action states.
- `lib/features/presentation/widgets/buttons/back_button_common.dart` — readable surface foreground and tooltip.
- `lib/features/presentation/widgets/common/auth_text_field.dart` — consistent input states and accessible password toggle.
- `lib/features/presentation/widgets/common/app_state_view.dart` — new responsive empty/error/retry component.
- `lib/features/presentation/widgets/common/not_found_page.dart` — uses shared state component.
- `lib/features/presentation/widgets/bloc helper/circular_progress.dart` — themed, labelled progress.
- `lib/features/presentation/widgets/bloc helper/scaffold_error.dart` — semantic error snackbar; optional context preserves old calls.
- `lib/features/presentation/widgets/dialogs/logout_dailog.dart` — themed, wrapping signing-out dialog.
- `lib/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart` — shared theme-aware image fallback.
- `lib/features/presentation/widgets/page_reusable_widgets/image_relate/image_not_support_icon.dart` — readable, labelled fallback.
- `lib/features/presentation/widgets/page_reusable_widgets/image_relate/image_place_holder.dart` — light/dark, reduced-motion placeholder.
- `lib/features/presentation/widgets/search_helper/empty_product_state.dart` — shared empty/search-reset state.
- `assets/fonts/Manrope.ttf` — bundled font (replaced in M15 by static `Manrope-Regular/Medium/SemiBold/Bold/ExtraBold.ttf`).
- `assets/fonts/OFL.txt` — font licence.
- `pubspec.yaml` — font asset declarations only.
- `test/design_foundation_test.dart` — 21 isolated M01 regression tests.
- `PROJECT_MEMORY.md` — current status, tracker, audit and this handover.

**Verification evidence — 2026-12-11, Windows 10 x64**

| Command / scenario | Actual result |
|---|---|
| `flutter --version` | PASS — Flutter 3.38.0 stable, framework a0e9b9dbf7; Dart 3.10.0 (3.10.0-290.4.beta tool build). SDK at C:/flutter. |
| `flutter pub get` | FAIL — dependencies resolved/downloaded, then exit 1: plugins require symlink support / Windows Developer Mode. SDK automatically adjusted 14 SDK-pinned transitive lock entries; those generated pubspec.lock changes were restored. No dependency upgrades retained. Subsequent checks use --no-pub with the generated local package configuration. |
| Baseline `flutter analyze --no-pub` | FAIL — untouched base-commit snapshot analyzed separately after an initial stalled run: 5 existing deprecation infos plus missing .env asset warning (6 total). Snapshot created with git archive outside the repo; not a second module/worktree. |
| Baseline `flutter test --no-pub` | Initially failed asset bundling because .env was absent. After an empty ignored local .env was created: 1 passed, 3 failed. The one pass is an empty existing device_type_test and is not meaningful coverage. Two cart tests throw core/no-app in CartDataSource construction; obsolete counter smoke test throws missing GetIt SigninUsecase registration and expects nonexistent counter UI. |
| `dart format <actual changed Dart paths>` | PASS — all modified/added Dart files formatted; unrelated Dart paths not formatted. |
| Final `flutter analyze --no-pub` | FAIL (exit 1) — exactly the same 5 existing deprecation infos: payment_option_card.dart groupValue/onChanged at 138/139 and 243/244; settings_appearance_section.dart activeColor at 56. No M01 diagnostics. Missing-asset warning absent because of ignored local .env. No diagnostics suppressed. |
| `flutter test --no-pub test/design_foundation_test.dart` | PASS — 21 relevant tests. Final full-suite run also passed all 21 M01 tests after the last source refinement. |
| Final `flutter test --no-pub` | FAIL (exit 1) — 22 passed, 3 failed; the same 3 baseline failures above. Of the passes, 21 are M01 coverage and one is the empty historical test. Log saved outside repo in chat workspace work/m01-final-tests.txt. |
| Light/dark colour contrast | PASS — automated 4.5:1 foreground pairs for primary, surface/secondary text, primary/secondary/error containers, success/warning/info; input-outline contrast at least 3:1. Disabled controls retain Material disabled opacity; they are not counted as active-text contrast passes. |
| Buttons / inputs / theme state | PASS — enabled/disabled/loading callbacks, effective disabled label colour, minimum 48dp button height, validation/error text, focus, password visibility/disabled toggle, ThemeCubit toggle both ways, back tooltip/foreground. |
| Small-screen / large-text / wider layout | PASS in widget harness — light/dark at 320x640 and 800x600 with 200% text, wrapping buttons/cards/chips/inputs/images; short 320x320 retry/empty views scroll to actions; signing-out dialog fits large text. This is not an audit of all existing pages. |
| Image fallback / loading | PASS in widget harness — null/blank URLs, Unicode initials, fallback semantics, reduced-motion placeholder and loading label. Real network/cache error transport not exercised; failed-image callback uses the same fallback renderer. |
| Visual inspection | PASS for isolated components — actual Flutter-rendered 390x1100 light/dark previews with bundled Manrope and MaterialIcons loaded, settled theme frames inspected. Temporary harness/images are outside repo in work/m01_preview_test.dart and work/m01-light.png / work/m01-dark.png. These are component previews, not full-app/device screenshots. |
| Basic navigation | PASS only in isolated themed widget harness — push/pop and not-found component. Full authenticated application navigation/manual theme switching: NOT_RUN — safe integration configuration/accounts and Android test device/emulator not prepared. |
| `flutter devices` | PASS — Windows, Chrome and Edge listed; no Android device connected. |
| `git diff --check` | PASS — no whitespace errors under repository Git configuration. Git emitted normal LF-to-CRLF conversion notices. |
| Release build | NOT_RUN — not required for M01; M12 owns the release build gate. |

**Outstanding blockers and next steps**

1. Enable Windows plugin symlink support in the development environment, rerun flutter pub get, and resolve the project's intended SDK/lockfile pinning before committing environment-driven lock changes. Empty ignored .env contains no secrets and only supports offline asset bundling; obtain safe test configuration for real app runs.
2. Repair the pre-existing Firebase/GetIt test harness and obsolete counter test in an explicitly scoped test-maintenance change, and address the five baseline deprecations before claiming a clean shared gate. No exceptions have been approved or assumed.
3. Run full-app light/dark rendering and basic auth/navigation on an Android emulator/device using safe test services/accounts; check real network image-error behaviour, keyboard/insets and screen-reader navigation. Existing pages' explicit styling has not been fully audited.
4. Resume M01 on this branch; do not repeat the implemented foundation or begin M02 while blocked. After the required checks pass, update status/evidence, commit implementation plus memory, push the module branch and request review targeting feature/rizqmart-v2-ui. No integration merge is authorised by this handover; main stays untouched.

---

### 2026-12-11 — M01 source gate repaired; phone-free verification

- **Date/time (IST):** 2026-12-11 12:12.
- **Module / status:** M01 — Design foundation / VERIFIED for the Windows widget-test and Chrome validation scope requested by the owner. Not MERGED; Android/release readiness is not certified.
- **Branch / base:** `ui/m01-design-foundation` / `a8f9cf7ec520ff254e32b8422f54c9191880486e`. Continued the existing local work without stashing, resetting or creating another module branch.
- **Implementation commit / PR:** `85a48ee4b7bd557874b8060edc393feda98facd4`; pushed to origin/ui/m01-design-foundation. [Draft PR #2](https://github.com/AflahShadilk/rizqmart_app/pull/2) targets feature/rizqmart-v2-ui. No merge performed.
- **Integration merge:** none; integration and main refs remain unchanged.
- **Owner steering:** “OK DO NEXT” continued the documented M01 blockers; “CAN YOU DO WITHOUT A PHONE” selected phone-free checking; the owner requested reuse of the existing responsiveness file and permitted a suitable verification harness. These instructions do not approve a production transaction, release or main merge.

**Completed work and changed files in this follow-up**

- `lib/features/data/data_source/main/cart_data_source.dart` — added optional Firestore/Auth constructor injection, retaining the default Firebase instances and every existing no-argument caller. This is a testability seam only; cart methods/business rules are unchanged apart from formatting.
- `test/cart_data_source_test.dart` — uses fail-on-access Firebase fakes to verify five empty-user guard behaviours, including stream completion and rejected removal, without initializing or contacting Firebase.
- `test/widget_test.dart` — replaced the obsolete counter scenario with the actual SettingsPage, production named settings route, theme switch both ways and push/pop. Does not pretend to cover production startup/auth.
- `test/device_type_test.dart` — replaced the empty test with four boundary tests against the existing `lib/features/presentation/widgets/common/page_responsive.dart` Responsive utility (599/600/1023/1024 px). No second device-classification helper was introduced. Existing ResponsiveWrapper remains in use by the actual settings page.
- `lib/features/presentation/pages/main/payment/payment_selection_page.dart` — provides one RadioGroup for available payment options, keeping selection in the existing Cubit.
- `lib/features/presentation/pages/main/payment/widgets/payment_option_card.dart` — removed deprecated per-radio groupValue/onChanged; retained card callbacks and the insufficient-wallet guard.
- `test/payment_option_card_test.dart` — verifies radio/card selection, focused arrow-key navigation and insufficient-wallet exclusion with an offline wallet repository. No payment is submitted.
- `lib/features/presentation/pages/main/profile/help&about&setting/widgets/settings_appearance_section.dart` — uses activeThumbColor instead of deprecated activeColor.
- `pubspec.yaml` — declares Flutter >=3.35.0 for RadioGroup, matching the [official stable-release migration](https://docs.flutter.dev/release/breaking-changes/radio-api-redesign). Tested SDK is Flutter 3.38.0; older Flutter is no longer supported by this UI branch.
- `pubspec.lock` — retains the 14 changes required by this installed Flutter SDK's pinned transitive/test packages (characters, clock, collection, fake_async, leak_tracker family, matcher, meta, path, stack_trace, stream_channel, test_api, vector_math). Application package versions were not broadly upgraded; no new package was added.
- `.github/workflows/android-deploy.yml` — aligns its obsolete Flutter 3.22.3 pin to the tested 3.38.0. Deployment trigger, credentials and signing steps are unchanged; no workflow/deployment was invoked.
- `PROJECT_MEMORY.md` — updated current tracker and appended this record; prior handovers remain historical evidence.

**Environment repair**

- Prepared directory junctions only in ignored, generated Windows/Linux plugin-link folders, using paths from .flutter-plugins-dependencies. Flutter recognizes the existing links, so normal pub get now passes. No Windows security/Developer Mode setting was changed. Junctions are local tooling artifacts, not repository content.
- An Android debug build exhausted disk space while compiling shared_preferences_android's Gradle script. Stopped this task's build/compiler processes and removed only verified generated workspace build/test/baseline artifacts. Source files and user caches were preserved. Restored Flutter's automatic min-SDK edit and generated registrant churn; no Android configuration changes remain.
- No phone is needed for the tests/browser checks below. Emulator launch failed; its acceleration check reports the Android Emulator hypervisor driver is not installed. No driver or system setting was changed.

**Verification evidence — 2026-12-11, Windows 10 x64, Flutter 3.38.0 / Dart 3.10.0**

| Check | Actual result |
|---|---|
| `flutter pub get` | PASS — normal command completed after local plugin-link repair. |
| `flutter analyze` | PASS — “No issues found!”; all five baseline deprecations resolved without suppression. |
| `flutter test` | PASS — 33 relevant tests: 21 design-foundation, 5 cart guards, 4 existing Responsive boundary checks, 2 payment-option regressions, 1 existing settings/named-route/theme scenario. No skipped/empty tests. Final output in chat workspace work/m01-verification-tests.txt. |
| Formatting | PASS — direct dart.exe format --output=none --set-exit-if-changed over all 31 changed/added Dart files; zero changes needed. Direct executable handles the historical ampersands in the settings path safely. |
| `git diff --check` | PASS — no whitespace errors. Normal Git CRLF conversion notices only. |
| Local web preview build | PASS — flutter build web --no-pub --debug --no-web-resources-cdn --no-wasm-dry-run -t ../work/m01_browser_smoke.dart --output with the absolute chat-workspace work/m01-web path; exit 0, built in 76.9s. This compiles the temporary offline harness and imported existing routes/screens, not production service startup. |
| Chrome desktop and 320x740 UI checks | PASS — actual rendered light/dark typography and surfaces, action counter, disabled/loading primary action, validation error and valid email, password-toggle label, image fallback semantics, modal dialog, existing Settings route/theme switch/back, and invalid-product-arguments route's readable not-found view. Browser accessibility enabled for inspection. Temporary viewport override reset and test tab closed afterward. |
| Large text / contrast | PASS — existing foundation regression tests retain both themes at 200% text on 320x640 and 800x600, short-screen scrollable actions, contrast/touch targets and reduced motion. These are scoped shared-component checks, not a full visual audit of every legacy page. |
| Android emulator | NOT_RUN for app checks — configured Pixel_9 launch failed; acceleration check reports missing hypervisor driver. |
| Android debug build | FAIL — flutter build apk --debug, exit 1, “There is not enough space on the disk” in Gradle compilation after 976.1s. Existing Gradle/AGP/Kotlin support warnings also appeared. Generated artifacts cleaned and auto source edits restored; no native build pass claimed. |
| Production auth/Firebase/Stripe and release build | NOT_RUN — safe accounts/configuration and native environment still needed for later integration/release checks. No production service operation or financial transaction was performed. |

Browser development-server attempts initially stayed blank and one browser-control call timed out. A relative web-output path also caused shader write errors. Final validation used a self-contained web build with an absolute output path and locally served rendering assets; that build and the listed browser scenarios actually passed. The temporary harness/output/server files are in chat workspace work/, outside committed application source.

**Remaining work / next action**

1. Review the M01 branch/PR and integrate only into feature/rizqmart-v2-ui after authorised review. Do not mark MERGED until integration verification is performed. Do not modify main.
2. M02 is next after integration; reuse existing Responsive/ResponsiveWrapper, Cubits and route contracts. A smoke-test exploration confirmed unknown route names currently fall through to NavigationBarPage; safe not-found handling belongs to M02 and was not changed here.
3. Before Android integration/release certification, ensure adequate disk space, repair emulator acceleration or use a supported device, and rerun native build/runtime checks with safe test services. Phone-free M01 verification does not waive those later checks.

---

### 2026-12-11 — M01 integration verification / M02 authorisation

- Owner instruction: “we can check android later, do next module if first completed”. This authorises progressing from completed M01 and explicitly defers Android checks; it does not approve a main merge or release.
- Reviewed the M01 implementation/current PR head `66dd1b0d53bddb16b1840576826938ce195009ce` and verified its clean checkout and mergeability. Marked PR #2 ready and merged it only into feature/rizqmart-v2-ui, producing `68e26f3631691e3df576848828416f51b4320b31`.
- Updated the local integration checkout with a fast-forward and reran `flutter pub get` (PASS), `flutter analyze` (PASS, no issues, 233.1s), and `flutter test` (PASS, 33 relevant tests). Integration logs are in chat workspace work/m02-baseline-*.txt. Restored only generated registrant line-ending churn after the run.
- M01 is MERGED for the agreed phone-free development scope. Native build/runtime, production service integration and release gates remain outstanding with the previous environment evidence preserved above.
- main remains at `b57ebe1c197ce36a1b632f699959b618274c810b`; no main operation or release was performed.
- Next: create ui/m02-navigation from this verified integration checkout before source edits. Scope: five destinations, lazy retained roots with root-Navigator detail overlays, real cart quantity, safe route arguments/not-found handling, wishlist access and navigation/auth lifecycle compatibility. Reuse Responsive and existing Cubits/named routes. No new router/state package or page-wide redesign.

---

### 2026-12-11 15:53 IST — M02 navigation implementation and phone-free verification

**Status:** VERIFIED for the agreed phone-free development scope; awaiting review/integration.

**Branch:** `ui/m02-navigation`.

**Base:** `23edca82977164d54b0536797e2a923b0e764441`, the clean, verified UI integration branch, before any M02 source changes.

**Implementation commit / PR:** recorded in the follow-up review-reference entry. No M02 merge performed.

**Completed work and routing decision**

- Five labelled destinations: Home, Explore, Rizq AI, Cart and Account. Rizq AI opens the existing Cook Tonight form; its backend, matching logic and cart confirmation remain unchanged. Wishlist is reachable from the Home header and Account menu.
- Kept NavigationCubit, named routes, MaterialPageRoute, BLoC/Cubit and GetIt. No new dependency. Lazy IndexedStack roots preserve controllers, scroll and feature state; inactive roots exclude focus, tickers and Hero participation. Existing Responsive selects the mobile bar or desktop rail at its existing 1024px breakpoint; a retained PageContainer key preserves roots across that change.
- Deliberate detail approach: one root Navigator presents focused detail/payment/chat/auth routes above the retained roots, hiding the bar. Their Back pops the overlay; Back at a non-Home root selects Home before normal exit. There are no independently switchable per-tab detail stacks because focused routes cover the shell.
- Home and Explore own separate SearchCubits. Explore root and category overlays receive separate factory-created ExploreBlocs, preventing category requests from replacing the retained Explore catalog. Removed superseded global search/catalog providers.
- Cart badge sums actual item quantities, caps visual text at 99+, keeps the last quantity through transient loading/error states and clears on an empty cart. The shell starts the session stream once; CartPage does not start another. CartBloc cancels a replaced/session-ended stream and ignores stale generations. Session reset clears only in-memory state, never the stored cart.
- Root shortcuts reuse the existing shell. Auth entry/exit clears previous routes and roots. Guest Account now opens/disposes safely without a late-initialization crash. Profile load initialization failure has a retry action.
- Cook Tonight results reuse the feature Bloc above the result route. A result completing while AI is hidden remains available from AI instead of navigating over another tab. Form and serving state survive tab switching.
- RouteSettings are retained, initial navigation creates exactly one route, and unknown/malformed arguments open a readable not-found screen instead of silently creating another shell. Existing product, address, profile, order, payment and chat argument contracts are validated. Product details accept the existing shared ShowProductEntities contract, including cart items, with safe variant bounds/default zero.
- Notification chat arguments require a real order ID, safely handle IDs shorter than five characters and normalize optional metadata. No invented fallback order ID, new backend or notification permission behavior.

**Actual changed files** (all paths relative to the repository root)

| File | Change |
|---|---|
| `lib/di/bloc_providers.dart` | Global navigation owner, single initial route; remove superseded search/Explore providers. |
| `lib/di/register.dart` | ExploreBloc factory using existing use cases; formatter changes within this modified file. |
| `lib/features/data/data_source/services/notification_service.dart` | Safe pure chat argument adapter and notification caller. |
| `lib/features/presentation/bloc/main/cart/cart_bloc.dart` | One cancelable session stream and stale-event guard. |
| `lib/features/presentation/bloc/main/cart/cart_event.dart` | In-memory session reset and stream-result events. |
| `lib/features/presentation/cubits/navigation/navigation_cubit.dart` | Five named tab indices, bounds and correct current-index getter. |
| `lib/features/presentation/pages/auth/login_page.dart` | Both successful sign-in paths clear the old navigation stack. |
| `lib/features/presentation/pages/main/cart/cart_page.dart` | Use shell-owned cart subscription. |
| `lib/features/presentation/pages/main/cook_tonight/cook_tonight_page.dart` | Root-tab mode, retained result/Bloc lifetime and hidden-tab completion guard. |
| `lib/features/presentation/pages/main/dashboard/topbar_items.dart` | Wishlist entry, Account selection, safe sign-in transition and compact flexible row. |
| `lib/features/presentation/pages/main/dashboard/widgets/cook_tonight_dashboard_card.dart` | Select the single AI tab. |
| `lib/features/presentation/pages/main/navbar/navigation_bar.dart` | Retained responsive shell, cart badge/session and root Back behavior. |
| `lib/features/presentation/pages/main/navbar/widgets/bottom_navigation_bar_widget.dart` | Five accessible actions, real quantity badge and desktop rail. |
| `lib/features/presentation/pages/main/navbar/widgets/page_container.dart` | Lazy retained roots with scoped search, Explore and Cook Tonight providers. |
| `lib/features/presentation/pages/main/order/error_order.dart` | Reuse shell for Home. |
| `lib/features/presentation/pages/main/order/orders_page.dart` | Reuse shell on root fallback; current PopScope callback. |
| `lib/features/presentation/pages/main/order/success_page.dart` | Reuse shell for Home and Account/Orders. |
| `lib/features/presentation/pages/main/profile/profile_page.dart` | Guest/error initialization and safe Bloc disposal. |
| `lib/features/presentation/pages/main/profile/widget/profile_logout_button.dart` | Clear authenticated routes after logout. |
| `lib/features/presentation/pages/main/profile/widget/profile_options_list.dart` | Wishlist menu link. |
| `lib/features/presentation/pages/main/wishlist/widgets/wishlist_empty_state.dart` | Continue shopping reuses Home. |
| `lib/features/presentation/routes/app_navigation.dart` | New shared tab/auth transition helper. |
| `lib/features/presentation/routes/app_routes.dart` | Explicit root and shell aliases. |
| `lib/features/presentation/routes/rout_generator.dart` | Settings, arguments, not-found, root aliases and scoped category route. |
| `lib/features/presentation/widgets/common/not_found_page.dart` | Recovery action and AppBar. |
| `test/helpers/navigation_test_app.dart` | Offline service doubles and route/root fixtures for the actual shell. |
| `test/navigation_shell_test.dart` | Eight navigation, retention, badge, Back, auth-stack and responsive scenarios. |
| `test/route_generator_test.dart` | Thirty malformed-route, alias, entity, initial-stack and notification-contract checks. |
| `test/cart_session_test.dart` | Actual CartBloc subscription cancellation/reset/stale-event regression. |
| `test/navigation_feature_lifecycle_test.dart` | Guest ProfilePage, real Home AI shortcut and Cook Tonight form/result lifecycle. |
| `PROJECT_MEMORY.md` | Actual scope, files, verification, exceptions and handover. |

**Verification — Windows / Flutter 3.38.0 / Dart 3.10.0, 2026-12-11**

| Check | Actual result |
|---|---|
| Integration baseline before M02 | PASS — flutter pub get, clean flutter analyze and 33 tests on the merged M01 integration branch. work/m02-baseline-*.txt in chat workspace. |
| Format changed Dart files | PASS — direct dart.exe format on all 30 changed/added Dart files; zero changes needed at the final format gate. No dependency changes. |
| `flutter analyze --no-pub` | PASS — “No issues found!”, 9.6s, work/m02-final-analyze.txt. Initial style findings in the implementation/test helper were fixed without suppression. |
| `flutter test --no-pub` | PASS — all 75 tests, including 33 baseline and 42 new M02 checks, 25s on the final run. work/m02-final-tests.txt; focused M02 run also passed all 42. |
| `git diff --check` | PASS — no whitespace errors; ordinary LF/CRLF conversion notices only. |
| Offline browser build | PASS — flutter build web --no-pub --debug --no-web-resources-cdn --no-wasm-dry-run with work/m02_browser_smoke.dart and absolute work/m02-web output, exit 0, 92.2s. work/m02-web-build.txt. |
| Chrome desktop / 320x740 | PASS — actual shell rail/bar, all five destinations, visible badge 6, counter and entered search retained across tabs and breakpoint change. Product/payment/chat fixture overlays hide the bar and return to retained roots. Wishlist fixture and Go to cart reuse the shell; simulated sign-out/sign-in clears old roots and badge. |
| Chrome 320x740 / 200% text | PASS for shell scope — light/dark screenshots inspected, all labels/actions exposed to accessibility, wrapping labels fit without overflow; dark-mode tab actions exercised. Widget tests independently cover all five actions in both themes at that size/scale. |
| Production feature lifecycle with doubles | PASS — actual guest Account safely opens/signs in/disposes; real Home Cook Tonight shortcut selects AI; actual Cook Tonight form survives switches and delayed mocked results reuse the Bloc without navigating over Home. |
| Native Android build/runtime | NOT_RUN this module — explicitly deferred by owner. Previous missing hypervisor driver/disk-space failures remain documented in M01. Widget Back tests are not native Android certification. |
| Live Firebase auth/catalog/cart, push delivery, Gemini and payment transactions | NOT_RUN — checks use offline fixtures/doubles and validate route contracts, not live-service success. No production writes/transactions performed. Complete safe-service/native regression during later feature/integration gates. |

The first browser origin showed cached M01 service-worker content; checks used a fresh local origin on port 7359. Browser creation needed binding to the created tab after a temporary control error. Final scenarios above actually ran. Console inspection on the last preview showed Flutter startup lifecycle-buffer warnings and an unrelated browser-extension warning, with no application error. Temporary harness, web output and logs stay under chat workspace work/, outside production source. Viewport override reset and preview tab closed.

**Next actions**

1. Review the M02 PR targeting feature/rizqmart-v2-ui. Do not mark MERGED until review/integration and integration checks complete. Do not merge into main.
2. After M02 integration, start M03 from the clean updated integration branch. Preserve these route/auth stack contracts while improving auth UI and first-run flows.
3. Deferred Android/live-service/release checks remain required before release; the owner's phone-free development exception does not certify them.

---

### 2026-12-11 15:57 IST — M02 review reference

- Implementation and verification memory committed as `ef0b27ab58a16322258ec6a0376dd00fa9d952d4` and pushed to `origin/ui/m02-navigation`.
- Opened [draft PR #3](https://github.com/AflahShadilk/rizqmart_app/pull/3), head ui/m02-navigation, base feature/rizqmart-v2-ui at `23edca82977164d54b0536797e2a923b0e764441`. Attached the PR to this chat. Review remains pending; M02 is not merged.
- Final tests passed all 75; formatting checked all 30 changed Dart files and whitespace is clean. Temporary loopback preview servers stopped; viewport reset and preview tab closed.
- main and origin/main remain `b57ebe1c197ce36a1b632f699959b618274c810b`. Android/live-service/release gates remain deferred/unrun as recorded above.
- Next: review and integrate M02 only into the UI integration branch, verify that integration, then start M03. No M03 implementation in this branch.

---

### 2026-12-11 — M02 integration verification / M03 authorisation

- Owner instruction “NEXT” continues the recorded module sequence, including integration of verified M02 before M03. Android remains explicitly deferred; no main/release authorisation.
- Reviewed the clean M02 checkout and PR #3 head `bc0942998e42458b61ecf6d2f0653a77d10c0223`; verified mergeability and existing test evidence. Marked ready and merged only into feature/rizqmart-v2-ui, producing `fdab69c238fb719e49ad9b85890c815ce15ff7c6`.
- Fast-forwarded the integration checkout. `flutter pub get` PASS; `flutter analyze --no-pub` PASS (no issues, 198.5s; direct repeat also clean); `flutter test --no-pub` PASS (all 75, 21s). Logs in chat workspace work/m03-baseline-*.txt. Restore only generated registrant line-ending churn before branching.
- M02 is MERGED for the agreed phone-free scope. Native/live-service/release checks remain unrun as previously recorded. main remains `b57ebe1c197ce36a1b632f699959b618274c810b`.
- Next: create ui/m03-auth from this verified integration commit before source edits. Scope: real-session startup, persisted three-slide onboarding, themed responsive auth forms, inline validation/status, keyboard/autofill and duplicate-submit/loading behavior. Preserve Firebase use cases and M02 route contracts; no new package/backend change.

---

### 2026-12-11 — M03 splash, onboarding and authentication

**Status:** VERIFIED for the agreed phone-free/offline development scope; review/integration pending.
**Branch / base:** `ui/m03-auth` / `b520e5b56a8ec61710c224873937dd11e7da3517`, created from the clean verified UI integration branch before source edits.
**Implementation commit / PR:** recorded in the follow-up review-reference entry. No M03 merge performed.

**Completed work and preserved contracts**

- Replaced the Lottie-completion startup gate with a compact branded restoring state. Startup waits for Firebase Auth's first auth-state event; the legacy login boolean is no longer treated as proof of authentication. Signed-in users go to the shell even if the local onboarding flag is missing. Signed-out users see onboarding or sign-in according to the existing welcome preference. Startup errors offer retry, and late results after disposal are ignored.
- Three themed, scrollable onboarding slides cover groceries, shopping and the existing Cook Tonight capability. Removed unsupported farm/organic, one-hour delivery and refund promises. Next/swipe/Skip work, completion uses the existing welcome key, saves are guarded and failed saves can retry. Reduced motion uses jumpToPage and a nonanimated indicator; no production artificial delay.
- Shared responsive auth layout uses existing ResponsiveWrapper and AppSpacing. Existing logo retained in a compact header. Sign-in, registration and reset now use the central light/dark theme, bundled typography, scrollable forms, inline live-region feedback, keyboard actions, autofill hints and accessible password visibility controls.
- UI latches and all four existing auth Blocs prevent duplicate requests. Sign-in also locks the other sign-in method while one is pending. Request exceptions end loading with retryable feedback. Existing BLoC events, states, constructor contracts, use cases, repositories and Firebase operations remain in place; no new dependency or backend/configuration change.
- Trim name/email only; passwords and confirmation are passed unchanged. Login accepts any nonempty password so an existing credential is not rejected by registration policy. Registration retains its existing eight-character/uppercase/lowercase/number/special-character policy, fixes its misleading minimum-length message and checks confirmation inline. Email validation accepts plus-addresses and longer domain suffixes; Firebase remains authoritative.
- Registration success and reset success are explicit readable states with user-controlled return to sign-in, replacing timed/automatic navigation. Registration preserves the existing sign-in-after-success contract and its existing Firebase account/profile creation behavior. Back before completion reuses the existing login route and retains its form, with a safe direct-entry fallback.
- Auth success preserves M02's stack-clearing shell entry. Initial notification handling now runs after the destination is installed, both for restored sessions and fresh sign-in; optional notification failure cannot block the session. Notification routing and the route order are tested with an injected callback, not real push delivery.
- No M04 work, real account creation, reset email, OAuth interaction, production write, release or main operation.

**Actual changed files** (repository-relative)

| File | Change |
|---|---|
| `lib/features/presentation/bloc/auth/forgot/forgot_bloc.dart` | Pending-request guard and failure recovery. |
| `lib/features/presentation/bloc/auth/google/google_bloc.dart` | Pending-request guard, cancellation/exception recovery, legacy preference compatibility. |
| `lib/features/presentation/bloc/auth/signIn/signin_bloc.dart` | Pending-request guard, safe success ordering and failure recovery. |
| `lib/features/presentation/bloc/auth/signUp/signup_bloc.dart` | Pending-request guard, mismatch and exception recovery. |
| `lib/features/presentation/pages/auth/forgot_password.dart` | Responsive reset form, inline feedback, deliberate success and safe return. |
| `lib/features/presentation/pages/auth/login_page.dart` | Responsive email/Google sign-in, validation, loading, autofill and route integration. |
| `lib/features/presentation/pages/auth/sign_up_page.dart` | Responsive registration, confirmation, guards and deliberate success. |
| `lib/features/presentation/pages/auth/widgets/auth_page_layout.dart` | Shared auth layout and semantic inline status component, also reused by onboarding. |
| `lib/features/presentation/pages/onboarding/splash_screen.dart` | Real-session startup decision, progress/error/retry and lifecycle guards. |
| `lib/features/presentation/pages/onboarding/welcome1.dart` | Three-slide persisted flow, Next/Skip/save guards and reduced motion. |
| `lib/features/presentation/pages/onboarding/widget/onboarding_indicator.dart` | Theme-aware semantic page position and reduced-motion animation. |
| `lib/features/presentation/pages/onboarding/widget/welcome_page_widget.dart` | Reusable themed slide content without unsupported claims. |
| `lib/features/presentation/pages/validators/email_validator.dart` | Compatible frontend email validation. |
| `lib/features/presentation/pages/validators/password_validator.dart` | Consistent registration policy/messages; not applied to existing-login credentials. |
| `lib/features/presentation/routes/auth_navigation.dart` | Stack-safe sign-in/back and post-destination initial notification helper. |
| `lib/features/presentation/widgets/buttons/google_sign_button.dart` | Wrapping, disabled/loading Google action using the existing package logo asset. |
| `lib/features/presentation/widgets/common/app_logo.dart` | Compact accessible brand header using the unchanged logo. |
| `lib/features/presentation/widgets/common/auth_text_field.dart` | Compatible optional labels/autofill/keyboard/capitalization APIs; password suggestions disabled. |
| `test/helpers/auth_test_app.dart` | Offline use-case doubles and real auth/intro screen harness. |
| `test/auth_flow_test.dart` | 26 widget scenarios across startup, onboarding, auth results, state retention, reduced motion and layouts. |
| `test/auth_bloc_test.dart` | Five direct concurrent-request, mismatch, cancellation and unexpected-error regressions. |
| `PROJECT_MEMORY.md` | Actual module status, scope, evidence and handover. |

**Verification — 2026-12-11, Windows / Flutter 3.38.0 / Dart 3.10.0**

| Check | Actual result |
|---|---|
| Pre-edit integration baseline | PASS — pub get, clean analysis, all 75 tests on M02 integration. work/m03-baseline-*.txt. SDK version confirmed. No dependency/lockfile changes. |
| Final format gate | PASS — all 21 changed/added Dart files formatted; final no-change check passes. |
| Final analysis | PASS — no issues; work/m03-final-analyze.txt. Initial curly-brace style findings fixed without suppression. |
| Final tests | PASS — all 106 tests, 75 baseline and 31 new M03 scenarios; work/m03-final-tests.txt. Initial password-visibility test used the wrong framework widget type and was corrected; no test was skipped. |
| Whitespace / scope | PASS — git diff --check; no unrelated source, dependency, Firebase/signing or native configuration edits. |
| Offline web build | PASS — debug web preview with no external rendering CDN, absolute work/m03-web output and work/m03_browser_smoke.dart entry; work/m03-web-build.txt. Rebuilt after the reduced-motion fix. |
| Actual browser / normal text | PASS — Brave (Chromium), desktop and 320x740: three slides, Get started, persisted welcome across fresh splash launch, real sign-in/reset screens, required-field errors, mocked credential error/retry, mocked Google cancellation, offline sign-in success and reset success. The connected browser was Brave; no Chrome-specific/native certification claimed. |
| Actual browser / large text | PASS for inspected scope — dark signup at 320x740 and 200% text; full form scrolls to Create account and sign-in action. Eight widget cases separately verify login/signup/reset/onboarding at 320x640, both themes, 200% text and 240px simulated keyboard inset. |
| Browser console / cleanup | PASS — final preview error/warning log empty. Viewport reset, preview tab closed and identified loopback server stopped. Browser text automation needed a focused input and settled frame; final listed scenarios actually ran. |
| Android build/runtime | NOT_RUN — deferred by owner. Prior native environment blockers remain in M01; no driver/settings change. |
| Live Firebase/OAuth/reset delivery/push/release | NOT_RUN — no safe test service/accounts were provided. Real Blocs and screens were exercised with offline use-case/session/notification doubles; actual Firebase session hydration, OAuth platform configuration, reset email delivery and push delivery still need safe-service integration checks. |

The temporary browser harness adds a small simulated response delay only under chat workspace work/, outside production source. Offline preview artifacts/logs remain there. No production service was contacted for verification.

**Next steps**

1. Review the M03 PR targeting feature/rizqmart-v2-ui; keep it unmerged until review and the accepted verification scope are confirmed.
2. Integrate only into the UI integration branch, verify that integration, then start M04 — Home dashboard and notifications from the updated clean integration branch.
3. Run deferred native and safe-service auth/notification scenarios before release certification. The owner's Android deferral and offline development checks are not a live-service/release pass.

---

### 2026-12-11 17:39 IST — M03 review reference

- Implementation and verification memory committed as `e91ae35dcee56a659784a1a5b44e2b6e41c85ec2`, pushed to origin/ui/m03-auth.
- Opened and attached [draft PR #4](https://github.com/AflahShadilk/rizqmart_app/pull/4), targeting feature/rizqmart-v2-ui at `b520e5b56a8ec61710c224873937dd11e7da3517`. Review pending; no M03 merge performed.
- Final source gate: clean analysis (133.2s), all 106 tests (22s), all 21 Dart files format clean, whitespace clean, rebuilt offline web preview (57.7s). The reduced-motion regression is included in that final run. Browser inspection preceded only that nonvisual transition fix; the final source build and regression verify it.
- main and origin/main remain `b57ebe1c197ce36a1b632f699959b618274c810b`. No native configuration, backend, dependency or production service operation was performed.
- Next: review/integrate M03 only into the UI integration branch, verify integration, then start M04. Native and live-service verification remain outstanding as recorded above.

---

### 2026-12-11 — M03 integration verification / M04 authorisation

- Owner instruction “NEXT” continues the recorded module workflow, including integration of verified M03 before M04. Android remains deferred; no main/release authorisation.
- Reviewed the clean M03 checkout/PR #4 at `30173afa0971043ab67e924759cf5334529c8bbf`, confirmed mergeability and recorded checks. Marked ready and merged only into feature/rizqmart-v2-ui, producing `05b469f144b129fc427d95956e25357a2d511bc0`.
- Fast-forwarded integration and reran pub get (PASS), analysis (PASS, no issues, 14.7s), and all 106 tests (PASS, 24s). Logs in chat workspace work/m04-baseline-*.txt. Restore only verified generated registrant line-ending churn before branching.
- M03 is MERGED for the agreed phone-free/offline scope; native/live-service/release checks remain unrun as documented. main remains `b57ebe1c197ce36a1b632f699959b618274c810b`.
- Next: create ui/m04-home from this clean verified integration checkout before source edits. Scope: responsive Home/header/search, real flat catalog categories, compact product cards and cart/wishlist sync, real coupons, working AI shortcut and notification list/preview/actions. Keep existing architecture and financial rules; no hierarchy/schema/backend or future-module redesign.

---

### 2026-12-11 18:45 IST — M04 Home and notifications

**Status:** VERIFIED for the owner's agreed phone-free/offline development scope; review/integration pending.
**Branch / base:** `ui/m04-home` / `8a73d0a7f2a3107335188057de7e2d1c3a529d5d`, created from the clean verified UI integration branch before source edits.
**Commit / PR:** recorded in the follow-up review reference. No M04 merge performed; main remains unchanged.

**Completed scope and preserved behaviour**

- Responsive Home uses the existing ResponsiveWrapper, central light/dark theme, retained navigation shell and named routes. The header scrolls with the page so the keyboard/large text can leave room for results. Search trims matching input, covers actual name/brand/flat category, retains the entered query across tabs, updates against new catalog snapshots and has a clear action. Loading, empty, failed initial loads and cached refresh failures have readable recovery. Pull-to-refresh finishes on a catalog result, with timeout feedback rather than a fake success delay.
- Home shows the actual default saved address and offers an explicit saved-address route or current-location request. Opening Home does not request GPS permission. A chosen Home location is a local UI preference; checkout still confirms its own address in the existing flow. Wishlist, notifications and account actions reuse existing routes. The Cook Tonight action opens the existing AI tab; Gemini/backend functionality is unchanged.
- Product cards use actual first-variant data, optional real image or shared fallback, unit, valid MRP/percentage discount, two-decimal price and known stock. Ratings appear only when backed by reviews. Malformed price/variant/stock data cannot enable purchase. No fake ETA, popular products, ratings or stock. Home previews eight products; See All receives the actual matching list and uses scrolling rows. The small Home grid uses natural-height eager rows so scrolling does not recycle its controls; the larger See All list retains lazy rows.
- Shared Add/quantity and wishlist buttons use confirmed shared Bloc state, accessible actions, auth guards and pending guards. Home quantities allow removal at one and cap increments at the smaller of known variant stock and the existing limit of 20. This is a UI snapshot guard; no inventory transaction/business rule or backend was changed. Home and See All report write errors on the active route, without optimistic success messages. Existing constructor callers remain compatible.
- Offers use actual active, unexpired, usable coupon data, with loading/error/retry/empty states. Manual horizontal browsing replaces the timer-driven carousel. Details show actual amount/percentage, minimum spend, applicability and expiry, and browse loaded eligible products through the existing route. Eligibility and discount application remain checkout responsibilities; no coupon is automatically applied. The previous banner's fabricated promotions were removed.
- Notification preview adapts to a mobile bottom sheet or wider dialog, and the full list hides the shell navigation. Both use the same typed items/read state and shared empty/retry/error presentation. Loaded items survive failures and expose retry; unread counts come from confirmed items. Mark read, mark all read and confirmed clear use the existing repository. Pending operations are guarded, wrong-user writes rejected and stale stream callbacks ignored. Order/chat routing reuses existing routes and M02 payload validation, including short IDs and malformed optional metadata. Clear confirmation is tested only with disposable offline fixtures.
- Catalog, wishlist and notification subscriptions are replaced/cancelled deliberately. Session disposal resets local presentation memory and does not remotely clear the cart, wishlist or notifications. No data/domain/schema/admin/native/configuration/dependency changes or new packages.

**Actual changed files** (repository-relative; 35 production Dart files, three test files and this memory)

| File | Change |
|---|---|
| `lib/features/presentation/bloc/main/dashboard/dash_bloc.dart` | Catalog subscription lifecycle, error recovery, generation and reset. |
| `lib/features/presentation/bloc/main/dashboard/dash_event.dart` | Compatible generation metadata and reset event. |
| `lib/features/presentation/bloc/main/wishlist/wish_list_bloc.dart` | One retained stream, guarded writes, failure cache and reset. |
| `lib/features/presentation/bloc/main/wishlist/wish_list_event.dart` | Stream and local-reset events. |
| `lib/features/presentation/bloc/notification/notification_bloc.dart` | Active-user stream, retained data, guarded writes and reset. |
| `lib/features/presentation/bloc/notification/notification_event.dart` | Compatible generation metadata and reset. |
| `lib/features/presentation/bloc/notification/notification_state.dart` | Compatible updating/message fields. |
| `lib/features/presentation/cubits/coupon/coupon_cubit.dart` | Duplicate-load and exception/disposal guards. |
| `lib/features/presentation/cubits/dashboard/search/dash_board_search_cubit.dart` | Trimmed name/brand/category matching. |
| `lib/features/presentation/pages/main/cart/widget/cart_quantity_counter.dart` | Shared accessible stock-aware counter; compatible defaults. |
| `lib/features/presentation/pages/main/dashboard/dashboard_page.dart` | Responsive Home, inline search, catalog recovery/refresh and lifecycle. |
| `lib/features/presentation/pages/main/dashboard/topbar_items.dart` | Explicit location selection and functional top actions. |
| `lib/features/presentation/pages/main/dashboard/product_card.dart` | Theme, actual variant data, safe availability and shared controls. |
| `lib/features/presentation/pages/main/dashboard/see_all_page.dart` | Responsive list and active-route mutation errors. |
| `lib/features/presentation/pages/main/dashboard/notifications_page.dart` | Full notification states, actions, retry and guest access. |
| `lib/features/presentation/pages/main/dashboard/widgets/all_products_section.dart` | Preview/result count/See All. |
| `lib/features/presentation/pages/main/dashboard/widgets/product_grid.dart` | New responsive natural-height rows. |
| `lib/features/presentation/pages/main/dashboard/widgets/home_categories.dart` | New shortcuts derived from actual flat categories. |
| `lib/features/presentation/pages/main/dashboard/widgets/cook_tonight_dashboard_card.dart` | Compact themed existing AI shortcut. |
| `lib/features/presentation/pages/main/dashboard/widgets/exclusive_offers_section.dart` | Actual usable coupons and recovery states. |
| `lib/features/presentation/pages/main/dashboard/widgets/auto_scrolling_coupon_list.dart` | Natural-height manual horizontal browsing; legacy API retained. |
| `lib/features/presentation/pages/main/dashboard/widgets/coupon_card.dart` | Actual offer terms and eligible-product route. |
| `lib/features/presentation/pages/main/dashboard/widgets/notification_button.dart` | Confirmed badge and responsive preview. |
| `lib/features/presentation/pages/main/dashboard/widgets/notification_dropdown.dart` | Shared list/status/actions in bounded preview. |
| `lib/features/presentation/pages/main/dashboard/widgets/notification_dropdown_header.dart` | Wrapping heading, actions and close control. |
| `lib/features/presentation/pages/main/dashboard/widgets/notification_dropdown_footer.dart` | Safe close-then-open full list. |
| `lib/features/presentation/pages/main/dashboard/widgets/notification_item.dart` | Shared typed item/read/routing behaviour. |
| `lib/features/presentation/pages/main/dashboard/widgets/dropdown_notification_item.dart` | Compatible compact item wrapper. |
| `lib/features/presentation/pages/main/dashboard/widgets/notification_empty_state.dart` | Shared themed empty state. |
| `lib/features/presentation/pages/main/dashboard/widgets/notification_actions.dart` | New read-all and confirmed-clear menu. |
| `lib/features/presentation/pages/main/dashboard/widgets/notification_status_message.dart` | New shared retained-error/retry feedback. |
| `lib/features/presentation/widgets/buttons/add_to_cart_button.dart` | Compatible shared confirmed quantity/pending/auth controls. |
| `lib/features/presentation/widgets/buttons/like_button.dart` | Compatible confirmed wishlist/pending/auth controls. |
| `lib/features/presentation/widgets/page_reusable_widgets/offer_banner_widget.dart` | Compact brand banner with working Explore action. |
| `lib/features/presentation/widgets/search_helper/search_bar.dart` | Compatible themed labelled search and clear control. |
| `test/helpers/home_test_app.dart` | Offline repositories/auth/address doubles with actual Blocs, Home/See All/notifications and shell. |
| `test/home_dashboard_test.dart` | 19 Home/notification widget scenarios, including both themes, large text, keyboard, routes, writes and refresh. |
| `test/home_bloc_test.dart` | Eight state regressions for cancellation/retry/stale callbacks/guarded writes/cache/reset/coupon exceptions. |
| `PROJECT_MEMORY.md` | Actual status, changed files, evidence, limits and handover. |

**Verification — 2026-12-11, Windows / Flutter 3.38.0 / Dart 3.10.0**

| Check | Actual result |
|---|---|
| Pre-edit integration baseline | PASS — pub get, clean analysis, all 106 tests; work/m04-baseline-*.txt. No dependency changes. |
| Final formatting | PASS — direct dart.exe format --output=none --set-exit-if-changed on all 38 changed/added Dart files; zero changes. |
| Final analysis | PASS — flutter analyze --no-pub, no issues, 14.1s; work/m04-final-analyze.txt. All style/unused-import findings fixed without suppression. |
| Final full suite | PASS — flutter test --no-pub, all 133 tests, 28s: 106 baseline plus 27 M04 (19 widget/eight state); work/m04-final-tests.txt. No skipped/empty tests. |
| Widget/state scenarios | PASS — dependency startup/no automatic GPS; category/details, explicit addresses, trimmed search/tab retention/new snapshots/clear, cart confirmation/deduplication/stock/removal/failure, shared wishlist, malformed/same-ID products, initial errors/empty/retry, genuine coupon filtering/details, eight-product preview/12-product See All scroll, preview dismiss/full-list, read/clear confirmation, retained errors/retry, order/chat/general routing, stream disposal/stale generations and no remote deletion on reset. |
| Responsive/keyboard | PASS in widget harness — Home and notification preview, light/dark at 320x640, 200% text and 200px simulated keyboard inset. Existing Responsive boundary and navigation regression tests remain in the full suite. |
| Offline web build | PASS — debug web build with local rendering assets, temporary work/m04_browser_smoke.dart entry and absolute work/m04-web output, 102.6s; work/m04-web-build.txt. Subsequent source change only adds See All error listeners and lint braces/import cleanup, covered by the final suite/analysis; browser build predates that change. |
| Actual browser inspection | PASS for inspected scope — Brave/Chromium desktop and 320x740: Home header/category/AI/offer layout, mobile product/fallback/stock controls, confirmed Add/quantity/cart badge, wishlist confirmation, trimmed category search, desktop notification preview/mark-all-read/full-list route; dark 320px at 200% text Home, scrolling cards and notification sheet/footer/dismissal. Browser uses actual widgets with offline fixtures. No live catalog/service pass claimed. |
| Browser diagnostics/cleanup | No application errors observed. Flutter preview logged two service-worker startup timeouts and recovered; missing favicon requests also appeared in local server output. Preview tab closed, viewport reset and this task's loopback server stopped. |
| Whitespace/scope/Git | PASS — git diff --check. Branch remains ui/m04-home, based on verified integration; main/origin/main stay b57ebe1c197ce36a1b632f699959b618274c810b. |
| Android/runtime/live services/release | NOT_RUN — Android deferred by owner. Live Firestore catalog/coupons/cart/wishlist/notification writes, actual GPS permissions/geocoding and push delivery need a safe test environment. No production writes, payment, account operation or release performed. |

Initial widget failures exposed scrolling/layout assumptions, tooltip finder types and fixture cancellation scheduling. The final tests use explicit settled scroll/refresh frames and allow asynchronous fixture cancellation to finish; no failure was skipped. An earlier automatic approval-review usage limit interrupted the SDK command; owner instruction CONTINUE resumed it and the required SDK checks subsequently ran successfully. This is no longer a verification blocker.

**Next steps and limits**

1. Review the M04 draft PR targeting feature/rizqmart-v2-ui. Merge only after authorised review, then verify that integration and update status to MERGED. Do not merge into main.
2. Start M05 from the clean verified integration branch. Current Home shortcuts use actual flat product category values and the existing category route. Inspect category/product models, Firestore queries/indexes and admin compatibility before implementing hierarchy. Do not invent subcategories or migrate schema without approval; record the hierarchy acceptance criterion as blocked if the data is unavailable.
3. M06/M07 own the remaining details/wishlist/checkout redesign, transaction-level inventory validation and checkout address consistency. M11 owns broader AI presentation; existing Gemini operations remain untouched.
4. Run Android and safe live-service/push/location/network-image integration checks before release. The offline harness's other tab roots and details/category/order/chat/address destinations are clearly labelled fixtures; tests verify route contracts/arguments there, not their service integrations. Phone-free verification does not certify release readiness.

---

### 2026-12-11 18:48 IST — M04 review reference

- Implementation and verification memory committed as `30f19990c3288e4c4ca050fee19e457fab0ec24e`, pushed to origin/ui/m04-home.
- Opened and attached [draft PR #5](https://github.com/AflahShadilk/rizqmart_app/pull/5), targeting feature/rizqmart-v2-ui at `8a73d0a7f2a3107335188057de7e2d1c3a529d5d`. Review pending; M04 remains VERIFIED, not MERGED.
- Final source gate: no analyzer issues, all 133 tests pass, all 38 Dart files format clean, whitespace clean. Browser/Android/live-service scope and limitations are recorded above. The follow-up commit changes only this review reference.
- main and origin/main remain `b57ebe1c197ce36a1b632f699959b618274c810b`. Next: authorised M04 review/integration and integration verification, then M05 schema/discovery audit from the clean integration branch.

---

### 2026-12-11 21:25 IST — M04 re-verification and M05 Explore/discovery

**Status:** M04 VERIFIED, merge pending owner approval. M05 VERIFIED for the interim flat-category scope; hierarchy criterion BLOCKED.
**Branch / base:** `ui/m05-discovery`, created from `ui/m04-home` at `d808842c67777b8dfa276bed2ee7363e8951a72d` (stacked) because the M04 merge into the integration branch was not authorised in this session. Rebase or retarget is not needed once PR #5 merges: the M05 PR targets `feature/rizqmart-v2-ui` and will then show only M05 commits.
**Environment:** cloud Linux container, Flutter 3.38.0 / Dart 3.10.0 (same versions as earlier Windows runs). The gitignored `.env` asset is absent in a fresh clone, so an empty placeholder `.env` was created locally (not committed) to let `flutter test` build the asset bundle.

**M04 re-verification (PR #5 head d808842)**

- flutter pub get PASS; flutter analyze PASS (no issues); flutter test PASS (all 133).
- Merging PR #5 into `feature/rizqmart-v2-ui` was blocked by the session's automated safety check; the owner was asked to approve the merge. No merge was performed and main is unchanged.

**M05 schema gate (inspected, no data/domain/schema changes)**

- `categories` documents: id plus `name`/`categoryName` and an image under several legacy keys (`logoUrl`, `image`, `categoryImage`, ...). No parent or subcategory field.
- `products` documents: flat `category` string matched by name, `brand`, `discount` (product level), `variantDetails[]` with `unitName`, `unitType`, `mrp`, `quantity`, `imageUrls`; optional `rating`/`reviewCount`. No subcategory, product type, created date or sales count.
- Queries: `getAllProducts` streams the whole `products` collection; no paging, so client-side filtering covers the full catalog. No new Firestore index is needed.
- Hierarchy (Main -> Subcategory -> Product type) therefore cannot be built from real data. Subcategory and product-type chips are omitted rather than faked. Enabling them needs an additive `parentId`/`subcategory` field, admin CRUD in rizqmart_admin and an owner-approved migration plan.

**Completed scope (interim flat categories)**

- Explore landing: sticky title and search, responsive category grid built from the categories collection plus any product-only (legacy) category, real per-category product counts and images with fallback. Search is debounced (300 ms), matches name/brand/category, shows inline result cards with a count and a distinct no-results state. The fragile overlay dropdown with a hardcoded offset was removed.
- Category browser (existing `productByCategory` route and argument contract unchanged): left sidebar (88 dp phone, 112 dp at 600+) with image, label, selected indicator and selected semantics; it scrolls independently and switching category does not push a route. Below 360 dp or above 1.3x text it becomes a horizontal category chip bar.
- Sticky result header: product count, sort menu (Featured, price low/high, biggest discount, top rated using only reviewed ratings), filter button with active-count badge, removable active-filter chips and Clear all.
- Filter sheet built only from loaded fields: in stock only, on offer only (real discount), brand and pack size (only shown when more than one option). Category change resets brand/pack size but keeps stock/offer/sort/search. Empty category ("No products in X yet") is distinct from zero filtered results ("No matching products" with Clear filters and search).
- One card per product; the pack-size filter selects the matching variant, which is passed to the shared card, cart button and details route. Search within the category is debounced and combines with filters. State is held by the page's `FilterCubit`, so returning from details keeps category, filters, sort and search.
- Shared `ProductCard` now accepts any `ShowProductEntities` and an optional `variantIndex` (default 0, so Home/See All callers are unchanged). Its validated price/stock/image parsing moved to `VariantValues` and is reused by discovery sorting/filtering.
- `ExploreBloc`: the three load handlers share one path that turns stream errors into a retryable failure state and ignores results from superseded requests. Events, states and DI registration unchanged.
- Cart/wishlist errors are shown on the active category route. No data, domain repository, Firestore, admin, native, dependency or routing changes.

**Changed files**

| File | Change |
|---|---|
| `lib/features/domain/utils/product/variant_values.dart` | New validated variant price/MRP/discount/stock/image/unit values. |
| `lib/features/presentation/pages/main/dashboard/product_card.dart` | Accepts ShowProductEntities and variantIndex; uses VariantValues. |
| `lib/features/presentation/bloc/main/explore/explore_bloc.dart` | Shared load path, error handling, stale-request guard. |
| `lib/features/presentation/cubits/productbycategory/catalog_filter.dart` | New category options, filter/sort/search over the loaded catalog. |
| `lib/features/presentation/cubits/productbycategory/filter_cubit.dart`, `filter_state.dart` | Category selection, stock/offer filters, sort and query; compatible `applyFilter`. |
| `lib/features/presentation/cubits/productbycategory/filteritem/filter_cubit.dart`, `filter_state.dart` | Draft stock/offer toggles in the sheet. |
| `lib/features/presentation/pages/main/explore/explore_page.dart` | Landing redesign, debounced inline search, recovery states. |
| `lib/features/presentation/pages/main/explore/product_by_category_page.dart` | Sidebar/chip browser, sticky filter bar, empty/no-match states. |
| `lib/features/presentation/pages/main/explore/filter_bottom_sheet.dart` | Themed sheet with real-field filters. |
| `lib/features/presentation/pages/main/explore/widgets/explore_category_grid.dart` | Responsive tiles with counts and semantics. |
| `lib/features/presentation/pages/main/explore/widgets/filtered_product_grid.dart` | Lazy natural-height rows of shared product cards. |
| `lib/features/presentation/pages/main/explore/widgets/category_sidebar.dart` | New sidebar and narrow-screen chip bar. |
| `lib/features/presentation/pages/main/explore/widgets/discovery_filter_bar.dart` | New count/sort/filter/active-chip header. |
| `lib/features/presentation/pages/main/explore/widgets/explore_search_dropdown.dart` | Deleted; replaced by inline results. |
| `test/helpers/explore_test_app.dart` | Offline explore repository, fixtures and harness reusing Home cart/wishlist fixtures. |
| `test/explore_filter_test.dart` | Seven filter/sort/cubit/bloc unit tests. |
| `test/explore_discovery_test.dart` | 14 widget scenarios. |
| `PROJECT_MEMORY.md` | Status, evidence and handover. |

**Verification — 2026-12-11, Linux container / Flutter 3.38.0 / Dart 3.10.0**

| Check | Actual result |
|---|---|
| Pre-edit baseline (M04 head) | PASS: pub get, analysis clean, all 133 tests. |
| Formatting | PASS: `dart format --output=none --set-exit-if-changed` on all 18 changed/added Dart files, zero changes. |
| flutter analyze --no-pub | PASS: no issues (3.5 s). |
| flutter test --no-pub | PASS: all 154 tests (133 existing plus 21 new), no skips. |
| Widget scenarios | PASS: landing counts incl. empty and legacy categories and route argument; debounced landing search, results and clear; landing failure/retry; sidebar selection semantics, in-place switching without routes, sort retained across categories, empty category; filter sheet apply, badge, chip removal, no-match and clear; pack-size variant passed to details and state kept after back; debounced in-category search across category change; confirmed cart add; 320 px at 200% text in light/dark (chip bar, scroll, sheet) and landing; 360 px sidebar scroll; 900 px wide sidebar and multi-column grid. |
| git diff --check | PASS. |
| Browser / Android / live Firestore | NOT_RUN: no device or safe test project in this session; owner previously deferred Android. |

Initial test failures were test-side (lazy rows off screen, an extra matching chip, an uninitialised fixture cart, a menu tap warning) plus one real layout bug: the filter sheet header squeezed its title at 320 px / 200% text, fixed by letting the header wrap.

**Known limits**

- On phones narrower than about 420 dp the sidebar leaves room for one product column, because the shared quantity control needs about 148 dp per card with 48 dp touch targets. A compact shared quantity control could allow two columns; it belongs with the shared card work in M06.
- Popularity and newest sorts are omitted (no sales or created-date fields). Hierarchy chips are omitted (no data).

**Next action**

1. Owner: approve merging PR #5 (M04) into `feature/rizqmart-v2-ui`; then review/merge the M05 PR into the same branch and re-run the integration gate. Never main.
2. Owner decision for the hierarchy: approve an additive subcategory schema plus admin work, or accept the flat-category scope for this UI programme.
3. Then start M06 from the updated integration branch.

---

### 2026-12-11 21:35 IST — M04 integration

- Owner approved merging PR #5 via the thread decision card. Marked ready and merged only into feature/rizqmart-v2-ui, producing `e7f976c01676f020908c3b72f71f31f71316c332`.
- Integration verification (Linux, Flutter 3.38.0): flutter analyze PASS (no issues), flutter test PASS (all 133). main/origin/main remain `b57ebe1c197ce36a1b632f699959b618274c810b`.
- Merged the integration branch into ui/m05-discovery so PR #6 shows only M05 work. Next: review/merge PR #6 into the integration branch, then M06.

---

### 2026-12-11 22:15 IST — M05 integration and M06 product details, reviews and wishlist

**M05 integration:** owner approved via the thread card; PR #6 merged into feature/rizqmart-v2-ui as `89c217b830e46e5365c89ec42b3bcff23b17eaa6`. Integration gate: analysis PASS, all 154 tests PASS. main unchanged at `b57ebe1`. The owner then gave a standing instruction to merge verified module PRs without asking (recorded above).

**M06 status:** VERIFIED. Branch `ui/m06-product` from integration `89c217b`. Linux container, Flutter 3.38.0 / Dart 3.10.0, local untracked empty `.env` as before.

**Completed scope**

- Details page rebuilt as one responsive layout: app bar with product name and wishlist heart (the placeholder share buttons that did nothing are removed), image gallery, details list, and a sticky purchase bar. At 840 dp and wider the gallery sits beside the details.
- Live data: the existing `SingleProductBloc` (previously created but unused) now drives the page, so price, stock and variants come from the current product. Wishlist snapshots (ids `<id>_variant_<n>`, no discount stored) open the live product and saved variant; if refresh fails a notice says saved details are shown.
- Variant chips show pack size, real price and out-of-stock state. Changing variant updates image, price, MRP/discount, stock and the purchase bar and resets the gallery to the first image.
- Gallery: swipe plus previous/next buttons, position semantics, dots, fallback when no images.
- Price/stock via shared `VariantValues`; ratings shown only when backed by reviews; description hidden when empty with Read more for long text.
- Offers reuse the M04 usable-coupon rule (moved to `domain/utils/coupon/usable_coupon.dart`, also used by Home) filtered to the product; terms shown; nothing auto-applied.
- Purchase bar: quantity limited by min(stock, existing per-item limit 20) minus what is already in the cart; add or update via existing cart events; success snackbar (with View cart) only after the cart confirms; errors shown; guests go to sign-in. The old optimistic toast, the timed overlay dialog that could pop the page, and the unused `ProductCartCheckCubit` are removed.
- Reviews: preview of three, See all page sharing the same `ReviewBloc`, loading/error/retry/empty states. Write/Edit only when the existing purchase check allows it; review dialog now a shared `openReviewDialog` with labelled field and 500-char limit. `ReviewBloc` takes an optional `FirebaseAuth` (DI unchanged), keeps reviews visible when the purchase/own-review lookup fails, and reloads after a failed submit.
- Wishlist page: live catalog data via the existing `DashBloc`, shared `ProductCard` (heart removes, cart button adds the real product id/variant), items no longer in the catalog marked and removable, count in title, empty/guest/error states.

**Changed files**

| File | Change |
|---|---|
| `lib/features/domain/utils/coupon/usable_coupon.dart` | New shared usable-coupon rule and discount label. |
| `lib/features/presentation/bloc/main/review/review_bloc.dart` | Optional auth, resilient eligibility, reload after failed submit. |
| `lib/features/presentation/cubits/product/product_cart_check_cubit.dart` | Deleted (unused after redesign). |
| `lib/features/presentation/pages/main/dashboard/widgets/coupon_card.dart`, `exclusive_offers_section.dart` | Use the shared coupon helper; behaviour unchanged. |
| `lib/features/presentation/pages/main/product_details/view_details_page.dart` | Live, responsive page composition. |
| `lib/features/presentation/pages/main/product_details/reviews_page.dart` | Themed list, states, shared bloc, eligibility-based write/edit. |
| `lib/features/presentation/pages/main/product_details/widgets/*` | Gallery, title, price/stock, variant chips, description, offers, reviews, review card/dialog; new `product_purchase_bar.dart`. |
| `lib/features/presentation/pages/main/wishlist/wish_list_page.dart`, `widgets/wishlist_product_grid.dart`, `widgets/wishlist_empty_state.dart` | Live-data wishlist with shared cards; `wishlist_remove_button.dart` deleted. |
| `test/helpers/product_test_app.dart`, `test/product_details_test.dart` | Offline product/review fixtures registered in GetIt; 14 scenarios. |
| `test/helpers/home_test_app.dart` | Fixture user exposes `photoURL`. |

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration 89c217b) | PASS: analysis clean, 154 tests. |
| Formatting | PASS: 22 changed/added Dart files, zero changes. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 168 (154 + 14 new). |
| Scenarios | PASS: live price/discount/stock/rating/offer/review preview; variant switch to out-of-stock blocks purchase; quantity capped at stock, add confirmed by cart, in-cart limit; cart failure shows error and no success; wishlist snapshot opens live product and saved variant; failed refresh notice; purchaser writes review with variant and sees confirmation; failed purchase check keeps reviews; See all page; wishlist live card, unavailable item removal and count; empty wishlist; 320 px at 200% text light/dark; 1100 px side-by-side layout. |
| git diff --check | PASS. |
| Not run | Multi-image gallery swipe with real network images (widget tests cannot load network images, so fixtures have none); browser, Android, live Firestore. |

**Next action:** merge the M06 PR into the integration branch, verify, then start M07 (cart, checkout, coupons, addresses).

---

### 2026-12-11 22:20 IST — M06 integration

- PR #7 merged into feature/rizqmart-v2-ui under the owner's standing approval: `c96a26600d25fe310d1d5800ed542aa75fcc5c93`.
- Integration gate (Linux, Flutter 3.38.0): analysis PASS (no issues), all 168 tests PASS. main unchanged at `b57ebe1`.
- Next: M07 on `ui/m07-checkout` from this commit.

---

### 2026-12-11 22:09 IST — M07 cart, checkout, coupons and addresses

**Branch:** `ui/m07-checkout` from integration c96a266.

**Completed**
- Cart: compact cards (image, name, unit, price with struck MRP/discount, line total, labelled remove with confirmation, tap opens details), quantity counter capped at min(stock, existing limit 20). Stock comes from the live catalog (`DashBloc`) when loaded, else the cart snapshot. Out-of-stock, unavailable, malformed-price and over-stock rows are flagged; over-stock offers "Set quantity to N"; checkout stays disabled until fixed. Sticky bar with item total, savings and Checkout. Guest, loading, retryable load error and empty ("Start shopping") states. Count in title.
- `CartBloc`: a failed add/remove/update now emits the error and then restores the last loaded items, so pages no longer go blank after a failed write. Totals use `CouponEngine` (one pricing rule for cart and checkout).
- Dedicated checkout route `/checkout` (`pages/main/checkout/`) replacing the old bottom sheet (`show_order_files.dart` deleted, along with unused `cart_checkout_helpers.dart`). Sections: delivery address (default pre-selected, Change opens the picker with the current address pre-selected, Add when none, retry on load failure; list reloaded after returning so edits/deletes are reflected), items (read-only, Edit cart goes back), offers, optional delivery instructions (200 chars, existing `deliveryNotes` field), bill details. Totals still come from `CheckoutCalculationCubit` and `CouponEngine`; fee rule unchanged (₹40, free above ₹150) and now named constants. Totals and coupon follow live cart changes; a coupon the cart no longer qualifies for is removed with the reason.
- Coupons: sheet lists usable coupons (shared M04 rule) with discount, minimum and the engine's ineligibility reason; ineligible ones cannot be applied; applied coupon can be removed.
- Removed fabricated "Quick Delivery / Within 1 hour" banner and the delivery-method tap. Orders now carry `deliveryMethod: 'Standard delivery'` (the field is not shown in the customer app).
- Removed the duplicate payment-method dialog from checkout; the existing payment page chooses the method and now records it on the order (`saved_card` stored as `stripe`, so the existing Stripe retry button still works).
- `CheckoutCubit` rewritten: address/notes/preparing/error state, reads the signed-in user at call time (fixes the old top-level `userId` captured once at app start, which went stale across logins), profile lookup with fallback to auth/address phone. Order address string format unchanged.
- Address picker: accepts `{userId, selectedAddressId}` (plain userId still works), pre-selects the current or default address, shows a retryable error instead of the empty view, and no longer flashes the empty view after delete/default.

**Changed files**

| File | Change |
|---|---|
| `lib/features/domain/utils/cart/cart_line.dart` | New: per-row price/stock/problem, `rupees()`. |
| `lib/features/domain/utils/address/delivery_address.dart` | New: order address string (unchanged format) and summary. |
| `lib/features/presentation/bloc/main/cart/cart_bloc.dart`, `cart_state.dart` | Restore items after failed actions; totals via `CouponEngine`. |
| `lib/features/presentation/cubits/checkout/*` | Checkout state/cubit rewritten; fee constants. |
| `lib/features/presentation/cubits/coupon/apply_coupon_cubit.dart` | Revalidation keeps the removal reason. |
| `lib/features/presentation/pages/main/cart/*` | Redesigned page, card, summary bar, empty state; helpers deleted. |
| `lib/features/presentation/pages/main/checkout/*` | New page and section widgets (address, items, coupon sheet, bill). |
| `lib/features/presentation/pages/main/order/show_order_files.dart` | Deleted (old checkout sheet). |
| `lib/features/presentation/pages/main/address/address_display_page.dart` | Pre-selection, error state, no empty flash. |
| `lib/features/presentation/pages/main/payment/payment_selection_page.dart` | Records the chosen method on the order (one line). |
| `lib/features/presentation/routes/app_routes.dart`, `rout_generator.dart` | `/checkout`; select-address map args. |
| `test/cart_checkout_test.dart`, `test/helpers/checkout_test_app.dart` | 19 offline scenarios. |
| `test/route_generator_test.dart`, `test/helpers/home_test_app.dart` | Route cases; configurable fixture address list. |

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration c96a266) | PASS: analysis clean, 168 tests. |
| Formatting | PASS: all changed/added Dart files, zero changes. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 190 (168 + 19 checkout + 3 route). |
| Scenarios | PASS: live vs snapshot stock, out-of-stock/unavailable/over-stock flags, malformed price blocks checkout; totals 200 MRP − 20 discount, free delivery, 10% coupon = 162; below-minimum cart drops the coupon with reason and adds the ₹40 fee (130); address sync (default, edit refresh, delete fallback, none); order built with address string, notes, profile/fallback contact, coupon only when applied; failed cart write keeps items; cart page totals/savings/checkout; set quantity and remove; empty cart; checkout default address and bill; apply/remove coupon; ineligible coupon explained; change address keeps choice; no address disables continue until added; stock lost during checkout disables continue; empty cart on checkout; 320 px at 200% text light/dark. |
| git diff --check | PASS. |
| Not run | Payment page end-to-end from checkout (needs wallet/saved-card services; M08), add/edit address form and location permission prompts (unchanged data layer; device needed), browser, Android, live Firestore. |

**Blockers / notes**
- Donation: no donation feature exists in the app or data model, so none was added. Needs a product decision and backend support.
- Cart stores a price snapshot; checkout charges that snapshot. Live price drift is not reconciled and stock is not reserved; server-side validation at order time is still required (backend, separately approved).
- M08: `payment_repository_imple.dart` does not pass `couponId/couponName/discountAmount` when it creates the order, so coupon details may be dropped there. Not changed here.

**Next action:** open the M07 PR into `feature/rizqmart-v2-ui`, merge under the owner's standing approval, verify, then start M08.

---

### 2026-12-11 22:22 IST — M07 integration

- PR #8 merged into feature/rizqmart-v2-ui under the owner's standing approval: `1b85cb6d1db0950a1113f30068802bd9220a699a`.
- Integration gate (Linux, Flutter 3.38.0): analysis PASS, all 190 tests PASS. main unchanged at `b57ebe1`.

---

### 2026-12-11 22:22 IST — M08 payment, saved cards and wallet

**Branch:** `ui/m08-payment-wallet` from integration 1b85cb6.

**Security review**
- Saved cards: card data is collected by Stripe `CardField` and turned into a Stripe PaymentMethod; Firestore stores only the PaymentMethod id, brand, last 4, expiry, holder name and colour. No raw card number or CVV is stored. Acceptable; unchanged. (PaymentMethods are not attached to a Stripe customer, so reuse can fail with "previously used"; existing message kept. Backend follow-up.)
- **Wallet "Add money" credited the wallet with no payment** (free money). Owner decided 2026-12-11 to hide it until a real paid top-up exists: the Add money button/dialog is removed from the payment page; `AddMoneyEvent`/`CreditWalletUseCase` remain (refunds use credit).
- Wallet ledger: balance is read outside the Firestore transaction and written as an absolute value, so concurrent spends can race. Needs a server-side or transactional fix (separately approved). Not changed.
- Stripe is charged before the order exists. If saving the order then fails, the customer has paid without an order. UI now says so and blocks retry (see below); a server-side reconciliation/webhook is still needed.

**Completed**
- `PaymentBloc`: ignores repeat Process taps while a payment runs (no double charge); shared finalise path for Stripe/saved card/wallet; a payment that succeeded but whose order could not be saved emits `PaymentFailedState(paymentTaken: true)` with the order reference and no retry; order id generator and notifier injectable for tests (defaults unchanged).
- `PaymentRepositoryImpl.createOrder`: prepaid orders are now saved as `confirmed` / `paymentStatus: success` (previously the save after a successful Stripe/wallet payment overwrote them back to `pending_payment`/`pending`) and coupon id/name/amount are kept.
- Payment selection: choosing another method clears a previously selected saved card (it was still charged when Stripe sheet was chosen); expired or unknown-expiry saved cards cannot be selected; saved-card load error with retry; wallet option shows "Checking balance..." / "Balance unavailable" instead of a fake ₹0 and explains the shortfall; card option renamed "Card" (Stripe).
- Payment confirmation: summary no longer double-counts discounts (items subtotal, coupon, delivery "Free", total); method card shows Wallet / saved card •••• last4 / Card / COD correctly; removed the unverified "Supports Cards, UPI, Wallets & Net Banking" line; secure-payment note only for card payments; system back blocked while a payment is running; failure view hides "Try Again" when money was taken.
- Saved cards page: masked cards with expiry label ("Expired MM/YY", "--/--" instead of a crash for missing expiry), labelled remove with confirmation naming the card, storage note, keeps the list during reloads, signed-out/error/retry states.
- Wallet: fixed a crash after returning from Withdraw (bloc read above its provider); load error shows retry instead of a ₹0 balance; Withdraw disabled at zero balance; withdrawal amount must have at most 2 decimals; pending-request note.

**Changed files**

| File | Change |
|---|---|
| `lib/features/data/repository/main/payment_repository_imple.dart` | Prepaid order status/payment status and coupon fields kept; braces added after formatting. |
| `lib/features/presentation/bloc/main/payment/payment_bloc.dart`, `payment_state.dart` | Double-tap guard, finalise path, `paymentTaken`, injectable id/notifier. |
| `lib/features/presentation/cubits/payment/payment_selection_cubit.dart`, `payment_selection_state.dart` | Clearing saved card. |
| `lib/features/presentation/pages/main/payment/payment_selection_page.dart` | Add money removed, card errors, expired cards, labels. |
| `lib/features/presentation/pages/main/payment/payment_processing_page.dart`, `widgets/payment_confirmation_view.dart`, `widgets/payment_error_state.dart`, `widgets/payment_option_card.dart` | Back guard, summary, method card, no-retry failure, wallet balance states. |
| `lib/features/presentation/pages/main/profile/payment/saved_cards_page.dart`, `widgets/user_card_widget.dart` | States, confirmation, expiry helpers, semantics. |
| `lib/features/presentation/pages/main/wallet/wallet_screen.dart`, `withdraw_screen.dart`, `widgets/wallet_balance_card.dart` | Provider fix, error state, validation. |
| `test/payment_wallet_test.dart`, `test/helpers/payment_test_app.dart` | 20 offline scenarios. |

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration 1b85cb6) | PASS: analysis clean, 190 tests. |
| Formatting | PASS: all changed/added Dart files, zero changes. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 210 (190 + 20). |
| Scenarios | PASS: COD order + confirm + cart clear; cancelled card payment creates no order and retries; saved card charged and order saved as paid; double tap charges once; payment taken but order save failed is not retryable and keeps the cart; insufficient wallet fails without order; method switch drops saved card; expiry rules; summary without double discount; retry returns to confirmation; back blocked during payment; wallet load error/retry, zero-balance withdraw disabled, withdrawal validation and refresh; wallet option without Add money; saved cards masked/expired/remove with confirmation/error retry; 320 px at 200% text light/dark. |
| git diff --check | PASS. |
| Not run | Real Stripe test-mode payments, saved-card creation with `CardField`, Android, browser, live Firestore. |

**Next action:** open the M08 PR into `feature/rizqmart-v2-ui`, merge under the owner's standing approval, verify, then start M09.

---

### 2026-12-11 22:25 IST — M08 integration

- PR #9 merged into feature/rizqmart-v2-ui under the owner's standing approval: `1b183bc`.
- Integration gate (Linux, Flutter 3.38.0): analysis PASS, all 210 tests PASS. main unchanged at `b57ebe1`.

---

### 2026-12-11 23:00 IST — M09 orders, delivery tracking and support chat

**Branch:** `ui/m09-orders` from integration 1b183bc.

**Defects found and fixed**
- **Cancelling refunded twice and refunded COD.** The cancel use case credited the wallet first, then the Firestore transaction also added the total to a legacy `users.walletBalance` for every payment method; a repeated or rejected cancel had already credited the wallet. Now: eligibility is checked first, the order is cancelled in a transaction that rejects any status other than pending/confirmed/processing, and only then is a completed prepaid payment (`paymentStatus: success`) credited to the `wallets` ledger once. The legacy `users.walletBalance` increment is removed (nothing in the app reads it; admin app not audited).
- Cancel showed success and closed the page before the result arrived; it now waits for the result for that order, shows the reason on failure and keeps the page.
- Out-for-delivery orders could be cancelled from the app; now only pending/confirmed/processing.
- Delivery partner was invented (random name from a fixed list, fake "4.8 ★" rating). Removed; the order has no partner data, so the page shows the saved delivery address, method and notes instead.
- Item prices showed MRP instead of the price paid; order and invoice now use the stored `priceAtPurchase` (parsed onto the order line).
- Bill showed "Discount" (offers + coupon) and the coupon again, so rows did not add up to the total; now Items, Delivery, Coupon, Total and "You saved".
- Invoice used today's date instead of the order date and swallowed errors; fixed and an error message is shown.
- Order id `substring(0, 8)` crashed on short ids; status label crashed on an empty status.
- Chat: a failed send replaced the whole conversation with an error page (now a message, conversation kept, text restored); auto-scroll jumped to the oldest message (reversed list); the shared ChatBloc kept emitting the previously opened chat's messages into a newly opened chat (old streams now stop).

**Completed**
- Order history with Active / Completed / Cancelled tabs and counts from real statuses (refunded and failed under Cancelled; unknown statuses stay under Active with their own label), redesigned cards (date, status, item names, units, payment method, total), empty/error/retry states and pull to refresh without losing the list.
- Order details: header (number, status, placed time, payment method and status), vertical delivery timeline built only from the stored status (Order placed, Processing, Shipped, Out for delivery, Delivered; awaiting payment, cancelled, refunded and failed explained instead of steps), delivery, products with paid prices and review on delivered orders, bill, actions (retry payment for failed Stripe payments, invoice, chat with support, email support, cancel only when eligible with refund-specific confirmation).
- Success page: "Order placed" with item count, View my orders / Continue shopping, back returns Home.
- Chat: "Today"/"Yesterday"/date dividers, local times, labelled bubbles, send disabled for empty text, closed-chat banner for cancelled orders pointing to email support, sign-in and load-error/retry states.
- Removed unused `error_order.dart`, order status/tracking/delivery-partner cubits.

**Not done / follow-up**
- Reorder: not implemented (no existing support; would need catalog revalidation). Not exposed.
- Chat opened from a notification has no order status, so a cancelled order's chat is not closed on that path.
- `support@rizqmart.com` is the existing support address (also in Help and the invoice); not verified as a real mailbox. M10 to confirm.
- Status timestamps are not stored, so the timeline shows no per-step times.
- ChatBloc.close() never completes while a message listener started from a nested event is open (pre-existing; the app keeps one ChatBloc for its lifetime). Tests close it without waiting.

**Changed files**

| File | Change |
|---|---|
| `lib/features/domain/utils/order/order_progress.dart` (new) | Status labels/groups/steps, cancellable statuses, refund rule, payment labels, short id, paid unit price. |
| `lib/features/domain/usecase/main/order/cancel_order_usecase.dart`, `lib/features/data/data_source/main/order_data_source.dart` | Eligibility, cancel-then-refund, transaction status check, legacy balance write removed. |
| `lib/features/domain/entities/main/cart_entities.dart`, `lib/features/data/model/main/order_firestore_model.dart` | Optional `priceAtPurchase` read from order lines. |
| `lib/features/presentation/bloc/main/order/`, `cubits/order/orders/`, `cubits/order/order cancel/` | Cancel result states per order, list kept during refresh, awaitable refresh. |
| `lib/features/presentation/cubits/order/invoice/invoice_cubit.dart`, `support/support_cubit.dart` | Paid prices, order date, coupon-only deduction; email launch errors handled. |
| `lib/features/presentation/pages/main/order/` (pages and widgets) | Redesign described above; new `order_section.dart`, `order_delivery_section.dart`. |
| `lib/features/presentation/bloc/main/chat/`, `cubits/chat/chat_page_init_cubit.dart`, `pages/main/chat/` | Send failure state, stale stream stop, injectable token/user, redesign. |
| Deleted | `error_order.dart`, `order_delivery_boy_section.dart`, `cubits/delivery/`, `cubits/order/order status/`, `cubits/order/order Tracking/`. |
| `test/order_support_test.dart`, `test/helpers/order_test_app.dart` | 20 offline scenarios. |

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration 1b183bc) | PASS: analysis clean, 210 tests. |
| Formatting | PASS: all changed/added Dart files, zero changes. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 230 (210 + 20). |
| Scenarios | PASS: status mapping and cancellable rules; refund only for paid prepaid orders; shipped order cancel rejected with no write; COD cancel without refund; paid cancel refunds once and a repeat credits nothing; failed cancel never credits; failed refund reported; tabs and counts; empty tab/history, load error and retry; card opens details; details show real address/payment/paid price/bill and no partner or rating; delivered order offers review; unpaid order explains state and offers retry payment; cancel confirm/keep, success with refund message, failure keeps order; chat day dividers/times/send; failed send keeps messages and restores text; cancelled order chat closed; signed-out chat; old chat stream stops; orders list and details at 320 px and 200% text light/dark. |
| git diff --check | PASS. |
| Not run | Live Firestore cancellation and refund, real chat with the admin app, invoice printing on a device, email app launch, Android, browser. |

**Next action:** open the M09 PR into `feature/rizqmart-v2-ui`, merge under the owner's standing approval, verify, then start M10.

---

### 2026-12-11 23:20 IST — M09 integration

- PR #10 merged into feature/rizqmart-v2-ui under the owner's standing approval: `5028765`.
- Integration gate (Linux, Flutter 3.38.0): analysis PASS, all 230 tests PASS. main unchanged at `b57ebe1`.

---

### 2026-12-11 23:45 IST — M10 account, profile, settings, help and about

**Branch:** `ui/m10-account` from integration 5028765.

**Defects found and fixed**
- Theme choice was never saved (reset to light on every launch). `ThemeCubit` now saves to SharedPreferences (`theme_dark_mode`) and restores at start-up; a choice made before restore finishes wins. Sign-out does not clear it.
- Editing the profile: uploading a photo closed the edit page with "Profile updated successfully" (the reload looked like a save) and any error left a blank page. The page now closes only after Save succeeds, keeps the form on errors, disables Save while saving and labels the photo button.
- A failed save/upload switched the Account tab to "Unable to load profile"; the Bloc now reports the error and returns to the last profile. Profile reloads after an upload no longer flash a spinner.
- The details page under the edit page repeated every toast; it now reports only while it is on top and keeps its content during saves.
- Photo picker errors (permissions) were unhandled; now a message is shown.
- Phone number was not validated; the existing 10-digit Indian rule from addresses is applied when a number is entered.
- "Promo code" menu item did nothing; removed.
- Fabricated content removed: phone "+1 (234) 567-8900", address "123 Market Street", "50K+ products / 100K+ customers / 24/7 support", values claims, hard-coded version "1.0.0" (pubspec is 1.0.2+3), and FAQ answers that did not match the app (1-hour delivery, cancel within 30 minutes, returns from Orders, PayPal, encryption claim).

**Completed**
- Account tab: header (photo, name, email, phone, edit), grouped menu (Shopping: My orders, Wishlist, Delivery addresses; Payments: Rizq wallet, Saved cards; Personal: My details, Notifications, Settings; Support: Help & support, About RizqMart), load error with retry, guest sign-in state, log out with confirmation.
- Settings: dark theme switch (saved on device) and links to Help and About.
- Help & support: FAQ written from actual behaviour (checkout steps; COD, Stripe card, wallet; delivery free above ₹150 else ₹40 from the checkout constants; cancel until shipped with wallet refund; status in My orders; no in-app returns), "Help with an order" (opens My orders) and Email support.
- About: plain description and contact email.
- Support email now comes from one constant (`lib/core/constant/support_contact.dart`) shared by Help, About, order support and the invoice.

**Release blockers recorded (not built as dummy actions)**
- No account deletion or data-deletion request flow exists; Play requires one for apps with account creation. Needs product/backend decision.
- No privacy policy or terms URL exists in the app or repo.
- `support@rizqmart.com` is the only support contact in the app and is not verified as a working mailbox; no verified phone or address was found. Owner to supply real details.
- App version is not shown (no `package_info_plus`); add it in M12 only if wanted.

**Changed files**

| File | Change |
|---|---|
| `lib/features/presentation/cubits/theme/theme_cubit.dart`, `lib/di/bloc_providers.dart` | Saved theme and restore at start-up. |
| `lib/features/presentation/bloc/main/profile/user_profile_bloc.dart` | Keeps last profile on failures; reload without spinner. |
| `lib/features/presentation/cubits/profile/edit_profile_form_cubit.dart` | Uses the loaded profile's id (no direct FirebaseAuth), trims fields. |
| `lib/features/presentation/pages/main/profile/profile_page.dart`, `widget/profile_header.dart`, `widget/profile_menu_item.dart`, `widget/profile_options_list.dart`, `widget/profile_logout_button.dart` | Account redesign, groups, logout confirmation, injectable Bloc factory. |
| `lib/features/presentation/pages/main/profile/edit_user_details_page.dart`, `show_details_page.dart`, `widget/edit_basic_info_section.dart`, `widget/edit_save_button.dart`, `widget/profile_photo.dart` | Save/upload flow, validation, picker errors. |
| `lib/features/presentation/pages/main/profile/help&about&setting/` | Settings, Help and About rewritten; old section widgets deleted; new `widgets/info_card.dart`. |
| `lib/core/constant/support_contact.dart` (new), `cubits/order/support/support_cubit.dart`, `cubits/order/invoice/invoice_cubit.dart` | Shared support email and mail launch. |
| `test/account_settings_test.dart`, `test/helpers/account_test_app.dart` | 13 offline scenarios. |

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration 5028765) | PASS: analysis clean, 230 tests. |
| Formatting | PASS: all changed/added Dart files formatted. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 243 (230 + 13). |
| Scenarios | PASS: theme saved and restored, early user choice kept, settings switch applies dark theme; account groups and links, no Promo code, Notifications opens; load failure retry; log out confirm/cancel and sign-out to login; edit saves trimmed name and returns; invalid phone blocked; failed save keeps the form and values; Bloc returns to last profile after a failed update; Help answers match app rules and constants, no fake phone/address/PayPal, Help with an order opens My orders; About has no invented figures; Account, Settings, Help and About at 320 px and 200% text light/dark. |
| git diff --check | PASS. |
| Not run | Real photo upload to Cloudinary, picker permissions on a device, Firestore profile writes, email app launch, Android. |

**Next action:** open the M10 PR into `feature/rizqmart-v2-ui`, merge under the owner's standing approval, verify, then start M11.


### 2026-12-11 — M10 integration and M11 Rizq AI / Cook Tonight

**M10 integration:** PR #11 merged into `feature/rizqmart-v2-ui` as `c1a61c3` under the owner's standing approval. Integration gate: analysis PASS, all 243 tests PASS. main unchanged at `b57ebe1`.

**Branch:** `ui/m11-rizq-ai` from integration c1a61c3.

**Inspection findings (existing behaviour)**
- Cook Tonight works through Gemini (`gemini-2.0-flash`, key from `.env`), returning up to 10 ingredients `{name, quantity, category}`. There was no product matching at all: the result page listed AI text only, and its "Find in Store" sheet's "Go to Explore" button just closed the sheet (dead action).
- Any API failure text (including the raw HTTP body) reached the Bloc; the page then showed a fixed generic snackbar.
- One malformed AI entry (missing or non-string field) failed the whole list.
- The AI tab is already titled "Rizq AI" and hosts Cook Tonight; Home's card opens that tab (M02).

**Completed**
- Store matching (`lib/features/domain/utils/cook_tonight/ingredient_matcher.dart`): plain word match of ingredient names against the live catalog (lowercase, singular, filler words like "fresh"/"chopped" ignored). Only variants with a valid price are offered; in-stock first; up to 3 candidates. Every result is labelled "Possible match".
- Result page redesign: dish header, AI notice ("AI-generated list. Check amounts and allergens…"), "X of Y found in store", one card per ingredient with recipe amount, matched product with unit, real price and stock state (Out of stock, Limit reached in cart, N already in cart), checkbox, quantity stepper capped by stock, the 20-per-item cart limit and what is already in the cart, "Change product" sheet, "Not found in store". Catalog loading and load failure (Retry) states.
- Bottom bar: estimated total and "Add N to cart". Nothing is added until the shopper presses it; guests get a "Sign in" prompt. `RecipeCartCubit` writes each product through the existing cart use cases, updating (not overwriting) rows already in the cart, and reports exactly what succeeded; failed products stay selected and are named. Duplicate picks of one product are merged and capped.
- Friendly errors: no connection → "Check your internet connection and try again."; anything else → "Rizq AI could not build a list right now. Please try again." Raw API text is never shown.
- Malformed AI entries are skipped; list capped at 10. Dish name limited to 60 characters.
- Removed dead/unused widgets: `cart_summary_bar.dart`, `ingredient_list.dart`, `ingredient_tile.dart`.

**Not built (deferred, documented only)**
- Future assistant, budget planner, list scanner and voice tools: no UI is exposed, because none has a working backend. They stay in "Deferred work → AI backend".
- No separate Rizq AI hub page: with one working tool a hub would only add a tap; the AI tab opens Cook Tonight directly under the Rizq AI title.

**Correctness gaps / risks recorded**
- Matching is text-only; the AI amount (for example "500g") is not converted into product units, so the quantity defaults to 1 and the shopper adjusts it.
- The Gemini key ships in the client `.env`, so it can be extracted from the APK; move the call behind a server with quotas before release (backend work, needs approval).
- `gemini-2.0-flash` is being retired by Google in 2026 (see ai.google.dev/gemini-api/docs/deprecations); confirm the model is still served, or switch models, before release. Not changed here because no key is available to test.

**Changed files**

| File | Change |
|---|---|
| `lib/features/domain/utils/cook_tonight/ingredient_matcher.dart` (new) | Catalog matching. |
| `lib/features/presentation/cubits/cook_tonight/recipe_cart_cubit.dart` (new) | User-confirmed multi-product cart add with per-product results. |
| `lib/features/presentation/pages/main/cook_tonight/cook_tonight_result_page.dart` | Redesigned result page. |
| `lib/features/presentation/widgets/cook_tonight/ingredient_match_card.dart` (new) | Ingredient/match card. |
| `lib/features/presentation/widgets/cook_tonight/cart_summary_bar.dart`, `ingredient_list.dart`, `ingredient_tile.dart` | Deleted (dead action / replaced). |
| `lib/features/presentation/bloc/main/cook_tonight/cook_tonight_bloc.dart`, `pages/main/cook_tonight/cook_tonight_page.dart` | Friendly error messages. |
| `lib/features/presentation/widgets/cook_tonight/dish_input_field.dart` | 60-character limit. |
| `lib/features/data/model/main/cook_tonight_response_model.dart`, `ingredient_model.dart` | Skip malformed entries, cap at 10. |
| `test/cook_tonight_test.dart` (new) | 17 offline scenarios (mocked AI, catalog and cart). |

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration c1a61c3) | PASS: analysis clean, 243 tests. |
| Formatting | PASS: all changed/added Dart files formatted. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 260 (243 + 17), including the existing AI tab lifecycle test. |
| Scenarios | PASS: plural/multi-word matching, unpriced products excluded, in-stock ranking and 3-candidate cap, in-stock variant chosen, unrelated products not matched; malformed AI entries skipped; raw API errors hidden and connection message shown; new items added and existing rows topped up without overwrite; partial failure reported; result page counts, notice, not-found state and estimated total; only picked products added after pressing the button, then unselected with "already in cart"; failed adds stay selected; guest sign-in prompt with no writes; out-of-stock not selectable; Change product switches the added product; back resets the search; 320 px at 200% text; dish name capped. |
| git diff --check | PASS. |
| Not run | Live Gemini request (no API key here), live Firestore cart writes, Android device. |

**Next action:** open the M11 PR into `feature/rizqmart-v2-ui`, merge under the owner's standing approval, verify, then start M12.


### 2026-12-11 — M11 integration and M12 release QA

**M11 integration:** PR #12 merged into `feature/rizqmart-v2-ui` as `800cb2e` under the owner's standing approval. Integration gate: analysis PASS, all 260 tests PASS. main unchanged at `b57ebe1`.

**Branch:** `ui/m12-release-qa` from integration 800cb2e.

**Fixes made in M12**
- Play generative-AI policy needs a way to report offensive AI output: Cook Tonight results now have a "Report AI result" action that opens an email to support with the dish name (falls back to showing the address when no mail app exists). Depends on the support mailbox being real (M10 blocker).
- Removed 13 Dart files left unused by the redesign (old notification dropdown pieces, search dropdown overlay, banner/like-button cubits, unused buttons/text helpers, variant card, scaffold error, variant accessor) and two stray root files (`tmp_add_comments.dart`, `results.txt`). Analysis and tests confirm nothing referenced them.
- Still unused but kept on purpose: `cubits/payment/add_money_cubit.dart` (wallet top-up hidden by owner decision, not deleted). Other pre-existing unused files on `main` (for example `location_services.dart`, chat/wallet use cases, `signup_user_model.dart`) were left; remove in a later cleanup if wanted.

**Release blockers (not fixed here; need owner or backend decisions)**

| Severity | Blocker | Recommended action |
|---|---|---|
| Critical | `android/app/keystore.txt` is a base64 PKCS#12 keystore committed to the repository (looks like the upload key; the CI decodes the same kind of value from secrets). Passwords are not in the repo, but the key file is. | Ask Play Console for an upload key reset, store the new key only in CI secrets, delete the file and purge it from history (history rewrite needs owner approval). |
| Critical | Cloud Function `/refund-payment` (also `/create-payment-intent`, `/confirm-payment`, `/upload-image`) has no authentication: anyone with the URL can refund any PaymentIntent. | Verify the Firebase ID token and order ownership server-side before refunds/payments/uploads. Backend change, needs approval. |
| Critical | Gemini API key is bundled in the app via the `.env` asset, so it can be extracted from the APK/web build. | Move the Gemini call behind an authenticated server endpoint with quotas. |
| High | Play account-deletion requirement: no in-app or web account deletion flow; no privacy policy URL. | Product + backend work; publish a privacy policy and deletion URL before submission. |
| High | Support email `support@rizqmart.com` unverified; AI reports and help depend on it. | Owner confirms a working mailbox. |
| High | `gemini-2.0-flash` is being retired by Google in 2026. | Check the deprecations page and switch models if needed; test with a real key. |
| Medium | Stripe charged before the order exists; wallet balance race; no Stripe customer for saved cards (from M08). | Backend work. |
| Medium | Firestore security rules are not in this repository, so they could not be audited. | Review rules in the Firebase console. |
| Medium | Data safety form must declare location (address auto-fill), photos (profile upload), payment info (Stripe), and AI input (dish names sent to Google). | Fill in Play Console. |
| Low | `upload_certificate.pem` (public certificate) and `android/app/local.properties` (machine path) are committed. | Remove when convenient. |

**Release configuration (read only, nothing changed):** applicationId `com.shadil.rizqmart`, version `1.0.2+3`, minSdk 23, compileSdk/targetSdk 36 (meets Play's API 36 requirement for updates from 31 Aug 2026), release signing from `key.properties` (not committed). CI workflow now pins Flutter 3.38.0.

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration 800cb2e) | PASS: analysis clean, 260 tests. |
| Formatting | PASS: changed Dart files formatted. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 261 (260 + AI report scenario). |
| `flutter build web --release` | PASS: whole app compiles in release mode (Linux container, Flutter 3.38.0); used as a compile check only. |
| `flutter build appbundle --release` | NOT_RUN: no Android SDK in this environment (download host blocked) and no signing key. Owner must run it. |
| Device, test track, performance, offline/slow network on device, live Firebase/Stripe/Gemini | NOT_RUN: no device or credentials. Widget tests cover 320 px and 200% text for redesigned screens. |
| git diff --check | PASS. |

**Final release gate status:** not passed. Code side is complete and tested; the blockers above and the NOT_RUN device/build checks remain. Do not merge PR #1 into `main` or publish until the owner has resolved or accepted each blocker and approves.

**Next action:** owner reviews the blocker table, decides on the keystore and backend fixes, runs the Android release build and device checks, then reviews PR #1.


### 2026-12-12 — Phone check, M12 integration and M13 Home grid/list and smoothness

**M12 integration:** PR #13 merged as `f8e655c`; integration analysis clean, 261 tests. main unchanged at `b57ebe1`.

**Phone check (owner's laptop, Remote Control):** f8e655c built with a separate Flutter 3.35.7 (`C:\flutterDev\sdk\flutter_new`; the owner's main Flutter 3.27.1 is too old for `flutter: >=3.35.0`) in a worktree `C:\flutterDev\projects\rizqmart_app_test`. analyze clean, 261 tests pass, debug build installed and launched on OPPO CPH2707 / Android 16 with no app errors. Only splash, onboarding, sign-in and sign-up were exercised (no test account). Android tooling is old (AGP 8.3.2, Gradle 8.4, Kotlin 1.9.24): fine with Flutter 3.35, fails with Flutter 3.50; upgrade separately.

**Owner feedback (2026-12-12):** Home product cards need grid and list views; the app is not smooth and images load badly while scrolling; the product-details Add to cart does not look modern; the whole app should look modern and classy. Section 2A records the full design and smoothness specification; modules M14–M18 apply it.

**M13 root causes found**
- Every image placeholder was an animated shimmer; dozens animating at once caused jank while scrolling.
- Images decoded at 3× a fixed logical height regardless of device pixel ratio or drawn width, so wide cards decoded too small or too large; the default 500 ms fade made images pop in late.
- Product rows were not isolated for repaint and lists built no rows ahead of the viewport, so images only started loading once visible.

**Completed**
- `ProductImage`: decodes at drawn width × device pixel ratio (one side only, keeping aspect), flat tinted placeholder, 150 ms fade-in, no fade-out, keeps the old image on URL change.
- New `ProductLayoutCubit` (grid/list, saved in SharedPreferences `product_layout_list`, restore on start like the theme) and `ProductLayoutToggle` (segmented Grid view / List view) on Home's "Shop groceries" header and the All products app bar.
- Redesigned `ProductCard` (square photo, offer badge, wishlist bubble, muted brand, pack size · rating, larger price, stock note only when relevant) and new `ProductListTile`. Shared `ProductInfo`, `OfferBadge`, `productStockNote` ("Only N left" from real stock).
- `ProductGrid` and Explore's `FilteredProductGrid`: `RepaintBoundary` per item, `cacheExtent` 800.

**Changed files:** `lib/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart`, `lib/features/presentation/pages/main/dashboard/product_card.dart`, `.../dashboard/widgets/product_grid.dart`, `.../dashboard/widgets/all_products_section.dart`, `.../dashboard/see_all_page.dart`, `.../explore/widgets/filtered_product_grid.dart`, new `lib/features/presentation/cubits/product_layout/product_layout_cubit.dart`, new `lib/features/presentation/widgets/buttons/product_layout_toggle.dart`, `lib/di/bloc_providers.dart`, `test/helpers/home_test_app.dart`, new `test/product_layout_test.dart` (8 scenarios), PROJECT_MEMORY.md (section 2A).

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration f8e655c) | PASS: analysis clean, 261 tests. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 269 (261 + 8). |
| Scenarios | PASS: layout choice saved/restored and early choice wins; Home switches grid ↔ list and See all follows; list rows show real price, offer and stock, open details and add to cart; list view at 320 px / 200% text light and dark; image decode width = drawn width × DPR with no fade-out; stock notes. Existing Home 320 px/200% test still passes after wrapping the header actions. |
| Not run | Profile-mode scroll timing on the phone (no device connected to this run). |

**Next action:** merge M13 into integration, then start M14 (shared `AddToCartControl` and `StickyPurchaseBar`, product details redesign) per section 2A.5.


### 2026-12-12 — M13 integration and M14 Add to cart control and product details

**M13 integration:** PR #14 merged as `b8a438b`; integration analysis clean, 269 tests. main unchanged at `b57ebe1`. Owner said "go" to proceed with section 2A as written (not waiting for their local design-token work).

**Branch:** `ui/m14-details-cart-control` from integration b8a438b.

**Completed**
- `AddToCartButton` is now the single add-to-cart control: a rounded "Add" pill (40 px on cards, 52 px "Add to cart" on details) that animates (200 ms, reduce-motion respected) into a green `– n +` stepper once the cart confirms; delete icon at 1; spinner while waiting; "Unavailable" (cards) or "Out of stock" (details) when it cannot be bought; light haptic on each change. New options: `productId` (wishlist snapshot ids), `large`, `expand`, `onAdded`, `onFailed`. Cards fill the width; list rows use the compact pill.
- Product details: edge-to-edge square photo on phones with the details on a rounded sheet overlapping it; stock shown as a tonal chip; pack sizes as selectable cards (size, price, sold out); new sticky purchase bar (price or cart total for the item on the left, "N in your cart · View cart", the 52 px control on the right; stacks vertically for large text on narrow phones). The old separate quantity selector and "Add · ₹total" button are gone: add once, then use the stepper. Success ("Added to cart · View cart") and failure messages wait for the cart.
- Home is now slivers: header content in one sliver and every product in a lazily built `SliverProductGrid` (the full catalogue instead of 8). See all keeps its own page.
- Explore category pages: grid/list switch in the filter bar; `FilteredProductGrid` renders list rows.

**Moved to M15 (not done here):** `SectionHeader`, `PriceText`, `StatusChip`, skeleton loaders, `AppBottomSheet`; wishlist grid/list switch; See all sort row; Home collapsing search bar and category photo strip.

**Changed files:** `lib/features/presentation/widgets/buttons/add_to_cart_button.dart`, `.../pages/main/product_details/view_details_page.dart`, `.../product_details/widgets/product_purchase_bar.dart`, `product_variant_selector.dart`, `product_price_section.dart`, `product_image_gallery.dart`, `.../dashboard/dashboard_page.dart`, `product_card.dart`, `widgets/product_grid.dart` (new `SliverProductGrid`), `widgets/all_products_section.dart` (header only), `.../explore/widgets/filtered_product_grid.dart`, `discovery_filter_bar.dart`; tests `product_details_test.dart` (purchase flow rewritten for the stepper), `home_dashboard_test.dart` (tall viewport for lazy rows), `product_layout_test.dart`, `explore_discovery_test.dart` (+1 list-view scenario), helpers.

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration b8a438b) | PASS: analysis clean, 269 tests. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 270. |
| Scenarios | PASS: card add confirmed once, stepper increments to the stock cap and removes at 1; details add shows "Added to cart", "1 in your cart", stepper to 3 then disabled, total ₹270.00; cart failure shows the error and keeps "Add to cart"; sold-out pack disables the button; Explore list view shows rows and returns to grid with the same order; existing 320 px / 200% text checks for Home, Explore and details in light and dark. |
| Visual check | Rendered Home grid, Home list, details and details-in-cart with Manrope in a local golden run (not committed); layouts looked as specified. |
| Not run | Profile-mode scroll timing and look on the phone. |

**Next action:** merge M14 into integration, then start M15.

### 2026-12-12 — M14 integration and M15 wishlist, sorting, cart and fonts

**M14 integration:** PR #15 merged as `3fa4421`; integration analysis clean, 270 tests. main unchanged at `b57ebe1`.

**Branch:** `ui/m15-wishlist-sort-cart` from integration 3fa4421.

**Parallel branch found:** a session on the owner's laptop built its own version of the same request on `claude/project-thread-1w9ow6` (commit 97b8198, based on f8e655c, before M13). It overlaps M13/M14 and is **not merged**. Its one fix not already here, static Manrope font files, is ported in this module (verified as genuine Manrope 4.505, OFL). Ideas kept for later: fade-forward page transitions on Android (M18). It also reported a catalogue data issue: Beetroot shows the apple photo (fix the image link in the admin app). The phone currently runs that branch's build, not integration.

**Completed**
- Fonts: the bundled `Manrope.ttf` was a variable font that Flutter drew at one weight, so all bold text was thin. Replaced with static Regular/Medium/SemiBold/Bold/ExtraBold files mapped to 400–800 in `pubspec.yaml`.
- Wishlist: grid/list switch in the app bar (same saved choice as Home), list rows use `ProductListTile` with the saved pack; rows are repaint-isolated and preloaded a screen ahead.
- All products: sort chips (Featured, Price low to high, Price high to low, Biggest discount, Top rated) using real price, discount and only reviewed ratings; unpriced products go last; ties keep catalogue order (`sortProducts` in `widgets/product_sort_row.dart`).
- Shared: `StatusChip` (neutral/success/warning/error) and `QuantityStepper` (the green `– n +` pill, now public and used by both the add control and the cart).
- Cart: rows with an 80 px photo, pack, price with struck MRP, problems as a `StatusChip` (with "Set quantity to N" where it fixes it), line total and the green stepper; minus at 1, or swiping the row left, removes it with an Undo snackbar (re-adds the same item and count); rows that cannot change quantity show a Remove button. Removed rows hide at once and come back if the removal fails. New "Price summary" card (items at MRP, product discount, delivery fee from the checkout rule: free above ₹150 else ₹40, total, coupon note). Rows with a problem are left out of the totals with a note. Sticky bar: "Total ₹X" with savings or "Fix N items" and a 52 px Checkout pill; stacks for large text on narrow phones. `CartQuantityCounter` removed; `cart_summary_button.dart` renamed `cart_summary.dart`.

**Changed files:** `pubspec.yaml`, `assets/fonts/Manrope-*.ttf` (new), `assets/fonts/Manrope.ttf` (removed), `lib/features/presentation/pages/main/wishlist/wish_list_page.dart`, `wishlist/widgets/wishlist_product_grid.dart`, `dashboard/see_all_page.dart`, `dashboard/widgets/product_sort_row.dart` (new), `cart/cart_page.dart`, `cart/widget/cart_item_card.dart`, `cart/widget/cart_summary.dart`, `widgets/buttons/add_to_cart_button.dart`, `widgets/buttons/quantity_stepper.dart` (new), `widgets/common/status_chip.dart` (new); tests `cart_checkout_test.dart` (+2), `product_details_test.dart` (+1), `product_layout_test.dart` (+1 group, sort scenario).

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration 3fa4421) | PASS: analysis clean, 270 tests. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 274. |
| Scenarios | PASS: cart totals, savings, free delivery and price summary; stock problems block checkout and are fixed; remove button and swipe remove with Undo re-adding the item; failed removal brings the row back with the error; wishlist switches to list rows; See all re-orders by price and back; `sortProducts` ordering incl. unpriced last; existing 320 px / 200% text checks for cart (under checkout) in light and dark. |
| Visual check | Rendered the cart with the new static fonts in a local golden run (not committed); bold weights now render. |
| Not run | Phone profile-mode scrolling and look. |

**Next action:** merge M15 into integration, then start M15B.

### 2026-12-12 — M15 integration and M15B checkout, payment and wallet

**M15 integration:** PR #16 merged as `62f26f7`; integration analysis clean, 274 tests. main unchanged at `b57ebe1`.

**Owner decision (2026-12-12):** keep `feature/rizqmart-v2-ui` as the redesign; leave the laptop branch `claude/project-thread-1w9ow6` unmerged. That laptop session later also built a Home top bar, round category photo shortcuts and a new bottom bar there (88edeb6); those ideas belong in M16 on this branch if the owner wants them. It also found a second catalogue data issue: the "Drinks" shortcut uses the apple photo.

**Branch:** `ui/m15b-checkout-payment` from integration 62f26f7.

**Completed**
- Shared `StickyTotalBar` (amount and note on the left, 52 px pill action on the right, soft top shadow, stacks for large text on narrow phones); used by the cart, checkout and payment method pages.
- Checkout: outlined section cards with numbered steps (1 address, 2 items, 3 offers, 4 delivery instructions, 5 bill); address shows a tonal pin and the label as a `StatusChip`; items show 44 px photos and orders over 3 products start collapsed ("Show all N products" / "Show less"); pay bar uses `StickyTotalBar` ("To pay ₹X · Continue to payment", reason shown when disabled). All M07 bill and coupon rules unchanged.
- Payment method: "Amount to pay" tonal summary, sentence-case headings, method cards with tonal icon circles and the radio on the right (wallet stays unselectable while its balance is unknown or short; Add money stays hidden), Continue moved to a sticky bar.
- Saved cards: compact rows with a small card shape in the card colour, masked number, holder, expiry or an "Expired" `StatusChip`; remove button unchanged (with confirmation).
- Wallet: balance hero card (gradient, "Rizq wallet · Available balance", large amount, white pill Withdraw button); transactions grouped by month, signed green/red amounts, date and time, `StatusChip` for pending/failed/cancelled; amount moves under the date for large text on narrow phones.

**Changed files:** `widgets/common/sticky_total_bar.dart` (new), `cart/widget/cart_summary.dart`, `checkout/checkout_page.dart`, `checkout/widgets/checkout_section.dart`, `checkout_items_section.dart`, `checkout_address_section.dart`, `checkout_coupon_section.dart`, `checkout_bill_section.dart`, `payment/payment_selection_page.dart`, `payment/widgets/payment_option_card.dart`, `payment_selection_order_summary.dart`, `profile/payment/saved_cards_page.dart`, `profile/payment/widgets/user_card_widget.dart`, `wallet/wallet_screen.dart`, `wallet/widgets/wallet_balance_card.dart`, `wallet_transaction_list.dart`, `wallet_transaction_item.dart`; tests `cart_checkout_test.dart` (+1), `payment_wallet_test.dart` (+3), `helpers/payment_test_app.dart` (fixture transactions).

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration 62f26f7) | PASS: analysis clean, 274 tests. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 278. |
| Scenarios | PASS: long checkout collapses to 3 items and expands; wallet groups by month with signed amounts and a Pending chip; wallet at 320 px / 200% text in light and dark; existing checkout, payment option, saved card and withdrawal tests. |
| Visual check | Rendered checkout and wallet with the static fonts in a local golden run (not committed). |
| Not run | Payment method page rendering (no widget test: it reads Firebase Auth and GetIt directly); phone check. |

**Next action:** merge M15B into integration, then start M16.

### 2026-12-12 — M15B integration and M16 orders, chat and notifications

**M15B integration:** PR #17 merged as `a523099`; integration analysis clean, 278 tests. main unchanged at `b57ebe1`.

**Branch:** `ui/m16-orders-chat-notifications` from integration a523099. Home header and bottom bar were split out to M16B because the owner has not yet answered whether to stop the laptop session (which built its own versions on the unmerged branch) and rebuild its ideas here.

**Completed**
- Orders: outlined cards with the first three product photos and "+N", names, item count, payment, total, and a "View details" row.
- Order details: status header tinted by status colour with an icon (delivery truck, check, cancel, hourglass for unpaid); sections are outlined cards with bold titles. Timeline, bill, actions and all M09 rules unchanged.
- Support chat: 18 px bubbles with a small tail corner and more padding; input is a filled rounded pill with a soft top shadow.
- Notifications page: "Today" / "Earlier" headers; unread rows have a green dot (screen readers hear "Unread, title") instead of the "Unread" text; swiping an unread row right marks it read without opening it.

**Changed files:** `order/widgets/order_card.dart`, `order_header.dart`, `order_section.dart`, `chat/widgets/chat_bubble.dart`, `chat_input_section.dart`, `dashboard/notifications_page.dart`, `dashboard/widgets/notification_item.dart`; tests `order_support_test.dart` (+1), `home_dashboard_test.dart` (+1).

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration a523099) | PASS: analysis clean, 278 tests. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 280. |
| Scenarios | PASS: order card shows 3 photos and "+2" for 5 products; notifications grouped Today/Earlier, unread label for screen readers, swipe marks read and keeps the row; existing orders, order details (incl. 320 px / 200% text light/dark), chat and notification flows. |
| Not run | Phone check; visual golden run for these pages. |

**Next action:** merge M16 into integration; then M16B if the owner wants the laptop's Home ideas rebuilt here, else M17.

---

### 2026-12-12 — M16 integration and M17 sign-in, account, addresses and Rizq AI

**M16 integration:** PR #18 merged as `df75c61`; integration analysis clean, 280 tests. main unchanged at `b57ebe1`.

**Branch:** `ui/m17-auth-account-ai` from integration df75c61.

**Completed**
- App-wide controls: buttons and text fields use one 14 px radius (`AppSpacing.controlRadius`); field outlines use the lighter `outlineVariant` so forms look less boxed; `MainButton` is 52 px tall.
- Sign-in, sign-up and reset pages: bolder `headlineSmall` title through the shared auth layout.
- Account: header is a soft green gradient panel with a ringed avatar, bold name and a tonal edit button; menu rows have tinted round icons, bolder titles, muted subtitles and muted group titles.
- Address book: cards show an icon, name, label and "Default" chips, address lines and phone; one options menu (Set as default only when not default, Edit, Delete with a confirm dialog); tapping a card edits it.
- Rizq AI (Cook Tonight): green-to-gold hero banner with a "RIZQ AI" eyebrow, sentence-case section labels; the Get Ingredients flow is unchanged.

**Changed files:** `core/theme/app_spacing.dart`, `core/theme/app_theme.dart`, `widgets/buttons/reusable_main_button.dart`, `pages/auth/widgets/auth_page_layout.dart`, `profile/widget/profile_header.dart`, `profile/widget/profile_menu_item.dart`, `address/widget/address_card.dart`, `cook_tonight/cook_tonight_page.dart`; new test `test/address_card_test.dart`.

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration df75c61) | PASS: analysis clean, 280 tests. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 283. |
| Scenarios | PASS: address menu set default / edit / delete with confirm; address card at 320 px and 200% text in light and dark; existing auth, account and Cook Tonight tests. Temporary goldens of sign-in and address book checked by eye, not committed. |
| Not run | Phone check. Onboarding, splash, settings/help/about, edit profile, add-address form and the Rizq AI result page were not restyled (moved to M18). |

**Next action:** merge M17 into integration; then M16B if the owner wants the laptop's Home ideas rebuilt here, else M18.

---

### 2026-12-12 — M17 integration and M18 remaining pages and motion

**M17 integration:** PR #19 merged as `c25193b`; integration analysis clean, 283 tests. main unchanged at `b57ebe1`.

**Branch:** `ui/m18-polish-motion` from integration c25193b.

**Completed**
- Splash: brand green background, logo in a white rounded tile, "Rizq Mart" fades in over 300 ms (none with reduce motion), spinner only if start-up takes over 1.5 s. Routing and retry unchanged; the failure view stays on the normal surface.
- Native launch colour: Android `launch_background` (both variants) uses `@color/splash_background` (#194D37 = `AppColors.primary500`); the activity now starts on `LaunchTheme` (standard Flutter template; Flutter switches to `NormalTheme` after the first frame); new `values-v31` and `values-night-v31` set `windowSplashScreenBackground` for Android 12+. iOS `LaunchScreen.storyboard` background is the same green. App ID, signing and icons unchanged.
- Onboarding: each slide has a gradient illustration panel (green to gold, soft circles, icon in a raised circle) and a bolder `headlineSmall` title. Same three slides, text and flow.
- Settings, Help, About: section titles match the Account page; rows use the shared `TonalIcon` (extracted from `ProfileMenuItem`); FAQ rows are separated, bolder questions and muted answers; About has a gradient hero with the logo tile. No version number (needs `package_info_plus`, owner decision).
- Edit profile and add/edit address: Save is a sticky bottom bar that stays above the keyboard; fields use the 14 px radius; "Use Current Location" is an outlined button.
- Rizq AI result page: gradient dish header, "N of M found in store" with a progress bar, bottom bar is the shared `StickyTotalBar`.
- Motion: new `SharedAxisPageTransitionsBuilder` (`core/theme/app_page_transition.dart`) for Android/Linux/Windows/Fuchsia (fade plus short slide, old page eases left; iOS/macOS keep Cupertino); none when the system asks for reduced motion. Tab switches fade and scale in over 220 ms (`page_container.dart`); tabs stay alive, so scroll is kept.

**Changed files:** Android `AndroidManifest.xml`, `drawable*/launch_background.xml`, `values/colors.xml`, new `values-v31/styles.xml`, `values-night-v31/styles.xml`; iOS `LaunchScreen.storyboard`; `core/theme/app_theme.dart`, new `core/theme/app_page_transition.dart`; `onboarding/splash_screen.dart`, `onboarding/widget/welcome_page_widget.dart`; `profile/help&about&setting/*` (settings, help, about, info_card); `profile/edit_user_details_page.dart`, `profile/widget/edit_save_button.dart`, `profile_menu_item.dart`, `profile_text_field.dart`; `address/add_edit_address_page.dart`, `address/widget/address_picker_button.dart`, `address_text_field.dart`; `cook_tonight/cook_tonight_result_page.dart`; `navbar/widgets/page_container.dart`. New tests `test/motion_test.dart`, `test/large_text_pages_test.dart`.

**Verification**

| Check | Actual result |
|---|---|
| Baseline (integration c25193b) | PASS: analysis clean, 283 tests. |
| flutter analyze | PASS: no issues. |
| flutter test | PASS: all 294. |
| Scenarios | PASS: page fades in on push and appears at once with reduce motion; splash spinner only after 1.5 s; onboarding, settings, help and about fit 320 px at 200% text in light and dark; existing auth, account, address, Cook Tonight (incl. 320 px / 200%) flows. Temporary goldens of splash, onboarding (light/dark), settings, help and about (dark) checked by eye, not committed. |
| Not run | Android/iOS build with the new launch theme (no Android SDK in the container); phone check; profile-mode frame times; card-to-details hero and haptics not built. |

**Next action:** merge M18 into integration. Then M16B if the owner wants the laptop's Home ideas rebuilt here; the owner should build on the phone to confirm the green launch screen and the transitions, and review the whole redesign before PR #1.

---

## 9. Short prompt for starting or resuming a module

Copy the following into Claude/Codex/Cursor with the repository open:

> Read `PROJECT_MEMORY.md` in full and inspect Git status, current branch, recent commits and the latest handover. Continue the next incomplete approved module (or the module I explicitly name). First inspect the module's listed files and tell me the scoped plan and actual files involved. Follow the existing project structure, mid-level Flutter coding style, BLoC/Cubit, Clean Architecture and GetIt. Create or reuse the correct module branch from the UI integration branch, preserving my local work. Implement only that module; preserve all existing functionality and avoid unnecessary refactoring. Run the shared and module-specific tests, fix regressions, and update `PROJECT_MEMORY.md` with real results, changed files, status, blockers and next action. Never claim unrun tests passed. Do not merge a failed or unverified module. Merge a verified module only into `feature/rizqmart-v2-ui` when authorised. Never merge into `main` until all required UI modules and final QA pass and I approve. If you cannot execute a check or access a service, record the blocker rather than guessing.
