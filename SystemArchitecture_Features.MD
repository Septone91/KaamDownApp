# Kaam Down — System Architecture & Feature Inventory

**Kaam Down** is a privacy-first, hyper-local service marketplace connecting **Hosts** (individuals needing home/personal tasks completed) and **Helpers** (service contractors). The platform is built with **Flutter**, **Firebase** (Auth, Firestore, Cloud Functions, Storage), and localized in **4 languages**.

---

## 1. 👥 Identity, Dual-Role & Onboarding

### Seamless Dual-Role Architecture
* **Single-Account Dual-Role**: A single user account holds both **Host** and **Helper** capabilities. Users can switch modes anytime via a toggle in the Profile tab (`authProvider.switchMode`).
* **Persistent Mode State**: The active mode (`client` vs `contractor`) updates Firestore and instantly switches the dashboard tabs, navigation, and matching feeds.

### Authentication & Account Creation
* **Multi-Method Login / Sign-Up**:
  * Email & Password authentication.
  * Facebook OAuth authentication (`flutter_facebook_auth`) with auto-population of profile data and verified Facebook badges.
  * Secure sign-out and session hydration.
* **Browse as Guest**:
  * Unauthenticated users can explore public job listings and helper profiles.
  * **`GuestBlurOverlay`**: Sensitive details (contact swap, job descriptions, private information) are blurred with call-to-action prompts directing guests to register.

### Structured Multi-Step Onboarding
* **Host Flow (3 Steps)**:
  1. Account registration / login.
  2. Legal & Agreements acceptance.
  3. Profile Details (Name & validated location).
* **Helper Flow (6 Steps)**:
  1. Account registration / login.
  2. Legal & Agreements acceptance.
  3. Profile Details (Name & validated location).
  4. **Skills Selection**: Categorized accordion-style skill selector with single-expansion logic (`HelperSkillsScreen`).
  5. **Bio & Background**: Bio description, Gender selection (`Male`, `Female`, `Other`), Fluent Languages selection, and Facebook profile verification.
  6. **Portfolio Upload**: Multi-photo gallery upload (up to 6 photos) representing past work.
* **`OnboardingProgressBar`**: Segmented visual progress bar indicating `Step X of N`.

---

## 2. 📍 Geocoding & Privacy-Preserving Handshake

### Real-Time Address & Zip Code Validation (`LocationUtils`)
* Validates US City, State, and 5-digit ZIP codes against the Zippopotam.us API.
* Automatically extracts and stores precise geographic coordinates (latitude and longitude).
* Enforces consistency (e.g., prevents entering an invalid ZIP code or mismatched city/state).
* Calculates straight-line distance (in miles) between Hosts and Helpers using the GPS `Geolocator`.

### "The Handshake" Privacy Model
* **Zero PII Exposure**: Phone numbers and exact street addresses are **never** collected or shared.
* **Contact Swap Reveal**: Contact details (Facebook Profile / Messenger deep link) remain locked until **both parties confirm** the hire on an open post.
* **Direct External Link**: Tapping the contact card opens the user's Facebook profile via `url_launcher`.

---

## 3. 💼 Job Creation, Bidding & Lifecycle Management

### 4-Step Job Creation Wizard (`CreateJobPostScreen`)
1. **Category & Subcategory Selection**: Multi-level taxonomy (e.g., *Kitchen Assistance* ➔ *Food Shopping, Prepping, Cooking*; *Cleaning Services* ➔ *Full House, Kitchen, Lawn*; *Gardening Services*).
2. **Helper Preferences**: Filter criteria by gender preference (*Male*, *Female*, *Either*) and required languages (*English*, *Hindi*, *Bengali*, *Urdu*).
3. **Job Details & Verification**: Title, description, address with real-time ZIP validation, timing options (*ASAP*, *Within 1 Week*, *Within 1 Month*, *Flexible*), budget model (*Fixed Price*, *Hourly*, *Quote Needed*), and photo attachments.
4. **Review & Publish**: Final review step before deploying to the open market.

### Draft Auto-Save & Recovery (`JobDraftService`)
* Form inputs are automatically saved locally via `SharedPreferences`.
* Hosts can exit anytime and resume later via an interactive **Draft Card** on the Projects tab.

### Private Direct Job Invites
* Hosts browsing helper profiles can tap **"Invite to Job"** to create a private job listing specifically assigned to that helper (`isPrivate: true`).
* Private jobs bypass the public market and notify the helper directly.

### Job Lifecycle States
| State | Behavior & Features |
|---|---|
| **Open** | Publicly listed or privately sent. Helpers can submit bids/applications; Hosts can review applicants, view candidate profiles, and accept a bid. Helpers can withdraw applications. |
| **Active (In Progress)** | Created upon Host accepting a Helper. Competing applicants are cleared. Mutual Facebook contact cards are unlocked. Either party can cancel or mark the job complete. |
| **Completed** | Triggered once mutual reviews are submitted. Moved to project history. |

