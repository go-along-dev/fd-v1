# Go Along - Flutter Frontend Design Plan

## App Overview
**Go Along** is a daily commute ride-sharing app that connects drivers posting rides with passengers looking for affordable shared rides. The app supports dual roles (Driver/Passenger) with seamless role switching.

**Tagline:** "Your daily commute, shared."

---

## 1. Design System

### 1.1 Color Palette
| Token | Hex | Usage |
|-------|-----|-------|
| `teal` (Primary) | `#1FBFAA` | CTAs, active states, brand identity |
| `tealDark` | `#0E8F7E` | Pressed/active primary |
| `tealLight` | `#7DE8DC` | Completed step dots |
| `tealBg` | `rgba(31,191,170,0.08)` | Selected card backgrounds |
| `tealBorder` | `rgba(31,191,170,0.25)` | Selected borders, tags |
| `white` | `#FFFFFF` | Cards, inputs |
| `bg` | `#F6F8F8` | Page background |
| `card` | `#FFFFFF` | Card surfaces |
| `border` | `#E4EAEA` | Default borders |
| `borderDark` | `#C8D6D6` | Stronger borders, toggles |
| `textPrimary` | `#0F2020` | Headings, key text |
| `textSecondary` | `#5A7070` | Body text, descriptions |
| `textMuted` | `#98B0B0` | Placeholders, captions |
| `danger` | `#E05252` | Cancel, errors, destructive |
| `warn` | `#D4900A` | Pending states, warnings |
| `success` | `#1B9E6E` | Completed, verified, credits |

### 1.2 Typography
| Style | Font | Size | Weight | Usage |
|-------|------|------|--------|-------|
| H1 | Sora | 30px | 800 | Screen titles |
| H2 | Sora | 21px | 700 | Section headings |
| H3 | Sora | 15px | 600 | Card titles |
| Body | DM Sans | 14px | 400 | Paragraphs |
| Label SM | DM Sans | 11px | 600 | Uppercase labels |
| Button | Sora | 15px | 600 | CTA buttons |
| Caption | DM Sans | 12px | 400 | Metadata, dates |

**Font Families:**
- **Sora** — Headings, buttons, numbers, stat values
- **DM Sans** — Body text, descriptions, form labels

### 1.3 Border Radius Tokens
| Token | Value | Usage |
|-------|-------|-------|
| `xs` | 6px | Small elements |
| `sm` | 10px | Inputs, small cards |
| `md` | 14px | Buttons (icon), cards (inset) |
| `lg` | 18px | Main cards |
| `xl` | 24px | Hero sections, wallet |
| `full` | 9999px | Pills, buttons, avatars |

### 1.4 Shadow Tokens
| Token | Value |
|-------|-------|
| `sm` | `0 1px 3px rgba(15,32,32,0.07)` |
| `md` | `0 2px 8px rgba(15,32,32,0.08)` |
| `lg` | `0 4px 14px rgba(15,32,32,0.10)` |

---

## 2. Screen Inventory (21 Screens)

### 2.1 Auth & Onboarding Flow (5 screens)
| # | Screen | ID | Description |
|---|--------|----|-------------|
| 1 | Welcome | `welcome` | Logo, tagline, Google/Email/Apple sign-in buttons |
| 2 | Role Select | `role_select` | Driver vs Passenger selection cards |
| 3 | Personal Details | `onboard_personal` | Name, age, phone, profession, city form (Step 1) |
| 4 | OTP Verification | `otp_verify` | 4-digit OTP input with resend timer (Step 2) |
| 5 | Driver Documents | `driver_docs` | DL upload, Govt ID upload, car number/type/model/condition (Step 3, driver only) |

### 2.2 Home Screens (2 screens)
| # | Screen | ID | Description |
|---|--------|----|-------------|
| 6 | Home — Driver | `home_driver` | Greeting, route search bar + post ride, monthly stats, ride requests (accept/decline), posted rides list |
| 7 | Home — Passenger | `home_passenger` | Greeting, route search + date/time/seats, recent searches, recommended rides |

