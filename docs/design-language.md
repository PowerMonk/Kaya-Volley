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
| Court lavender | `#B99FEB` | Court surface and spatial context |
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
  context above a court/lineup and quick-entry controls.
- The phone layout is compact, not a squeezed tablet layout. Tablet space is
  used for a larger court and clearer event controls, while keeping the main
  action locations familiar.
- Scores and serving/rotation context use strong contrast and simple shapes.
- Court boundaries, net, rotation positions, and player selection must remain
  legible without competing with the score.
- Avoid excessive cards, dense tables, tiny labels, and controls that move
  around during a match.

## Interaction language

- A typical point should be loggable in one tap; player selection adds optional
  context and never blocks the event.
- Keep undo visible and provide immediate visual and haptic feedback.
- Use large, stable touch targets and concise action labels.
- Rotation is an explicit action. Players glide clockwise to their next
  positions, the rotation indicator updates, and reduced-motion preferences
  disable the movement animation.
- Insights are opened on the coach's request during a stoppage; do not interrupt
  live entry with proactive prompts.
- Each insight should show the observation and its evidence/sample size. Coach
  feedback is useful/unuseful, not an automatic instruction to change tactics.

## Motion

Motion should communicate change rather than decorate the screen:

- Rotation: approximately 560 ms, eased player movement around the court.
- Rotation affordance: a 60-degree icon turn with the lineup movement.
- Score updates and recent-event changes: short fade/slide transitions.
- Button press feedback: subtle scale and ink response; haptic confirmation on
  supported devices.
- Respect the platform's reduced-motion preference.

Keep motion quick and controlled. It must not delay the next event or obscure a
player's new position.

## Prototype boundary

The current screen uses sample data and in-memory state only. The opportunity
cards are interaction examples, not validated match analysis. Storage, real
analytics, event editing, team setup, and final brand choices remain future
product decisions.

## Components and dependencies

The app uses Flutter's built-in Material 3 widgets and Material Symbols through
`ThemeData(useMaterial3: true)` and `uses-material-design: true`. No third-party
UI, animation, icon, or state-management packages are needed for this prototype.