---

## 4. 🛒 Discovery & Market Engine

### Host Market Tab (`ClientMarketTab`)
* **Live Helper Feed**: Queries the indexed `available_contractors` collection for instantaneous lookup.
* **Distance Radius Badge**: Displays distance in miles (e.g., `📍 3.2 miles away`).
* **Search & Filters**:
  * Free-text search matching helper names, categories, or specific skills.
  * Filter Bottom Sheet: Distance slider (5 to 100+ miles), skill multi-select, gender filter, language filter.
* **Helper Profile Inspector (`HelperDetailScreen`)**: View bio, verified Facebook badge, star rating, hourly rate, skill tags, and past portfolio pictures. Supports sliding navigation through candidate applicants.

### Helper Market Tab (`ContractorMarketTab`)
* **Skills-Matched Job Feed**: Automatically filters jobs based on the intersection of the helper's registered skill set and job categories.
* **Language & Gender Intersection**: Automatically hides jobs where the host requested languages the helper does not speak, or specified a different gender.
* **"Available Now" Mode**:
  * Interactive switch at the top of the feed.
  * Enabling prompts a pay rate modal (Flat rate, Hourly rate, or Range).
  * Automatically registers or unregisters the contractor from the public `available_contractors` fast index.
* **Distance Slider Filter**: Filter jobs by radius up to 100 miles.
* **Application Modal**: Submit an application directly from the job card or detail view.

---

## 5. 📂 Projects & Pipeline Dashboard

### Host Projects (`ClientProjectsTab`)
* **Segmented Control**:
  * **Open Posts**: Active listings awaiting candidates, plus any locally saved unposted drafts.
  * **Active Jobs**: Projects currently in progress with accepted helpers.
  * **Job History**: Completed jobs with submitted reviews.

### Helper Projects (`ContractorProjectsTab`)
* **Segmented Control**:
  * **Invited / Applied**: Track pending applications and private job invitations (with one-tap Accept or Reject).
  * **Active**: Jobs currently underway with contact swap unlocked.
  * **History**: Completed past jobs and earned ratings.

---

## 6. ⭐ Double-Blind Reviews, Ratings & Tipping

### Double-Blind Mutual Review System (`JobReviewScreen`)
* A review is marked **Verified** only after both sides confirm completion.
* Neither party can see the other's feedback until both reviews are submitted.

### Dynamic Category-Specific Evaluation Criteria
Rather than a generic star rating, evaluation rubrics adapt to the job type:
* **Kitchen Assistance**: Order Accuracy, Food Safety & Hygiene, Quality & Taste, Attention to Detail.
* **Cleaning Services**: Thoroughness, Care of Property, Post-Job Condition.
* **Gardening / Lawn**: Physical Effort & Execution, Care & Knowledge, Cleanup & Disposal.
* **General Services**: Overall Quality, Timeliness, Professionalism.
* **Host Feedback (Rated by Helper)**: Job Accuracy & Scope, Communication, Safety & Environment, Prompt Payment, Respectful Treatment.

### Collusion Detection & Fraud Mitigation
* Backend logic detects if two users review each other more than twice. If pairwise frequency exceeds thresholds, the account is automatically flagged for collusion (`flaggedForCollusion: true`) to preserve rating integrity.

### Public Reviews Breakdown (`UserReviewsScreen`)
* Displays aggregate star rating and total review counts.
* Category breakdown bar showing average scores per specific criterion.
* Chronological list of written reviews with timestamps.

### Post-Job Tipping (`TippingScreen`)
* Optional contribution screen to support the platform.
* Slider with predefined tiers ($1, $3, $5, $10, $20) and playful copy ("Buy the dev a Chai", "Keep the servers running for a day").
* Celebratory confetti animation (`ConfettiController`) upon completion.

---

## 7. 🔗 Deep Linking, QR Codes & Sharing

* **Universal Deep Links (`DeepLinkService`)**:
  * `https://kaamdown.app/job/{jobId}` ➔ Opens job details directly.
  * `https://kaamdown.app/user/{userId}` ➔ Opens helper profile directly.
* **Integrated QR Code Generator & Scanner**:
  * Hosts can generate a QR code for any open job post (`ShareQrDialog`, `QrCodeWidget`).
  * Helpers can generate a QR code for their Digital ID / Profile.
* **Native Share Sheet**: Integrated via `share_plus` to share links over WhatsApp, SMS, or social media.
* **Deleted User Fallback (`DeletedUserScreen`)**: Graceful error handling when a shared deep link points to a deleted account.

---

## 8. 🌐 Internationalization & Localization (i18n)

