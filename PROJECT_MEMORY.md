# Rizq Mart 2.0 — UI/UX Project Memory

> Permanent working instructions, module backlog and handover record for Claude, Codex, Cursor, or any other coding agent working on Rizq Mart. Keep this file in the repository root and update it as development progresses.

**Repository:** https://github.com/AflahShadilk/rizqmart_app  
**Scope:** Flutter customer application — UI, UX, navigation and related integration changes.  
**Baseline:** previously inspected `main` branch file tree and navigation sources. Confirm the actual working branch and file paths before modifying code.  
**Current status:** Planning only. No redesign, branch creation, migration or test execution has been performed by the author of this file.  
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
| M01 | Design foundation | `ui/m01-design-foundation` | NOT_STARTED | NOT_RUN |
| M02 | Main and nested navigation | `ui/m02-navigation` | NOT_STARTED | NOT_RUN |
| M03 | Splash, onboarding, authentication | `ui/m03-auth` | NOT_STARTED | NOT_RUN |
| M04 | Home dashboard and notifications | `ui/m04-home` | NOT_STARTED | NOT_RUN |
| M05 | Explore, category hierarchy, search & filters | `ui/m05-discovery` | NOT_STARTED | NOT_RUN |
| M06 | Product details, reviews, wishlist | `ui/m06-product` | NOT_STARTED | NOT_RUN |
| M07 | Cart, checkout, coupon, address | `ui/m07-checkout` | NOT_STARTED | NOT_RUN |
| M08 | Payment, saved cards and wallet | `ui/m08-payment-wallet` | NOT_STARTED | NOT_RUN |
| M09 | Orders, tracking and support chat | `ui/m09-orders` | NOT_STARTED | NOT_RUN |
| M10 | Account, settings, help and about | `ui/m10-account` | NOT_STARTED | NOT_RUN |
| M11 | Rizq AI interface and existing Cook Tonight | `ui/m11-rizq-ai` | NOT_STARTED | NOT_RUN |
| M12 | Integration, regression and release readiness | `ui/m12-release-qa` | NOT_STARTED | NOT_RUN |

**Next module:** M01.  
**Active module:** None.  
**Integration branch:** Planned `feature/rizqmart-v2-ui`; existence not verified.  
**Known blockers:** none assessed yet; baseline audit and test execution pending.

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

## 9. Short prompt for starting or resuming a module

Copy the following into Claude/Codex/Cursor with the repository open:

> Read `PROJECT_MEMORY.md` in full and inspect Git status, current branch, recent commits and the latest handover. Continue the next incomplete approved module (or the module I explicitly name). First inspect the module's listed files and tell me the scoped plan and actual files involved. Follow the existing project structure, mid-level Flutter coding style, BLoC/Cubit, Clean Architecture and GetIt. Create or reuse the correct module branch from the UI integration branch, preserving my local work. Implement only that module; preserve all existing functionality and avoid unnecessary refactoring. Run the shared and module-specific tests, fix regressions, and update `PROJECT_MEMORY.md` with real results, changed files, status, blockers and next action. Never claim unrun tests passed. Do not merge a failed or unverified module. Merge a verified module only into `feature/rizqmart-v2-ui` when authorised. Never merge into `main` until all required UI modules and final QA pass and I approve. If you cannot execute a check or access a service, record the blocker rather than guessing.
