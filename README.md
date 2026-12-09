# Maintenance Genie: Project Documentation

**Maintenance Genie** is a Flutter mobile app that helps people keep up with the maintenance of their **vehicles, homes and other equipment**. Users add an asset, see suggested service intervals, and with **Premium** get AI-generated maintenance tasks, reminders, receipts and smart suggestions.

This document is the handover guide for the development team. It explains what the app does, who can do what, how the code is organised, and how to extend it.

| | |
|---|---|
| **Version** | 1.0.0 |
| **Platforms** | Android and iOS (portrait only) |
| **App id** | `com.biglickenterprises.maintenancegenie` |
| **Developer** | Big Lick Enterprises |
| **Plans** | Free, Premium Monthly (**$4.99**), Premium Yearly (**$49.99**) |
| **Privacy Policy** | https://sites.google.com/biglickenterprises.com/home/home/privacy-policy |
| **Terms and Conditions** | https://sites.google.com/biglickenterprises.com/home/home/terms-and-condition |

**Contents:** 1 Tech Stack · 2 Architecture · 3 State Management · 4 Navigation · 5 User Roles · 6 Use Cases · 7 App Flow · 8 Screens · 9 API · 10 Notifications · 11 Subscriptions · 12 Legal · 13 Setup · 14 Extending the Project

---

## 1. Tech Stack

| Area | Choice |
|---|---|
| Framework | Flutter |
| State management | `provider` (`ChangeNotifier` view models) |
| Responsive UI | `flutter_screenutil` (design size 375 × 812) |
| Networking | Dio through a shared `ApiService`; `http` multipart for add-asset with a photo |
| Dependency injection | GetIt (`diConfig()`) |
| Session | Access and refresh tokens (`TokenStorageService`), `AuthInterceptor`, single-flight `SessionRefreshService` |
| Subscriptions | RevenueCat (`SubscriptionService`) |
| Push notifications | Firebase Cloud Messaging + `flutter_local_notifications` |
| External links | `url_launcher` |
| Backend | REST API under `/api` |

---

## 2. Architecture

The app uses **MVVM with Clean Architecture** layering.

| Layer | Role | Code |
|---|---|---|
| **View** | Screens and widgets. They only display state and forward user actions. | `presentation/view`, `shared` |
| **ViewModel** | `ChangeNotifier` providers that hold state and call repositories. | `presentation/view_models` |
| **Domain** | Entities and abstract repositories. No Flutter or network code. | `domain` |
| **Data (Model)** | JSON models and repository implementations that call the API. | `data` |

```
View  ──►  ViewModel  ──►  Repository (interface)  ◄──  Repository implementation  ──►  ApiService ──► Backend
(screens)  (providers)        (domain)                        (data)
```

**Rules used everywhere**

- Screens never call Dio. They read a provider, and the provider calls a repository.
- Repositories show the server's error message as a toast and return `null` or `false`; providers expose the result to the view.
- The user's role comes from **RevenueCat**, through `RoleService`, not from the backend profile call.
- Premium access is checked in one place: `RoleService.can(AppFeature.x)`. Screens never test "is premium" directly.

**Folder structure**

```
lib/
├── main.dart                         # setup, providers, MaterialApp
├── app/
│   ├── routes/                       # route_names.dart, route_configs.dart
│   └── controller/                   # auth_session_handler.dart, notification_navigator.dart
├── core/
│   ├── constants/                    # api_end_points.dart, app_colors.dart, app_links.dart, subscription_constants.dart
│   ├── di/                           # di_configs.dart (GetIt)
│   ├── helper/                       # logger, toast, external_link
│   ├── providers/                    # app_providers.dart (list of all view models)
│   └── services/                     # navigation, notification, role, subscription
├── data/
│   ├── models/                       # Item, question, task and notification models
│   └── repository/                   # repository implementations
├── domain/
│   ├── entities/                     # AddItemData, ExistingItemFlowArgs
│   └── repository/                   # abstract repositories
├── presentation/
│   ├── view/                         # screens grouped by feature
│   └── view_models/                  # providers
└── shared/                           # common widgets (app bar, buttons)
```