* **4 Full Locales Supported**:
  * English (`en`)
  * Hindi (`hi` - हिन्दी)
  * Bengali (`bn` - বাংলা)
  * Urdu (`ur` - اردو)
* **On-the-Fly Switching (`LanguageProvider`)**: Change languages at any time from the Landing screen or Profile tab without restarting the app.

---

## 9. 🎓 Interactive Guided Tours (`TourService`)

* **Feature Onboarding with `showcaseview`**:
  * Guided spotlight walkthroughs highlighting key UI elements on first launch:
    * Host Market (Filter button, Helper cards, Navigation icons).
    * Helper Market (Available Now toggle, Pay rate modal, Job cards).
    * Projects Tab (Create post button, Segments).
    * Profile Tab (Mode switching, Settings).
* **Interactive Mock Job Simulator (`MockActiveJobScreen`)**:
  * Allows new users to practice managing jobs, completing milestones, and reviewing actions in a safe sandbox before interacting with live users.

---

## 10. 🛡️ Safety, Moderation & Admin Console

### Admin Portal (`AdminConsoleScreen`)
Accessible only to users with custom Firebase admin claims:
1. **Analytics Dashboard Tab**: Live KPI cards for Total Users, Active Jobs, Open Jobs, Completed Reviews, and Pending Moderation Reports.
2. **User Management Tab**:
   * Search by name or email.
   * Filter by role (Host/Helper) and status (Active, Pending, Suspended).
   * Visual indicators for accounts **Flagged for Collusion**.
   * One-tap Account Suspension and Restoration via Cloud Function.
3. **Job Moderation Tab**:
   * Search jobs across titles, categories, hosts, and descriptions.
   * Filter by status (Open, Active, Completed, Suspended, Flagged).
4. **Reports & Incident Details Tab (`ReportingTab`, `ReportDetailsScreen`)**:
   * View user and job incident reports with reporter details, timestamps, and reasoning.
   * Moderate content or suspend target users/jobs directly.

### Anti-Abuse & Tombstoning (`functions/index.js`)
* **Secure Account Deletion (`deleteAccount`)**:
  * Atomically wipes active jobs, received reviews, and index entries.
  * **Tombstoning**: Hashes email and phone using HMAC SHA-256 (`crypto`) and stores them in `account_tombstones` to track repeat offenders.
* **Identity Blocking (`checkBannedUser`)**:
  * Cloud Function v2 `beforeUserCreated` blocks suspended or tombstoned users from creating new accounts.

---

## 11. ⚙️ App Versioning & Remote Maintenance

### Version Control Service (`VersionService`)
* Tracks local app versions against Firestore configuration (`app_config/version`).
* **Force Update**: Blocks usage if the installed app is below `min_supported_version`, redirecting to App Store / Google Play.
* **Soft Update**: Shows an update prompt with release notes, allow users to dismiss.
* **In-App Release Notes**: Users can inspect the version history modal (`VersionHistoryModal`) from the Profile tab.

---

## Summary Overview Table

| Category | Key Modules & Screens | Main Functionality |
|---|---|---|
| **Auth & Onboarding** | `LandingScreen`, `RoleSelectionScreen`, `AuthScreen`, `HelperSkillsScreen`, `HelperBioScreen`, `HelperPortfolioScreen` | Dual-role selection, OAuth & Email, Guest mode, 3-step Host & 6-step Helper onboarding. |
| **Market & Search** | `ClientMarketTab`, `ContractorMarketTab`, `HelperDetailScreen` | Real-time geocoded distance filters, skill matching, language & gender intersection, "Available Now" toggle. |
| **Job Management** | `CreateJobPostScreen`, `JobDetailScreen`, `JobDraftService` | 4-step wizard, local draft recovery, private helper invites, applicant review, bid withdrawal. |
| **Handshake & Privacy** | `LocationUtils`, `JobDetailScreen`, `GuestBlurOverlay` | ZIP validation via Zippopotam.us, zero street/phone PII, locked contact swap via Facebook profile link. |
| **Reviews & Tipping** | `JobReviewScreen`, `UserReviewsScreen`, `TippingScreen` | Category-specific rubrics, collusion fraud detection, aggregate breakdown charts, in-app tipping flow. |
| **Social & Links** | `DeepLinkService`, `ShareQrDialog`, `ShareUtils` | Universal links (`kaamdown.app`), QR code generation/scanning, system share sheet. |
| **Administration** | `AdminConsoleScreen`, `ReportDetailsScreen`, `functions/index.js` | User & job moderation, suspension API, collusion flags, HMAC tombstoning, KPI dashboard. |
| **Maintenance & UX** | `LanguageProvider`, `TourService`, `VersionService`, `MockActiveJobScreen` | 4 languages (EN/HI/BN/UR), Showcase tutorial tours, mock simulator, remote force/soft updates. |
