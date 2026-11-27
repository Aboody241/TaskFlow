# TaskFlow: Animation Implementation Spec (Flutter)

## Instructions for the coding agent

- Inspect the codebase first: structure, state management, navigation, theme, and existing widgets. Follow the existing architecture and conventions.
- This spec is based on screenshots of Home, Project Tasks, and Profile. If an element or feature described here does not exist in the code, report it. Do not build new features just to animate them.
- Do not change business logic, data models, or the visual design, except for the fixes listed under "UI fixes".
- Implement one phase at a time (see "Implementation order"). After each phase, run `flutter analyze` and the existing tests.
- Check that any added package is compatible with the project's Flutter SDK.

## Motion style

Lively and playful. Elements enter with a light bounce. Big celebrations are reserved for completion. All values are starting points to be tuned on a device.

Define them once in an `AppMotion` file. Do not scatter magic numbers.

| Token | Duration | Curve | Use |
| --- | --- | --- | --- |
| tap | 100ms press + 200ms release | `easeOut`, then `easeOutBack` | Scale to 0.96 on buttons and cards |
| entrance | 400ms | `easeOutBack` (scale), `easeOutCubic` (translation) | Card entrance |
| stagger | 60ms offset | n/a | Delay between sibling items |
| progress | 900ms | `easeInOutCubic` | Progress rings and counters |
| celebrate | 600–1200ms | `elasticOut` | Task or day completion |
| exit | 220ms | `easeInCubic` | Delete and dismiss |

Opacity must use `easeOut`. `easeOutBack` and `elasticOut` overshoot 1.0.

Timeline tables below show start times. Use the token durations unless stated otherwise.

## Global rules

- Screens stay interactive during entrance animations.
- Entrance animations must not replay on rebuilds or tab switches. Use stable keys and preserve state.
- Celebrations fire only on a state transition, never on initial load of an already completed state. With BLoC, use `BlocListener` with `listenWhen`.
- When `MediaQuery.disableAnimationsOf(context)` is true, show final states immediately, with no confetti or looping effects.
- Dispose all controllers. Check `mounted` after async gaps.
- Wrap progress rings and confetti in `RepaintBoundary`.

## Screen 1: Home

### Entrance

| Start | Element | Animation |
| --- | --- | --- |
| 0ms | Avatar | Scale 0 → 1, `easeOutBack` |
| 80ms | "Hello!", then user name (60ms apart) | Fade + 16px horizontal slide |
| 160ms | Notification button | Fade in. If unread, the bell then shakes twice and the dot pops |
| 200ms | Purple summary card | Slide up 32px + scale 0.94 → 1 |
| 450ms | Summary progress ring | Arc draws from 0 to value while the number counts up |
| 550ms | "In Progress" title and badge | Fade; badge pops |
| 620ms | Empty-state card | Slide up; info icon pulses once |
| 700ms | "Task Groups" cards | Staggered entrance; each ring fills |
| 900ms | Center + button | Scale from 0 with 90° rotation |

### Day reaches 100%

1. The ring closes, scales to 1.12, and returns with `elasticOut`.
2. The percentage swaps to a checkmark for 1s, then back to 100%.
3. Small confetti burst from the ring, with `HapticFeedback.mediumImpact()`.
4. The title changes via `AnimatedSwitcher` to "Your today's task all done! 🎉".

The title must also read as done when the screen loads at 100% (without replaying the celebration). It currently says "almost done!" at 100%.

### Interactions

- **View Task:** tap effect, then navigate to the tasks screen.
- **Task Group card:** container transform to Project Tasks using `OpenContainer`.
- **Count badges:** old number exits upward, new number enters from below.
- **First in-progress task:** empty state fades out and the task card enters, with `AnimatedSize`.

## Screen 2: Project Tasks

### Entrance

Header fades in, then the search field, then both filter rows slide in from the right, then task cards stagger in. Animate only the first 6 cards.

### Complete a task