### 2.3 Ride Discovery & Booking (4 screens)
| # | Screen | ID | Description |
|---|--------|----|-------------|
| 8 | Available Rides | `trips_list` | Filter chips (Earliest/Verified/FCFS/2+ seats), ride cards with Book button |
| 9 | Ride Booked | `ride_booked` | Confirmation status, driver info, masked phone, car details, live location toggle, trip details |
| 10 | Trip Status | `trip_status` | Pending request status with pulse icon, trip details, simulate accept |
| 11 | Feed / Discover | `feed` | Filter chips, live rides with full detail cards, popular pickup points tags |

### 2.4 Driver Action Screens (2 screens)
| # | Screen | ID | Description |
|---|--------|----|-------------|
| 12 | Post a Ride | `post_ride` | Route input, toll auto-detect, pickup/drop time, seats selector, booking mode (FCFS/Request), payment method |
| 13 | Map View | `map_view` | Stylized map with route preview, distance/time info, confirm button |

### 2.5 Ride Management (2 screens)
| # | Screen | ID | Description |
|---|--------|----|-------------|
| 14 | My Rides — Driver | `my_rides_driver` | Active rides with Start/Stop control, passenger list, completed rides with earnings |
| 15 | My Rides — Passenger | `my_rides_passenger` | Confirmed rides with share/chat/cancel, pending rides awaiting approval |

### 2.6 Analytics & Wallet (2 screens)
| # | Screen | ID | Description |
|---|--------|----|-------------|
| 16 | Ride Analytics | `analytics` | Monthly earnings hero card, stat grid, payment breakdown bars, top routes list |
| 17 | Wallet | `wallet` | Balance hero, received/withdrawn split, withdraw button, transaction history |

### 2.7 Communication (2 screens)
| # | Screen | ID | Description |
|---|--------|----|-------------|
| 18 | Group Chat | `chat` | Anonymous ride group chat, sent/received bubbles, safety notice banner |
| 19 | Share Ride | `share_ride` | Route header, driver live location (with blur overlay), driver contact, car details grid |

### 2.8 Profile (2 screens)
| # | Screen | ID | Description |
|---|--------|----|-------------|
| 20 | Profile — Driver | `profile_driver` | Avatar, role tag (verified), role switch button, menu: Analytics/Edit/Payment/Car/GovtID/Settings/SignOut |
| 21 | Profile — Passenger | `profile_passenger` | Avatar, role tag, role switch button, menu: Edit/Payment/GovtID/Settings/SignOut |

---

## 3. Navigation Architecture

### 3.1 Bottom Navigation Bar (5 tabs)
Shared structure, content varies by role:

| Tab | Icon | Driver Label | Passenger Label |
|-----|------|-------------|-----------------|
| 1 | Home icon | Home | Home |
| 2 | Chat bubble | Feed | Feed |
| 3 | **Role Switch FAB** (center, elevated teal circle) | Switch to Passenger | Switch to Driver |
| 4 | Grid icon | My Rides | My Rides |
| 5 | Person icon | Profile | Profile |

**Center FAB:** Role-switch button (swap arrows icon) — opens role-switch modal for passengers, switches directly for drivers.

### 3.2 Navigation Flow
```
Welcome → Role Select → Onboarding (1-3 steps) → Home
                                                    ├── Feed (shared)
                                                    ├── My Rides (role-specific)
                                                    ├── Profile (role-specific)
                                                    ├── Wallet (from driver home)
                                                    ├── Analytics (from driver home/profile)
                                                    ├── Post Ride (driver only)
                                                    ├── Trips List → Ride Booked / Trip Status
                                                    ├── Chat (from ride cards)
                                                    └── Share Ride (from passenger my rides)
```

### 3.3 Role Switch Modal
- Bottom sheet modal with handle
- Title: "Switch to Driver?"
- Description explains posting is a driver feature
- "Yes, switch to Driver" (primary) / "No, stay as Passenger" (outline)

---

## 4. Component Library

### 4.1 Buttons
| Component | Style |
|-----------|-------|
| `BtnPrimary` | Full-width, teal bg, white text, pill radius, scale on press |
| `BtnOutline` | Full-width, white bg, teal border, teal text, pill radius |
| `BtnGhost` | No bg/border, teal text, 14px |
| `BtnDanger` | No bg/border, red text, 14px |
| `BtnIcon` | 42x42, white bg, border, rounded-md, icon centered |
| `BtnSocial` | Full-width, white bg, border, pill, icon + text |
| `NavPost` | 52x52 teal circle, elevated, centered in nav bar |

