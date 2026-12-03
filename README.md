# Kaya Volley

A landscape-first Flutter Material 3 UI prototype for live volleyball match
tracking.

## Run

```sh
flutter pub get
flutter run
```

The current build is a UI-only prototype with mock match data. It includes a
live score, a wood-finish court, animated rotation, a pending volleyball marker,
player selection, a compact phone event rail with a full-court toggle, undo, and
a separate categorized match observations screen. A court tap only places a
marker; event selection determines whether and for whom the score changes.
Match changes are in memory and reset when the app restarts.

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
