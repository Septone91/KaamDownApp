# Kaam Down — Figma Design Brief
> Auto-generated from the live Flutter codebase on 2026-08-30.
> Use this document as context for any AI tool, Figma plugin, or designer working on Kaam Down.

---

## 1. App Overview

**Kaam Down** is a mobile-first service marketplace connecting **Hosts** (people who need help with tasks) and **Helpers** (people offering their services). One account can hold both roles and switch between them seamlessly.

- **Platform:** iOS & Android (Flutter). Target canvas: `390 × 844 px` (iPhone 14/15 standard).
- **Architecture:** Firebase (Firestore, Auth, Storage) + Provider state management.
- **Navigation Pattern:** Bottom `NavigationBar` with 3 tabs. Top AppBar with Home icon, notification bell (with unread badge), and Logout.

---

## 2. Design Tokens

### 2.1 Color Palette

| Token | HEX | Usage |
|---|---|---|
| `primaryColor` — Dusty Olive | `#7A8B6B` | Primary buttons, active tab highlight, chip borders, focused input borders, skill tags |
| `secondaryColor` — Muted Terracotta | `#C8795A` | Secondary accents, badge highlights, role-specific accents |
| `backgroundColor` | `#F9F2EE` | Scaffold/page background (warm tinted white) |
| `cardColor` | `#F2F6EC` | Card surfaces, list tile backgrounds |
| `inputFillColor` | `#FFFFFF` | All text input field fills |
| `textPrimaryColor` | `#2D3142` | All headings and body text |
| `textSecondaryColor` | `#9094A6` | Subtitles, captions, hint text, disabled states |
| `helperRoleAccent` | `#4A6572` | Helper-specific UI elements |
| `splashColor` | `rgba(0,0,0,0.08)` | Button press ripple & highlight states |
| `errorColor` | `#B00020` | Validation error text and borders |
| `successColor` | `#388E3C` | Completion states, "Completed" status badges |

### 2.2 Typography

| Style | Size | Weight | Color | Usage |
|---|---|---|---|---|
| App Logo (AppBar) | 20px | Black (w900) | `#2D3142` | "KAAM DOWN" wordmark, letterSpacing: 1.2 |
| Hero Heading | 32px | Bold | `#2D3142` | Landing screen headline |
| Section Heading | 24–28px | Bold | `#2D3142` | Auth/onboarding screen titles |
| Card Title | 20px | Bold | `#2D3142` | Action cards, role cards |
| Body | 16px | Regular | `#2D3142` | General body content |
| Subtitle / Caption | 14–16px | Regular | `#9094A6` | Card subtitles, helper captions |
| Button Label | 16px | Bold | `#FFFFFF` / `#7A8B6B` | Primary/Outlined button labels |
| Chip / Tag | 13px | Bold | `#7A8B6B` | Skill chips, filter chips |

> **Font Family:** System default (SF Pro on iOS, Roboto on Android). Use **Inter** or **SF Pro** in Figma. Line height: 1.3–1.4 for multi-line headings.

### 2.3 Spacing & Layout Grid

| Property | Value |
|---|---|
| Screen horizontal padding | `24px` |
| Auth/landing vertical padding | `40px` |
| Dashboard tab padding | `16px` |
| Between sections | `24px–32px` |
| Between form fields | `16px` |
| Card internal padding | `16px–24px` |

### 2.4 Shape & Elevation

| Component | Border Radius | Shadow |
|---|---|---|
| Primary & Outlined Buttons | `12px` | None |
| Text Input Fields | `12px` | None (filled, borderless) |
| Action / Role Cards (tall) | `20px` | `rgba(0,0,0,0.05)` blur: 20, offset: (0, 10) |
| Market Feed Cards | `12px` | Subtle shadow |
| Skill / Category Chips | `12px` | None, `primaryColor` at 10% opacity fill |
| Bottom Sheets | `24px` top corners | Material default |
| Dialogs | `16px` | Material default |

---

