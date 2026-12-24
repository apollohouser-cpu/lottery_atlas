# Lottery Atlas mobile beta tester guide — draft

Updated December 23, 2026. This is a planning draft. Distribution remains
closed. The owner’s private iPhone build is for development testing only.

## What to test

Lottery Atlas helps explore available lottery reports, catalogs and retailer
information with source dates and coverage limits. As of December 23, the
following 23 states have accepted coverage within their documented limits.

Arizona, Colorado, Delaware, Idaho, Iowa, Kansas, Kentucky, Louisiana,
Missouri, Montana, Nebraska, New Mexico, New York, North Carolina, North
Dakota, Ohio, Oklahoma, Oregon, South Carolina, South Dakota, Texas,
Virginia, and Wyoming.

Connecticut is awaiting physical verification. Keep its owner checks separate
from the future beta sessions below. Map visibility alone does not establish
coverage. Ten-year history is outside this beta scope.

Read the source and scope notes for each screen. An empty result describes the
selected data and filters; it does not prove that there were no statewide wins.
Report prize counts are not necessarily distinct tickets or people. Scratch
unclaimed-prize estimates are not store inventory. The ticket checker compares
numbers with the latest completed national draw; it does not validate a ticket
or establish a prize entitlement.

Missouri's directory contains dated entries for Jefferson City and Columbia
only. Use its official search link for other locations. There are no Missouri
map coordinates or statewide directory count in that bundle.

## Before a session

Record the installed version/build, device model, OS version and orientation.
Use synthetic ticket numbers and labels when testing saved entries. Keep real
tickets, account details and private correspondence out of screenshots and
feedback. Use the designated beta installation route once supplied; the earlier
unsigned iOS build and debug-signed Android release archive are not beta releases.

## Cross-state phone session

Use the same build throughout this route. Record a pass, failure or untested
result for each transition. If a source is unavailable, record the displayed
date and fallback separately from whether the navigation worked.

| Transition | What to check |
| --- | --- |
| Texas to South Carolina | Choose a Texas county and a month. Switch states and inspect the timeline and Top Five. Check that no Texas county or entries carry over. Sparse South Carolina activity does not establish zero wins. |
| South Carolina to Kansas | Open Pick 3, switch between Midday and Evening, and return from the official source. Check the state, session and date together. |
| Kansas to Iowa | Switch from a drawing to Scratch, then inspect InstaPlay and PullTab. Check the product label and source date on each detail screen, including after rotation. |
| Iowa to Missouri | Leave the inventory and open the directory. Check the two-city coverage note and return from the wider search. No Iowa filter should restrict the directory. |
| Missouri back to Texas | Reopen the original month and county. Compare the labels and dates with the first observation. Note any refresh before comparing counts. |

Use a synthetic saved entry for the restart and deletion checks below. Switch
states before reopening it and confirm its game identity. Delete only the test
entry, restart again and confirm that other saved entries are still present.
Keep a separate record for each device and build. These checks cover shared
phone behavior and do not change state acceptance decisions.

## First-session checklist

| Step | Action | Expected observation |
| --- | --- | --- |
| Launch | Open from a cold start; inspect portrait and landscape | Navigation, map legend and timeline controls fit and remain usable; record any clipping or crash |
| Select a state | Tap the state name or Lottery Atlas in the compact header, search for an accepted state with the keyboard open, then dismiss it | Search and selection work without controls hiding behind keyboard or safe areas |
| Home setup | With no saved home state, tap Home, cancel, then reopen and choose a test state; navigate elsewhere and tap Home again | First tap opens setup, cancel saves nothing, saved Home returns to the chosen state; Settings can change it |
| Timeline modes | Tap the collapsed date/period bar, select Day, Week, Month and Year where available, then close and reopen in portrait and landscape | Choices remain aligned and selected mode persists; date-only sources retain their documented mode limits |
| Map menu | Open the header menu, then Drawings, Scratch games, Filters and Sources and coverage | Each action opens its controls on demand; dismissing returns to the map; selecting a state is required for state-specific catalogs and sources |
| State camera | Select an accepted state, rotate both directions, and return Home | Selected state remains visible between controls; the separate U.S. action returns to the contiguous national view; record clipped bounds or covered controls |
| Read a report | Change game, date and session where supported; scroll through tiers and footer | Selected identity, source date, retrieval date, units and limits remain legible |
| Follow a source | Open the official source, then return to the app | The source matches the selected report; record whether selection and scroll position persist |
| Browse Scratch | Search, apply ticket-price filters, select a game, clear filters | Results and empty states match filters; advertised prizes and unknown dates remain explicit |
| Browse a directory | Search within stated coverage, inspect available address/product fields, clear filters | No invented positions, stock or retailer-win implication; official wider-search route remains available |
| Favorites | Save a test game/place, close and reopen, then remove it | Entry persists, then stays removed after another restart |
| Saved numbers | Save synthetic numbers and a label, reopen, rename, then delete | Saved values are preserved correctly and deleted entry does not return; record any error |
| Readability | Enlarge system text and repeat core navigation | Controls and source limitations remain reachable; report clipping rather than assuming accessibility certification |
| Connection recovery | After loading a report, interrupt connectivity, reopen it, then reconnect | Record the actual error/fallback and displayed retrieval date; retained data must not acquire a fabricated new date |

