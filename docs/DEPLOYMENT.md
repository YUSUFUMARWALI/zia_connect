# ZIA Connect - Backend activation and deployment plan

Date: 2026-12-12
Status: **PLAN ONLY. Nothing was enabled, created or deployed.**
Approval from the project owner is required before each step.

## 1. Measured project state (2026-12-12)

| Item | State |
| --- | --- |
| Firebase project | `zia-connect-airport` |
| Authentication | Enabled (`identitytoolkit.googleapis.com` = ENABLED) |
| Cloud Firestore API | **DISABLED** (`SERVICE_DISABLED`) |
| Firestore database | **None** (`GET /databases` returns 403 SERVICE_DISABLED) |
| Rules releases | **None** (never deployed) |
| Realtime Database | Disabled, no instances |
| Client config | Correct project, appId `1:752739545466:android:bfb85f20a4cbceed6266c3`, package `com.ziaconnect.airport` (Firebase registration refresh pending) |

Cause of the profile and push-token failures: there is no Firestore database and
the API is disabled. The failure is not a rules problem.

## 2. Database location decision (needs approval)

Once a database is created, its location cannot be changed. Choose once.

### Options near Nigeria

| Location | Type | Notes |
| --- | --- | --- |
| `africa-south1` (Johannesburg) | Regional | The only African region. Closest African data residency. No App Engine dependency. |
| `europe-west1` (Belgium) | Regional | Common route from West Africa. Regional SLA 99.99%. |
| `eur3` (Belgium + Netherlands) | Multi-region | Highest availability (99.999%). Higher write cost and slightly higher write latency. |
| `me-central1` (Doha) | Regional | Middle East option; farther than Europe. |

Availability and latency facts come from
<https://firebase.google.com/docs/firestore/locations>.

### Recommendation

**`africa-south1`** for the default database.

Reasons:

- It keeps airport and passenger data on the African continent.
- It is a single region, so write latency and cost are lower than a multi-region
  database. The app writes small documents (profile, device token, requests).
- There is no App Engine or scheduled-function dependency in this project.

Trade-off: a regional database has a 99.99% monthly SLA, against 99.999% for
`eur3`. If the owner prefers maximum availability over cost and residency, choose
`eur3`.

The distance from Gusau to Johannesburg and to Europe is similar, so the final
choice should be confirmed by a latency measurement from the airport network
after the database exists. That measurement is not possible before creation.

### Check before creation

The console can show a preset "location for default Google Cloud resources" if
the project ever created an App Engine app or an `*.appspot.com` bucket. That
preset wins and cannot be changed. Check the location field on the Firestore
"Create database" screen and report it before you confirm.

## 3. Activation steps (after approval)

1. In the Firebase console for `zia-connect-airport`, open **Firestore
   Database** and click **Create database**.
2. Choose **Native mode** (not Datastore mode).
3. Choose the approved location.
4. Start in **production mode**. Do not use test mode; test mode opens the
   database to everyone for 30 days.
5. Wait until the database is ready. This also enables the Cloud Firestore API.
6. Deploy the tested rules:

   ```bash
   cd /d/Projects/ZIA_Connect_Work
   firebase deploy --only firestore:rules --project zia-connect-airport
   ```

7. Confirm the release exists:

   ```bash
   firebase firestore:databases:list --project zia-connect-airport
   ```

8. Relaunch the app on the Infinix X6720. No rebuild is needed for this step.
   Check that Profile loads and that `users/{uid}` is created.

### Rollback

- Rules: keep the previous release id from `firebase deploy` output and restore
  it with `firebase deploy --only firestore:rules` after checking out the older
  file, or use the console release history.
- Database: a database cannot be deleted and recreated in a new location. If the
  location is wrong, the only correction is a new project or a manual export and
  import into a non-default database.

## 4. Command-line alternative

The same result is possible without the console, but it changes production
configuration, so it also needs approval:

```bash
gcloud services enable firestore.googleapis.com --project zia-connect-airport
gcloud firestore databases create \
  --project zia-connect-airport \
  --location=africa-south1 \
  --type=firestore-native
```

`gcloud` is not installed on this computer. The console path is the supported
one here.

## 5. Cost

The Spark (free) plan includes Firestore with a daily free quota. This app uses
small documents and light traffic. Cloud Functions for staff provisioning
(Part 2) need the Blaze plan. Do not upgrade the plan without approval.

## 6. What stays blocked until approval

- Enabling the Cloud Firestore API.
- Creating the database.
- Deploying `firestore.rules`.
- Setting staff custom claims (needs the Admin SDK and a service account).
- Installing a new APK on the phone (the phone has about 507 MB free; the debug
  APK needs about 152 MB plus the install copy, and the system reserve is
  about 5.4 GB).

## 7. Release preparation (later stages)

In progress. Android application ID changed to `com.ziaconnect.airport`. Open items: Firebase Android app registration refresh, a real release keystore (the current release APK uses the debug key), iOS Firebase registration, web hosting target.

## 8. Staff functions (prepared, not deployed)

`functions/` holds the trusted operations for the staff dashboard. They are not
deployed and they are not needed for the passenger app.

| Function | Purpose |
| --- | --- |
| `assignStaffRole` | Sets the `roles` custom claim for one account and writes `staff_roles/{uid}` and an audit entry |
| `revokeStaffRole` | Removes every staff role from one account |

Both are callable functions in `africa-south1`. They check the caller's own
claim, refuse a self-change and refuse an unknown role. The shared role logic
has nine offline tests: `node --test functions/test/roles.test.js`.

Steps, after approval only:

1. `cd functions && npm install`
2. Confirm the Blaze plan is active.
3. `firebase deploy --only functions`
4. Set the first `super_admin` claim once with the Admin SDK, then assign other
   roles from the dashboard or the function.

Until step 4 is done, no account can open the dashboard. Do not simulate a
role grant.

Order of deployment matters: enable Firestore, create the database, deploy the
rules, deploy the functions, then grant the first role.