---

## 3. State Management

| Provider | Handles |
|---|---|
| `LoginProvider` and sign-up providers | Login, social login, registration steps, password reset, logout |
| `UserProvider` | Profile details, photo, password |
| `AddItemProvider`, `AllItemListProvider` | Adding assets, brand models, the asset list |
| `QuestionProvider` | Question flow, answers, task generation |
| `ItemTaskListProvider`, `ItemTaskListByItemIdProvider`, `AddReceiptProvider` | Tasks (all and per asset) and receipts |
| `NotificationProvider` | Notification list, unread count |
| `ParentScreensProvider` | Selected bottom tab |
| `SubscriptionService`, `RoleService` | Purchases, subscription status, free or premium role |

All providers are registered in `core/providers/app_providers.dart`.

---

## 4. Navigation

- Routes are declared in `route_names.dart` and mapped to screens in `route_configs.dart`. Unknown routes open `UnknownRouteScreen`.
- **Access:** `splash`, `login`, `signup`, `verifyEmailOtp`, `signupInfo`, `forgetPassword`, `resetPasswordOtp`, `resetPassword`.
- **Main:** `parent` (the shell with four tabs: **Dashboard, Tracking, Assets, Profile**), `addItem`, `itemDetails`, `itemAddQuestion`, `trackingDetail`, `notifications`.
- **Settings:** `editProfile`, `security`, `subscriptionScreen`, `about`, `faq`, `support`, `supportNext`.
- **Legal:** `privacyPolicy` and `terms` open the hosted pages in the external browser.
- **Back button:** on the main shell it asks "Exit app?"; on the splash screen it closes the app; elsewhere it goes back one screen.
- **Profile menu:** Edit Profile, Security, Subscription, About, Privacy Policy, Terms and Conditions, Support, Report an Issue, Delete Account, Logout.

---

## 5. User Roles

| Feature | Guest | Free | Premium |
|---|:-:|:-:|:-:|
| Sign up and log in | ✅ | – | – |
| Add assets (Vehicle, Home, Other) | ❌ | ✅ | ✅ |
| Service intervals | ❌ | ✅ | ✅ |
| Upcoming service | ❌ | ✅ | ✅ |
| Question flow and AI-generated tasks | ❌ | ❌ | ✅ |
| Generate tasks for an existing asset | ❌ | ❌ | ✅ |
| Tasks, reminders and mark as done | ❌ | ❌ | ✅ |
| Receipt attachments | ❌ | ❌ | ✅ |
| Forum suggestions | ❌ | ❌ | ✅ |
| Shop (service provider) suggestions | ❌ | ❌ | ✅ |
| Seasonal suggestions | ❌ | ❌ | ✅ |
| Notifications, profile, support, report an issue | ❌ | ✅ | ✅ |

The role updates as soon as RevenueCat reports a purchase, restore or expiry, so locked sections and the "Generate Tasks" card appear or disappear without a restart.

---

## 6. Use Cases

Actors: **Visitor** (not signed in), **Free user**, **Premium user**, **System** (backend and push service).

### 6.1 Account

| # | Actor | Use case | Result |
|---|---|---|---|
| UC-01 | Visitor | Sign up with email | A 6-digit code is emailed |
| UC-02 | Visitor | Verify the code, then set name and password | Account created, user is in the app |
| UC-03 | Visitor | Log in with email and password | Main shell opens |
| UC-04 | Visitor | Log in with a social account | Main shell opens |
| UC-05 | Visitor | Reset a forgotten password | Can log in with the new password |
| UC-06 | User | Edit name and profile photo | Profile updated |
| UC-07 | User | Change password | Password updated |
| UC-08 | User | Log out | Back to the login flow |
| UC-09 | User | Delete account (password and reason) | Account removed, user logged out |
| UC-10 | User | Report an issue (type, subject, description) | Report sent |
| UC-11 | User | Contact support | Message sent |
| UC-12 | User | Read the Privacy Policy or Terms | Opens in the external browser |

### 6.2 Assets

