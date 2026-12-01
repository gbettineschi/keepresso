# Personal build on current upstream

This branch is a personal-use build, not an official release or a download for other users. The upstream project and branding remain owned by their respective authors. No installer or signed app is published by this branch.

Reviewed upstream: `6f02fb19c8d73af90192e6f5a952b8062e7b46c0`, 1 December 2026. Previous personal build: `0225ab4e71f174840d7b10e99c1a6e980c9f5b73`.

The goal is to preserve the original use cases with the least native custom code. Stock behavior, settings and UI are used when equivalent. The installed apps are not changed by preparing this branch.

## Every native PR

| PR | Current upstream result | Personal-build decision and reason |
| --- | --- | --- |
| [38](https://github.com/gyorgysh/keepresso/pull/38) | Closed, not merged. | Do not restore the broad DarkWake admission block. The companion now reads current kernel wake capabilities itself, so the remaining native wake-status extension is also unnecessary. Explicit automation and native safety checks retain upstream behavior. |
| [39](https://github.com/gyorgysh/keepresso/pull/39) | Merged, with revisions, as `8c163fe`. | Use upstream invalidation of caches and in-flight reads at sleep/wake. Do not replay the older owner implementation. This fixes stale post-sleep process evidence, not every possible real CPU peak. |
| [40](https://github.com/gyorgysh/keepresso/pull/40) | Closed, not merged. | Drop the CPU opt-out. Upstream `59daee6` fixes the demonstrated repeated-sample mechanism and preserves authoritative idle hook evidence. Fresh CPU fallback remains a deliberate stock capability. No evidence currently establishes a need for a strict evidence-only policy. |
| [41](https://github.com/gyorgysh/keepresso/pull/41) | Closed, not merged. | Drop the single-switch implementation. The saved settings already enable stock session-scoped closed-display mode and hide the persistent menu control. Stock Preferences still offers persistent mode and the stock label is retained. |
| [42](https://github.com/gyorgysh/keepresso/pull/42) | Closed on 1 December pending visual evidence. | Retain the stable-width mode selector provisionally for the owner's reported UI issue. The replacement passed 12 fresh hosted updates, label changes, enabled-state checks and action/binding validation. Those tests validate the replacement, not a before/after reproduction of flicker on current stock. The maintainer reasonably requests screenshots and OS/reproduction details before considering its AppKit wrapper. |
| [43](https://github.com/gyorgysh/keepresso/pull/43) | Closed pending use-case discussion in [54](https://github.com/gyorgysh/keepresso/issues/54). | Retain optional Return to Automatic when timer ends and its independent movable, hideable and pinnable menu item. Normal late expiry hands off on the next tick without waking the Mac or replaying an end action. Explicit Stop and expiry during a safety pause do not hand off. Configured end actions take precedence. |
| [44](https://github.com/gyorgysh/keepresso/pull/44) | Open. | Retain active brew ownership and start metadata. Current companion unattended reminders need the start time, and exact ownership is needed to stop indefinite manual sessions reliably. |
| [45](https://github.com/gyorgysh/keepresso/pull/45) | Closed as a product-scope decision. | Retain the personal Critical policy: stop the session's own brewing assertions at either lid state, latch through Serious or unavailable readings, recover at Fair/Nominal. It checks starts and the normal one-second ticker. It does not stop hot workloads, force sleep or replace macOS thermal protection. |
| [46](https://github.com/gyorgysh/keepresso/pull/46) | Merged, expanded, as `0814aaa`. | Use the maintainer's stronger cooldown, missing-reading, configuration-edit, combined-safety and fan-operation behavior. Do not replay the old owner cooldown/fan implementation. |
| [47](https://github.com/gyorgysh/keepresso/pull/47) | Open; concrete companion use case supplied. | Retain process-bound, expiring, same-user, one-use mode requests and matching acknowledgements. Stock commands cannot switch trigger mode. The current companion's Accessibility fallback is restricted to native 1.27.0, so it is not an equivalent path on 1.30.0. |
| [48](https://github.com/gyorgysh/keepresso/pull/48) | Closed over API scope. | Retain best-effort last-input reporting for the current unattended reminder. Raw HID idle alone includes Keepresso's simulated input. This is an estimate, not proof of physical input or a user activity history. A narrower future API describing Keepresso's own synthetic input could be discussed separately. |
| [49](https://github.com/gyorgysh/keepresso/pull/49) | Closed, not merged. | Retain the shared public ProcessInfo thermal scale and pressure-based optional guard. Stock guard sampling still differs. Legacy degree configurations normalize to Serious while retaining dwell/actions. Existing fan diagnostics remain. This is a personal product choice, not a claim that upstream's sensor options are broken. |
| [50](https://github.com/gyorgysh/keepresso/pull/50) | Open. | Retain thermal guard/pause metadata and the four-second active-response heartbeat. The companion can already read public pressure, but needs native information to know whether Keepresso is responding. Active response follows the actual pause latch through Serious/unknown. |
| [51](https://github.com/gyorgysh/keepresso/pull/51) | Merged, expanded, as `df3a088`. | Use upstream serialized scoped-hold acquisition/release, current-demand checks and retries. Also preserve `f8c0ad4` / PR57, which repairs a dropped hold while its owner is still active. |
| [53](https://github.com/gyorgysh/keepresso/pull/53) | Closed, replaced by `6f02fb1`. | Drop the custom battery-notification implementation. Stock Notifications now includes Paused on low battery, using the same stored notifyOnBatteryPause key, and keeps the safety pause active when silenced. |

## Remaining atomic topics and scope

There are eight retained native topics, matching three currently open and five closed PRs. This is not a request to reopen closed work automatically. The selector topic remains provisional until visual comparison establishes its benefit on current stock.

| Topic | Current PR | Assessment |
| --- | --- | --- |
| Stable selector width | 42, closed | Small candidate UI fix. Hosted-control checks pass, but before/after visual evidence and a current-stock reproduction are still needed; do not resubmit it as an established upstream defect. |
| Timer to Automatic handoff | 43, closed; issue54 open | Plausible native workflow. Agree sleep, safety and end-action behavior before a new PR. |
| Brew ownership/start status | 44, open | Small read-only integration extension within session status. |
| Mandatory Critical cutoff | 45, closed | Personal safety policy; upstream's stated scope differs. Keep local unless that decision changes. |
| Same-user trigger-mode command | 47, open | Local automation capability with a concrete consumer and explicit request validation. |
| Estimated input status | 48, closed | Companion need is concrete, but the maintainer rejected user-activity API scope. Discuss a narrower synthetic-input interface before proposing more code. |
| Public thermal scale | 49, closed | A consistent personal scale/UI choice with a broader product tradeoff. Keep local for now. |
| Guard/pause status | 50, open | Small read-only status extension, independent of the mandatory cutoff policy. |

The companion wake adaptation is a separate small companion change, not a ninth native PR. The owner updater stays disabled and build number 48 is local packaging metadata, not an upstream feature proposal.

## Integration constraints

- Keep upstream detector/cache code, the 15-second observation wait bound, current fan orchestration, helper engine and scoped-hold controller.
- Do not replay the old aggregate owner merge or reintroduce the broad wake gate.
- The older owner per-rule observation refinements are not copied wholesale: they removed the newer bounded-failure policy. A delay of an independent OR rule during pending process evidence remains a separately testable follow-up, not evidence that the original broad wake gate is needed.
- A late timer expiry after ordinary sleep restores Automatic only when the app next reconciles. It does not wake the machine. An expiry across a safety pause does not restore Automatic or replay an end action.
- Menu migration inherits the visible manual controls' section, so moving those controls and hiding the original manual section cannot hide the new handoff row.
- Unattended reminders require both brew-start and adjusted-input metadata in the current companion. Removing one silently removes that feature.
- The companion wake-reading update must accompany installation of this native branch, because the previously installed companion requires the removed native wake field.

## Validation and release boundary

The reviewed candidate passed 1,354 core tests plus eight separately scheduled XPC tests, an unsigned macOS app build, the hosted selector check, thermal status-writer assertions, localization for 15 languages and version/location metadata checks. Late timer and moved-menu migration regressions were reproduced before correction.

Tests inject power and thermal inputs. No physical thermal transition, sleep request or installation was performed. The unsigned test app is archived locally, not published as a release. Installing a changed native binary still requires the separate owner update procedure and real helper verification; the existing app/helper and phone pairing remain untouched.

Investigation, implementation, review and writing were performed by LLMs under the owner's instructions.
