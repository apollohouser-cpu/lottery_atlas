# Texas source screen — September 15, 2026

Texas has a strong verified partial implementation. The six-hour workflow
imports the complete current [Scratch ticket list](https://www.texaslottery.com/export/sites/lottery/Games/Scratch_Offs/all.html),
including price, top prize and remaining top-prize count. The September 15
run contained 79 current games. Remaining prizes describe inventory, not the
number of winning tickets sold or claimed.

The app also imports the official [Texas Lottery sales-by-retailer open dataset](https://data.texas.gov/See-Category-Tile/Texas-Lottery-Sales-by-Fiscal-Month-Year-Game-and-/beka-uwfq).
The September 15 run found 20,033 current retailer licenses; 19,612 had exact
verified coordinates and 421 unresolved addresses were excluded from the map.
The source supports the retailer directory but does not itself identify every
winning ticket.

For winner activity, Lottery Atlas imports the Lottery's game-specific Scratch
top-prize selling-retailer reports. The current feed contains 5,889 exact 2026
records across 218 counties and 4,500 retailers, through September 13. Each map
record has a claim date, game, top-prize amount and exact retailer joined to the
official directory. Unmatched or ambiguous addresses are excluded. This is a
large, current, verified heat-map dataset, but its scope is Scratch top-prize
claims rather than all prize tiers or draw-game winning tickets.

An August 1–31, 2026 request was emailed September 15 to the official Public
Information Office address published in the [Texas request portal](https://texaslottery.govqa.us/WEBAPP/_rs/supporthome.aspx).
It seeks existing all-tier draw and Scratch counts, complete retailer joins,
definitions, cadence and corrections. Gmail confirmed “Message sent.” The
requester contact information was supplied directly and is not stored here.

Texas is ready for partial-coverage testing now. Testers should see the current
Scratch catalog, verified retailer heat points, filters and timeline, together
with the in-app warning that published records do not establish complete
statewide winning-ticket coverage. Texas must not appear in a complete all-tier
state ranking until responsive records establish that broader scope.

## September 24 processing and date limitation

The game 2678 [official top-prize selling-retailer report](https://www.texaslottery.com/export/sites/lottery/Games/Scratch_Offs/retailerswhosoldtopprizes.html_252699512.html),
opened from the app during native acceptance, states that its rows cover fully
processed Claim Center claims. Filed claims can enter game-page counts before
appearing in the retailer report. Its page-level as-of date was September 23.
The in-app Texas limitation notice now explains this processing delay.

The importer currently sets sourceLastUpdated to the latest included claim
date, not the report footer's as-of date. These dates must not be treated as
equivalent. No date was changed or inferred in this pass. The shared report
as-of metadata path remains a follow-up; the linked official page exposes the
report date. The historical September 15 counts above are snapshots, not current
counts. Final available-coverage acceptance is governed by STATE_COMPLETION_PLAN.

## September 25 UTC acceptance

Texas is ready for testing of its explicitly limited available-data experience.
See STATE_COMPLETION_PLAN.md for native filter, source, layout and offline
evidence and the final automated checks. This supersedes the earlier provisional
readiness statement; it does not establish complete statewide claims coverage.

## September 25 correction: national draw activity

The user rejected Scratch-only sign-off. Texas is active; Kentucky and Virginia
remain on hold. The earlier readiness statement is superseded for full-state
acceptance.

The official Powerball and Mega Millions annual archives link per-draw **Where
Sold** tables. The new importer inspected 114 Powerball and 76 Mega Millions
2026 draw pages, through September 23 and September 22 respectively. It mapped
nine Powerball and one Mega Millions second-tier records using a unique exact
address/city/ZIP join to verified directory coordinates. Source retailer names
are retained, even when the current directory name differs. This verifies the
address, not historical retailer/license identity. Three unmatched addresses
remain excluded; the May 2 Powerball jackpot is excluded because the advertised
jackpot is not evidence of the individual ticket's share.

Each included row has game, prize tier, draw date, source-listed prize amount and
its official report link. Dates are draw dates, not claim or purchase dates.
No validation time, claim time, cash payout or complete all-tier retailer counts
are inferred. The latest inspected draw date is sourceLastUpdated; it is not a
page publication timestamp. The six-hour refresh checks all inspected draw pages
and Texas rollback preserves the prior validated files if any importer fails.

Native acceptance verified both game shortcuts, automatic latest mapped date,
Dallas Powerball August 8 ($2 million), Wichita Falls Mega Millions January 16
($2 million), county summaries, individual records and visible source/date
limitations. A discovered camera issue after county inspection was fixed: game
selection now returns to Texas bounds. All 75 Flutter tests, six new importer
checks and a macOS debug build passed; analysis retains 12 pre-existing infos.

Remaining acceptance work includes the other Texas draw games, full-game filter
and reset checks, and independent live verification of this addition. Official
Lotto Texas pages also expose draw results and tier totals; retailer-level
coverage must be inspected before declaring those games unavailable. The
September 15 August records request remains unanswered in the checked mailbox.

### Additional state draw reports, September 25

Expanded the same 2026 audit to Lotto Texas (114 draw pages), Texas Two Step
(77), Cash Five (229) and All or Nothing (916 individual drawing pages). The
feed now has 144 matched selling-location rows: Powerball 9, Mega Millions 1,
Lotto Texas 3, Texas Two Step 19, Cash Five 106 and All or Nothing 6. Thirteen
rows are excluded: eight unmatched addresses, two ambiguous address joins and
three advertised/shared jackpot amounts. Each state report's top-tier winner
count must match its selling-row count before import. Repeated Cash Five rows
are retained because the official winner count reconciles with the row count.
All or Nothing's named drawing session is preserved in the source label without
inventing an exact event time. Lotto Texas amounts are source-listed nominal
jackpots; cash-value election does not make that nominal amount a cash payout.

September 24 Pick 3 and Daily 4 detail pages were inspected. They provide results
and prize information but no Where Sold retailer table. They remain unsupported
for retailer heat points; this is not evidence of zero wins. Existing official
records correspondence seeks the missing retailer/count evidence. Complete
statewide data remains a separate outcome from acceptance of available features.


Publisher 36099818061 successfully deployed the expanded feed September 25.
Independent live download matched the locally validated activity file exactly,
including all 144 draw records. This addition is ready for testing; final Texas
acceptance remains active in STATE_COMPLETION_PLAN.md. A no-fee follow-up in the
existing August request thread (message 1a0d714b2dc394b0) asks for receipt/status,
existing definitions and missing retailer reports without withdrawing the request.

### Scratch provenance and identifier correction

The current 6,473 mapped Scratch rows now carry the report footer's actual as-of
date in each source label (September 23 in this import), separately from their
individual claim dates. The feed retains latestClaimDate separately and uses
report dates for sourceLastUpdated. Missing report dates are explicitly labeled.
Public IDs are now SHA-256 hashes of the former internal composite identifiers;
pack/ticket components are no longer printed in the current public feed. Legacy
bundled/cached IDs and saved map favorites normalize to the same hash to avoid
double-counting and preserve saved selections in the updated app. Historical
repository versions are not rewritten by this change.

### September 25 statewide prize-table implementation

Added a separate Drawings in Texas → Statewide prize tables view with nine
latest-draw reports across Powerball, Mega Millions, Lotto Texas, Texas Two Step,
Cash Five and the four All or Nothing sessions. Each table retains official tier,
prize and winner columns independently; no rows become retailer map activity.
Mega Millions multiplier partitions are validated against each tier total.
Source publication dates remain explicitly unavailable; draw dates are shown.
Pick 3/Daily 4 are explicitly excluded from this view pending source review.

The importer participates in Texas transactional refresh/rollback and six-hour
publication, with bundled/cache fallback. At 800×632, native acceptance verified
readable wrapped headers, game switching, horizontal scrollbar access to 10X
columns, and vertical access to the final total row. 77 Flutter tests passed
before the scrollbar refinement; the targeted widget test and macOS debug build
passed again afterward. All 66 Node checks pass. Analysis retains 12 prior infos.
Texas remains active; next gap is Pick 3/Daily 4 statewide source review and final
acceptance reconciliation. Complete statewide retailer claims are not asserted.

### September 25 Pick 3 / Daily 4 source review and coverage flow

Inspected both September 24 official detail pages, reached through their current
Winning Numbers indexes. The main content contains drawn digits and FIREBALL
combinations, no HTML prize-count table and no Where Sold section. This is a
concrete limitation of these reviewed reports, not a claim that no such records
exist elsewhere or that there were zero winners. Detail URLs:

- https://www.texaslottery.com/export/sites/lottery/Games/Pick_3/Winning_Numbers/details.html_1158379760.html
- https://www.texaslottery.com/export/sites/lottery/Games/Daily_4/Winning_Numbers/details.html_1158379760.html

Added an accessible “Missing games?” explanation beside the statewide table's
source button, with direct official results links for both games. Native 800×632
inspection confirmed readable explanation and both links without overflow;
widget interaction test and macOS build pass. The original no-fee request remains
pending; no new request or fabricated count was created. Startup mail check had
no new agency messages. Publisher 36105817217 succeeded and the live nine-table
feed still exactly matches the validated local copy.

The eight-game source inventory is now reviewed. Texas stays active. Remaining
acceptance work: explicitly exercise the newly added table view's bundled/cache
fallback and reconnection, then reconcile the revised full Texas checklist.

### September 25 publication acceptance follow-up

Closed a publication gap in the new statewide tables: pushes skip source refresh,
so the prior plain file copy could publish an edited JSON file without validating
its report structure. The publisher now checks the nine unique game/session
reports, official game-specific URLs, real calendar dates, provenance, row shape,
winner-column totals and Mega Millions multiplier partitions before writing.
It preserves the exact validated bytes and source dates. Two regression checks
cover current data and malformed/missing/duplicate reports; all 68 Node checks
pass. No source data or app UI changed. Existing live tables matched at startup;
no new agency replies. Texas remains active and its supported acceptance remains
as documented above. This strengthens publication acceptance without claiming
additional statewide coverage.

### September 25, 06:58 AM ET — Texas release decision: accepted and closed

Decision: the full supported Texas experience is complete for the verified
available coverage. This includes Scratch, verified Powerball/Mega Millions
retailer activity, four other draw-game activity layers, nine statewide prize
tables, and evidence-based Pick 3/Daily 4 unavailable-data explanations with
results links. It is not a declaration of complete statewide claim coverage.
No release-blocking defect remains in the recorded acceptance evidence. No
extension was used. Kentucky becomes active under the approved deadline rules.

Acceptance evidence reviewed, without inventing additional prerequisites:

- Native compact/larger layout, game selection, date/focus/reset, source details,
  favorite add/remove, source navigation and the table/coverage dialogs are
  documented in the September 25 acceptance entries above.
- 83 Flutter tests, including integrated offline tables and cache/reconnection
  validation, pass. macOS debug build passes; analysis has 12 existing infos.
- 68 Node checks pass, including publication validation and rejection tests.
- Publisher 36121391338 succeeded. Fresh independent downloads this session
  matched all five local public feeds byte-for-byte: activity, Texas tables,
  state catalogs, retailer directories and state totals.
- Repository was clean at review. No new matching agency email arrived.

Distribution distinction: public JSON feeds are live; the accepted app build is
local macOS debug. This decision does not assert an App Store/mobile release.

Texas backlog, outside completed supported scope: broader historical/all-tier
retailer coverage and Pick 3/Daily 4 count/location records, subject to official
responses and verified definitions. The existing no-fee request remains open.
Do not reopen for routine polishing or another unchanged verification pass;
reopen only for an actual defect or meaningful verified new data with a named,
bounded task. Preserve privacy, original dates, exclusions and partial-coverage
labels. Kentucky work must not wait for these agency-only data expansions.

### September 25 request acknowledgment (no new data)

TLC/TDLR entered the definitions and missing Pick 3/Daily 4/lower-tier retailer
report inquiry as R030290-092526 on September 25. Gmail message
1a0d8da9922f46af, received 13:56 UTC, confirms routing to the appropriate division.
It supplies no data, definitions, fee estimate or calendar completion date.
No fees authorized. This acknowledgment does not reopen the accepted Texas app
scope; monitor alongside the original request and preserve existing limitations.

### September 28 response to original request — retrieval pending

Message 1a0e847999d7d4da at 13:50 UTC responds to R030267-092126.
The agency says responsive item #3 retailer documents are available in My Request
Center and refers the remaining items to the Texas Open Data Portal dataset
`54pj-3dxy` (Winners List of Texas Lottery Prizes). This referral does not itself
verify all-tier scope, date semantics, historical joins or coverage completeness.
No portal document has been downloaded or audited in this session. The agency
reports 0.08 personnel hours for this request and FY2027; this is not a fee invoice.

Desktop/browser interaction is unavailable. Sent reply 1a0e84e9974fa0b4 requesting
an email copy of the existing item #3 documents, without new compilation, fees
or paid work. Bounded follow-up: inspect those documents when accessible, then
compare against existing directory evidence before proposing any data change.
Texas's accepted supported release stays closed. The separate September 25
definitions inquiry remains distinct; no new retailer points or claims published.

### September 30 clarification answered — definitions request

TLC message 1a0f2cb3e7577cfe, received 14:50 UTC, asks what
“publication/correction cadence” means in request R030290-092526. It supplies
no new data or fee estimate and says written clarification is required within
61 calendar days after its clarification request.

Reply 1a0f2d6a2e2602bb was sent in the same thread to texaslottery@govqa.us.
It narrows that phrase to existing schedules, procedures, dictionaries or notes
describing when draw-specific Where Sold tables are posted/refreshed and how
errors or omitted entries are corrected. It requests existing records only,
asks processing of the other portions to continue if no such documentation
exists, and explicitly prohibits fees or paid work. No user action is required
for this clarification. Monitor the response; Texas's accepted supported app
release remains closed and no additional claims or locations were published.

### September 30 afternoon importer failure — bounded follow-up

Publisher 36759391265 / commit 18b76e4 completed, but the Texas transaction
reported retained_after_failure. All five Texas generated files were compared
with pre-run b92b63b and remain byte-identical, including source dates.
This is a new failed refresh after the morning recovery, not reopening accepted
app development. Check the next scheduled transaction; if failure persists,
investigate its source/validation error by October 1, 2026 at 3:00 PM ET.
No weaker validation, replacement source dates or public-data loss is authorized.

## October 9 conditional response date

The agency says it needs additional time to locate responsive information for
the September 25 definitions and missing retailer-report inquiry. It promises
any responsive documents, if they exist, no later than October 16, 2026. No
documents, definitions, fee or new question accompanied this notice. Recorded
the conditional date; no redundant acknowledgment was sent. Existing source
limitations and accepted Texas coverage remain unchanged.

## October 12 response — public Pick 3/Daily 4 summary reports

The agency answered the September 25 definitions/missing-report inquiry ahead
of its conditional October 16 date and says its file review found no additional
responsive documents. The September 30 clarification was verified in Sent;
the new response contains no fee, question or attachment, so no reply was sent.
This closes the awaited response for this inquiry only, not the separate
September 28 request for an email copy of retailer documents.

The email refers to September 21 Pick 3 and Daily 4 reports. Joining the line
break in the Pick 3 reference retrieves a 15,905-byte winner-summary text file.
The literal Daily 4 URL returns 404; appending `.txt` retrieves a 26,721-byte
Daily 4 winner-summary file. That suffix correction is an independently tested
candidate, not the literal URL supplied in the email. Both files were captured
and hashed privately under `work/agency_email_checks/texas_20261012/`.

Initial text inspection finds four sessions per game, base and FIREBALL rows,
and literal WINNING TKTS, PAYOFF/UNIT, TOTAL LIABILITY and SALES LESS CANCELS
columns. No retailer/address fields were found. These are newly identified
statewide summary sources requiring a separate bounded parser/units audit;
they do not resolve Where Sold row semantics, shared jackpots, selling versus
validating locations, or correction cadence. No counts, joins or public feeds
were promoted. Texas acceptance remains closed and North Carolina remains the
sole active state. Preserve this source-review backlog without claiming that
Pick 3/Daily 4 summary reports are unavailable.

## November17 — closed-game claim retention defect

The cross-state history audit confirms a named importer defect: current-catalog
refreshes discarded previously verified Scratch claims when games left that
catalog. Eight archived selling-retailer reports remain publicly accessible.
Fresh private captures verify all154 affected records by original claim date,
exact selling address/city/ZIP and source-row multiplicity. The current catalog's
85 exact game links omit these eight reports. These are historical claims, not
current inventory or evidence that closed games are still on sale.

Restored154 claims (8,849 retained Scratch records overall) with original
coordinates, claim dates, prizes and report dates; appended an archived-report
source label. Legacy IDs use the existing SHA256 normalization, never public
pack/ticket identifiers. All prior public records remain byte-equivalent.
Two other removed records belonging to still-listed reports were not restored:
both match current exclusions for multiple exact retailer rows (ambiguous joins).
Current-report corrections and location exclusions remain authoritative.
Private source hashes, transitions and bounded audit are retained under
work/texas_history_audit_20261117; raw source identifiers stay private.

Importer now retains previously verified claims for reports absent from the
current catalog, replaces active-report records, and rejects incomplete catalogs
or malformed archives. Two focused tests and8,849-record idempotence checks pass;
public publisher validates36,128 records. No new phone install is necessary for
the remote-feed restoration; device receipt/visual verification is not inferred.
This fixes a named accepted-scope defect. Delaware remains sole active/unaccepted.

## January 1, 2027 — All or Nothing year boundary

Publication 003526ef retained all five Texas outputs. The new year index
had only two January 1 sessions and no complete day. The importer now
consults the same game's linked prior year archive when the first January
day is partial. The isolated retry validated nine statewide tables and
reproduced the published file byte for byte, including all four December 31
sessions. Scheduled recovery remains to be verified.

## January 2 UTC — scheduled recovery

Publication 3709bd3d refreshed Texas successfully. The hosted tier file
matched the publication byte for byte and included all four January 1
All or Nothing sessions. The separate winner activity file retained every
prior activity ID and added 102. Existing location exclusions still apply.