| # | Actor | Use case | Result |
|---|---|---|---|
| UC-20 | Free / Premium | Add a **Vehicle** (brand, model, year, engine, mileage, photo) | Asset saved with service intervals |
| UC-21 | Free / Premium | Add a **Home** | Asset saved with service intervals |
| UC-22 | Free / Premium | Add **Other** equipment | Asset saved with service intervals |
| UC-23 | Free / Premium | Browse assets and filter by All, Vehicle, Home, Others | Asset list |
| UC-24 | Free / Premium | Open asset details | Info, service intervals, tasks |
| UC-25 | Free | See locked Premium sections | Understands what Premium adds |

### 6.3 Premium tasks

| # | Actor | Use case | Result |
|---|---|---|---|
| UC-30 | Premium | Add an asset and answer the question flow | Tasks created for the asset |
| UC-31 | Premium | Tap **Generate Tasks** on an asset that has no tasks | Same question flow, tasks created |
| UC-32 | Premium | View tasks (dashboard, tracking, per asset) and filter them | Task lists |
| UC-33 | Premium | Mark a task done or reopen it | Status toggled |
| UC-34 | Premium | Attach a receipt to a task | Receipt saved |
| UC-35 | Premium | Read forum suggestions for an asset | Owner-reported interval advice |
| UC-36 | Premium | See shop suggestions on a task | Service provider ideas |

### 6.4 Subscription

| # | Actor | Use case | Result |
|---|---|---|---|
| UC-40 | Free | Open Subscription and compare plans | Sees Monthly $4.99 and Yearly $49.99 |
| UC-41 | Free | Purchase a plan | Role becomes Premium |
| UC-42 | Any | Restore purchases | Premium restored if an active plan exists |
| UC-43 | Premium | Change plan, or manage and cancel in the store | Handled by Google Play or the App Store |
| UC-44 | Premium | See subscription status (auto-renew off, payment issue) | Status banner |
| UC-45 | System | Subscription expires | Role becomes Free, Premium sections lock |

### 6.5 Notifications

| # | Actor | Use case | Result |
|---|---|---|---|
| UC-50 | System | Send push notification | Tray notification and unread badge |
| UC-51 | User | Tap a notification | The app opens the related screen |
| UC-52 | User | Open the list, mark as read, delete | List and badge update |

---

## 7. App Flow

One diagram for the whole app. Blue boxes are screens, yellow boxes are Premium-only steps, grey diamonds are decisions.

