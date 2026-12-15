# Kaya volleyball match logic specification

**Status:** Preliminary implementation specification. This document turns the
current UI prototype into a set of domain rules and implementation requirements;
it is not a claim that the current app already enforces these rules.

**Rules baseline:** FIVB indoor volleyball, Official Volleyball Rules 2025–2028.
The matching PDF is in this repository as
[`FIVB-Volleyball_Rules2025_2028-EN-v05.pdf`](../FIVB-Volleyball_Rules2025_2028-EN-v05.pdf).

## 1. Product and rules scope

Kaya is a manual match-recording and scouting tool for a coach or statistician.
The operator records what happened; Kaya updates the match state and derives
statistics. Kaya is **not a referee** and should not silently decide ambiguous
faults from a court tap or an action label.

### Working assumptions

- Indoor, six-a-side volleyball is the first rules family. Beach and sitting
  volleyball are out of scope for this initial logic specification.
- Use FIVB 2025–2028 as the default rules profile. It is the edition approved
  by the 39th FIVB World Congress in 2024 and applies to competitions beginning
  after 1 January 2025 (PDF printed page 1).
- Competition, school, youth, national-federation, and tournament regulations
  can differ. The match must carry a rules profile instead of treating every
  FIVB value as universal.
- A match action is entered by a human observer. Counts and suggestions must be
  based on confirmed events and display their evidence/sample size.
- MVP capture is one completed rally outcome plus its decisive event, with
  player and court context when available. Coaches should not have to record
  every contact; optional pass/dig/set observations can be added when useful.
- MVP capture is one completed rally outcome plus its decisive event, with
  player and court context when available. Coaches should not have to record
  every contact; optional pass/dig/set observations can be added when useful.

### Decisions already reflected in the product interaction

- Tapping the court places a pending ball/location marker; **that tap alone
  never changes the score**.
- The selected half describes where the ball/event was placed. For a terminal
  ball landing on that half, the point normally goes to the other team.
- The coach may select a player by tapping their marker. An event can be logged
  against a selected player without a location marker.
- The coach chooses the event before it is committed. A non-scoring action such
  as a pass or dig must not create a point. Generic point actions explicitly
  name the team receiving the point.
- Rotation, player/event feedback, undo, and the stats screen should remain
  usable during offline match recording.

### Rule-profile decision still needed