## 3. Component Library (Build These First)

Building these 9 components covers ~85% of all app screens.

### C1. AppBar
- Transparent background, centered title, `#2D3142` icon/text color.
- **Leading:** Home icon + Notification Bell with unread count Badge.
- **Trailing:** Logout icon (dashboard) or Back arrow (push screens).
- **Variant — Logo mode:** "KAAM DOWN" wordmark (w900, letterSpacing 1.2).

### C2. ActionCard / RoleCard
- Height: `260px`. Padding: `vertical: 24px, horizontal: 16px`.
- Centered column: Icon circle → Title → Subtitle.
- Icon circle: 80px, `primaryColor` at 10% opacity, Icon at 48px.
- `20px` radius, subtle drop shadow.
- **Variants:** Host (Olive `#7A8B6B`), Helper (Slate `#4A6572`), Login (Slate).

### C3. PrimaryButton
- Background: `#7A8B6B`. Text: White, 16px Bold.
- Full width. Height: `~52px`. Radius: `12px`.
- **States:** Default / Loading (spinner) / Disabled (50% opacity).

### C4. OutlinedButton
- Border: `2px #7A8B6B`. Text: `#7A8B6B`, 16px Bold.
- Full width. Height: `~52px`. Radius: `12px`.
- Used for: Google Sign In, Facebook Sign In, secondary CTAs.

### C5. InputField
- Fill: `#FFFFFF`. Radius: `12px`. No border (enabled). `2px #7A8B6B` border (focused).
- Height: `~52px`. Padding: `16px` all sides.
- **States:** Default / Focused / Error (red border + text below) / Disabled.

### C6. JobCard (Helper Market Feed)
- `#F2F6EC` background, `12px` radius.
- **Content:** Category icon + chip | Job title (bold) | Budget badge | Distance badge | Timing badge | Short description.
- **States:** New / Applied / Private Invite (lock badge).

### C7. HelperCard (Host Market Feed)
- Avatar (photo or Initials circle) | Name + Location | Star rating + review count | Skill chips.
- **Initials fallback:** `#7A8B6B` background circle, white 2-letter initials.

### C8. OnboardingProgressBar
- Linear pill-style segmented bar. Active: `#7A8B6B`. Inactive: `#E0E0E0`.
- Displays `Step X of N`. Host: 3 steps. Helper: 6 steps.

### C9. FilterBottomSheet
- Draggable bottom sheet, `24px` top radius.
- **Host filters:** Distance slider, Skills chips, Gender chips, Language chips.
- **Helper filters:** Distance slider, Category chips, Budget type chips.
- Sticky bottom: "Apply Filters" PrimaryButton + "Clear All" TextButton.

---

## 4. Screen Inventory & Flutter Mapping

### 4.1 Auth & Onboarding

| Screen | Flutter File | Widget |
|---|---|---|
| Landing | `screens/landing_screen.dart` | `LandingScreen` |
| Role Selection | `screens/role_selection_screen.dart` | `RoleSelectionScreen` |
| Login | `screens/auth_screen.dart` | `AuthScreen(isLogin: true)` |
| Sign Up — Host 1/3 | `screens/auth_screen.dart` | `AuthScreen(role: 'client')` |
| Sign Up — Helper 1/6 | `screens/auth_screen.dart` | `AuthScreen(role: 'contractor')` |
| Legal Agreements | `screens/legal_agreements_screen.dart` | `LegalAgreementsScreen` |
| Profile Details | `screens/registration_details_screen.dart` | `RegistrationDetailsScreen` |
| Helper Skills 4/6 | `screens/helper_skills_screen.dart` | `HelperSkillsScreen` |
| Helper Bio 5/6 | `screens/helper_bio_screen.dart` | `HelperBioScreen` |
| Helper Portfolio 6/6 | `screens/helper_portfolio_screen.dart` | `HelperPortfolioScreen` |
| Privacy Policy | `screens/auth/privacy_policy_screen.dart` | `PrivacyPolicyScreen` |
| Terms of Service | `screens/auth/terms_of_service_screen.dart` | `TermsOfServiceScreen` |