### 4.2 Cards
| Component | Style |
|-----------|-------|
| `Card` | White bg, border, rounded-lg |
| `CardInset` | Grey bg, border, rounded-md (nested cards) |
| `RideCard` | Card + route header, meta row, action buttons |
| `FeedCard` | Card + avatar, route visual bar, 3-col stats grid, car info, action |
| `RequestCard` | Card + avatar, pending pill, route, price, accept/decline |
| `StatBox` | Centered number + label, border, rounded-md |
| `StatBoxTeal` | Teal bg version of StatBox |

### 4.3 Inputs
| Component | Style |
|-----------|-------|
| `InputField` | White bg, border, rounded-sm, focus: teal border |
| `InputRow` | Flex row, icon + text, tappable, border |
| `OtpBox` | 54x60, centered text, filled state: teal bg/border |
| `UploadBox` | Dashed border, grey bg, icon + label, tap to upload |
| `SelectPill` | Flex pill, border, toggleable, on: teal bg/border |
| `PaymentOption` | Flex row, icon box + info + radio dot, selectable |

### 4.4 Tags & Pills
| Component | Variants |
|-----------|----------|
| `Tag` | default (teal), warn (amber), success (green), grey |
| `StatusPill` | pending (amber), confirmed (teal), done (green) |
| `FilterChip` | active (teal bg, white text), inactive (white bg, border) |

### 4.5 Navigation
| Component | Style |
|-----------|-------|
| `BottomNavBar` | White bg, top border, 5 items + center FAB |
| `NavItem` | Icon + label, vertical stack, active: teal stroke/text |
| `BackButton` | 38x38, white bg, border, rounded-md, left arrow |
| `ScreenHeader` | Flex row: back button, title, optional right action |

### 4.6 Avatars
| Component | Style |
|-----------|-------|
| `Avatar` | Circle, teal bg default, white initial letter, Sora font |
| Sizes: 28px (list), 38px (card), 40px (feed), 48px (detail), 72px (profile) |

### 4.7 Specialized
| Component | Style |
|-----------|-------|
| `RouteVisual` | Horizontal bar with from/arrow/to labels, gradient bg |
| `ProgressBar` | 3px height, teal fill, animated width |
| `StepDots` | Horizontal dots, active: elongated teal, done: teal-light |
| `ChatBubble` | sent (teal, right-aligned) / received (white, left-aligned) |
| `Toast` | Bottom overlay, dark bg, teal icon + text, auto-dismiss |
| `ModalSheet` | Bottom sheet, rounded top corners, handle bar |
| `WalletHero` | Teal bg, large balance, received/withdrawn split |
| `TransactionItem` | Icon (credit green/debit red) + info + amount |
| `MenuListItem` | Icon box + title/subtitle + chevron, tappable |
| `DotIndicator` | Green (pickup) / Red (destination) dots for route inputs |

---

## 5. Key Design Features

### 5.1 Dual Role System
- Users select Driver or Passenger during onboarding
- Can switch anytime via center FAB or profile role-switch card
- Each role has its own Home, My Rides, and Profile screens
- Feed screen is shared with role-aware navigation

### 5.2 Booking Modes
- **FCFS (First Come First Serve):** Instant booking, seat confirmed immediately
- **Request Based:** Passenger sends request, driver approves/declines

### 5.3 Privacy & Safety
- **Anonymous group chat** — no personal info shared, shield icon notice
- **Masked phone numbers** — in-app only, cannot be used outside Go Along
- **Share Live Location** — toggle, visible only to driver, blur overlay when ride not started

### 5.4 Toll Auto-Detection
- Route-based toll detection with amount display
- Auto-credited to driver wallet after ride ends

### 5.5 Payment Options
- Wallet (in-app balance)
- UPI / Card (payment gateway)
- Cash (collect at pickup)

### 5.6 Ride Lifecycle (Driver)
1. Post Ride → Set route, time, seats, booking mode, payment
2. Receive Requests → Accept/Decline passengers
3. Start Ride → Live tracking begins
4. Stop Ride → Earnings credited, ride marked completed