The baseline FIVB 2025–2028 rules and a competition's local regulations should
be represented separately. In particular, FIVB announced tests for the 2026
Volleyball Nations League, FIVB U17 World Championships, and 2026 Continental
Championships. Those tests are **not a global replacement** for the 2025–2028
rulebook. See [FIVB's 2026 rule-test notice](https://www.fivb.com/fivb-board-of-administration-approves-rule-tests-for-2026-competitions).

## 2. What the code does today

The relevant prototype code is in [`live_match_screen.dart`](../lib/features/live_match/live_match_screen.dart),
[`models/live_match.dart`](../lib/features/live_match/models/live_match.dart),
[`widgets/court_panel.dart`](../lib/features/live_match/widgets/court_panel.dart),
[`widgets/quick_event_panel.dart`](../lib/features/live_match/widgets/quick_event_panel.dart),
and [`match_stats_screen.dart`](../lib/features/live_match/match_stats_screen.dart).

| Area | Current prototype behavior | What production logic still needs |
| --- | --- | --- |
| Match and score | Starts with mock score 12–10, set 2, sets 1–0 | Match creation, first serve/toss, rule profile, real set transitions |
| Teams and roster | One hard-coded Kaya six; no opponent roster or substitutions | Team roster, jersey identity, roles, both lineups and eligible players |
| Rally capture | Court tap creates a pending normalized coordinate; event selection commits an event | Rally ID/status, event sequence, explicit rally result/replay, correction history |
| Scoring | Prototype maps several event types to the side opposite the marker; generic Kaya/Rival +1 buttons are explicit | Use an explicit rally winner/fault result; only infer a winner where the event and location semantics make it unambiguous |
| Court location | Stores normalized court coordinates without a location-purpose field | Distinguish landing location, contact location, serve target, reception, and other zone semantics |
| Events | One action type, optional player number, optional point side and timestamp; only the four most recent are retained | Full event history, actor team, multiple actors where applicable, rally relation, outcome and correction metadata |
| Rotation | Rotate button manually shifts Kaya's list and sets Kaya serving | Rotate only after the receiving team wins the rally and gains serve; update server/order automatically |
| Sets | Set number and set wins are fixed mock values | Determine set winner and match winner; switch sides and initialize the next set correctly |
| Stats | Observation cards contain static sample values | Derive stats from match events/outcomes with definitions and denominators |
| Persistence | State is in memory only | Local durable save/reopen, offline-first operation and export/recovery |

In particular, `MatchEventType.scoringSide` and `scoreFromCourtHalf` are UI
prototype shortcuts, not sufficient definitions of official volleyball scoring.
`block` is currently a single label even though a block touch can continue play;
`opponentError`, `attackError`, and `serveError` also need the responsible team
and actual rally result. Do not build analytics on these shortcuts as if they
were authoritative match records. With a marker, the current code derives the
winner opposite the tapped half for several unrelated actions; without one it
uses fixed Kaya/Rival defaults. Those two heuristics do not capture all fault,
actor, landing-location, replay, or referee-call cases.

## 3. Canonical domain concepts

### Match and rules profile

Each match should identify:

- rules edition/profile and any event-specific variations;
- team names, roster, jersey numbers, player roles, and designated Libero(s);
- match format, set targets, deciding-set target, timeout/substitution limits;
- team court ends (left/right in the UI), which can change between sets;
- toss result, first serving team, and starting line-up for every set.

Keep competition values configurable. For example, the standard FIVB rules
specify six regular substitutions per set and two time-outs per set, but the
FIVB 2026 test notice specifies eight substitutions for its named test
competitions.

### Teams and player identities

- A player has a stable player ID; jersey number is a display/roster attribute,
  not the identity key.
- A roster player has a team, name, jersey number, optional role, and optional
  Libero designation.
- Make the roster limit a competition setting: FIVB Rule 4.1.1 describes up to
  12 players generally and up to 14 in FIVB/World/Official Senior competitions.
  The 2026 rule-test profile has its own 12–14-player roster conditions.
- Make the roster limit a competition setting: the general FIVB match rule
  describes up to 12 players; FIVB World/Official Senior competitions allow up
  to 14 (Rule 4.1.1). The 2026 test profile has its own 12–14 roster rule.
- Tactical role (setter, outside hitter, middle blocker, opposite, libero) is
  distinct from the **rotation slot** (positions 1–6). A substitute inherits the
  replaced player's slot; the slot/service order does not disappear when the
  person changes.
- Each completed lineup contains six regular on-court slots. A team may have up
  to two designated Liberos under the baseline rules, with at most one Libero on
  court at a time.
- Store both teams' lineups and serving order. Rival points cannot be
  interpreted correctly if the app models only Kaya players.

### Set and court state

A set needs at least:

- set number and status (`notStarted`, `inProgress`, `complete`, `incomplete`);
- each team's set score and points;
- starting line-ups and rotational order;
- serving team and next server;
- team-to-left/right court-end mapping;
- substitutions, Libero replacements, time-outs, and sanctions used;
- the active rally, if any.

The court graphic's player circles should be understood as **rotation-slot
positions**, unless actual live positions are separately recorded. After the
service hit, players may move freely; the drawn slot arrangement is not a
referee-grade observation of where their feet were at service contact.

### Rally, action event, and outcome

Do not treat an action tag and a point as the same thing.

- A **rally** starts when the authorized service is hit and ends when the ball
  goes out of play or a referee stops play.
- An **action event** records an observed action: serve, reception/pass, set,
  attack, block attempt/touch, dig/defense, or fault. It may have an actor,
  actor team, player(s), court location, and optional scouting quality.
- A **rally result** is one of: point for Kaya, point for Rival, or replay/no
  point. A completed rally awards exactly one point to one team. A replay
  awards neither team a point.
- A **terminal cause** explains a point: kill/attack winner, ace/service winner,
  block point, opponent fault, penalty, or unclassified/manual point.
- The action log may contain multiple actions in one rally. A pass, dig, set,
  block touch, or attack that remains in play does not independently increment
  the scoreboard.

Suggested conceptual record (not a committed database schema):

```text
RallyEvent
- id, matchId, setId, rallyId, sequenceNumber, timestamp
- actorTeamId, playerIds[]
- actionType, actionOutcome
- courtPosition? (normalized x/y) and locationKind?
- rallyResult? (winnerTeamId | replay)
- terminalCause? / faultType? / faultTeamId?
- captureSource (manual, correction, import)
```

The marker coordinate needs a declared meaning. For a terminal attack marker it
may represent the ball's landing side; for a block it may represent block
contact; for a pass it may represent reception location. Persist a
`locationKind` or make the chosen location semantics explicit in the action UI.
The coordinate alone must never silently select the scoring team for every
event type.

For the already-agreed quick interaction, interpret the court marker as a
terminal ball/point location when the selected action is a terminal kill, ace,
or block point: a ball landing on Kaya's half means Rival won that point and
vice versa. Treat errors differently: identify the team/player that faulted,
then award the opponent. For non-terminal actions, store action/contact location
and do not score. `Kaya +1` and `Rival +1` remain explicit manual outcomes.

## 4. Scoring and rally state machine

### Official baseline scoring

Under FIVB Rule 6.1, a team scores when it grounds the ball on the opponent's
court, when the opponent commits a fault, or when the opponent receives a
penalty. Every completed rally is a point (rally-point system). If the serving
team wins, it scores and serves again. If the receiving team wins, it scores,
receives the right to serve, and rotates before serving (Rules 6.1.1–6.1.3,
12.2.2; printed pages 22 and 32).

### Required atomic transition

`completeRally(result)` must be a single undoable operation:

1. Require one active rally and a confirmed result.
2. If the result is a replay, close/restart the rally without changing points,
   server, or rotation.
3. If the result is a point, increment exactly one team's score by one and
   append the result/cause to the rally history.
4. If the winner was serving, retain the same service order/server and do not
   rotate.
5. If the winner was receiving, transfer service to that team and rotate its
   line-up one slot clockwise before the next serve.
6. Check set completion and, if complete, check match completion; otherwise
   prepare the next rally using the updated server.
7. Recompute displayed score and derived stats from the saved result/event
   history, rather than incrementing separate unlinked counters.

The next server is determined by the submitted service order. Under Rules
7.6.2 and 12.2, the player rotating from position 2 to position 1 serves after
a side-out; when the serving team wins, the same server serves again.

### Replay, faults, and penalties

- If two opposing teams commit faults simultaneously, FIVB Rule 6.1.2.2 calls a
  double fault and the rally is replayed. Do not award two points or rotate.
- If faults occur successively, only the first fault is counted (Rule 6.1.2.1).
- A referee penalty awards a point and service to the opponent (Rule 6.1.1.3,
  21.3.1). Record it as a penalty result, not a fabricated rally action.
- Serious accident during a live rally and external interference can cause a
  replay (Rules 17.1.1, 17.2). Provide an explicit replay/redo path.
- A manual undo/correction must reverse the point, service, rotation, set
  transition, and derived statistics together. Never leave a score updated while
  its rally record is reverted.

### Point-ending action semantics

These are scouting categories, not a substitute for the referee's point
decision:

| Action tag | Can it end a rally? | Required interpretation |
| --- | --- | --- |
| Ace | Yes | Service action wins the rally; scorer is the serving team. Do not add a separate extra point after recording the rally result. |
| Kill / attack winner | Yes | Attack action directly wins the rally; scorer is the attacking team. Define the app's “kill” stat convention. |
| Block | Sometimes | Distinguish attempt, touch/continuation, and block point. A completed block contact alone is not necessarily a point. If a block point is logged at its landing half, the other team wins. |
| Serve error | Yes | Identify the faulting server/team; opponent wins point/service. Marker half may be out of play and cannot determine the winner. |
| Attack error | Yes | Identify the faulting attacker/team; opponent wins point/service. A ball landing out may be outside the court marker. |
| Opponent error | Yes, if it is the rally-ending fault | Store the faulting team/player and opponent as winner. The label “opponent” must be relative to the selected scouting team, not a universal event enum. |
| Pass / reception, dig, set | Normally no | Record action/player/quality; only score if a separately confirmed rally result ends the rally. |
| Generic Kaya/Rival point | Yes | Explicitly assign the rally winner and optionally an unclassified cause. |

FIVB Rules 9.1 and 14.4 specify a maximum of three team hits in addition to
blocking; a block contact is not one of the three hits. Rule 14.2 allows
consecutive contacts by blocker(s) during one blocking action. A block touch can
therefore be followed by up to three further team hits. A generic `block`
counter must not presume a block point.

## 5. Match, set, and service flow

### Standard FIVB match format

- Best of five sets: first team to win three sets wins the match (Rule 6.3.1).
- Sets 1–4: first to 25, win by two; there is no ceiling (Rule 6.2).
- Deciding set 5: first to 15, win by two (Rule 6.3.2).
- The first service/side is set by toss. The deciding set has a new toss (Rule
  7.1). The first service alternates across non-deciding sets: the team that did
  not serve first in the previous set serves first in the next (Rule 12.1.2).
- Teams change courts after each set except the deciding set. In set 5 they
  change ends when the leading team reaches 8 points; player positions stay the
  same (Rule 18.2).
- A team that is declared incomplete loses the set/match; it keeps its existing
  points/sets and the opponent is awarded only what is needed to win (Rule
  6.4.3). Refusal/no-show default is 0–3 for the match and 0–25 for each set
  (Rules 6.4.1–6.4.2).

These values should be defaults in a competition profile, not hard-coded
assumptions in event widgets.

### Line-up, positions, and rotation

- Six players per team must be in play (Rule 7.3.1). The starting line-up
  determines the service/rotation order and is set for each set (Rules 7.3.2,
  7.6.1).
- Court slots: front row 4 (left), 3 (centre), 2 (right); back row 5 (left), 6
  (centre), 1 (right) (Rule 7.4.1).
- At service contact, the receiving team must be in correct rotational order.
  Under the 2025–2028 FIVB text, the serving team is free to arrange its other
  players at service contact; the server remains the player in service order
  and serves from the service zone (Rules 7.4, 12.2, 12.4).
- After the receiving team gains service, rotate one slot clockwise: 2→1, 1→6,
  6→5, 5→4, 4→3, 3→2 (Rule 7.6.2). Do this automatically from the confirmed
  rally result, not with an unrestricted “rotate” button after any point.
- Substitutions replace a player in a slot; they do not create a new rotation or
  reset service order. Substitution limits and eligibility must be tracked per
  set.
- A rotation/position mismatch is a referee-called fault, not something a basic
  court sketch can reliably judge. For exact validation, the app would need a
  snapshot of the six players' actual court positions at service contact and the
  applicable rule profile.

### Service state

Track the next server and serving team explicitly. A service begins a rally when
authorized and hit (Rules 8.1, 12.3). The FIVB baseline includes: service order
from the line-up, server in the service zone, no end-line/outside-zone contact
at the service hit, one toss/release, service within 8 seconds of the whistle,
and the service must cross within the crossing space (Rules 12.2–12.6). A serve
may touch the net and remain in play if it legally crosses; a service fault
awards the opponent a point and next service.

The UI's `Kaya serving` indicator should be derived from this state, not directly
from a button tap or an unverified event tag.

## 6. Court, position, and action validation

The FIVB court is 18 m × 9 m; the centre line divides it into two 9 m × 9 m
courts. The attack line is 3 m from the centre-line axis (Rules 1.1, 1.3.3,
1.3.4; printed pages 12–13). A scouting coordinate can be normalized to each
team's court, but it should store the team-end mapping and coordinate purpose
so switching ends does not silently mirror historical data.

Important validation/rules areas to plan for:

| Area | FIVB baseline | Data/logic need |
| --- | --- | --- |
| In/out | A ball touching any part of a boundary line is in; out includes wholly outside, an outside object, antenna/outside crossing, or fully through lower space (Rules 8.3–8.4) | Store referee/observer outcome; do not infer in/out from a rough tap alone |
| Team contacts | Up to three hits, excluding a block; four hits is a fault (Rules 9.1, 9.3.1) | Optional contact sequence and team-hit counter per rally; block contact handled separately |
| First-team-hit handling | The first team hit can include successive body contacts in one action (Rule 9.2.3.2) | Do not automatically call every double touch on reception a fault |
| Service | Order, server and service fault sequence matter; service fault takes precedence over positional fault if both occur at hit (Rules 7.5.2, 12.6–12.7) | Track service order and record the called fault/cause |
| Attack | Back-row attacks from the front zone are restricted when the ball is entirely above the net; other attack faults include attack into opponent space/out (Rules 13.2–13.3) | Player's row/attack line context, ball height/result if validating; otherwise manual tag |
| Block | Back-row players and the Libero may not complete/participate in a block; blocking a serve is forbidden (Rules 14.1, 14.5–14.6) | Track blocker(s), front/back slot, attempt vs touch vs point |
| Libero | Back-row replacement; cannot serve, block/attempt to block, or complete an above-net attack; front-zone overhand finger pass has a related attack restriction (Rule 19.3) | Separate Libero replacement history from regular substitutions and validate eligibility |
| Net/centre line | Net contact during an action and interference/illegal penetration can be faults (Rules 11.2–11.4) | Usually referee-called; not inferable from a tap coordinate |
| Double fault/replay | Simultaneous opposing faults replay the rally (Rule 6.1.2.2); successive faults count only the first (6.1.2.1) | Replay result must not award a point or rotation |

Kaya should be a fast scouting system, not an automated referee. Rules requiring
foot placement, ball height, net contact, antenna crossing, screening, or a
referee judgment should remain manually confirmable unless the product later
adds a validated observation method.

## 7. Substitutions, Libero, and time-outs

### Regular substitutions

FIVB 2025–2028 baseline: each team may request at most six regular substitutions
and two time-outs per set (Rules 15.1, 15.6). A starter may leave once and
re-enter once, only to the same lineup position. A substitute may enter once
for a starter and can only be replaced by that same starter (Rule 15.6). A
substitution must be recorded and updates the player occupying a rotation slot;
it does not itself rotate the team. Multiple player changes may be one request,
but repeated substitution requests require a completed rally between them
(Rules 15.2, 15.5, 15.10).

The FIVB 2026 test competitions increase regular substitutions from six to
eight per set. Keep the limit in the selected rules profile.

### Libero replacements

FIVB allows up to two designated Liberos (Rule 19.1), with only one on court at
a time. Libero replacements are unlimited and do not count as regular
substitutions, but normally a completed rally must separate replacements. The
Libero replaces a back-row player and has restrictions on serving, blocking,
and above-net attacks (Rules 19.3–19.4). A Libero replacement must not change
the underlying rotational slot/service order. It must be recorded as its own
transition, not as a regular substitute.

### Time-outs and interruptions

The standard allowance is two time-outs per team per set, normally 30 seconds;
the request is made while the ball is out of play and before the service
whistle (Rules 15.1, 15.4). Store requests and usage separately from rallies.
Injury, external interference, default/incomplete status, penalties, and
misconduct/delay sanctions have distinct state transitions (Rules 16–17, 21).

## 8. 2026 FIVB rule tests and profiles

The FIVB notice dated 27 February 2026 says the following tests apply to the
2026 Volleyball Nations League, FIVB U17 World Championships, and 2026
Continental Championships. These should only be enabled when the actual
competition uses them:

- **Receiving-team position timing:** receive formation is correct at the
  referee's whistle, but players may move when the serving action is initiated.
- **Substitutions:** up to eight per team per set.
- **Roster/Libero designation:** test-specific 12–14-player roster; at least one
  Libero and optional second Libero designation up to one hour before the match.
- **Ceiling/venue infrastructure:** first or second team ball contacting
  overhead venue infrastructure can continue if it remains playable on the
  same side; if it rebounds into the opponent court, it is a fault. Spider/crane
  camera contact inside the field of play remains replayed.
- **Attack contacts:** strict interpretation of catch/throw/push/carry actions;
  a short tip is distinguished from those faults.
- **Setting double-contact clarification:** the notice says the second-contact
  setting interpretation remains allowed when the ball stays on the same side;
  it calls this no rule change, not a new global setting.
- **Challenge bookmarks:** teams can mark a potentially challengeable action
  during a rally and, if they lose the rally, pursue one bookmarked challenge.
- The notice also specifies coach/referee interaction and a serving warm-up
  protocol; these are not core score/rotation logic but may affect competition
  setup and interruptions.

The FIVB also says the 2025–2028 Rules remain the base text and that rule tests
are subject to review. Keep a named `FIVB-2025-2028` profile and separate named
test overlays rather than silently changing the global rule set.

## 9. Product stat definitions and insight inputs

FIVB rules define legal play and rally winners; labels such as **kill**, **ace**,
**pass rating**, **dig**, and **attack efficiency** are scouting/statistics
conventions and need Kaya definitions. For every derived stat specify:

- numerator and denominator;
- which event outcomes qualify and which do not;
- team/player/rotation and set scope;
- treatment of replayed, corrected, or incomplete rallies;
- minimum sample/confidence threshold before presenting an observation.

Initial metric definitions to review with the consumer:

- side-out percentage = receiving-team rallies won ÷ receiving opportunities;
- break-point percentage = serving-team rallies won ÷ service opportunities;
- attack efficiency formula (commonly kills minus attack errors and blocked
  attacks, divided by attempts) must be named and fixed before display;
- serve performance separates ace, in-play serve, opponent error induced, and
  service error; do not count a service error as an ace or an attempt that
  pressure created unless the definition says so;
- reception quality scale (0–3, 0–4, or another convention) must be declared;
- player/rotation splits use the lineup and rotation at the **start of the
  rally**, not whichever rotation happens to be current when reviewing later.

Every live observation must be traceable to event IDs and show its sample size.
If the sample is too small, show “insufficient data” rather than a confident
suggestion. Coach useful/not-useful feedback is a quality signal, not proof that
the underlying rule or event classification was correct.

## 10. Implementation sequence and acceptance checks

### P0 — Make the match state real

- Add team/roster/match setup and a per-set starting line-up/service order.
- Select a rules profile and match format before first serve.
- Represent team court ends and switch them correctly between sets.
- Replace the fixed mock score/state with a match aggregate derived from rally
  results.

### P1 — Correct live rally capture

- Start/close/replay rallies explicitly; record the serving team/player at rally
  start.
- Keep court marker position separate from action/team/outcome.
- Allow one or more player IDs on an action (especially a collective block).
- Add event categories and non-scoring outcomes; separate block touch from block
  point and attack continuation from kill/error.
- Commit one point winner at most once per completed rally. Implement replay,
  correction, and undo atomically.
- Auto-retain service or side-out/rotate based on winner and prior serving team.

### P2 — Complete standard set/team operations

- Set winner, match winner, next-set service, court change, deciding-set toss
  and change at 8 points.
- Regular substitution eligibility/limits and service-slot inheritance.
- Libero replacement state/eligibility and the regular-substitution distinction.
- Timeout counters and interruption logging.

### P3 — Rule validation and exceptions

- Service/rotation order checks; optional receiving-position snapshot.
- Team-hit counter and fault categories; manual fault/penalty, replay, injury,
  default/incomplete, sanctions, and correction handling.
- Competition-specific profiles for local rule variants and designated 2026
  test events.

### Acceptance scenarios

1. Kaya serves and wins a rally: Kaya +1, same server, no rotation.
2. Kaya serves and loses a rally: Rival +1, Rival becomes serving team, Rival
   rotates once clockwise, position 2 player becomes next server.
3. Kaya receives and wins a rally: Kaya +1 and rotates before serving.
4. A court tap alone creates a pending coordinate only; score/service/rotation
   are unchanged.
5. A Kaya-half landing for a terminal Rival attack awards Rival; a Rival-half
   landing for a terminal Kaya attack awards Kaya.
6. A pass/dig/set or block touch is logged without a point; a separately
   confirmed rally result later awards exactly one point.
7. A block point/ace/kill is one rally point, not a stat point plus a second
   score increment.
8. A double fault/replay changes neither score nor service/rotation.
9. A side-out after rotation 6 wraps to rotation 1 with the right player at
   position 1; undo restores the exact prior state.
10. A regular substitute inherits the replaced player's slot; a Libero
    replacement does not consume a regular substitution.
11. A fifth set stops at 15 only with a two-point lead; 14–14 continues and
    court ends switch when a team first reaches 8.
12. Restarting the app restores the active match exactly once local persistence
    is implemented.

## 11. Open product/configuration decisions

- Which first users' competition profile is the actual default (FIVB
  2025–2028, USAV, school/youth, or a local league)?
