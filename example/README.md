# card_expand_route example

Demo app for [`card_expand_route`](../README.md): a grid of cards, each of which
morphs into a full-screen detail page and collapses back into the card it came
from.

```bash
cd example
flutter pub get
flutter run
```

What to try:

- **Tap a card** — the page grows out of that card's rect. Short cards keep their
  proportions instead of being stretched to full height.
- **Swipe from the left edge** — dismisses back into the originating card with a
  same-frame hand-off; works on every platform.
- **Open a sheet on top, then pop back** — the card morph survives the route-stack
  change, because source rects are remembered per `Page.key`.
- **Turn on system Reduce Motion** — durations collapse to zero and the transition
  becomes instant.

The entry point is [`lib/main.dart`](lib/main.dart). Only `lib/` and the widget
tests are published to pub.dev; platform runners are kept local (the macOS
runner is excluded via `.pubignore`).