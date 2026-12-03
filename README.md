# Kaya Volley

A landscape-first Flutter Material 3 UI prototype for live volleyball match
tracking.

## Run

```sh
flutter pub get
flutter run
```

The current build is a UI-only prototype with mock match data. It includes a
live score, a tappable lineup, animated rotation, quick event logging, undo,
and a manually opened sample insights panel. Match changes are in memory and
reset when the app restarts.

## Orientation

The app is configured for landscape on Android and iOS phones and tablets. The
UI uses available layout constraints to adapt the live console between compact
phone and wider tablet layouts.

## Design notes

See [`docs/design-language.md`](docs/design-language.md) for the initial visual
and interaction language. It is an experimental starting point and can evolve
as Kaya's product direction develops.
