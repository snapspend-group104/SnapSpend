Original App Design Project - README
===

# SnapSpend

Group 104 - Rafael Eskinazi (Z23346103)

COP 4655 - iOS Mobile App Development, Florida Atlantic University, Fall 2026

## Video Presentation

**Final demo presentation with my narration (4:47): [progress/final_demo.mp4](progress/final_demo.mp4)**

It shows the running app, the Firebase backend, the AI feature working, a quick code walkthrough and the lessons I learned. If the class repo is not open for you, the same video is in the public copy: https://github.com/snapspend-group104/SnapSpend/blob/main/progress/final_demo.mp4

### Final project requirements

| Requirement | How SnapSpend does it | In the video |
|---|---|---|
| Login / Signup with a backend | Firebase Authentication (email + password), stays logged in | 0:09, 2:38 |
| External API | [Frankfurter](https://frankfurter.dev) exchange rates: expenses in other currencies are converted to USD, and the AI uses it too | 1:10, 2:04 |
| Backend for data and images | Cloud Firestore: one document per expense with the compressed receipt photo, live snapshot listener | 2:32, 3:00 (Firebase console) |
| AI integration (FAU Trussed) | "Ask" tab: chat that calls the FAU Trussed gateway with **tool calls** over my app's data (`get_expenses`, `get_month_summary`) and `convert_currency` | 1:56, 2:04, code at 3:48 |
| Splash screen with name and Z number | `SplashView` when the app opens | 0:05 |
| Login / Signup screen | `LoginView`, `SignUpView` | 0:09 |
| Summary page | Insights tab (Swift Charts donut by category) and the month total + budget at the top of Expenses | 1:44, 1:52 |
| List view | Expenses tab | 0:33 |
| Details view | Expense detail with receipt photo, amount paid and map | 1:31 |
| More screens | Add / Edit Expense, Ask (AI), Profile | |
| Extra: Maps and location | Core Location saves where the expense was added, MapKit shows it in the detail | 1:31 |
| Extra: Camera | Take Photo opens the camera to take the receipt photo (needs a real iPhone, the simulator has no camera feed) | 1:02 |
| API keys | The Trussed key is only in `Config/Secrets.xcconfig`, which is gitignored (see [How to run](#How-to-run)) | code slides |

## Table of Contents

1. [Video Presentation](#Video-Presentation)
2. [Overview](#Overview)
3. [Product Spec](#Product-Spec)
4. [Wireframes](#Wireframes)
5. [Schema](#Schema)
6. [Sprint Planning](#Sprint-Planning)
7. [Build Progress](#Build-Progress)
8. [AI Feature](#AI-Feature)
9. [How to run](#How-to-run)

## Overview

### Description

SnapSpend is a personal expense tracker. Instead of typing every expense, the user takes a picture of the receipt and the app reads the total with on-device text recognition. The user picks a category (food, transport, school, etc.) and the expense is saved in Firebase with the photo, the date and where it was bought. The home screen shows this month's total and the list of expenses, and the Insights tab shows a chart of spending by category and a monthly budget.

### App Evaluation

- **Category:** Finance / Productivity
- **Mobile:** Yes, it is built around the phone: the camera to take the receipt photo, Apple's Vision framework to read the total from the photo, and location to save where the purchase was made. Taking the photo at the store is the main flow and only makes sense on a phone.
- **Story:** "Snap the receipt and forget it." At the end of the month you know where your money went without saving paper receipts or typing everything in a spreadsheet.
- **Market:** Students and young people on a budget, freelancers, and employees who need to keep receipts to get reimbursed by their company.
- **Habit:** Daily/weekly use. The user opens it every time they buy something and checks the monthly total and the chart a few times a week. The user creates content (expenses) and also consumes it (totals and charts).
- **Scope:** Narrow and well defined. The MVP is login, add an expense with a photo, the list, the detail and delete. Text recognition is the hardest part, but the amount can always be typed by hand, so the app still works if it fails. Charts, budget and the map are optional and can be added in the second sprint.

## Product Spec

### 1. User Stories (Required and Optional)

**Required Must-have Stories**

- [x] User can create a new account with email and password
- [x] User can log in and stays logged in after closing the app
- [x] User can log out
- [x] User can add an expense by taking a photo of a receipt (or choosing one from the photo library)
- [x] App reads the total from the receipt photo and fills in the amount, and the user can edit it
- [x] User can enter the merchant, pick a category and change the date of an expense
- [x] User can see a list of their expenses, newest first, with this month's total at the top
- [x] User can tap an expense to see its details and the receipt photo
- [x] User can delete an expense
- [x] User's name and Z number are shown in the app (Profile screen)

**Optional Nice-to-have Stories**

- [x] User can see a chart of this month's spending by category (Swift Charts)
- [x] User can set a monthly budget and see a progress bar of how much is left
- [x] App saves the location of the purchase and the detail screen shows it on a map
- [x] User can search expenses by merchant and filter by category
- [x] User can edit an expense after saving it
- [x] User can add an expense in another currency and it is converted to USD with a currency API (Frankfurter)
- [x] User can ask an AI assistant about their spending, the AI uses the app's data with tool calls (FAU Trussed)
- [ ] User can export the month's expenses as a CSV file with the share sheet
- [ ] App sends a notification when the user goes over 80% of the budget

### 2. Screen Archetypes

- [x] **Splash Screen**
  * App name, my name and Z number when the app opens
- [x] **Login Screen**
  * User can log in
- [x] **Sign Up Screen**
  * User can create a new account with email and password
- [x] **Expenses Screen (Home)**
  * User can see a list of their expenses, newest first, with this month's total at the top
  * User can delete an expense (swipe to delete)
  * (Optional) User can search expenses and filter by category
- [x] **Add Expense Screen**
  * User can add an expense by taking a photo of a receipt or choosing one from the library
  * App reads the total from the receipt photo, the user can edit it
  * User can enter the merchant, pick a category and change the date
- [x] **Expense Detail Screen**
  * User can see the details and the receipt photo of an expense
  * User can delete an expense
  * (Optional) Map with the location of the purchase, edit the expense
- [x] **Insights Screen**
  * (Optional) Chart of spending by category
- [x] **Profile Screen**
  * User's name and Z number
  * User can log out
  * (Optional) User can set the monthly budget

### 3. Navigation

**Tab Navigation** (Tab to Screen)

- [x] Expenses
- [x] Insights
- [x] Ask (AI assistant)
- [x] Profile

**Flow Navigation** (Screen to Screen)

- [x] **Login Screen**
  * Leads to **Expenses Screen** (after logging in)
  * Leads to **Sign Up Screen**
- [x] **Sign Up Screen**
  * Leads to **Expenses Screen** (after creating the account)
  * Leads back to **Login Screen**
- [x] **Expenses Screen**
  * Leads to **Add Expense Screen** (+ button, opens as a sheet)
  * Leads to **Expense Detail Screen** (tap an expense)
- [x] **Add Expense Screen**
  * Leads back to **Expenses Screen** (Save or Cancel)
- [x] **Expense Detail Screen**
  * Leads back to **Expenses Screen** (back button, or after deleting)
- [x] **Insights Screen**
  * None (tab)
- [x] **Profile Screen**
  * Leads to **Login Screen** (after logging out)

## Wireframes

Low fidelity wireframes with the screens and the navigation between them:

<img src="wireframes/wireframes.png" width=800>

### [BONUS] Digital Wireframes & Mockups

<img src="wireframes/digital-wireframes.png" width=800>

### [BONUS] Interactive Prototype

Clickable prototype made with HTML (open `prototype/index.html` in a browser):

<img src="wireframes/prototype.gif" width=300>

## Schema

### Models

**User** (Firebase Authentication + `users` collection)

| Property      | Type   | Description                               |
|---------------|--------|-------------------------------------------|
| uid           | String | unique id of the user (from Firebase Auth) |
| email         | String | user's email, used to log in              |

The monthly budget is saved on the phone with `@AppStorage` (it is only a setting, so it doesn't need to be in Firestore).

**Expense** (`expenses` collection)

| Property     | Type    | Description                                        |
|--------------|---------|----------------------------------------------------|
| id           | String  | unique id of the expense                           |
| userId       | String  | uid of the user that owns the expense              |
| merchant     | String  | name of the store                                  |
| amount       | Double  | total of the receipt                               |
| category     | String  | food, transport, school, shopping, bills or other  |
| date         | Date    | date of the purchase                               |
| receiptImage | Data    | compressed JPEG of the receipt photo               |
| latitude     | Double? | (optional) where the expense was added             |
| longitude    | Double? | (optional) where the expense was added             |
| originalAmount   | Double? | (optional) amount on the receipt if it was another currency |
| originalCurrency | String? | (optional) currency code, for example EUR          |
| createdAt    | Date    | when the expense was saved                         |

### Networking

- Login / Sign Up Screens
  - `Auth.auth().signIn(withEmail:password:)` and `createUser(withEmail:password:)`
- Expenses Screen
  - `[GET]` listen to `expenses` where `userId == currentUser.uid` (snapshot listener), sorted by date in the app
  - `[DELETE]` delete an expense document
- Add Expense Screen
  - `[POST]` save a new document in `expenses`
  - Text recognition runs on the phone with `VNRecognizeTextRequest` (no network)
- Expense Detail Screen
  - `[PUT]` edit the expense (same document id, `setData` replaces it)
  - `[DELETE]` delete the expense document
  - The map uses MapKit and the location saved with Core Location (no network calls from the app)
- Add Expense Screen (other currency)
  - `[GET] https://api.frankfurter.dev/v1/latest?base=EUR&symbols=USD` to convert the amount to USD (free, no API key)
- Ask Screen (AI)
  - `[POST] https://trussed.eng.fau.edu/provider/generic/chat/completions` with the conversation and the tool definitions, the app runs the tools the model asks for and sends the results back

## Sprint Planning

CodePath asked us to create a GitHub organization for the group project, so the sprint planning lives in my team org **snapspend-group104** (the code is the same in this class repo and in [snapspend-group104/SnapSpend](https://github.com/snapspend-group104/SnapSpend)):

- **Project board:** [SnapSpend Sprint Board](https://github.com/orgs/snapspend-group104/projects/1) (public)
- **Milestones:** [Sprint 1, Sprint 2, Sprint 3](https://github.com/snapspend-group104/SnapSpend/milestones)
- **Issues:** [19 issues created from the user stories](https://github.com/snapspend-group104/SnapSpend/issues?q=is%3Aissue), each one assigned to me (I'm the only member of Group 104) and added to a sprint

| Sprint | Unit | Issues |
|---|---|---|
| Sprint 1 | Unit 8 (Milestone 2) | #1 - #11: project setup, sign up, log in, log out, tabs, add expense with photo, list, detail, delete, profile |
| Sprint 2 | Unit 9 (Milestone 3) | #12 - #17: read the total from the receipt (OCR), chart, budget, map, search and filter, edit |
| Sprint 3 | Unit 10 | #18 - #19: app icon and polish, demo video and final README |

Project board (all issues moved to Done as each sprint was finished):

<img src="progress/planning/board.jpg" width=800>

Milestones:

<img src="progress/planning/milestones.jpg" width=800>

Issues (each one assigned and in its sprint milestone):

<img src="progress/planning/issues.jpg" width=800>

## Build Progress

### Sprint 1 (Milestone 2)

Done in Sprint 1 (issues and progress are on the [SnapSpend Sprint Board](https://github.com/orgs/snapspend-group104/projects/1)):

- Sign up, log in and log out with Firebase Authentication, the user stays logged in after closing the app
- Expenses saved in Firestore, each user only sees their own expenses
- Add an expense with a receipt photo from the library (or the camera on a real phone), amount, merchant, category and date
- List of expenses, newest first, with this month's total, swipe to delete
- Detail screen with the receipt photo and delete
- Insights tab with the total by category and Profile tab with my name and Z number

Next sprint: read the total from the receipt photo with Vision, the chart with Swift Charts, the monthly budget and the map.

<img src="progress/sprint1.gif" width=300>

### Sprint 2 (Milestone 3)

Done in Sprint 2:

- **Reads the receipt (OCR):** when you pick or take the receipt photo, Apple's Vision framework reads the text on the phone, the app finds the `TOTAL` line and the store name and fills the form. It also works when the photo is a little tilted, and if it can't read it you type the details by hand
- The category is guessed from the store name (Chipotle is Food, a gas station is Transport)
- **Insights chart:** donut chart of this month by category with Swift Charts, the month total in the middle and the percent of each category
- **Monthly budget:** set it in Profile, the Expenses tab shows a bar with how much is left (green, orange after 80%, red when it's over)
- **Edit an expense** from the detail screen (it reuses the Add Expense form)
- **Search** by store and **filter** by category
- **Map:** the app saves where the expense was added (location when in use) and the detail screen shows it on a map
- App icon

<img src="progress/sprint2_ocr.gif" width=300>

Milestone 3 demo video (Demo Day practice run, 3:30): [progress/demo.mp4](progress/demo.mp4)

### Final (Unit 10)

- Splash screen with my name and Z number
- Expenses in other currencies converted with the Frankfurter API
- **Ask tab (AI):** see below

## AI Feature

The **Ask** tab is an assistant about your own spending, using the FAU Trussed AI gateway like in Lab 7 (model `gpt-5.6-luna`).
It is not a plain chat: the app sends tool definitions and the model calls them to get real data before answering.

| Tool | What it does |
|---|---|
| `get_expenses` | the user's expenses from the app (filter by category, month or store) |
| `get_month_summary` | this month's total, totals by category, the budget, what is left and the days left |
| `convert_currency` | live exchange rate from the Frankfurter API |

Example from the video: *"How much did I spend on food? Tell me in euros too"* → the model calls `get_expenses(category: Food)` and `convert_currency(30.53, USD, EUR)` and answers "$30.53, about €28.20". The tools that ran are shown above the answer.

Code: `TrussedClient.swift` (request, retry for gateway timeouts, parsing `tool_calls`), `AssistantTools.swift` (tools and system prompt), `AssistantView.swift` (the loop: send, run tools, send results with `tool_call_id`, until the model answers).

## How to run

1. Open `SnapSpend.xcodeproj` in Xcode (iOS 17+). Firebase is added with Swift Package Manager.
2. AI key: copy `Config/Secrets.xcconfig.example` to `Config/Secrets.xcconfig` and paste your key from the FAU Trussed AI Portal:
   ```
   TRUSSED_API_KEY = your-key
   ```
   `Config/Secrets.xcconfig` is in `.gitignore`, so the key never goes to GitHub. `Project.xcconfig` includes it and `Config/Info.plist` passes it to the app, `TrussedClient` reads it with `Bundle.main`.
3. Run on a simulator or an iPhone. To try the OCR on the simulator, drag a receipt photo into the simulator and choose it from the library.

The receipts in the videos are test receipts I made, because the simulator doesn't have a camera.
