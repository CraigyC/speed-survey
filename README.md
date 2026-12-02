# Speed Survey (iOS)

A simple iPhone/iPad app for manual vehicle speed surveys. You time each vehicle
between two fixed points on the road with one big button, and the app works out
the speeds.

## How to use

1. **Set up.** Enter the distance between the two road markers (metres or feet)
   and choose whether to report speeds in mph, km/h or m/s. Tap **Start Survey**.
2. **Time vehicles.** Tap the big green **POINT 1** button when a vehicle crosses
   the first marker. It turns orange (**POINT 2**) and shows a running timer. Tap it
   again when the vehicle crosses the second marker. That records one vehicle.
   - The button registers on touch-down, not release, so the timing is as
     accurate as possible.
   - The screen stays awake while a session is running.
3. **Fix mistakes.** **Delete Last Record** removes the last vehicle you recorded.
   If you're partway through timing a vehicle, the button becomes
   **Cancel Current Vehicle** instead.
4. **End the session.** Tap **End Session**, then **End & Show Results**.
5. **Results.** You get the speed for each vehicle, plus the average,
   15th percentile, 85th percentile, minimum and maximum.
   - Edit the **Title** at the top.
   - **Save** keeps the survey in the app (Home → Saved Surveys).
   - **Send** opens the iOS share sheet (Mail, Messages, AirDrop, Save to Files…)
     with a text summary and a CSV file named after the title. In Mail, the
     title is used as the subject.

Speed = distance ÷ time between the two taps. Percentiles use linear
interpolation, the same method as Excel's `PERCENTILE` / `PERCENTILE.INC`.

## Building and installing

You need a Mac with Xcode 15 or later. The app targets iOS 16+.

1. Open `SpeedSurvey.xcodeproj` in Xcode.
2. Select the **SpeedSurvey** target → **Signing & Capabilities**. Choose your
   Team (a free Apple ID works), and change the Bundle Identifier to something
   unique, e.g. `com.yourname.speedsurvey`.
3. Plug in your iPhone, select it as the run destination, and press **Run** (⌘R).
   On the phone, the first time, you may need to trust the developer under
   Settings → General → VPN & Device Management.

With a free Apple ID, apps installed this way expire after 7 days and need
re-running from Xcode. A paid Apple Developer account lets you use TestFlight or
the App Store.

## Project layout

| File | Purpose |
| --- | --- |
| `SpeedSurveyApp.swift` | App entry point |
| `SetupView.swift` | Distance/unit setup, start button, link to saved surveys |
| `SessionView.swift` | Big timing button, delete-last, end session |
| `ResultsView.swift` | Per-vehicle speeds, statistics, title, save and send |
| `HistoryView.swift` | List of saved surveys |
| `Models.swift` | Data model, unit conversion, statistics |
| `SurveyStore.swift` | Saves surveys as JSON in the app's Documents folder |
| `Export.swift` | Text summary, CSV export, share sheet |

## No Mac? Use the web app

`docs/` holds the web version, which runs in Safari on any iPhone. You don't
need a Mac or an Apple developer account. It is organised into projects, like
the Saturation Occupancy app.

### How the web app works

1. **Create a project.** Enter a project name and tap **Create project**. Saved
   projects are listed on the home screen and can be reopened at any time.
2. **Pick the phase and lane** (phase A–Z, lane 1–12) and set the **distance**
   between the two points for that lane, in metres or feet. Each phase and lane
   keeps its own distance; a new lane starts with the last distance used.
3. **Start timing.** Tap the big button when a vehicle crosses the first point and
   again at the second. Every vehicle is saved into the project straight away.
   **Delete last record** removes the last vehicle (or cancels the one being
   timed). Tap **Done** to go back to the project.
4. **Review and edit.** For the selected phase and lane you see the average,
   15th and 85th percentile, minimum and maximum, a chart of every vehicle, and
   the vehicle list. You can:
   - delete any vehicle,
   - change the lane's distance, which recalculates its speeds after you confirm,
   - rename the project,
   - add more vehicles later with **Start timing**.
   The **All phases and lanes** table summarises the project; tap a row to open it.
5. **Units.** Show speeds in mph, km/h or m/s.
6. **Export.** **Send** opens the share sheet with a text summary and a CSV of the
   whole project, named after the project. **Download CSV** and **Copy results**
   are also there.

Percentiles use linear interpolation, the same method as Excel's
`PERCENTILE` / `PERCENTILE.INC`. Surveys saved by the earlier, single-survey
version are imported automatically as projects (phase A, lane 1).

### Installing on an iPhone

1. Host the `docs/` folder on any HTTPS static host, for example GitHub Pages
   (Settings → Pages → deploy from a branch, folder `/docs`) or Netlify Drop
   (drag the `docs` folder onto app.netlify.com/drop).
2. On the iPhone, open the address in **Safari**, tap **Share → Add to Home Screen**.
3. It now opens full-screen from its own icon, works without signal, and keeps
   projects on the phone. Projects live in Safari's storage for that site, so
   send anything important rather than relying on the phone alone.

The native iOS app in `SpeedSurvey/` has not been updated to the project layout.
