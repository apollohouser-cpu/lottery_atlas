# Connecticut source screen — September 17, 2026

Connecticut is not yet ready for complete winning-ticket totals or a
retailer heat map. The [official Scratch Games page](https://www.ctlottery.org/ScratchGames)
has game and remaining top-prize information. Its FAQ explains overall
odds using the number of winning tickets printed for a game; those lifetime
print-run odds do not establish actual winning tickets for a selected period.
The [Where to Play locator](https://www.ctlottery.org/WhereToPlay) supports
nearby retailer searches, but a complete active statewide export with
stable IDs and verified coordinates was not established in this screen.

The public results and winner notices do not establish all-tier ticket counts
with physical selling retailer links for every game. Count definitions and
source cadence must be verified before a total can drive rankings. The
[state's Lottery statute](https://www.cga.ct.gov/2026/sup/chap_229a.htm)
applies FOIA to the corporation's records with specified exceptions; the
request seeks aggregate counts, not personal information or unclaimed ticket
serial numbers.

On September 13, 2026, a FOIA request was sent to
`ctlottery@ctlottery.org`, the corporation email published in its
[privacy policy](https://www.ctlottery.com/fr/privacy-policy), with a request
to route it to the custodian. It requests existing draw and Scratch counts,
selling retailer links, an active directory, definitions and cadence. Gmail
confirmed “Message sent.” No records have been verified from the request yet.

On September 17, assistant corporate counsel Jeffrey Yue acknowledged the
request as **FOIA #2026-025** and asked for the requester's name and date
range before processing. The intended range for ticket and claim records is
**January 1, 2026 through the latest available date**; the retailer directory
and Scratch catalog should be the latest available snapshots. The requester
sent a clarification on September 17 naming Apollo Houser and specifying
January 1, 2026 through the latest available date for winning-ticket and claim
records, while requesting a fee estimate before billable work. The sent message
was verified in Gmail. No agency data has been delivered.

## September 21 redesigned public catalog audit

The legacy `/ScratchGames` route now serves a Next.js catalog; its visible
first batch contains only 12 cards followed by Load More. The server's embedded
`games` array contains 74 unique printed `gameNo` records: 4 new, 44 active,
and 26 ended. None of their claim deadlines was before September 21 in this
snapshot. All published top remaining counts are nonnegative and at most the
original top count. Ended games must not be labeled currently on sale.

Fields include explicit numeric `ticketCostRaw` and `topPrizeRaw`, plus
formatted display strings (with doubled dollar prefixes in the payload).
Ten games have `displayTopPrize` values different from `topPrizeRaw`; one is
`$20,000 A YEAR FOR LIFE`. Verify the cash/annuity interpretation against each
detail rather than treating the two amounts as interchangeable.

Detail `/games/scratch-games/1891` was fetched successfully. It identifies
printed game 1891, a $10 price and $100,000 top prize, plus an eleven-tier
original/unclaimed table explicitly dated September 20, 2026. It renders
Game End and Last Day to Claim as TBD even though the listing payload uses
2099 dates. Do not publish these placeholder dates as real deadlines.
The FAQ also says specific active ticket-pack locations are not disclosed;
catalog inventory must not imply store availability.

Saved source material is in ignored `work/connecticut_catalog/`: `list.html`,
concatenated `rsc.txt`, `games.json`, and `detail1891.html`. Full per-game detail
joins, annuity/cash labels, eligibility and source-date validation remain before
import. No Connecticut catalog was published in this pass. This public-source
work is separate from pending FOIA #2026-025.

### September 21 full detail validation

Fetched all 74 listed game detail pages with two concurrent requests. The
reproducible `work/connecticut_catalog/audit_details.py` validated printed
identity, ticket price, advertised top-prize label, top-tier original and
remaining counts, exact tier-table headers, and nonnegative original/remaining
bounds for **740 tiers**. Every detail's inventory date was September 20, 2026.
`detail_audit.json` retains each result and source excerpt locally.

`audit_metadata.py` independently reconciled all 74 launch, end and last-claim
dates against the listing. The listing's 2099 dates correspond to visible TBD;
real dates agree. The 26 ended games must be labeled claimable ended games,
not currently on sale. `metadata_audit.json` records the date and cash-option
checks; nine of ten advertised annuity games have a rules-described cash
option matching `topPrizeRaw`.

**Unresolved source conflict:** game 1725, $20,000 A YEAR FOR LIFE, has catalog
`topPrizeRaw=575000`, but the detail rules explicitly describe a $440,000
one-time gross cash option, $20,000 per year for life and a $400,000 guaranteed
minimum payout. Its displayed life-prize label and top-tier counts agree.
Do not publish $575,000 as a verified cash option. An importer must quarantine
that amount or disclose the conflict with a source-specific rule; it must not
silently prefer one numeric source. Preserve the life-prize label and avoid
representing a guaranteed minimum as the full lifetime payout.

No app/feed changed during this audit. The next importer should preserve
per-game dates, separate annuity and cash values, distinguish ended claimable
games from active games, omit TBD dates, and explicitly handle game 1725 before
enabling Connecticut catalog testing. The existing Maryland live catalog and
publisher remain verified; no agency reply arrived during this check.

### Importer with explicit disputed-game exclusion

The importer excludes game 1725 entirely, with its reason recorded in the
catalog and disclosed in each game's inventory note. It does not publish
either conflicting cash value. Other annuity games require an exact cash-option
match between the listing and detail rules; the advertised annuity remains
the display label and amount filters use the verified cash option.

Per-game detail inventory supplies counts and dates, so a later detail refresh
is not mixed with undated listing counts. Original top-tier counts still must
agree. Eligibility, displayed status, prices, printed IDs, tier bounds and
dates are validated. TBD/2099 dates are omitted. Ended but unexpired games are
explicitly labeled with sales-ending and claim dates. Two listing records lack
HTML display names; their plain official game names are retained instead.

Six Python tests cover annuity/cash agreement, zero detail counts independent
of listing counts, the disputed-game exclusion, inclusive claim deadlines,
placeholder dates, missing HTML names, and invalid listing/price/identity/date/
inventory fields. An offline app test covers the exclusion, annuity label,
verified cash filter value and ended-game notice. Catalog readiness remains
separate from unavailable dated claims and retailer-linked activity.

Fresh-source import on September 21 produced 73 games and 731 prize tiers:
43 active, 4 new, and 26 ended but still claimable. All inventory dates were
September 20. The generated feed and offline bundle are registered in the
six-hour publisher and combined feed (now 21 state catalogs). The original
74-game audit remains accurate for the source; the one-game difference is
the explicitly excluded game 1725, not an unreported completeness claim.

### September 21 connection-failure recovery

Publisher run 35596079756 stopped on curl exit 7 fetching game 1892; the next
scheduled run 35599991940 succeeded and published Maine as well as Connecticut.
The importer now retries DNS/connect failures (curl exit 6 or 7) up to four
attempts with one-, two- and three-second delays. Existing bounded curl retries
for supported transient HTTP/timeouts remain. Permanent HTTP and certificate
failures are not retried by this additional loop; no saved data or source dates
are relabeled as fresh on failure.

Three regression tests verify recovery, four-attempt exhaustion, and no added
retry for HTTP/certificate errors. All 94 Python tests pass. A live fetch of
previously failed game 1892 succeeded after the change. This is a transport
resilience change only; catalog coverage and exclusions remain unchanged.

### September 22 optional odds row repair

Publisher 35733918009 passed the Nebraska repair, then failed at Connecticut's
identity/price check. A complete fresh source capture identified game 1840,
MEGA BUCKS, as the only failing entry. Its page omits Overall Odds and puts Game
Start directly after Price. Its game number, $5 price, $50,000 top prize,
listing/detail dates, and prize table agree. Sales ended October 20, 2025;
it remains claimable through September 25, 2026. The missing odds row is not
needed for the fields this importer publishes.

The parser now accepts either of those two exact headings after the price.
Wrong IDs/prices and missing date headings still fail; error messages include
the game number. One regression test exercises absent odds and those invalid
cases. A complete capture of the official catalog and all detail pages is kept
privately under `work/connecticut_september22`. Running the full importer against
that capture validated **74 eligible games and 742 tiers**, dated September 21.
Game 1840 is newly listed relative to the prior generated feed. Game 1725 stays
excluded. The combined feed retains its scope and ended-game notices.

Validation passed 131 Python, 50 Node and 70 Flutter tests, plus five HTTP checks.
Deployment remains a separate check; the last successful live feed stays available
while this publisher repair is pending.

September 22 deployment verification: publisher 35741615131 succeeded, and all
four live feeds matched published commit 9936bdf. The 74-game Connecticut catalog
with September 21 inventory is live and ready for catalog testing. The existing
cash-value exclusion and ended-game notices remain; no all-tier claims map is
implied.

## September 23 agency response — reviewed September 24

Jeff Yue replied September 23: no requested public download/API; draw/game/tier counts and Scratch prize inventory are on ctlottery.com. CLC says it has no existing records in the requested form tracing draw or Scratch winners to selling retailers and maintains no retailer coordinates. It referred to https://elicense.ct.gov/Lookup/GenerateRoster.aspx (Gaming licenses → Lottery Sales Agents) for a downloadable roster. This is a substantive response with unavailable fields and public-source referrals, not a verified data delivery or blanket refusal of all public data.


## November22 — supported-coverage activation and source reconnaissance

Connecticut is sole active after Delaware acceptance, with scope due November23
15:36EST and release decision due November27 15:36EST; fresh120elapsed hours,
no extension. See CONNECTICUT_ACCEPTANCE.md. The official homepage redirects to
https://ctlottery.com/ and presents national/state results, separate Double Play,
Xs & Os, Keno and Play3/Play4 DAY/NIGHT routes. Detail and payout semantics remain
to be audited before integration. A private homepage capture is retained under
work/connecticut_acceptance_20261122; no unvalidated source data was published.
The local scheduled Scratch catalog contains82 games. Existing source dates,
game1725 exclusion and cash/annuity limitations remain authoritative. Agency
correspondence and absent geographic joins do not block bounded public-source
implementation; no new mail or fees were authorized.


November22 structured-source follow-up: private homepage extraction confirms nine
product objects with separate Play3/Play4 DAY/NIGHT results, Wild Ball labels,
nested Double Play, Cash5 Kicker branding and a Keno game number/bonus. Generic
API multiplier fields are overloaded for Wild Ball; do not interpret them as
payout multipliers. React references and missing display dates remain unresolved.
The tested inventory extractor preserves source values but publishes no results,
counts or geographic activity. See CONNECTICUT_ACCEPTANCE.md for pending audits.


## November22 — scope fixed and detail captures retained

All nine draw detail pages were captured and hashed in the private opening audit.
Visible source sections distinguish Cash5 Kicker (player-selected additional
number), Play3/Play4 Wild Ball and sessions, life prizes, variable payouts and
Keno Bonus. The official https://ctlottery.com/lottery-rules index additionally
links Fast Play general rules; this establishes a rules route, not current game
availability or results. The complete bounded release matrix is fixed in
CONNECTICUT_ACCEPTANCE.md before the scope deadline. Result/count parsers and
app integration remain unfinished; no public feed or geographic data changed.


November22 Cash5 report audit: the official client tier mapping and captured payout
endpoint reconcile seven literal Winning Tickets rows, including separate Kicker
prizes. Private source/candidate evidence is retained; no distinct-ticket sum or
retailer map is inferred. The report echoes draw ID, not date; dated result/request
provenance is retained explicitly. Four focused parser tests pass; public app
integration remains pending. See CONNECTICUT_ACCEPTANCE.md.

## November23 — supported release evidence consolidated

The bounded results/reports, reference prize tables, rules links and retained
Scratch catalog are now published in the reviewed supported-coverage artifact.
See CONNECTICUT_ACCEPTANCE.md for source reconciliation, exact release digest,
publication verification and signed-build evidence. Earlier pending-integration
notes describe their historical checkpoints. Original source dates, game1725
exclusion, annuity/cash qualifications and withheld Mega Millions report counts
remain in force. Physical installation and acceptance are still pending; no
retailer-linked claims or geographic win activity has been added.

## November26 — installed Trending build retains Connecticut release

The owner-authorized Trending update was installed in place and CLI-launched
successfully. Its Connecticut bundle byte-matches the reviewed supported release;
source dates, exclusions and counting limitations remain unchanged. Private
evidence: work/owner_iphone/trending_20261126. The existing signing profile expires
November28 at21:08:17UTC; this installation did not renew that expiration.

Installation is complete; no repeated connection, trust or sign-in request is
needed. Physical Connecticut navigation/source-return, actual iOS text/layout
and offline-retention observations remain pending. No acceptance or broader
beta gate is closed. The November27 15:36EST deadline remains fixed.

## November27 deadline outcome — not accepted, no extension

Connecticut missed its November27,2026 15:36EST (20:36UTC) release-decision
deadline. The supported artifact is published, and the installed Trending build
retains the exact reviewed Connecticut bytes. Installation and CLI launch passed.
The unfinished gate is physical acceptance evidence: Connecticut navigation,
source-return, portrait/landscape and actual iOS Larger Text, plus offline restart
and failed-refresh retention with original source dates. Native cache evidence
also remains incomplete. No new app defect or missing agency record is asserted.

No extension or replacement deadline is assigned. Connecticut remains the sole
active state, not accepted;23 states remain accepted and22 unfinished. Required
intervention is actual physical checklist observations or an available authorized
physical UI control path. The existing checklist in CONNECTICUT_ACCEPTANCE.md
remains authoritative; do not repeat installation, trust, Delaware checks or
activate a successor. All four broader beta gates remain open.

## December 24 — shared Scratch cache safeguard

A synthetic download containing disputed game 1725 displaced the verified
Connecticut catalog in the shared cache despite the dedicated screen exclusion.
The shared loader now rejects that state's incoming snapshot and keeps the
prior catalog and timestamps. It also removes the disputed row when reading
legacy cache entries. The regression test verifies that Pennsylvania can
still use the same number and advance independently.

The published Connecticut data did not contain the disputed game. This was
a local failure-injection test. All 47 focused Flutter tests passed. The
change awaits the next phone build and physical verification.

## December 28 — inventory date regression guard

The importer now compares each returning game's detail date with its own
previous date before writing. A test with one stale detail among 29 newer
ones preserved the entire original file and timestamp. A same-day correction
then passed. All 61 focused Python tests passed. This was a simulated failure.

A separate official collection advanced inventory from December 26 to 27
for the same 83 games. Game 1725 remains excluded. Other states' catalog
entries were unchanged. These are inventory dates, not claim dates.