### 4.2 Dashboard Shell

| Element | Flutter File | Details |
|---|---|---|
| Dashboard Scaffold | `screens/dashboard_screen.dart` | Routes to role-specific tabs |
| Bottom Nav Bar | `dashboard_screen.dart` | Market / Projects / Profile |
| AppBar | `dashboard_screen.dart` | Home + Bell (leading), "KAAM DOWN" (center), Logout (trailing) |

### 4.3 Host Screens

| Screen | Flutter File | Widget |
|---|---|---|
| Market | `screens/dashboard/client_market_tab.dart` | `ClientMarketTab` |
| Market Filters | `client_market_tab.dart` | FilterBottomSheet |
| Helper Detail | `screens/dashboard/helper_detail_screen.dart` | `HelperDetailScreen` |
| Projects | `screens/dashboard/client_projects_tab.dart` | `ClientProjectsTab` |
| Create Job Steps 1–4 | `screens/jobs/create_job_post_screen.dart` | `CreateJobPostScreen` |
| Job Detail (Active) | `screens/jobs/job_detail_screen.dart` | `JobDetailScreen` (host) |
| Job Detail (Complete) | `screens/jobs/job_detail_screen.dart` | `JobDetailScreen` (completed) |
| Job Review | `screens/jobs/job_review_screen.dart` | `JobReviewScreen(isClient: true)` |
| Profile | `screens/dashboard/client_profile_tab.dart` | `ClientProfileTab` |
| Reviews | `screens/dashboard/user_reviews_screen.dart` | `UserReviewsScreen(isForHost: true)` |

### 4.4 Helper Screens

| Screen | Flutter File | Widget |
|---|---|---|
| Market | `screens/dashboard/contractor_market_tab.dart` | `ContractorMarketTab` |
| Market Filters | `contractor_market_tab.dart` | FilterBottomSheet |
| Projects | `screens/dashboard/contractor_projects_tab.dart` | `ContractorProjectsTab` |
| Job Detail | `screens/jobs/job_detail_screen.dart` | `JobDetailScreen` (helper) |
| Job Review | `screens/jobs/job_review_screen.dart` | `JobReviewScreen(isClient: false)` |
| Profile | `screens/dashboard/contractor_profile_tab.dart` | `ContractorProfileTab` |
| Edit Bio | `screens/dashboard/edit_bio_screen.dart` | `EditBioScreen` |
| Reviews | `screens/dashboard/user_reviews_screen.dart` | `UserReviewsScreen(isForHost: false)` |

### 4.5 Shared Screens

| Screen | Flutter File | Widget |
|---|---|---|
| Notifications | `screens/dashboard/notifications_screen.dart` | `NotificationsScreen` |
| Tipping | `screens/jobs/tipping_screen.dart` | `TippingScreen` |
| Tip Confirmation | `tipping_screen.dart` | Confetti + AlertDialog |

---

## 5. Navigation Architecture

```
App Launch
├── SplashScreen (3s)
├── LandingScreen (unauthenticated)
│   ├── Sign Up → RoleSelectionScreen
│   │   ├── Host → AuthScreen → LegalAgreements → RegistrationDetails → Dashboard
│   │   └── Helper → AuthScreen → LegalAgreements → RegistrationDetails
│   │         → HelperSkills → HelperBio → HelperPortfolio → Dashboard
│   └── Login → AuthScreen → Dashboard
└── DashboardScreen (authenticated)
    ├── [Host] Tab 0: ClientMarketTab → HelperDetailScreen
    ├── [Host] Tab 1: ClientProjectsTab → CreateJobPost / JobDetail → JobReview → Tipping
    ├── [Host] Tab 2: ClientProfileTab → UserReviews
    ├── [Helper] Tab 0: ContractorMarketTab → JobDetail → JobReview
    ├── [Helper] Tab 1: ContractorProjectsTab → JobDetail
    ├── [Helper] Tab 2: ContractorProfileTab → EditBio / UserReviews
    └── [Both] AppBar Bell → NotificationsScreen → JobDetailScreen
```