### 5.7 Ride Lifecycle (Passenger)
1. Search Rides → Filter by time, type, seats
2. Book/Request → FCFS instant or Request-based
3. View Booking → Driver info, car details, masked contact
4. Share Ride → Live driver location, car details for safety
5. Group Chat → Anonymous communication with driver + co-passengers

---

## 6. Animations & Interactions

| Interaction | Animation |
|-------------|-----------|
| Screen transitions | fadeIn with translateY(8px), 280ms ease |
| Button press | scale(0.97), 180ms |
| Nav FAB press | scale(0.92) |
| Progress bar fill | width transition 350ms ease |
| Step dots | background + width transition 300ms |
| Toast | fadeIn 300ms → auto fadeOut at 2.7s |
| Modal sheet | slide up from bottom |
| Toggle switch | thumb left/right with 220ms ease |
| OTP box focus | border-color + bg transition to teal |
| Card tap | bg transition 150ms |

---

## 7. Flutter Architecture

### 7.1 State Management
- **Provider** for app-wide state (current role, user data)
- Local state for screen-specific UI (form inputs, selections)

### 7.2 Project Structure
```
lib/
├── main.dart
├── app.dart
├── theme/
│   ├── app_theme.dart        # ThemeData, colors, typography
│   ├── app_colors.dart       # Color constants
│   └── app_text_styles.dart  # Text style presets
├── models/
│   ├── user.dart
│   ├── ride.dart
│   ├── ride_request.dart
│   ├── transaction.dart
│   └── chat_message.dart
├── providers/
│   ├── auth_provider.dart
│   ├── role_provider.dart
│   ├── ride_provider.dart
│   └── wallet_provider.dart
├── screens/
│   ├── auth/
│   │   ├── welcome_screen.dart
│   │   ├── role_select_screen.dart
│   │   ├── onboard_personal_screen.dart
│   │   ├── otp_screen.dart
│   │   └── driver_docs_screen.dart
│   ├── home/
│   │   ├── home_driver_screen.dart
│   │   └── home_passenger_screen.dart
│   ├── rides/
│   │   ├── trips_list_screen.dart
│   │   ├── ride_booked_screen.dart
│   │   ├── trip_status_screen.dart
│   │   ├── post_ride_screen.dart
│   │   ├── my_rides_driver_screen.dart
│   │   └── my_rides_passenger_screen.dart
│   ├── feed/
│   │   └── feed_screen.dart
│   ├── map/
│   │   └── map_view_screen.dart
│   ├── analytics/
│   │   └── analytics_screen.dart
│   ├── chat/
│   │   └── chat_screen.dart
│   ├── wallet/
│   │   └── wallet_screen.dart
│   ├── share/
│   │   └── share_ride_screen.dart
│   └── profile/
│       ├── profile_driver_screen.dart
│       └── profile_passenger_screen.dart
├── widgets/
│   ├── buttons/
│   │   ├── primary_button.dart
│   │   ├── outline_button.dart
│   │   ├── ghost_button.dart
│   │   ├── icon_button.dart
│   │   └── social_button.dart
│   ├── cards/
│   │   ├── ride_card.dart
│   │   ├── feed_ride_card.dart
│   │   ├── request_card.dart
│   │   ├── stat_box.dart
│   │   └── app_card.dart
│   ├── inputs/
│   │   ├── app_input_field.dart
│   │   ├── route_input.dart
│   │   ├── otp_input.dart
│   │   ├── upload_box.dart
│   │   ├── select_pill.dart
│   │   └── payment_option.dart
│   ├── navigation/
│   │   ├── app_bottom_nav.dart
│   │   ├── back_button.dart
│   │   └── screen_header.dart
│   ├── tags/
│   │   ├── app_tag.dart
│   │   ├── status_pill.dart
│   │   └── filter_chip.dart
│   ├── chat/
│   │   └── chat_bubble.dart
│   ├── avatar.dart
│   ├── route_visual.dart
│   ├── progress_bar.dart
│   ├── step_dots.dart
│   ├── toast_overlay.dart
│   ├── modal_sheet.dart
│   ├── menu_list_item.dart
│   ├── transaction_item.dart
│   └── wallet_hero.dart
└── utils/
    ├── constants.dart
    └── dummy_data.dart
```

