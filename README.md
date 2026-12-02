# Speed Survey

A phone web app for manual vehicle speed surveys. You time each vehicle between
two fixed points on the road with one big button, and the app works out the
speeds. It runs in Safari on any iPhone, so you don't need a Mac or an Apple
developer account. Like the Saturation Occupancy app, surveys are organised into
projects by phase and lane.

Live at https://craigyc.github.io/speed-survey/ (GitHub Pages, from `docs/`).

## How to use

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

## Installing on an iPhone

1. Host the `docs/` folder on any HTTPS static host, for example GitHub Pages
   (Settings → Pages → deploy from a branch, folder `/docs`) or Netlify Drop
   (drag the `docs` folder onto app.netlify.com/drop).
2. On the iPhone, open the address in **Safari**, tap **Share → Add to Home Screen**.
3. It now opens full-screen from its own icon, works without signal, and keeps
   projects on the phone. Projects live in Safari's storage for that site, so
   send anything important rather than relying on the phone alone.
