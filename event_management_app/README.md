# Event Management & Quotation System

Cross-platform (Android, iOS, Web, Windows, macOS, Linux) app for planning
weddings, birthdays, and corporate events. Built with Flutter + Firebase.

**Milestones so far:**
- ✅ **Vendor Management** — add/edit/delete/search/filter vendors, synced in real time.
- ✅ **Budget Tracking** — set a total budget cap, log line items (estimated vs
  actual cost, paid status), see spend vs. remaining and a per-category breakdown.
- ✅ **Quotation PDF Generation** — build a quotation (client info, event date,
  line items, tax/discount), save it to history, and generate a branded,
  shareable PDF with print/save/share built in.

Guest management is the next milestone — the project structure already
leaves room for it (see `lib/screens`, `lib/models`).

The app now has a bottom navigation bar with **Vendors**, **Budget**, and
**Quotes** tabs.

## 1. Prerequisites

- Flutter SDK (3.22+) — https://docs.flutter.dev/get-started/install
- A free Firebase account — https://console.firebase.google.com
- Node.js is *not* required, but the FlutterFire CLI needs Dart, which
  ships with Flutter.

Check your setup:
```bash
flutter doctor
```

## 2. Get the code running

```bash
cd event_management_app
flutter pub get
```

## 3. Create a Firebase project

1. Go to the [Firebase Console](https://console.firebase.google.com) → **Add project**.
2. Once created, enable:
   - **Authentication** → Sign-in method → **Email/Password**
   - **Firestore Database** → Create database (start in test mode for local dev)
3. Install the FlutterFire CLI and connect your project:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   This walks you through selecting your Firebase project and the platforms
   you want (Android/iOS/Web/macOS/Windows), then **overwrites**
   `lib/firebase_options.dart` with real config — replacing the placeholder
   values that ship in this repo.

## 4. Enable desktop/web platforms in Flutter (one-time)

```bash
flutter config --enable-windows-desktop
flutter config --enable-macos-desktop
flutter config --enable-linux-desktop
flutter create .   # regenerates platform folders (android/ios/web/windows/macos/linux)
```

Run `flutter create .` **before** `flutterfire configure` if the platform
folders (e.g. `windows/`, `web/`) don't exist yet in your checkout.

## 5. Run it

```bash
flutter run -d chrome      # Web
flutter run -d windows     # Windows
flutter run -d macos       # macOS
flutter run                # pick a connected Android/iOS device or emulator
```

## 6. Firestore data model

```
users/{uid}                         # top-level user doc
  budgetCap: number                 # overall budget cap, set from the Budget tab

users/{uid}/vendors/{vendorId}
  name, category, contactPerson, phone, email,
  address, price, rating, notes, createdAt

users/{uid}/budgetItems/{itemId}
  title, category, estimatedCost, actualCost,
  paid, vendorId (optional link to a vendor), notes, createdAt

users/{uid}/quotations/{quotationId}
  clientName, clientContact, eventType, eventDate,
  items: [{ title, category, quantity, unitPrice }],
  taxPercent, discountPercent, notes, createdAt
```

Quotations are saved as immutable-ish point-in-time snapshots — regenerating
the PDF of an old quotation always reproduces exactly what was quoted, even
if a vendor's price has since changed.

Data is scoped per signed-in user. For a shared team account, this is the
first place to change (e.g. move to `events/{eventId}/vendors/{vendorId}`
and `events/{eventId}/budgetItems/{itemId}` once the Event model is introduced).

### Suggested Firestore security rules (tighten before production)
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;

      match /vendors/{vendorId} {
        allow read, write: if request.auth != null && request.auth.uid == uid;
      }
      match /budgetItems/{itemId} {
        allow read, write: if request.auth != null && request.auth.uid == uid;
      }
      match /quotations/{quotationId} {
        allow read, write: if request.auth != null && request.auth.uid == uid;
      }
    }
  }
}
```

## 7. Project structure

```
lib/
  models/vendor.dart            # Vendor data model + Firestore (de)serialization
  models/budget_item.dart       # Budget line item model
  models/quotation.dart         # Quotation + line item models (with totals math)
  services/auth_service.dart    # Firebase Auth wrapper
  services/vendor_service.dart  # Firestore CRUD for vendors
  services/budget_service.dart  # Firestore CRUD for budget items + cap
  services/quotation_service.dart    # Firestore CRUD for saved quotations
  services/quotation_pdf_service.dart# Pure function: Quotation -> PDF bytes
  providers/vendor_provider.dart # State management for vendors
  providers/budget_provider.dart # State management + totals for budget
  providers/quotation_provider.dart  # State management for quotation history
  screens/login_screen.dart
  screens/home_screen.dart      # Shell — bottom nav: Vendors, Budget, Quotes
  screens/vendor_list_screen.dart
  screens/vendor_form_screen.dart
  screens/budget_screen.dart          # Overview: cap, progress, category breakdown
  screens/budget_item_form_screen.dart# Add/edit a budget line item
  screens/quotation_list_screen.dart  # Saved quotation history
  screens/quotation_form_screen.dart  # Build a quotation (supports "add from vendors")
  screens/quotation_preview_screen.dart # Live PDF preview + print/share/save
  widgets/vendor_card.dart
  main.dart                     # NOTE: Provider setup lives here, above the
                                 # authenticated Navigator — see comment in file
  firebase_options.dart         # Generated by flutterfire configure
```

## Next milestone (not yet built)
- **Guest Management**: guest list with RSVP status, plus-ones, and table
  assignments.

## 8. About PDF quotation generation

The **Quotes** tab uses the `pdf` package to draw the document and the
`printing` package to preview/print/share/save it. `printing` renders a live
preview using `pdfium` under the hood and works out of the box on
Android/iOS/Web/macOS/Windows/Linux — no extra native setup required beyond
`flutter pub get`. On the web, "Share" falls back to a direct download since
the OS share sheet isn't available.