```mermaid
flowchart TD
    START([App launch]) --> SPLASH[Splash]
    SPLASH -->|Session found| HOME
    SPLASH -->|No session| AUTH

    subgraph ACCESS[Access]
        AUTH{Log In or Sign Up}
        SIGNUP["Sign Up<br/>email, 6-digit code, name and password"]
        LOGIN["Log In<br/>email and password, or social login"]
        FORGOT["Forgot password<br/>email, code, new password"]
        AUTH -->|Sign Up| SIGNUP
        AUTH -->|Log In| LOGIN
        LOGIN -.-> FORGOT
        FORGOT -.-> LOGIN
    end
    SIGNUP --> HOME
    LOGIN --> HOME

    HOME["Main shell<br/>bottom tabs"] --> DASH[Dashboard]
    HOME --> TRACK[Tracking]
    HOME --> ASSETS[Assets]
    HOME --> PROFILE[Profile]

    subgraph TASKS[Tasks]
        TASK["Task detail<br/>mark done, receipts, shop suggestions"]
    end
    DASH --> TASK
    TRACK --> TASK

    subgraph ASSETFLOW[Assets and Premium task generation]
        ADD["Add Asset<br/>Vehicle, Home or Other"]
        ROLE{User role}
        DONE["Asset saved<br/>Item added dialog"]
        Q["Question flow<br/>Vehicle: Yes / No / Planned<br/>Home and Other: typed rounds"]
        REVIEW[Review answers]
        GEN[Generate Tasks]
        DETAILS["Item details<br/>info, service intervals,<br/>forum suggestions (Premium)"]
        ADD --> ROLE
        ROLE -->|Free| DONE
        ROLE -->|Premium| Q
        Q --> REVIEW --> GEN
        DETAILS -->|"Premium, no tasks yet:<br/>Generate Tasks card"| Q
    end
    TRACK -->|+ button| ADD
    ASSETS -->|+ button| ADD
    ASSETS --> DETAILS
    DONE --> HOME
    GEN --> TRACK

    subgraph ACCOUNT[Profile menu]
        SUB["Subscription<br/>Monthly or Yearly, restore"]
        PREM["Role becomes Premium<br/>locked features unlock"]
        SETTINGS["Edit Profile, Security,<br/>About, FAQ, Support, Report an Issue"]
        LEGAL["Privacy Policy and Terms<br/>external browser"]
        EXIT["Delete Account or Logout"]
        SUB -->|Purchase or restore| PREM
    end
    PROFILE --> SUB
    PROFILE --> SETTINGS
    PROFILE --> LEGAL
    PROFILE --> EXIT
    EXIT --> AUTH

    PUSH([Push notification]) -->|Tap| NOTIF[Notifications list]
    PUSH -->|Task reminder tap| TASK

    classDef premium fill:#FFF1CC,stroke:#C98A00,color:#000;
    classDef screen fill:#EAF2FF,stroke:#3B6FD4,color:#000;
    classDef decision fill:#F3F3F3,stroke:#777,color:#000;
    class Q,REVIEW,GEN,PREM premium;
    class SPLASH,SIGNUP,LOGIN,FORGOT,HOME,DASH,TRACK,ASSETS,PROFILE,TASK,ADD,DONE,DETAILS,SUB,SETTINGS,LEGAL,EXIT,NOTIF screen;
    class AUTH,ROLE decision;
    style ACCESS fill:#FAFAFA,stroke:#BBB,color:#333
    style TASKS fill:#FAFAFA,stroke:#BBB,color:#333
    style ASSETFLOW fill:#FAFAFA,stroke:#BBB,color:#333
    style ACCOUNT fill:#FAFAFA,stroke:#BBB,color:#333
```

**Flow notes**

| Flow | In short |
|---|---|
| **Start** | Splash checks for a saved session. A session opens the main shell; otherwise the user chooses Log In or Sign Up. |
| **Sign up** | Email → 6-digit code → name and password → main shell. |
| **Session** | An expired access token is refreshed once automatically. If refresh fails, the user is logged out to the login screen. |
| **Add asset (Free)** | Save the asset → "Item added" dialog → main shell. No tasks are created. |
| **Add asset (Premium)** | The asset is saved inside the question flow, then the user answers questions, reviews answers and taps Generate Tasks. The app lands on the Tracking tab. |
| **Question flow** | Vehicle: Yes / No / Planned. Home and Other: typed answers in up to 3 rounds. |
| **Existing asset** | The Generate Tasks card in Item Details shows only when the user is Premium, the asset has no tasks and `premium_generated` is false. It starts the same question flow. |
| **Subscription** | Purchase or restore → RevenueCat updates → `RoleService` updates → locked features unlock. |
| **Delete account** | Profile → Delete Account → password and reason → user is logged out and cleared. A store subscription is **not** cancelled by deleting the account. |

---

## 8. Screens

### 8.1 Access

| Screen | What the user can do |
|---|---|
| **Splash** | See the logo, then choose **Log In** or **Sign Up**. Signed-in users go straight to the app. |
| **Log In** | Sign in with email and password or a social account; open **Forgot password**. |
| **Sign Up** | Enter email, verify the 6-digit code, then set name and password. |
| **Forgot password** | Enter email, verify the code, set a new password. |

### 8.2 Main tabs

| Screen | What the user can do |
|---|---|
| **Dashboard** | See an overview of assets and tasks and open a task. |
| **Tracking** | Browse tasks with filters (all, overdue, due now, upcoming, future, completed), open a task, tap **+** to add an asset. |
| **Assets** | See all assets in a table with tabs **All / Vehicle / Home / Others**, open an asset, tap **+** to add one. |
| **Profile** | Open the account and settings menu (see section 4). |

