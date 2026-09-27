# Kaam Down — Design Brief
> Updated: 2026-09-27. Reflects the live Flutter codebase as of this date.
> Use this document as context for any AI tool, Figma plugin, or designer working on Kaam Down.

---

## 1. App Overview

**Kaam Down** is a mobile-first service marketplace connecting **Hosts** (people who need help with tasks) and **Helpers** (people offering their services). One account can hold both roles and switch between them seamlessly.

- **Platform:** iOS & Android (Flutter). Target canvas: `390 × 844 px` (iPhone 14/15 standard).
- **Architecture:** Firebase (Firestore, Auth, Storage) + Provider state management + Cloud Functions.
- **Navigation Pattern:** Bottom `NavigationBar` with 3 tabs (Market / Projects / Profile). AppBar with centered wordmark, notification bell (with unread badge) in leading, and role-mode switch + logout in trailing.
- **Deep Linking:** Profiles and job posts can be shared via deep links and QR codes that open directly into the app.
- **Localization:** Full multi-language support — English, Hindi (hi), Bengali (bn), Urdu (ur).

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

> **Accessibility Note:** `#7A8B6B` on white is ~3.9:1 — fails WCAG AA for small text. For text labels, prefer `#5E6B53`. Reserve brand olive for backgrounds, large icons, and decorative use.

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

## 3. Component Library

Building these components covers ~90% of all app screens.

### C1. AppBar
- Transparent background, centered "KAAM DOWN" wordmark (`#2D3142`).
- **Leading:** Notification Bell with unread count Badge.
- **Trailing:** Role-mode switch + Logout icon (dashboard), or Back arrow (push screens).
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
- **Share/QR icon:** tappable QR icon on profile/card to share a deep link.

### C8. OnboardingProgressBar
- Linear pill-style segmented bar. Active: `#7A8B6B`. Inactive: `#E0E0E0`.
- Displays `Step X of N`. Host: 3 steps. Helper: 6 steps.

### C9. FilterBottomSheet
- Draggable bottom sheet, `24px` top radius.
- **Host filters:** Distance slider, Skills chips, Gender chips, Language chips.
- **Helper filters:** Distance slider, Category chips, Budget type chips.
- Sticky bottom: "Apply Filters" PrimaryButton + "Clear All" TextButton.

### C10. SkillAccordion (Category Expansion Tile)
- Accordion-style expandable list. Only **one category open at a time**.
- Category header: icon circle + category name. Children: checkbox list of skills.
- Used in both onboarding (`HelperSkillsScreen`) and post-onboarding (`AddSkillScreen`).

### C11. QrCodeWidget / ShareQrDialog
- Bottom sheet containing a generated QR code for the user's profile or a job post.
- "Share" button triggers native share sheet with a deep link URL.

### C12. GuestBlurOverlay
- Overlay applied to locked/blurred content for unauthenticated/guest users.
- Semi-transparent blur with a CTA to sign in.

### C13. UpdateDialog
- Modal dialog presented at splash if a new app version is available.
- **Mandatory:** blocks usage, single "Update Now" button.
- **Optional:** dismissible, shows "Update Later" secondary button.

---

## 4. Screen Inventory & Flutter Mapping

### 4.1 Auth & Onboarding

| Screen | Flutter File | Widget |
|---|---|---|
| Splash | `screens/splash_screen.dart` | `SplashScreen` |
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
| Deleted User | `screens/deleted_user_screen.dart` | `DeletedUserScreen` |

### 4.2 Dashboard Shell

| Element | Flutter File | Details |
|---|---|---|
| Dashboard Scaffold | `screens/dashboard_screen.dart` | Routes to role-specific tabs |
| Bottom Nav Bar | `dashboard_screen.dart` | Market / Projects / Profile |
| AppBar | `dashboard_screen.dart` | Bell (leading), "KAAM DOWN" (center), Role switch + Logout (trailing) |
| Share QR Dialog | `widgets/share_qr_dialog.dart` | Triggered from AppBar or profile |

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
| Privacy & Security | `screens/dashboard/privacy_security_screen.dart` | `PrivacySecurityScreen` |
| Help & Support | `screens/dashboard/help_support_screen.dart` | `HelpSupportScreen` |
| Version History | `widgets/version_history_modal.dart` | `VersionHistoryModal` |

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
| Edit Skills Menu | `screens/dashboard/edit_skills_menu_screen.dart` | `EditSkillsMenuScreen` |
| Add Skills | `screens/dashboard/add_skill_screen.dart` | `AddSkillScreen` |
| Remove Skills | `screens/dashboard/remove_skill_screen.dart` | `RemoveSkillScreen` |
| Reviews | `screens/dashboard/user_reviews_screen.dart` | `UserReviewsScreen(isForHost: false)` |
| Privacy & Security | `screens/dashboard/privacy_security_screen.dart` | `PrivacySecurityScreen` |
| Help & Support | `screens/dashboard/help_support_screen.dart` | `HelpSupportScreen` |
| Version History | `widgets/version_history_modal.dart` | `VersionHistoryModal` |

