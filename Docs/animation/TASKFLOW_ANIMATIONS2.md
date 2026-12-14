# TaskFlow: Animation Implementation Spec (Flutter)

## Instructions for the coding agent

- Inspect the codebase first: structure, state management, navigation, theme, and existing widgets. Follow the existing architecture and conventions.
- This spec is based on screenshots of Onboarding (first page), Welcome, Sign In, Sign Up, Home, Project Tasks, and Profile. If an element or feature described here does not exist in the code, report it. Do not build new features just to animate them.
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

## Onboarding and auth flow

### Onboarding

First check whether each illustration is a single image or separate layers or widgets. If it is a single image, animate it as one unit. Do not rebuild the artwork. The content inside the illustration is decorative and not interactive. Only page 1 of the 3 indicated pages was reviewed; apply the same pattern to the others.

| Start | Element | Animation |
| --- | --- | --- |
| 0ms | Purple background | Fade in |
| 100ms | Back card (or whole illustration) | Slide up 40px + fade |
| 220ms | Front card, if separate | Slide in from bottom right + scale 0.92 → 1 |
| 450ms | Title | Fade + 16px slide up |
| 530ms | Description | Same as title |
| 600ms | Indicators and buttons | Stagger |

- **Idle:** cards float vertically by 6px over a 3s cycle, in opposite phase if separate. Stop when the page is not visible.
- **Swipe:** tie to the `PageController` value. The illustration moves with parallax; text cross-fades.
- **Page indicator:** the active dash stretches and its color follows the swipe.
- **Next:** tap effect, then animate to the next page in 400ms with `easeInOutCubic`. If the label changes on the last page, use `AnimatedSwitcher`.
- **Skip:** tap effect, then fade through to the existing destination.

### Welcome (Sign In / Sign Up)

- Use the onboarding entrance and idle motion for the illustration.
- Title, description, **Sign In**, then **Sign Up** enter in a stagger.
- If the chart is built from widgets, draw its line left to right (900ms), fade in the area, pop the points in order, then show the "46 hrs" label. If it is part of an image, skip this.
- **Sign In / Sign Up buttons:** tap effect, then `SharedAxisTransition` (vertical).

### Sign In

| Start | Element | Animation |
| --- | --- | --- |
| 0ms | White sheet | Slides up from the bottom, 500ms, `easeOutCubic` |
| 200ms | Title and subtitle | Fade + slide up |
| 300ms | Email, Password, options row | Stagger |
| 480ms | Sign In button | Scale 0.94 → 1 |
| 540ms | Divider, alternative buttons, sign-up link | Fade in with stagger |

### Sign Up

- Logo: scale 0.6 → 1 with `elasticOut`. If the checkmark is a separate vector layer, draw it after the logo appears; otherwise animate the logo as one unit.
- Fields, terms row, button, and sign-in link enter with a 50ms stagger. All content must be visible within 900ms.

### Shared auth interactions

| Event | Animation |
| --- | --- |
| Field focus | Border animates to purple with a soft glow; prefix icon bounces to 1.15 |
| Keyboard opens | Focused field scrolls into view; on Sign In the purple area may shrink |
| Show / hide password | Eye icon cross-fades with a slight scale |
| Checkbox | Pop with `elasticOut`; checkmark draws |
| Phone country selector | Chevron rotates 180° while the picker is open |
| Validation error | Error text expands and fades in; invalid field shakes (6px, 300ms) on submit only, with light haptic |
| Passwords match | Small check appears in Confirm Password, only when it is non-empty and both values match |
| Submit | Button shrinks into a circular loading indicator and ignores repeated taps |
| Success | Spinner becomes a checkmark (400ms), then fade through to the next existing destination |
| Failure | Button restores its width and the existing error message appears |
| Terms not accepted | Terms row shakes if the existing validation blocks submission |

- Loading and success states must follow real auth state. Do not add fake delays; the 400ms success checkmark is the only intentional hold.
- Preserve entered text, focus, autofill, and validation behavior.
- Do not shake or celebrate while the user is still typing.
- Employee ID, Phone, Forgot Password, and the account links get the tap effect only; keep their existing behavior.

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
| Screen transitions | `animations` (`OpenContainer`, `FadeThroughTransition`, `SharedAxisTransition`) |
| Onboarding swipe | `PageView` plus `PageController` |
| Day-completion celebration | `confetti` |

## UI fixes

- Project Tasks: the status bar is white on a light background. Use `SystemUiOverlayStyle.dark` in light theme, and light icons in dark theme.
- Profile: the Logout row is partly hidden behind the + button. Add enough bottom scroll padding.
- Onboarding and Welcome: a white strip appears along the left edge of the purple background in the screenshots. Reproduce it first, and fix it if it appears while the page is at rest.
- Sign In and Sign Up: the primary button shadow looks clipped into a rectangle. Check parent clipping and make the shadow follow the pill shape.
- Sign Up: the "Taskly" wordmark in the logo is very faint. Improve its contrast if the asset allows; otherwise report it.
- Sign Up: Company ID uses the email icon. Use a company or badge icon.
- Sign Up: the phone placeholder "+20 0000 0000 0000" is longer than an Egyptian number. Make the hint match the selected country, without changing validation.

## Questions to report (do not change without approval)

- The logo says "Taskly", but the app says "TaskFlow". Which name is correct?

## Implementation order

1. `AppMotion` tokens and reduced-motion handling
2. Task completion animation
3. Progress rings and day-completion celebration
4. List, search, filter, and delete animations
5. Screen entrances and tap effects
6. Navigation and container transitions
7. Profile interactions
8. Onboarding and Welcome
9. Sign In, Sign Up, and shared auth interactions
10. UI fixes

## Acceptance criteria

- `flutter analyze` reports no new issues, and existing tests pass.
- No entrance or celebration replays on rebuild or tab switch.
- Reduced motion works on all screens, including the onboarding idle float.
- Auth forms work with the keyboard open on a small screen, with no overflow.
- Animations are smooth in profile mode on a physical device. If no device is available, report this as unverified.
- The final report lists changed files, added packages, and any skipped items with reasons.