---

## 6. Component State Variations

| Component | States to Design |
|---|---|
| Buttons | Default / Loading / Disabled |
| Input Field | Default / Focused / Error / Filled |
| Profile Avatar | Photo / Initials fallback (olive circle) |
| JobCard | New / Applied / Private Invite / Expired |
| HelperCard | Default / Hired badge |
| Notification Bell | No unread / Badge with count |
| Projects Tab | Open Posts / Active Jobs / History |
| Market Feed | Loading / Results / Empty / Error |
| Job Detail | Open / In Progress / Awaiting Review / Completed |

---

## 7. Advised Design Upgrades

### 🔴 Priority 1 — Critical UX Fixes

#### U1. Replace Spinners with Skeleton Loaders
**Problem:** 12+ screens show raw `CircularProgressIndicator` while data loads.
**Affected:** Both Market tabs, both Projects tabs, Job Detail, Notifications, Reviews.
**Fix:** Shimmer skeleton cards matching JobCard and HelperCard shapes.
**Spec:** Animated grey gradient shimmer. Card-shaped with 3 skeleton lines + avatar placeholder circle.
**Flutter package:** `shimmer`

#### U2. Design Empty States for All List Screens
**Problem:** Blank screens when users have no content.
**Affected:** All Project tab segments (x2 roles), Notifications, Reviews, Market (no filter results).
**Fix:** Icon + headline + optional CTA per screen.
**Spec:**
- Host Open Posts: icon `post_add`, "No jobs posted yet.", CTA "Post Your First Job"
- Helper Applied: icon `work_off`, "You haven't applied to any jobs yet.", CTA "Browse the Market"
- Notifications: icon `notifications_none`, "You're all caught up!"
- Reviews: icon `star_border`, "No reviews yet."
- Market no results: icon `search_off`, "No results found.", sub "Try adjusting your filters."

#### U3. Explicit Error States
**Problem:** Network errors show raw Dart exception strings.
**Affected:** Market tabs, Job Detail, Notifications.
**Fix:** Friendly error card with "Retry" button.
**Spec:** Warning icon + "Something went wrong" + grey subtitle + OutlinedButton "Try Again".

---

### 🟡 Priority 2 — High-Value UX Improvements

#### U4. Redesign AppBar Top Navigation
**Problem:** Home icon + notification bell crammed into `leading` slot via a Row is unconventional. Logout in top-right is unexpected.
**Fix:**
- Leading: Notification bell (with badge) only.
- Center: "KAAM DOWN" wordmark.
- Trailing: User avatar (tappable → Profile tab). Move Logout to Profile settings list.
**Flutter File:** `screens/dashboard_screen.dart`

#### U5. Role Mode Indicator Badge
**Problem:** No persistent indicator of which mode (Host/Helper) is currently active.
**Fix:** Small pill badge in AppBar title area or below bottom nav.
- "Host Mode 🏠" or "Helper Mode 🔧". Tappable to open switch modal.
**Spec:** 12px font, white text. `#7A8B6B` for Host, `#4A6572` for Helper, `12px` radius.
**Flutter File:** `screens/dashboard_screen.dart`

#### U6. Upgrade Segmented Tabs (Projects Screen)
**Problem:** Custom Row of text buttons on grey background looks unpolished.
**Fix:** Replace with Material 3 `SegmentedButton`.
**Spec:** Active: `#7A8B6B` fill, white text. Inactive: transparent, `#9094A6` text. `12px` radius.
**Flutter Files:** `client_projects_tab.dart`, `contractor_projects_tab.dart`

#### U7. Tipping Screen Visual Upgrade
**Problem:** Tipping screen lacks a celebratory feel.
**Fix:** Large animated emoji/icon at top that changes per tier (🙂 → ☕ → 🚀 → 🌟 → 👑). Use `AnimatedSwitcher` bouncy transition as slider moves. Subtle gradient background.
**Flutter File:** `screens/jobs/tipping_screen.dart`

