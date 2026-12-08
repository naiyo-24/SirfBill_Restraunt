# Subscription Module — Design Document

## 1. Overview

The **Subscription Module** in **SirfBill Restaurant** provides outlet/branch-level license management, plan comparison, GST-inclusive checkout, and invoice history inside the Admin Panel. It also enforces license validity at the auth/session boundary when a branch subscription expires.

---

## 2. Architecture & File Map

| Layer | File | Responsibility |
| --- | --- | --- |
| **Main Screen / Tab** | [admin_subscription_tab.dart](file:///Users/sayarpaul/Project/SirfBill_Restraunt/lib/screens/admin/widgets/admin_subscription_tab.dart) | Stateful coordinator (`AdminSubscriptionTab`) managing loading state, branch selection, plan list, checkout, and invoice history. |
| **Models** | [subscription_plan_models.dart](file:///Users/sayarpaul/Project/SirfBill_Restraunt/lib/screens/admin/models/subscription_plan_models.dart) | `SubscriptionPlanItem`, `SubscriptionStatusModel`, and `SubscriptionInvoiceItem` with JSON parsing and GST/pricing helpers. |
| **API Service** | [subscription_api_service.dart](file:///Users/sayarpaul/Project/SirfBill_Restraunt/lib/screens/admin/services/subscription_api_service.dart) | `SubscriptionApiService` for fetching branch subscriptions, plans, invoices, and executing checkout. |
| **Branch Selector** | [subscription_branch_selector.dart](file:///Users/sayarpaul/Project/SirfBill_Restraunt/lib/screens/admin/widgets/subscription_branch_selector.dart) | Outlet/branch switcher showing per-branch subscription status. |
| **Executive Summary** | [subscription_executive_card.dart](file:///Users/sayarpaul/Project/SirfBill_Restraunt/lib/screens/admin/widgets/subscription_executive_card.dart) | Top status banner displaying license state, days remaining, invoice link, and renew action. |
| **Plan Cards** | [subscription_plan_card.dart](file:///Users/sayarpaul/Project/SirfBill_Restraunt/lib/screens/admin/widgets/subscription_plan_card.dart) | Individual plan tier cards (1M, 3M, 6M, 12M) with pricing, discount badges, and CTA. |
| **Checkout Dialog** | [subscription_checkout_dialog.dart](file:///Users/sayarpaul/Project/SirfBill_Restraunt/lib/screens/admin/widgets/subscription_checkout_dialog.dart) | Modal dialog for reviewing base price + 18% GST and completing payment/renewal. |
| **Invoice History** | [subscription_invoice_history_table.dart](file:///Users/sayarpaul/Project/SirfBill_Restraunt/lib/screens/admin/widgets/subscription_invoice_history_table.dart) | Table of past subscription invoices with view/download links. |
| **Expired Gate** | [branch_subscription_expired_dialog.dart](file:///Users/sayarpaul/Project/SirfBill_Restraunt/lib/screens/auth/widgets/branch_subscription_expired_dialog.dart) | Blocking dialog shown when a branch's subscription has expired. |

---

## 3. Component Hierarchy & Data Flow

```mermaid
flowchart TD
    A["AdminSubscriptionTab"] --> B["SubscriptionApiService.fetchBranchSubscriptions()"]
    A --> C["SubscriptionBranchSelector"]
    A --> D["SubscriptionExecutiveCard"]
    A --> E["SubscriptionPlanCard (1M / 3M / 6M / 12M)"]
    A --> F["SubscriptionInvoiceHistoryTable"]
    E -->|onSelect| G["SubscriptionCheckoutDialog"]
    G -->|onSuccess| A
    D -->|onRenew| G
    D -->|invoiceNumber| H["/api/subscriptions/invoices/{invNum}/view"]
```

### Lifecycle
1. **Initialization (`initState`)**:
   - Seeds `_status` from `widget.initialStatus` and `_selectedOutletId` from `widget.initialOutletId`.
   - Calls `_loadSubscriptionData()` to fetch branch subscriptions from `SubscriptionApiService`.
   - Falls back to `widget.initialBranches` if the API returns an empty list.
2. **Branch Switching**:
   - Selecting a branch in `SubscriptionBranchSelector` updates `_selectedOutletId` and reloads status, plans, and invoices for that outlet.
3. **Renewal / Checkout**:
   - Triggered from `SubscriptionExecutiveCard` (`onRenew`) or `SubscriptionPlanCard`.
   - Opens `SubscriptionCheckoutDialog`; on completion, refreshes data and invokes `widget.onStatusChanged`.

---

## 4. Data Models & Pricing Logic

### `SubscriptionPlanItem`
- **Core fields**: `id`, `planCode` (default `'RESTAURANT_PRO_299'`), `name`, `tag`, `description`, `features`, `durationDays` (default `30`), `durationMonths`.
- **Pricing & GST (18%)**:
  - `safeBasePrice`: uses `basePrice` if `> 0`, otherwise falls back to `price`.
  - `safeGstAmount`: uses `gstAmount` if `> 0`, otherwise computes `18%` of `safeBasePrice` rounded to 2 decimal places.
  - `safeTotalPrice`: uses `totalPrice` if `> 0`, otherwise `safeBasePrice + safeGstAmount`.
- **Plan Tier Mapping** (derived from `plan_code` or `duration_days`):

| Duration | Months | Discount Label | Tag | Accent Color |
| --- | --- | --- | --- | --- |
| `< 80` days | 1 | `Standard` | `Standard Monthly` | `#10B981` (Emerald) |
| `>= 80` days (`3M`) | 3 | `Quarterly` | `Popular • 3 Months` | `#0EA5E9` (Sky Blue) |
| `>= 170` days (`6M`) | 6 | `5% OFF` | `Save 5% • Semi-Annual` | `#6366F1` (Indigo) |
| `>= 360` days (`12M`) | 12 | `10% OFF` | `Best Value • 10% OFF` | `#8B5CF6` (Violet) |

---

## 5. UI & Visual Design System

### Status Accent Colors (`SubscriptionExecutiveCard`)
- **Trial (`status == 'TRIAL'`)**: `#F59E0B` (Amber) — `TRIAL LICENSE (X DAYS REMAINING)`
- **Active (`isActive && daysRemaining > 0`)**: `#10B981` (Emerald) — `ACTIVE RESTAURANT LICENSE (X DAYS REMAINING)`
- **Expired / Due**: `#F43F5E` (Rose) — `SUBSCRIPTION RENEWAL DUE • 0 DAYS REMAINING`

### Surface & Theming
- Receives `cardBg`, `borderColor`, `textColor`, `subtitleColor`, and `isDark` from the parent Admin Panel.
- `SubscriptionExecutiveCard` uses `#1E293B` (dark) / `Colors.white` (light), `16px` border radius, `4px` top accent bar, and a subtle `1.2px` tinted border.

### Complete Color Palette Reference

| Category | Hex Code | Usage |
| --- | --- | --- |
| **Brand / Primary** | `#10B981` | Emerald — Active status, 1M plan accent, GST compliant badges, primary CTAs, verified icons |
| **Brand / Dark Navy** | `#0C2340` | Razorpay/checkout header background, dark CTA buttons (`SubscriptionExecutiveCard`, `SubscriptionPlanCard`) |
| **Brand / Razorpay Blue** | `#3395FF` | Invoice links, download icons, checkout verified icon, button borders |
| **Plan Tier — 3M** | `#0EA5E9` | Sky Blue — Quarterly (3 Months) plan accent |
| **Plan Tier — 6M** | `#6366F1` | Indigo — Semi-Annual (6 Months) plan accent, branch selector & invoice history icons |
| **Plan Tier — 12M** | `#8B5CF6` | Violet — Annual (12 Months) plan accent |
| **Status — Trial / Warning** | `#F59E0B` | Amber — Trial license badge & discount highlight |
| **Status — Discount Text** | `#D97706` | Dark Amber — Discount badge text on `SubscriptionPlanCard` |
| **Status — Expired (Card)** | `#F43F5E` | Rose — Expired / renewal-due executive card accent |
| **Status — Inactive (Branch)** | `#EF4444` | Red — Inactive branch indicator in `SubscriptionBranchSelector` |
| **Surface — Dark Card** | `#1E293B` | Slate 800 — Card & dropdown background in dark mode |
| **Surface — Dark Base** | `#0F172A` | Slate 900 — Nested dark containers & primary dark text on light |
| **Surface — Light Base** | `#F8FAFC` | Slate 50 — Dropdown / subtle surface background in light mode |
| **Surface — Light Chip** | `#F1F5F9` | Slate 100 — Invoice chip background in light mode |
| **Border — Dark** | `#334155` | Slate 700 — Card borders in dark mode & secondary text in light mode |
| **Border — Light** | `#E2E8F0` | Slate 200 — Card borders in light mode |
| **Text — Muted** | `#64748B` | Slate 500 — Subtitle & helper text |
| **Text — Light Muted** | `#94A3B8` | Slate 400 — Secondary text on dark navy (`#0C2340`) |

### Responsive Breakpoints (`LayoutBuilder`)
- **Wide (`maxWidth > 800`)**: Horizontal multi-column layout.
- **Compact / Tablet (`550 <= maxWidth <= 800`)**: Adjusted spacing/wrapping.
- **Mobile (`maxWidth < 550`)**: Stacked vertical layout.

---

## 6. External Links & API Integration
- **Invoice Viewing**: Tapping an invoice badge opens `${ApiConstants.baseUrl}/api/subscriptions/invoices/$invNum/view` in an external browser via `url_launcher` (`LaunchMode.externalApplication`).