- The current interaction treats the marker on a terminal kill/ace/block-point
  as the ball's landing side. For pass, dig, set, block touch, serve target, or
  an out-of-court error, should the event composer ask for location type (contact,
  target, landing, error location), or should the UI define a fixed default per
  action?
- For an error tag logged without a selected player, how should Kaya determine
  which team committed the fault? The current names `Attack err.`, `Serve err.`,
  and `Opp. error` assume a Kaya-focused scout and are not symmetric for
  opponent scouting.
- Should “block” be recorded as an individual/collective block touch, a block
  point, or both as separate events? How many blockers must be selectable?
- What reception quality scale and attack/serve stat definitions should match
  the coaches' existing terminology?
- How detailed must opponent roster/rotation be in the first useful prototype?
- Should the MVP include substitutions/Libero/timeouts at launch, or begin with
  score, six-player line-ups, server, rotation, undo, and set progression?

These decisions change the data and rule profile, so resolve them before
turning the mock event buttons into a production scoring engine.

## Sources

1. FIVB, *Official Volleyball Rules 2025–2028*, approved by the 39th FIVB World
   Congress 2024, 89 pages. Local copy:
   [`FIVB-Volleyball_Rules2025_2028-EN-v05.pdf`](../FIVB-Volleyball_Rules2025_2028-EN-v05.pdf).
   Official listing: [FIVB Official Volleyball Rules](https://www.fivb.com/volleyball/the-game/official-volleyball-rules/).
   Important provisions cited above: Rules 6–7 (pp. 22–26), 8–14 (pp. 27–35),
   15–18 (pp. 36–41), 19 (pp. 42–45), 21 (pp. 46–48), and scorer duties Rule
   27 (pp. 56–57).
2. FIVB, [Board of Administration approves rule tests for 2026 competitions](https://www.fivb.com/fivb-board-of-administration-approves-rule-tests-for-2026-competitions),
   27 February 2026. The tests are competition-specific and subject to review.