### 4.5 Shared Screens

| Screen | Flutter File | Widget |
|---|---|---|
| Notifications | `screens/dashboard/notifications_screen.dart` | `NotificationsScreen` |
| Tipping | `screens/jobs/tipping_screen.dart` | `TippingScreen` |
| Tip Confirmation | `tipping_screen.dart` | Confetti + AlertDialog |
| Admin Console | `screens/admin/admin_console_screen.dart` | `AdminConsoleScreen` |

---

## 5. Navigation Architecture

```
App Launch
├── SplashScreen → checks version → UpdateDialog (optional/mandatory)
├── LandingScreen (unauthenticated)
│   ├── Sign Up → RoleSelectionScreen
│   │   ├── Host → AuthScreen → LegalAgreements → RegistrationDetails → Dashboard
│   │   └── Helper → AuthScreen → LegalAgreements → RegistrationDetails
│   │         → HelperSkills → HelperBio → HelperPortfolio → Dashboard
│   └── Login → AuthScreen → Dashboard
└── DashboardScreen (authenticated)
    ├── [Host] Tab 0: ClientMarketTab → HelperDetailScreen (→ ShareQrDialog)
    ├── [Host] Tab 1: ClientProjectsTab → CreateJobPost / JobDetail → JobReview → Tipping
    ├── [Host] Tab 2: ClientProfileTab → UserReviews / PrivacySecurity / HelpSupport / VersionHistory
    ├── [Helper] Tab 0: ContractorMarketTab → JobDetail → JobReview
    ├── [Helper] Tab 1: ContractorProjectsTab → JobDetail
    ├── [Helper] Tab 2: ContractorProfileTab → EditBio / EditSkillsMenu (→ Add/Remove Skill)
    │                                          UserReviews / PrivacySecurity / HelpSupport / VersionHistory
    ├── [Both] AppBar Bell → NotificationsScreen → JobDetailScreen
    └── [Both] AppBar QR → ShareQrDialog (deep link for profile)

Deep Links (via DeepLinkService)
    ├── /profile/:userId → HelperDetailScreen or ClientProfileTab
    ├── /job/:jobId → JobDetailScreen
    └── /deleted → DeletedUserScreen
```

---

## 6. Business Logic & Filtering Rules

### Job Visibility (Helper Market)
Helpers only see jobs that pass **all** of the following filters:

| Filter | Rule |
|---|---|
| Category | Job's `category` must match one of the Helper's skill parent-categories |
| Gender | If the Host set a preferred gender (not "Either"), the Helper's gender must match |
| **Language** | If the Host selected preferred languages, the Helper must have **all** of those languages in their profile. If the Host selects no languages, this filter is skipped. |
| Distance | Job location must be within the Helper's selected max-distance radius |
| Applied | Jobs the Helper has already applied to are hidden |
| Private | Private jobs are only visible to the specifically invited Helper |

### Job Preferences (Host Create Job)
When posting a job, Hosts can optionally specify:
- **Preferred Languages** — multiselect (e.g. English, Urdu, Hindi, Bengali)
- **Preferred Gender** — Single select: Male / Female / Either
- **Budget Type** — Fixed / Hourly / Quote Needed

---

## 7. Component State Variations

| Component | States to Design |
|---|---|
| Buttons | Default / Loading / Disabled |
| Input Field | Default / Focused / Error / Filled |
| Profile Avatar | Photo / Initials fallback (olive circle) |
| JobCard | New / Applied / Private Invite / Expired |
| HelperCard | Default / with QR share icon |
| Notification Bell | No unread / Badge with count |
| Projects Tab | Open Posts / Active Jobs / History |
| Market Feed | Loading / Results / Empty / Error |
| Job Detail | Open / In Progress / Awaiting Review / Completed |
| UpdateDialog | Mandatory (blocking) / Optional (dismissible) |
| SkillAccordion | Collapsed (all) / One expanded / Skills checked |

---

## 8. Advised Design Upgrades

### 🔴 Priority 1 — Critical UX Fixes

#### U1. Replace Spinners with Skeleton Loaders
**Problem:** Multiple screens show raw `CircularProgressIndicator` while data loads.
**Affected:** Both Market tabs, both Projects tabs, Job Detail, Notifications, Reviews.
**Fix:** Shimmer skeleton cards matching JobCard and HelperCard shapes.
**Flutter package:** `shimmer`

#### U2. Explicit Error States
**Problem:** Network errors show raw Dart exception strings.
**Affected:** Market tabs, Job Detail, Notifications.
**Fix:** Friendly error card: Warning icon + "Something went wrong" + grey subtitle + OutlinedButton "Try Again".

---

### 🟡 Priority 2 — High-Value UX Improvements

