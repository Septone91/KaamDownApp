# Directive: Update App Screens Terminology & UI

## Goal
Systematically go through every screen and tab in the Kaam Down application to update the UI, verify functionality, and apply the new Role Terminology rebranding.

## Terminology Rebranding Rules
Whenever modifying a screen, ensure the terminology is updated throughout the app's user-facing text:
- Replace **"Client"** with **"Host"** or **"The Host"** (whichever fits the UI context better).
- Replace **"Contractor"** with **"Helper"** or **"The Helper"** (whichever fits the UI context better).

*Note: This strictly applies to user-facing UI text. Internal variable names, database role identifiers (like `'client'` or `'contractor'`), and file names (like `client_market_tab.dart`) should remain as they are to avoid breaking the backend database logic, unless explicitly instructed.*

## Screen Update Checklist
Follow this sequence to update the screens:

### Authentication & Onboarding
- [ ] Splash Screen (`app/lib/screens/splash_screen.dart`)
- [ ] Role Selection Screen (`app/lib/screens/role_selection_screen.dart`)
- [ ] Authentication Screen (`app/lib/screens/auth_screen.dart`)
- [ ] Legal Agreements Screen (`app/lib/screens/legal_agreements_screen.dart`)

### Dashboard & Main Navigation
- [ ] Dashboard Screen (`app/lib/screens/dashboard_screen.dart`)

### Host (formerly Client) Tabs
- [ ] Host Market Tab (`app/lib/screens/dashboard/client_market_tab.dart`)
- [ ] Host Profile Tab (`app/lib/screens/dashboard/client_profile_tab.dart`)
- [ ] Host Projects Tab (`app/lib/screens/dashboard/client_projects_tab.dart`)

### Helper (formerly Contractor) Tabs
- [ ] Helper Market Tab (`app/lib/screens/dashboard/contractor_market_tab.dart`)
- [ ] Helper Profile Tab (`app/lib/screens/dashboard/contractor_profile_tab.dart`)
- [ ] Helper Projects Tab (`app/lib/screens/dashboard/contractor_projects_tab.dart`)

### Job Management
- [ ] Create Job Screen (`app/lib/screens/jobs/create_job_screen.dart`)
- [ ] Job Detail Screen (`app/lib/screens/jobs/job_detail_screen.dart`)
- [ ] Review Rating Screen (`app/lib/screens/jobs/review_rating_screen.dart`)

## Verification
- After each file update, use the hot reload framework (`flutter run`) to verify UI components render correctly.
- Evaluate that the terminology reads naturally.
