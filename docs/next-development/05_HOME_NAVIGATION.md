# 05 — Home and navigation refinements (P2)

## Fixed architecture

The Home is a live idle flight field. Dragging the Guardian begins normal flight. No Play button, pause control or bottom tab bar is introduced.

The six floating island shortcuts remain:
- Store, Characters, Quests
- Events, Ranks, Raids

Each opens its own dedicated full-screen interface. Primary destinations must not appear as popups, bottom sheets, embedded Home panels or overlays. Completely hide the Home interface while inside a destination. Keep dialogs/overlays for temporary confirmations and item details only.

## Refinements

- Lightweight, subtle idle island motion and responsive tap feedback.
- Clear, nonintrusive drag-to-start affordance, preferably existing tutorial/hint behavior rather than a permanent instruction overlay.
- Smooth transition from idle flight to combat without a loading interruption or extra confirmation.
- Independent navigation and scroll state for destinations.
- Consistent Back button and Android Back handling.
- Return to live idle Home without automatically starting combat.
- Preserve persistent wallet/coin display where relevant.
- Preserve nested navigation (character collection, details, inventory, Mystic Fruit).
- Do not allow shortcut taps to accidentally initiate a flight.
- Avoid duplicate transition input and stale overlays.
- Respect reduced motion and keep animations inexpensive.

## Acceptance

Exercise all six destinations, nested screens, scroll restoration, repeated Back presses, rapid taps, Home drag initiation and return from completed/terminated runs. Verify that no hidden Home input handler can trigger behind a destination. Render at both supported portrait sizes.