Map tiles may require connectivity. Retained reports do not imply an offline
map. Only report newer-data adoption when the displayed source/retrieval evidence
actually changes to a newer validated snapshot. A successful reconnect alone is
not proof of a refresh.

## Historical local Android review — October 15

The prepared API 36 emulator now runs ordinary debug build 2c4b6ed. This local
review is separate from a signed beta invitation. The app version remains 1.0.0
(build 1), so include the source revision when reporting this particular build.
No installation link or store availability is implied.

From a report, use Close reports to return to Sources and coverage, then Android
Back to return to the map. Open the map header menu for Scratch games or Sources
and coverage. Source links open the configured external browser; on this emulator
that is WebView Browser Tester. Use Android Back to return and check whether the
selected game and scroll position remain unchanged.

Kansas was undergoing acceptance at this checkpoint; it was accepted October 16.
The following describes the October 15 Android handoff, not current state status.
For its reports, compare local draw date
with the separately labeled UTC timestamp; select both available dates and check
that scroll returns to the top. Powerball Base/Double Play and Pick 3 Midday/
Evening must stay distinct. Keno/Racetrax are retained snapshots, not live results.
Advertised cash/annuity amounts belong to their separately labeled drawing;
schedules are not actual winner counts. For Scratch, try an absent name, reset,
then a ticket-price filter and reset again. FREE TICKET must remain categorical,
and conflicting launch dates must remain disclosed.

Native checks recorded so far cover Kansas Scratch filtering/detail return and
2by2/Lotto America dates, schedules and source returns. Other Kansas groups,
landscape, persistence, enlarged text and network recovery still need evidence;
this list is a test handoff, not a claim they passed. Use the first-session
checklist above for accepted-state mobile testing as well.

## Historical Iowa reading path — October 22

Iowa is accepted for bounded draws and separate Scratch, InstaPlay and PullTab
inventories. Use the fixed Previous page and Next page buttons to read long
reports and inventory details, and Close to return. Button navigation is verified;
native swipe automation is not claimed recovered. Read each product's source
date and cumulative $50-plus subset limitation; these are not store stock or
individual claim records. Missing exact-date reports remain unavailable.

The ordinary iOS simulator build contains production revision 9ff894e. Latest
Android launch evidence remains aabff9f; do not assume it contains Iowa or that
broader Android visual testing passed. No signed installation route is available
in this guide. Retain the per-build revision in feedback because version 1.0.0
(build 1) alone does not distinguish these local builds.

## Feedback template

Copy this template into the verified feedback route once it is supplied:

- App version/build:
- Device and OS:
- State, screen, game/date/session and filters:
- Network condition and displayed retrieval date:
- Steps to reproduce:
- Expected result:
- Actual result:
- Frequency (once / sometimes / every attempt):
- Screenshot or short recording with personal information removed:

Report launch crashes, lost saved entries, incorrect state/game/session labels,
misleading coverage or freshness claims, and controls that cannot be reached
before cosmetic issues. Do not send passwords, signing keys, private agency
attachments or actual ticket barcodes. No automatic crash-upload service is
promised by this guide.

## Release-owner handoff — required before sending

- Fill in verified iOS/Android installation links, build numbers and a working
  feedback/support destination; use already supplied contact details where
  applicable, without publishing private contact data by default.
- Confirm signed installation and update, final phone layout, supported-state
  scope, network recovery, privacy/support publication and icon/launch appearance.
- Provide known mobile defects for that exact build and the current supported
  state list. Do not present desktop acceptance as completed mobile acceptance.
- Test the feedback route and assign triage ownership. Do not send invitations,
  purchase enrollment or make human account attestations as part of this draft.