#### U8. Helper Availability Toggle
**Problem:** No way for Helper to mark themselves as temporarily unavailable.
**Fix:** Prominent On/Off toggle at top of Helper Profile: "Available for Jobs". When off, helper card is greyed out in market.
**Flutter File:** `screens/dashboard/contractor_profile_tab.dart`

---

### 🟢 Priority 3 — Polish & Delight

#### U9. Onboarding Progress Bar Labels
**Problem:** Basic bar doesn't show what step names are, feels slow on 6-step helper flow.
**Fix:** Add step labels below segments: Account → Terms → Info → Skills → Bio → Portfolio. Active step label highlighted.
**Flutter File:** `widgets/onboarding_progress_bar.dart`

#### U10. Job Review — Star Tap Rows
**Problem:** Rating sliders are functional but uninspiring.
**Fix:** Replace each category's `Slider` with a 5-star tap row. Stars fill `#7A8B6B` with subtle scale bounce on tap.
**Flutter File:** `screens/jobs/job_review_screen.dart`

#### U11. Notification Bell Shake Animation
**Problem:** Badge is static, users may miss it.
**Fix:** Brief 2-cycle shake animation on bell icon when new unread notification arrives using `AnimationController`.
**Flutter File:** `screens/dashboard_screen.dart`

#### U12. Profile Complete Confetti
**Problem:** Helper 6-step onboarding completes with a plain `AlertDialog`.
**Fix:** Add full-screen confetti (reuse `confetti` package already in `TippingScreen`) when Profile Complete dialog appears.
**Flutter File:** `screens/helper_portfolio_screen.dart`

#### U13. Accessibility — Fix Contrast Ratios
**Problem:** Several combinations fail WCAG AA (4.5:1 minimum for normal text):
- `#7A8B6B` on `#FFFFFF` → ~3.9:1 ❌
- `#9094A6` on `#F9F2EE` → ~3.1:1 ❌
- `#C8795A` on `#F9F2EE` → ~3.4:1 ❌

**Fix:**
- For text labels: Use `#5E6B53` (~5.1:1 on white) instead of `#7A8B6B`.
- For secondary text: Use `#6B6F82` (~4.6:1) instead of `#9094A6`.
- Reserve original brand colors for backgrounds, large icons, and decorative use only.

---

## 8. AI Prompt Template

Copy this into Figma AI, Claude, or any AI design tool alongside your screenshot:

```
Context: I'm designing screens for "Kaam Down," a mobile service marketplace app
(Flutter, 390x844px). The design system uses:

COLORS:
- Primary: #7A8B6B (Dusty Olive)
- Secondary: #C8795A (Muted Terracotta)
- Background: #F9F2EE
- Cards: #F2F6EC / #FFFFFF
- Text: #2D3142 (primary), #9094A6 (secondary)
- Helper accent: #4A6572

TYPOGRAPHY: Inter / SF Pro. Headings: Bold. Body: Regular.
Heading sizes: 32px (hero), 24-28px (screen titles), 20px (card titles), 16px (body).
Line height: 1.3-1.4.

LAYOUT: 24px horizontal screen padding. 16px field gap. 24-32px section gap.

SHAPES:
- Buttons & inputs: 12px radius
- Large action cards: 20px radius, soft drop shadow
- Bottom sheets: 24px top radius
- Chips: 12px radius

COMPONENTS ALREADY EXIST:
ActionCard, PrimaryButton, OutlinedButton, InputField, OnboardingProgressBar,
HelperCard (with initials fallback), JobCard, FilterBottomSheet, NotificationBell.

THE APP HAS TWO USER ROLES:
- HOST: Posts jobs (4-step wizard), browses Helpers, pays & reviews.
- HELPER: Offers services (6-step onboarding), browses jobs, submits bids.
- Both roles live under one account with a mode toggle in Profile.

TASK: 6. Component State Variations
Most screens have multiple states that need separate Figma frames to be designed properly. Document them explicitly:

Job Detail Screen: 4 states — Active (bidding open) → In Progress (helper assigned) → Completed (awaiting review) → Archived
Buttons: Default / Loading (CircularProgressIndicator) / Disabled
Market Feed Cards: Unread / Applied / Saved
Profile Avatar: Photo set / Initials fallback (the ?? / RJ initials auto-generated in your code)
7. Dual-Mode Dark/Edge States
Your app has edge-case UX states that need intentional design:

Empty States: All three project tabs (Active, In Progress, Completed) can be empty — these need placeholder illustrations or copy.
Error States: Network failure on the market feed, job detail, or notification stream.
Loading Skeletons: Any FutureBuilder or StreamBuilder showing CircularProgressIndicator could be replaced with proper shimmer skeletons.
8. Icon & Interaction Inventory
Pull these directly from your code to hand off to Figma:

UI Element	Icon / Detail
Market tab (Host)	Helper avatar, skills chips, distance badge
Market tab (Helper)	Job category icon, budget badge, timing badge
Profile settings list	chevron_right rows for Reviews, Privacy, Help & Support
Job review categories	Dynamic — changes per job category (Cleaning vs Kitchen vs etc.)
Notification bell	Unread dot badge
Role switch toggle	Host ↔ Helper with confirmation prompt
Confetti	Post-tip celebration (Tipping screen)
9. Accessibility & Contrast Checklist
Flag these to your designer upfront — they're common misses:

Dusty Olive #7A8B6B on white: Contrast ratio ~3.9:1 — fails WCAG AA for small text. Consider darkening to #5E6B53 for text labels if accessible design is a goal.
Muted Terracotta #C8795A on #F9F2EE: Borderline — good for decorative use, not for small body text.
Text Secondary #9094A6: Only ~3.1:1 contrast — same caveat for small UI copy.
10. What to Build as a Figma Design System (not just screens)
The single highest-ROI thing you can do is establish a small Component Library in Figma before designing new screens. Based on what's in your codebase, you only need these ~8 components to cover 80% of your UI:



1. AppBar (transparent, centered title, back arrow + bell)
2. ActionCard (tall 260px card with icon circle, title, subtitle) 
3. PrimaryButton / OutlinedButton (full-width, 12px radius)
4. InputField (filled white, 12px radius, focus state)
5. JobCard (thumbnail, title, category chip, budget badge, distance)
6. HelperCard (avatar/initials, name, rating stars, skills chips)
7. ProgressBar (OnboardingProgressBar — step X of N)
8. BottomSheet (Filter panel with chip selectors)

I'm also looking for quick free flowing transitional frames between screens
```

---

## 9. Screenshot to Flutter File Reference Map

