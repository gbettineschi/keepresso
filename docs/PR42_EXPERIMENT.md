# Selector sizing experiment

This branch contains the selector-only change from PR42 as cherry-pick `5dfab7c`, on top of central owner commit `f29218b`. The original PR commit was `c234a18`. The central branch `owner/minimal-2026-12-01` uses the exact stock selector expression.

The experiment changes only `MenuBarContent.modeSwitch` and adds `KeepAwakeModePicker.swift`. Session, trigger, power and thermal code is identical between the two branches. The cherry-pick is the reusable source change; this document is separate from it. Existing upstream PR branches are unchanged.

## What changed

The original patch replaces SwiftUI's segmented Picker with an AppKit NSSegmentedControl. It explicitly gives both segments the width of the longer localized label plus padding, caps fitting width to the available space, and avoids redundant selection/tint writes. It does not change mode-switch semantics or background timers.

The old report and apparent improvement motivated this patch, but do not establish its cause. Current isolated before/after runs did not reproduce stock flicker. Both native controls reported equal-fill distribution and stable bounds. Those runs also logged inactive windows, so they cannot settle full-menu behavior.

## Controlled comparison

Build both branches from the same upstream base and otherwise identical settings. Regenerate the ignored Xcode project before each build. Use the existing installation path and normal increasing-build-number/signing/helper checks for any approved trial. Do not run two native Keepresso copies or their registered helper installations together. No app is installed by creating these source branches.

For a real-menu reproduction, keep OS, theme, menu layout/width and display arrangement constant. Record the source revision, window activation, screen identity/readability scale, selection and the on-screen selector bounds alongside the video. Distinguish a spontaneous resize while selection is unchanged from a selection animation or a whole-panel scale change.

If the stock selector reproduces the issue and this change removes it, retain the matched evidence before revisiting PR42 with the maintainer. If stock does not reproduce it, leave central on stock; a passing replacement-control test is not proof of the original bug. Any new cause should be addressed with the smallest suitable fix rather than assuming this wrapper is required.

## Checks

The central app compiles after restoring stock. This experiment's production sources match the previously tested owner source before extraction. A fresh hosted-control check passed twelve updates, changed labels, enabled state, selection and native target/action binding.

Investigation, implementation, review and writing were performed by LLMs under the owner's instructions.
