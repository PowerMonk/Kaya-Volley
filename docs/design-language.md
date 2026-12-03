# Kaya — initial design language

**Status:** Experimental UI direction for the first interactive prototype. The
visual theme is intentionally easy to change; the interaction principles are
more important than the current palette.

## Product feeling

Kaya should feel like a calm, capable courtside instrument: clear at a glance,
fast under pressure, and trustworthy about what its data does and does not say.
It should not feel like a generic analytics dashboard or a paper score sheet
copied onto a screen.

## Visual foundations

The current UI takes cues from the `Inspo/` images while simplifying their
surfaces and hierarchy.

| Token | Initial value | Use |
| --- | --- | --- |
| Canvas | `#FFF8FA` | Soft, low-glare page background |
| Surface | `#FFFFFF` | Main control and information surfaces |
| Ink | `#17183F` | Scores, headings, high-priority labels |
| Primary blue | `#4D61E8` | Selected state, insights, secondary action |
| Court wood | `#C58A51` | Warm, varnished court surface |
| Court line | `#FFF8EC` | Court boundaries, net, and markings |
| Serve orange | `#F1744E` | Serving marker and attention accent |
| Action olive | `#788E35` | Positive point-producing events |
| Error red | `#C65354` | Errors and points conceded |

Color values live in `lib/app/kaya_theme.dart`; feature widgets should use those
tokens rather than defining their own palette. The logo mark and palette are
provisional. No remote fonts, network assets, or decorative gradients are
required for the prototype.

## Layout and hierarchy

- Landscape is the supported mobile orientation on phones and tablets.
- The live-match screen is the app's primary surface: persistent score and set
  context with the court as the dominant visual anchor.
- On phones, keep the court at least 75% of the screen width and put a minimal,
  two-column event rail on the right; show labels when they fit and otherwise
  use clear icons with tooltips.
- A phone/small-device toggle switches between the side rail and a full-width
  court with a two-row, full-label event bar below it in a scroll view.
- On mini-tablet landscape widths (up to roughly 1180 logical pixels), put the
  court above a compact event bar. On larger tablets, keep the court at a 2:1
  shape and use the additional width for a side event panel.
- Keep the full court visible and clearly divided into the two scoring sides.
- Scores and serving/rotation context use strong contrast and simple shapes.
- Court boundaries, net, rotation positions, and point-tap areas must remain
  legible without competing with the score.
- Avoid excessive cards, dense tables, tiny labels, and controls that move
  around during a match.

## Interaction language

- A court tap places a pending volleyball marker at the exact location; it never
  changes the score by itself.
- Tapping a player marker selects or clears that player as event context. After
  a court marker is placed, an event choice commits it; scoring events update
  the score on commit, while pass/dig/set are recorded without a point. When a
  court marker is present, kill/ace/block/error point attribution is opposite
  the marked half (e.g. a kill landing on Kaya's half awards Rival). Without a
  marker, a selected player's action uses the event's default scoring side.
  Generic points have explicit Kaya/Rival actions.
- A selected player also enables event recording without a court marker, so
  player stats such as blocks or passes can be logged directly.
- The pending ball has a short pop animation and remains visible until the event
  is chosen or the marker is undone; it has no `+1` cue.
- Keep undo visible and provide immediate visual and haptic feedback.
- Use large, stable touch targets and concise action labels.
- Rotation is an explicit action. Players glide clockwise to their next
  positions, the rotation indicator updates, and reduced-motion preferences
  disable the movement animation.
- Match observations live on a separate screen, grouped into Team, Players, and
  Rotations. The coach opens that screen during a stoppage; do not interrupt
  live entry with proactive prompts.
- Tablet observation cards are uniform and capped at half the screen height;
  phone cards use a denser layout to avoid clipping in landscape.
- Each insight should show the observation and its evidence/sample size. Coach
  feedback is useful/unuseful, not an automatic instruction to change tactics.

## Motion

Motion should communicate change rather than decorate the screen:

- Rotation: approximately 560 ms, eased player movement around the court.
- Rotation affordance: a 60-degree icon turn with the lineup movement.
- Pending play feedback: a volleyball pops at the selected court location and
  stays until the event is recorded or undone.
- Score updates and recent-event changes: short fade/slide transitions.
- Button press feedback: subtle scale and ink response; haptic confirmation on
  supported devices.
- Respect the platform's reduced-motion preference.

Keep motion quick and controlled. It must not delay the next event or obscure a
player's new position.

## Prototype boundary

The current screens use sample data and in-memory state only. The observation
cards are interaction examples, not validated match analysis. Storage, real
analytics, event editing, team setup, and final brand choices remain future
product decisions.

## Components and dependencies

The app uses Flutter's built-in Material 3 widgets and Material Symbols through
`ThemeData(useMaterial3: true)` and `uses-material-design: true`. No third-party
UI, animation, icon, or state-management packages are needed for this prototype.