| Start | Animation |
| --- | --- |
| 0ms | Check circle shrinks to 0.8, with `HapticFeedback.lightImpact()` |
| 100ms | Circle fills green and scales to 1, `elasticOut` |
| 200ms | Checkmark draws with `CustomPainter` |
| 250ms | 8 small particles burst around the circle and fade |
| 350ms | Strikethrough draws across the title and the text dims. Handle multi-line titles and RTL text |
| 500ms | "N completed" counter flips to the new value |

- **Undo completion:** reverse in 250ms with no celebration.
- If completion causes a re-sort or filters the card out, wait for the animation to finish before moving or removing it. Do not delay saving the data.
- Rapid repeated taps must not leave the UI out of sync with the real state.

### Other interactions

| Event | Animation |
| --- | --- |
| Search focus | Border turns purple; search icon bounces |
| Search typing | Excluded results collapse; remaining items slide into place |
| Filter selection | `AnimatedContainer` for colors; scroll the chip into view |
| Reset | Icon shakes; filters return to defaults |
| Refresh | Icon spins while loading; shimmer only if there is no data yet |
| Sort | Show options in a bottom sheet if consistent with the existing flow; cards move to their new positions |
| Delete (trash, or swipe if supported) | Card slides out, height collapses, SnackBar with Undo if restore is supported |
| Undo delete | Card returns to its position with `easeOutBack` |
| New Task button | `OpenContainer` if it opens a full page |
| Scroll down / up | FAB collapses to the + icon / expands again |
| Task created | New card scales in at its sorted position, with an 800ms purple highlight |

## Screen 3: Profile

### Entrance

| Start | Element | Animation |
| --- | --- | --- |
| 0ms | Purple header | Drops from the top; bottom corners round |
| 150ms | Avatar square | Scale from 0.5 with slight rotation, `easeOutBack` |
| 300ms | Name | Fade + slide |
| 450ms | Verified badge | Pop, `elasticOut` |
| 500ms | "TaskFlow Member" | Fade |
| 550ms | Account, then Settings rows | Stagger, 50ms apart |

### Interactions

- **Dark Mode:** sun rotates into a moon, and the new theme expands as a circular reveal from the switch (600ms). If the reveal needs major restructuring, use `AnimatedTheme` instead.
- **List rows:** light highlight; chevron nudges 4px.
- **Logout:** icon nudges outward, then a confirmation dialog scales in. No celebration. If there is no confirmation dialog today, report it before adding one.
- **Scroll:** collapse the header and shrink the avatar using `SliverPersistentHeader`.

## Navigation

- **Home ↔ Profile:** `FadeThroughTransition`, preserving each tab's state.
- **Selected tab icon:** bounce to 1.2, then settle at 1.0; color animates.
- **Center + button:** if it opens a bottom sheet, rotate 45° while open and rotate back on every dismissal path. If it opens a full page, use `OpenContainer`.

## Implementation tools

| Need | Tool |
| --- | --- |
| Task completion | `AnimationController` with `Interval`, plus `CustomPainter` |
| Progress rings | `TweenAnimationBuilder` plus `CustomPainter` |
| List insert and remove | `SliverAnimatedList` or `AnimatedList`. These do not animate reordering, which needs a separate solution |
| Entrance and stagger | `flutter_animate` |
| Screen transitions | `animations` (`OpenContainer`, `FadeThroughTransition`) |
| Day-completion celebration | `confetti` |

## UI fixes

- Project Tasks: the status bar is white on a light background. Use `SystemUiOverlayStyle.dark` in light theme, and light icons in dark theme.
- Profile: the Logout row is partly hidden behind the + button. Add enough bottom scroll padding.

## Implementation order

1. `AppMotion` tokens and reduced-motion handling
2. Task completion animation
3. Progress rings and day-completion celebration
4. List, search, filter, and delete animations
5. Screen entrances and tap effects
6. Navigation and container transitions
7. Profile interactions and UI fixes

## Acceptance criteria

- `flutter analyze` reports no new issues, and existing tests pass.
- No entrance or celebration replays on rebuild or tab switch.
- Reduced motion works on all three screens.
- Animations are smooth in profile mode on a physical device. If no device is available, report this as unverified.
- The final report lists changed files, added packages, and any skipped items with reasons.