### 8.3 Assets and tasks

| Screen | Opened from | What the user can do |
|---|---|---|
| **Add Asset** | Tracking, Assets | Choose **Vehicle**, **Home** or **Other**, fill in the form, tap **Add Asset**. |
| **Question flow** | Add Asset (Premium), Item Details | Answer maintenance questions, review the answers, tap **Generate Tasks**. |
| **Item Details** | Assets | View the asset, its service intervals and forum suggestions (Premium), see its tasks, and tap **Generate Tasks** when the card appears. |
| **Task Detail** | Dashboard, Tracking, push notification | See task information, mark it done, add receipts, see shop suggestions. |

### 8.4 Account and settings

| Screen | What the user can do |
|---|---|
| **Notifications** | Read, mark as read and delete notifications. |
| **Subscription** | See the current plan, compare Free and Premium, buy **Monthly $4.99** or **Yearly $49.99**, restore purchases, see status. |
| **Edit Profile** | Change name and profile photo. |
| **Security** | Change password. |
| **About, FAQ, Support** | Read about the app, find answers, send a message to support. |
| **Report an Issue** (dialog) | Send a report with type, subject and description. |
| **Delete Account** (dialog) | Confirm with password and reason to delete the account. |
| **Privacy Policy, Terms** | Open the hosted pages in the external browser. |

---

## 9. API

Base path: `/api`. Protected endpoints need `Authorization: Bearer <access token>`. The host (`baseUrl`) is set in `core/constants/api_end_points.dart`.

| Area | Action | API endpoint |
|---|---|---|
| **Auth** | Log in | `POST /users/login` |
| | Social log in | `POST /users/social-login` |
| | Refresh token | `POST /users/refresh-token` |
| | Sign up: send code | `POST /users/register-step1` |
| | Sign up: verify code | `ApiEndPoints.verifyOtp` |
| | Sign up: set name and password | `ApiEndPoints.register` |
| | Forgot password: send code | `ApiEndPoints.forgetPassword` |
| | Forgot password: verify code | `ApiEndPoints.resetPasswordOtp` |
| | Forgot password: set new password | `ApiEndPoints.resetPassword` |
| **Profile** | Get profile | `ApiEndPoints.getMe` |
| | Update details | `ApiEndPoints.updateUserDetails` |
| | Update photo | `PUT /users/update-image` |
| | Change password | `ApiEndPoints.updatePassword` |
| | Delete account | `POST /users/delete-account` |
| **Assets** | Add asset | `POST /items/add-item` |
| | List assets | `GET /items/get-all-items` |
| | Get one asset | `GET /items/get-item/:id` |
| | Prepare an existing asset for task generation | `POST /items/:id/generate` |
| | Vehicle models by brand (public NHTSA API) | `GET https://vpic.nhtsa.dot.gov/api/vehicles/getmodelsformake/{brand}?format=json` |
| **Question flow** (Premium) | Get questions | `GET /items/:id/questions` |
| | Submit answers | `POST /items/:id/submit-answers` |
| | Generate tasks | `POST /items/:id/generate-tasks` |
| **Tasks** | All tasks (filter, page, limit) | `GET /items/all-tasks` |
| | Tasks of one asset | `GET /items/:id/tasks` |
| | Mark done or reopen | `PATCH /items/toggle-task-status/:taskId` |
| | Add a receipt | `POST /items/upload-maintenance-history/:id` |
| **Notifications** | List | `GET /notifications` |
| | Mark one as read | `PATCH /notifications/:id/read` |
| | Delete one | `DELETE /notifications/:id` |
| **Reports** | Report an issue | `POST /reports` |

**Notes**

- Rows that show an `ApiEndPoints.*` name use a path defined in `core/constants/api_end_points.dart`.
- **Task filters:** `all`, `overdue`, `duenow`, `upcoming`, `future`, `completed`. The default page size is 20 (maximum 100). The response includes `counts` for each filter.
- **Premium endpoints** (question flow, generate tasks) return `403` with `premiumRequired` for Free users.
- Other responses to handle: `429` (rate limit), `ACCOUNT_SUSPENDED`, `ACCOUNT_DELETED`.