### 7.3 Dependencies
```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.0          # State management
  google_fonts: ^6.1.0       # Sora + DM Sans fonts
  flutter_svg: ^2.0.0        # SVG icon support (if needed)
  intl: ^0.19.0              # Date/time formatting
```

---

## 8. Screen-by-Screen Feature Breakdown

### Screen 1: Welcome
- App logo (teal rounded square with car icon)
- "Go Along" title + "Your daily commute, shared." subtitle
- 3 social sign-in buttons (Google, Email, Apple)
- Terms & Privacy links at bottom
- White background (exception to default grey)

### Screen 2: Role Select
- Back button → Welcome
- "How do you want to start?" heading
- Two role cards side-by-side (Driver/Passenger)
- Selected card: teal border + teal bg + teal icon
- "Continue as [Role]" primary button (dynamic text)
- Note: "You can switch roles anytime from your profile"

### Screen 3: Onboarding — Personal Details
- Back button, step indicator "Step 1 of N"
- Progress bar (33%)
- Form fields: Full Name, Age, Contact, Profession, City
- "Next: Verify Phone" button

### Screen 4: OTP Verification
- Step 2 of N, progress bar (66% or 100%)
- Phone number display
- 4 OTP boxes (filled state: teal)
- Resend timer countdown
- Verify button

### Screen 5: Driver Documents (Driver only)
- Step 3 of 3, progress bar (100%)
- Upload: Driving License, Govt ID (Aadhaar/PAN)
- Car Number input (uppercase)
- Car Type pills: Sedan / SUV / Hatchback
- Car Model input
- Car Condition pills: Excellent / Good / Fair
- "Start Driving" button

### Screen 6: Home — Driver
- Greeting header + wallet icon (with ₹ badge)
- Route search card: from/to inputs, date/time/seats row, "Post This Ride" button
- This Month stats: Saved (teal), Rides done, Rating
- Ride Requests section: 2 new badge, request cards with Accept/Decline
- Posted Rides section: active ride card with chat count

### Screen 7: Home — Passenger
- Greeting: "Where to, [Name]?"
- Route search card: from/to, date/time/seats, "Search Rides"
- Recent Searches: history items with route + date
- Recommended: ride card with driver info, route, meta

### Screen 8: Available Rides (Trip List)
- Header: "Available Rides" + route subtitle
- Filter chips: Earliest (active), Verified, FCFS Only, 2+ seats
- Ride cards: driver avatar + name/rating, FCFS/Request badge, route, time/seats/distance, Book button

### Screen 9: Ride Booked
- Check icon in teal box, "Booked" pill, "Seat Confirmed!"
- Driver Info card: avatar, name, rating, verified badge
- Masked phone with in-app call button
- Car Details: Model, Number Plate, Colour, Type
- Share Live Location toggle
- Trip Details: Route, Departure, Pickup Point
- "Open Group Chat" button + "Cancel Booking" link

### Screen 10: Trip Status
- Pulse icon, "Request Sent" pending pill
- "Awaiting Driver" heading
- Trip Details card
- "Simulate: Driver Accepts" button (for demo)
- "Cancel Request" button

### Screen 11: Feed / Discover
- "Discover" heading + search icon
- Filter chips: All Rides, FCFS Only, Near Me, Verified, Morning
- "Live Rides Near You · N available" label
- Full feed cards: driver info, route visual bar, 3-col stats, car info, pickup point, Book Now/Request button
- Popular Pickup Points tags section
- Role-aware bottom nav

### Screen 12: Post a Ride
- Step dots (4 steps visual)
- "Set Your Route" heading
- Route inputs: from (with Detect button) / to
- Toll auto-detected notice (teal bg): "Toll auto-detected: ₹65"
- Pickup/Drop time inputs
- Available Seats: 1-4 pills
- Booking Mode: FCFS / Request Based (2-col grid with descriptions)
- Payment Accepted: Wallet / UPI-Card / Cash (radio selection)
- "Post Ride" button

### Screen 13: Map View
- Gradient header overlay on map
- Stylized map: grid pattern, roads (h/v), teal route line
- Location labels (Andheri, BKC)
- Bottom sheet: route name + via, distance + duration, progress bar, Confirm Route