| Screenshot | Flutter File | State / Notes |
|---|---|---|
| `Main_Screen.png` | `screens/landing_screen.dart` | `LandingScreen` |
| `Login_Screen.png` | `screens/auth_screen.dart` | `isLogin: true` |
| `SignUp_Screen.png` | `screens/role_selection_screen.dart` | `RoleSelectionScreen` |
| `SignUp_Screen_Host_1.png` | `screens/auth_screen.dart` | `role: 'client'`, step 1/3 |
| `SignUp_Screen_Host_2.png` | `screens/legal_agreements_screen.dart` | step 2/3 |
| `SignUp_Screen_Host_3.png` | `screens/registration_details_screen.dart` | step 3/3 |
| `SignUp_Screen_Helper_1.png` | `screens/auth_screen.dart` | `role: 'contractor'`, step 1/6 |
| `SignUp_Screen_Helper_2.png` | `screens/legal_agreements_screen.dart` | step 2/6 |
| `SignUp_Screen_Helper_3.png` | `screens/registration_details_screen.dart` | step 3/6 |
| `SignUp_Screen_Helper_4.png` | `screens/helper_skills_screen.dart` | step 4/6 |
| `SignUp_Screen_Helper_5.png` | `screens/helper_bio_screen.dart` | step 5/6 |
| `SignUp_Screen_Helper_6.png` | `screens/helper_portfolio_screen.dart` | step 6/6 |
| `Helper_Profile_Complete.png` | `screens/helper_portfolio_screen.dart` | Success AlertDialog |
| `Host_Market_Screen.png` | `screens/dashboard/client_market_tab.dart` | `ClientMarketTab` |
| `Host_Market_Filters.png` | `screens/dashboard/client_market_tab.dart` | Filter BottomSheet |
| `Host_Projects_Screen.png` | `screens/dashboard/client_projects_tab.dart` | `ClientProjectsTab` |
| `Host_Profile_Screen.png` | `screens/dashboard/client_profile_tab.dart` | `ClientProfileTab` |
| `Host_Create_Job_1.png` | `screens/jobs/create_job_post_screen.dart` | Step 0 — Category |
| `Host_Create_Job_2.png` | `screens/jobs/create_job_post_screen.dart` | Step 1 — Preferences |
| `Host_Create_Job_3.png` | `screens/jobs/create_job_post_screen.dart` | Step 2 — Details & Budget |
| `Host_Create_Job_4.png` | `screens/jobs/create_job_post_screen.dart` | Step 3 — Review & Post |
| `Host_Job_Details.png` | `screens/jobs/job_detail_screen.dart` | Host view, active |
| `Host_Job_Details_Complete.png` | `screens/jobs/job_detail_screen.dart` | Host view, completed |
| `Host_Job_Review_Screen.png` | `screens/jobs/job_review_screen.dart` | `isClient: true` |
| `Host_Reviews_Screen.png` | `screens/dashboard/user_reviews_screen.dart` | `isForHost: true` |
| `Host_SwitchToHelper_Setup_1.png` | `screens/helper_skills_screen.dart` | Switch setup step 1 |
| `Host_SwitchToHelper_Setup_2.png` | `screens/helper_bio_screen.dart` | Switch setup step 2 |
| `Host_SwitchToHelper_Setup_3.png` | `screens/helper_portfolio_screen.dart` | Switch setup step 3 |
| `Helper_Market_Screen.png` | `screens/dashboard/contractor_market_tab.dart` | `ContractorMarketTab` |
| `Helper_Market_Filters.png` | `screens/dashboard/contractor_market_tab.dart` | Filter BottomSheet |
| `Helper_Projects_Screen.png` | `screens/dashboard/contractor_projects_tab.dart` | `ContractorProjectsTab` |
| `Helper_Profile_Screen.png` | `screens/dashboard/contractor_profile_tab.dart` | `ContractorProfileTab` |
| `Helper_Edit_Bio_Screen.png` | `screens/dashboard/edit_bio_screen.dart` | `EditBioScreen` |
| `Helper_Job_Details.png` | `screens/jobs/job_detail_screen.dart` | Helper view |
| `Helper_Job_Details_Complete.png` | `screens/jobs/job_detail_screen.dart` | Helper view, completed |
| `Helper_Job_Review_Screen.png` | `screens/jobs/job_review_screen.dart` | `isClient: false` |
| `Helper_Reviews_Screen.png` | `screens/dashboard/user_reviews_screen.dart` | `isForHost: false` |
| `Notification_Screen.png` | `screens/dashboard/notifications_screen.dart` | `NotificationsScreen` |
| `Privacy_Policy.png` | `screens/auth/privacy_policy_screen.dart` | `PrivacyPolicyScreen` |
| `Terms_Of_Service.png` | `screens/auth/terms_of_service_screen.dart` | `TermsOfServiceScreen` |
| `Tipping_System.png` | `screens/jobs/tipping_screen.dart` | `TippingScreen` |
| `Tipping_Confirmation.png` | `screens/jobs/tipping_screen.dart` | Confetti + AlertDialog |