---

## 10. Notifications

The backend sends push notifications through Firebase. Every notification carries a `type`, an optional `entityId` and a JSON `data` string, and all of them are also saved for the in-app list.

| Type | Sent when |
|---|---|
| `login`, `welcome` | After login, and on first social sign-in |
| `item_added`, `tasks_created` | An asset was added, or tasks were generated |
| `task_reminder` | A daily digest of overdue or soon-due tasks, sent up to three times a day |
| `premium_activated`, `premium_renewed`, `premium_cancelled`, `premium_payment_issue`, `premium_expired`, `premium_refunded` | Subscription events |
| `report_update` | An admin answered or closed a report |
| `system` | A message sent by an admin |

**How the app handles them**

- **App open:** `NotificationProvider.onPushReceived` refreshes the list and badge at once.
- **Background or closed:** `NotificationService` shows the notification on the `high_importance_channel` channel; the Android badge shows the unread count (capped at 99).
- **Tap:** `NotificationNavigator` waits until the home screen is ready (`attachHome`), then opens the target. A `task_reminder` opens the task detail.
- **Resume:** when the app returns to the foreground, the list refreshes.

---

## 11. Subscriptions

| Plan | Price |
|---|---|
| Free | $0 |
| Premium Monthly | **$4.99** per month |
| Premium Yearly | **$49.99** per year (shown with a savings tag) |

- **Premium unlocks:** question flow and AI tasks, task reminders, receipts, forum, shop and seasonal suggestions.
- Billing runs through Google Play and the App Store; RevenueCat reports the entitlement (`entitlementID` in `subscription_constants.dart`).
- `SubscriptionService` handles purchase, plan change and restore, and refreshes when the app resumes.
- After a purchase the backend role can lag by a few seconds, so `RoleService` retries the token refresh for up to 8 seconds.
- Statuses shown in the app: auto-renew off, payment issue, waiting for store confirmation, expired.
- Cancelling is done in the store. Deleting the account does not cancel a subscription.

---

## 12. Legal

| Item | Details |
|---|---|
| Privacy Policy | https://sites.google.com/biglickenterprises.com/home/home/privacy-policy |
| Terms and Conditions | https://sites.google.com/biglickenterprises.com/home/home/terms-and-condition |
| In-app deletion | Settings → Delete Account |
| Data collected | Name, email, address, asset details, photos, usage data |

- Both links live in `core/constants/app_links.dart` and open in the external browser through `openExternalLink`. Change them there only.
- Android 11 and newer need this inside `<manifest>` in `AndroidManifest.xml` so links can open:

```xml
<queries>
    <intent>
        <action android:name="android.intent.action.VIEW" />
        <data android:scheme="https" />
    </intent>
</queries>
```

---

## 13. Setup

1. Install Flutter and run `flutter pub get`.
2. Add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS); `firebase_options.dart` comes from FlutterFire.
3. Set `baseUrl` in `core/constants/api_end_points.dart`.
4. Set the RevenueCat keys and entitlement id in `main.dart` and `subscription_constants.dart`.
5. Run `flutter run`.

---

## 14. Extending the Project

| Task | Steps |
|---|---|
| **Add a screen** | Create the screen in `presentation/view`, add a constant to `route_names.dart`, and a `case` in `route_configs.dart`. |
| **Add an API call** | Add the endpoint to `api_end_points.dart`, the method to the abstract repository in `domain/repository`, implement it in `data/repository`, then call it from a provider. |
| **Add a provider** | Create it in `presentation/view_models` and register it in `core/providers/app_providers.dart`. |
| **Add a repository** | Register the interface and its implementation in `core/di/di_configs.dart`. |
| **Add a Premium feature** | Add a value to `AppFeature`, allow it for the Premium role in `RoleService`, and wrap the UI with `RoleService.can(AppFeature.yourFeature)`. |
| **Add a push type** | Add the `type` to the backend, then handle its tap target in `NotificationNavigator`. |
| **Change a legal link** | Edit `core/constants/app_links.dart`. |