#### U3. Role Mode Indicator Badge
**Problem:** No persistent indicator of which mode (Host/Helper) is currently active.
**Fix:** Small pill badge in AppBar title area.
- "Host Mode 🏠" or "Helper Mode 🔧". Tappable to open switch modal.
**Spec:** 12px font, white text. `#7A8B6B` for Host, `#4A6572` for Helper, `12px` radius.

#### U4. Helper Availability Toggle
**Problem:** No way for Helper to mark themselves as temporarily unavailable.
**Fix:** Prominent On/Off toggle at top of Helper Profile: "Available for Jobs". When off, helper card is greyed out in market.
**Flutter File:** `screens/dashboard/contractor_profile_tab.dart`

#### U5. Tipping Screen Visual Upgrade
**Problem:** Tipping screen lacks a celebratory feel.
**Fix:** Large animated emoji at top that changes per tier (🙂 → ☕ → 🚀 → 🌟 → 👑). Use `AnimatedSwitcher` as slider moves.
**Flutter File:** `screens/jobs/tipping_screen.dart`

---

### 🟢 Priority 3 — Polish & Delight

#### U6. Notification Bell Shake Animation
**Problem:** Badge is static, users may miss it.
**Fix:** Brief 2-cycle shake animation on bell icon when a new unread notification arrives.
**Flutter File:** `screens/dashboard_screen.dart`

#### U7. Profile Complete Confetti
**Problem:** Helper 6-step onboarding completes with a plain `AlertDialog`.
**Fix:** Add full-screen confetti (reuse `confetti` package from `TippingScreen`) when Profile Complete dialog appears.
**Flutter File:** `screens/helper_portfolio_screen.dart`

---

## 9. Screenshot to Flutter File Reference Map

| Screenshot | Flutter File | State / Notes |
|---|---|---|
| `Splash_Screen.png` | `screens/splash_screen.dart` | Version check → UpdateDialog |
| `Main_Screen.png` | `screens/landing_screen.dart` | `LandingScreen` |
| `Login_Screen.png` | `screens/auth_screen.dart` | `isLogin: true` |
| `SignUp_Screen.png` | `screens/role_selection_screen.dart` | `RoleSelectionScreen` |
| `SignUp_Screen_Host_1.png` | `screens/auth_screen.dart` | `role: 'client'`, step 1/3 |
| `SignUp_Screen_Host_2.png` | `screens/legal_agreements_screen.dart` | step 2/3 |
| `SignUp_Screen_Host_3.png` | `screens/registration_details_screen.dart` | step 3/3 |
| `SignUp_Screen_Helper_1.png` | `screens/auth_screen.dart` | `role: 'contractor'`, step 1/6 |
| `SignUp_Screen_Helper_2.png` | `screens/legal_agreements_screen.dart` | step 2/6 |
| `SignUp_Screen_Helper_3.png` | `screens/registration_details_screen.dart` | step 3/6 |
| `SignUp_Screen_Helper_4.png` | `screens/helper_skills_screen.dart` | step 4/6 — accordion skill picker |
| `SignUp_Screen_Helper_5.png` | `screens/helper_bio_screen.dart` | step 5/6 |
| `SignUp_Screen_Helper_6.png` | `screens/helper_portfolio_screen.dart` | step 6/6 |
| `Helper_Profile_Complete.png` | `screens/helper_portfolio_screen.dart` | Success AlertDialog |
| `Host_Market_Screen.png` | `screens/dashboard/client_market_tab.dart` | `ClientMarketTab` |
| `Host_Market_Filters.png` | `screens/dashboard/client_market_tab.dart` | Filter BottomSheet |
| `Host_Projects_Screen.png` | `screens/dashboard/client_projects_tab.dart` | `ClientProjectsTab` |
| `Host_Profile_Screen.png` | `screens/dashboard/client_profile_tab.dart` | `ClientProfileTab` |
| `Host_Create_Job_1.png` | `screens/jobs/create_job_post_screen.dart` | Step 0 — Category |
| `Host_Create_Job_2.png` | `screens/jobs/create_job_post_screen.dart` | Step 1 — Preferences (Language/Gender) |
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
| `Helper_Add_Skills.png` | `screens/dashboard/add_skill_screen.dart` | `AddSkillScreen` — accordion picker |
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
| `Share_QR.png` | `widgets/share_qr_dialog.dart` | `ShareQrDialog` |
| `Update_Dialog_Mandatory.png` | `widgets/update_dialog.dart` | `UpdateDialog(isMandatory: true)` |
| `Update_Dialog_Optional.png` | `widgets/update_dialog.dart` | `UpdateDialog(isMandatory: false)` |
| `Version_History.png` | `widgets/version_history_modal.dart` | `VersionHistoryModal` |
| `Deleted_User.png` | `screens/deleted_user_screen.dart` | `DeletedUserScreen` |