### Screen 14: My Rides — Driver
- "My Posted Rides" + "+ Post New" button
- Active ride card: route, status, time, passengers count, toll, FCFS badge
- Passengers list (nested card): avatar + name + status pill
- Start Ride / Stop Ride toggle buttons + Chat button
- Completed ride card: earnings highlighted in green

### Screen 15: My Rides — Passenger
- "My Rides" heading
- Confirmed ride: route, status, driver info, FCFS badge
- "Driver has not started yet" warning notice
- Share Ride / Chat / Cancel buttons
- Pending ride: "Awaiting driver approval" notice, Cancel Request

### Screen 16: Ride Analytics
- Teal hero: month label, total earned (large), "Total earned" label
- Stat grid: Total Rides, Current Ride, Avg Rating, Avg Booking Time, Accept Rate
- Payment Breakdown card: Wallet/UPI vs Cash with progress bars + percentages
- Top Routes card: route + ride count + earnings list

### Screen 17: Wallet
- Teal hero card: Total Balance (large), Received / Withdrawn split
- Withdraw button
- Transactions list: credit (green down arrow) / debit (red up arrow)
- Transaction types: Ride earnings, Withdrawal to bank, Toll credits

### Screen 18: Group Chat
- Header: "Group Chat" + route + member count + "Anonymous"
- Safety notice: "Anonymous chat — no personal info shared"
- Chat bubbles: sent (teal, right) / received (white, left)
- Timestamps between messages
- Input bar: text field + send button (teal circle)

### Screen 19: Share Ride
- Header: "Share Ride"
- Teal route header: route, time, pickup, status pill
- Driver Live Location card: location icon, status, OFFLINE/LIVE badge
- Map area with blur overlay ("Location unavailable — Visible once driver starts ride")
- Demo button: "Simulate driver started ride"
- Driver Contact card: avatar, name, rating, masked phone, Call button
- Car Details: 2x2 grid (Model, Number, Colour, Type)
- "Open Group Chat" button

### Screen 20: Profile — Driver
- Avatar (72px) with teal border, name, profession, city
- Tags: Driver, rating, Verified
- Active Role card: "Driver · Currently active" + Switch Role button
- Menu items: Analytics, Edit Profile, Payment Methods, Car Details, Govt ID Status (Verified), Settings, Sign Out (red)

### Screen 21: Profile — Passenger
- Avatar (72px), name, profession, city
- Tags: Passenger, rating
- Active Role card: "Passenger · Currently active" + Switch Role button (teal styled)
- Menu items: Edit Profile, Payment Methods, Govt ID Status (Not verified), Settings, Sign Out (red)

---

## 9. Interaction Patterns

### 9.1 Role Switching
- Center FAB in nav bar triggers role switch
- If passenger tries driver-only action → bottom sheet modal asking to switch
- Direct switch available from Profile → "Switch Role" button

### 9.2 Ride Booking Flow
```
Feed/Home → Trips List → [Book] → Ride Booked (FCFS) OR Trip Status (Request)
                                    ↓
                              Group Chat ← → Share Ride
```

### 9.3 Ride Posting Flow (Driver)
```
Home → Post Ride → [Set route, time, seats, mode, payment] → Post → Home (updated)
```

### 9.4 Start/Stop Ride (Driver)
- My Rides → Active ride → Start Ride button → button changes to Stop Ride (red outline)
- Status pill updates from "Active" to "In Progress" to "Completed"

### 9.5 Edit Profile
- Profile → Edit Profile → reuses Onboarding Personal Details screen
- Back button returns to Profile (not to Welcome)

---

## 10. Dummy Data Strategy

All screens will use hardcoded dummy data to simulate a production app:
- **User:** ABHINAVKUMAR, Software Engineer, Mumbai, 4.9 rating
- **Routes:** Andheri→BKC, Andheri→Powai, Bandra→Worli
- **Drivers:** Rahul K. (Honda City), Sneha M. (Swift Dzire), Amit P. (Innova)
- **Wallet:** ₹1,240 balance, ₹3,860 received, ₹1,000 withdrawn
- **Stats:** ₹4,280 saved, 18 rides, 4.9 rating
