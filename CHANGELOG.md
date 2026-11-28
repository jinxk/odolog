# Changelog

## 1.5.4 - 2026-11-28

- Quote marks in names, notes and other text fields are kept as typed, and an import with them is no longer refused.
- The message for a line break in a text field, on save or import, no longer mentions quote marks.
- Dependency updates.

## 1.5.3 - 2026-11-14

- Settings can download a template that already lists your vehicles, for adding new items and importing them back. Its example rows are for the newest vehicle and start after its newest odometer reading.
- The import summary counts odometer readings too.
- Importing a backup whose ids are already on this phone shows the "already on this phone" message even when another error came first.
- Picking a file that cannot be read as text, in Settings or on the welcome screen, shows the import failure message and gives the controls back.
- A spinner shows on the import controls while an import runs.
- After a save, the Home figures count up from their old value instead of dropping first, and History and Stats stay on screen while they reload.
- Large amounts in the History, Service and Expenses rows are no longer cut off. The service cost stays on one line.
- The history date no longer overflows at large text sizes.
- Rows in Settings, Service and Expenses show the ripple when tapped.
- Filled buttons use the Inter font like the rest of the app.
- Dependency updates.

## 1.5.2 - 2026-10-21

- Importing a backup whose fills or odometer readings are already on this phone now shows the "already on this phone" message instead of an odometer error.
- More backups of histories the app saved now import, including two vehicles that need a different import order and a reading saved at the same moment as a fill.
- Importing a large backup no longer freezes the screen.

## 1.5.1 - 2026-10-18

- Backups with an odometer rollover and a backdated fill entered with the override now import.
- Backups where a fill entered with the override is dated before a later odometer reading now import.
- Money amounts show thousands separators everywhere, the same way distances do.
- Motorcycles and scooters show a two-wheeler icon in the vehicle switcher and the vehicle list.
- When the mileage change rounds to 0.0, the screen reader no longer reads a zero trend.

## 1.5.0 - 2026-10-14

- Backups that hold an odometer rollover now import.
- Latest fill, last price and lifetime distance follow an odometer rollover, and the fuel of the span a rollover skips is left out of mileage.
- Importing a file whose ids are already on the phone shows a plain message instead of a database error.
- The Service and Expenses lists build rows as you scroll, so long lists open faster.
- Predictive back on Android.
- The Inter font licence is on the licence page, and the privacy page names the developer and a contact.
- The Play Store version and the APK from GitHub releases are signed with different keys, so one cannot update the other. To switch, export a backup and uninstall first.

## 1.4.0 - 2026-09-04

- Release builds are minified and have unused code and resources stripped.
- A privacy page, a public roadmap, this changelog, issue and pull request templates, a security policy, and a code of conduct.
- Dependency updates.
- The mileage card no longer overflows on a 360 dp wide screen.

## 1.3.0 - 2026-08-29

- Update the odometer without logging a refuel, from Home or from the history list, so the service countdown and cost per km stay current between fills.
- Undo on a snack bar after deleting a refuel, a service entry, an expense, or an odometer reading.
- Delete all data from Settings, Data, behind a typed confirmation.
- A warning on the refuel form when the quantity goes past the tank capacity, with an estimated top-up.
- A reminders section in Settings: what is scheduled and when, a switch per category, and a test notification.
- The notification permission is asked for when the first expiry date or the first service is saved, not at first launch.

## 1.2.0 - 2026-08-09

- Restoring a backup runs as one transaction and rolls back whole if any row fails.
- A backup row naming a vehicle that is neither in the file nor on the device is refused instead of being attached to the wrong vehicle.
- Error states with a retry in place of a raw error string, and a real empty state on Stats.
- The vehicle name and the switcher on History, Stats, Service and Expenses.
- Save shows progress, and a save that fails is reported on the form instead of doing nothing.
- The start-up sweep is shorter and can be tapped away.

## 1.1.0 - 2026-07-18

- The history tab folds the service log and the expenses into one place.
- JSON backup format. CSV backups from 1.0 still restore.
- Automatic daily backup to Downloads/OdoLog, kept to the last seven days, and restore from the welcome screen.
- Rupee first refuel entry: amount chips and litres derived from your last price.
- Screen reader labels throughout.
- The odometer check now reads the fills either side of the date, not just the last one.

## 1.0.0 - 2026-05-24

- Visual overhaul: Material 3, the Inter type scale, and a hero first dashboard.
- Mileage trend chart, one point per full tank window.
- CSV export and import, a blank template to fill in, and a currency picker.
- Company claimed mileage shown next to the real figure.
- Document expiry reminders for insurance, PUC, RC and fitness, as local notifications.
- Service log with due reminders, and non-fuel expenses folded into a total cost of ownership figure.

## 0.1.0 - 2026-04-11

- Vehicles, the refuel log, and the core stats: mileage between full tanks, cost per km, range per tank, and monthly spend.
- India first fuel catalog: IOCL, BPCL, HPCL, Shell, Nayara, Jio-bp, CNG and Auto LPG.
- SQLite storage, offline only.
