# Kaya UI test devices

Primary physical devices for interaction and responsive-layout checks:

| Device | Form factor | Primary orientation | Focus |
| --- | --- | --- | --- |
| Samsung Galaxy S24 Ultra | Phone | Landscape | Court stays at least 75% of screen width; rail/full-court toggle; tap-side scoring direction; compact stat cards do not overflow |
| Samsung Galaxy Tab S11 Ultra | Tablet | Landscape | 2:1 wood court with side event panel; stat cards are capped at half the screen height and centered |

The dimensions in widget tests are logical-pixel approximations. Physical
device checks should also verify system insets, font scaling, touch targets,
court marker placement, rotation animation, event/player selection, and stats
navigation. Exact OS/build versions can be added when recorded during hands-on
testing.
