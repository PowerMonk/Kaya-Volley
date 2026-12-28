# Kaya Volley

A landscape-first Flutter Material 3 prototype for live volleyball match
tracking.

## Run

```sh
flutter pub get
flutter run
```

The current build starts with a seeded demonstration match. It includes a live
score, a wood-finish court, animated rotation, a pending volleyball marker,
player selection, a compact phone event rail with a full-court toggle, undo,
categorized observations, a point/event log, and a point heatmap. Match state,
the event audit log, and the undo history are saved locally in SQLite and
restored when the app restarts. No account or network connection is required.

## Match logic and storage

`domain/` contains Flutter-independent match data and scoring rules;
`application/MatchEngine` applies rallies, set changes, and undo; `data/` owns
the SQLite repository. The audit timeline is the source for active event
history, and undo actions append audit entries instead of erasing prior rows.

## Orientation

The app is configured for landscape on Android and iOS phones and tablets. The
UI uses available layout constraints to adapt the live console between compact
phone and wider tablet layouts.

## Design notes

See [`docs/design-language.md`](docs/design-language.md) for the initial visual
and interaction language. It is an experimental starting point and can evolve
as Kaya's product direction develops.

Primary physical UI test devices are recorded in
[`docs/test-devices.md`](docs/test-devices.md).
