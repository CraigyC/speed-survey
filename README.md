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

`docs/` holds the same app as a web app that runs in Safari on any iPhone. You
don't need a Mac or an Apple developer account.

1. Host the `docs/` folder on any HTTPS static host. For example:
   - **GitHub Pages** (Settings → Pages → deploy from branch, folder `/docs`).
     This needs a public repo or a paid GitHub plan.
   - **Netlify Drop** (app.netlify.com/drop): drag the `docs` folder onto the page.
2. On the iPhone, open the address in **Safari**, tap **Share → Add to Home Screen**.
3. It now opens full-screen from its own icon, keeps working without signal,
   and keeps saved surveys on the phone.

**Send** uses the iPhone share sheet (Mail, Messages, Save to Files) with a
summary and a CSV attachment. Saved surveys live in Safari's storage for that
site, so send anything important rather than relying on it alone.
