# OpenWrt Proxy Guard Enhanced

This document records the changes maintained in
[OpenWrt Proxy Guard Enhanced](https://github.com/xenstar/OpenWrt-Proxy-Guard-Enhanced)
on branch `fix/bounded-hold`. It is separate from the upstream documentation
so future upstream syncs can see exactly what this release adds.

- **Upstream base:** `beezcheyenna/Proxy-Guard` at `7c61bc0` (Proxy Guard 1.0.2)
- **Repository:** `xenstar/OpenWrt-Proxy-Guard-Enhanced`
- **Branch:** `fix/bounded-hold`
- **Last updated:** 2026-12-16

## The problem this fork solves

Upstream Proxy Guard blocks protected devices when PassWall or PassWall2 fails, which stops direct leaks. During a real outage that also means a stuck recovery can block traffic without a time limit, and stopping PassWall blocks direct sessions such as remote desktop or SSH even when those destinations never needed the proxy. This version adds opt-in bounded holds, a leased direct-only path during a PassWall hold, and verified split retention across unchanged-config PassWall restarts. Proxied traffic still stays blocked, and configuration or Guard scope edits still fail closed.

## Feature difference: upstream vs OpenWrt Proxy Guard Enhanced

Every feature in this table exists only in OpenWrt Proxy Guard Enhanced. The main Proxy Guard 1.0.2 release does not include any of them.

| Feature | Main Proxy Guard 1.0.2 | OpenWrt Proxy Guard Enhanced | What it does |
|---|---|---|---|
| Bounded recovery hold (`fast_hold_enabled`) | ❌ No | ✅ Yes | Caps how long a failed proxy can block protected devices; releases traffic at the limit until a fresh probe succeeds. |
| Configurable hold limit (`fast_hold_seconds`) | ❌ No | ✅ Yes (default 300s, range 10-86400s) | Sets the maximum hold duration for bounded recovery hold. |
| Direct-only outage hold (`passwall_direct_hold`) | ❌ No | ✅ Yes (opt-in) | Keeps destinations classified as direct reachable during a PassWall outage while proxied and unclassified traffic stay blocked. |
| Foreign-only outage hold (`passwall_foreign_hold`) | ❌ No | ✅ Yes (opt-in) | During an outage hold, keeps verified direct destinations plus Chinese IPv4/IPv6 ranges from PassWall's installed `chnroute`/`chnroute6` files reachable while other forwarded traffic stays blocked. |
| Leased interface safety (`direct_hold_ifaces`) | ❌ No | ✅ Yes | Renews a 6-second lease while the guard runs; the direct path expires automatically if the guard stops renewing it. |
| Verified split preservation across PassWall stop/restart | ❌ No (flushes split) | ✅ Yes | Keeps the verified split across native PassWall table churn when PassWall configuration and Guard scope are unchanged. |
| Separate native and Guard scope tokens | ❌ No (single scope token) | ✅ Yes (`pw-native-change` + `pw-scope-change`) | PassWall restarts preserve the split; Guard scope and PassWall config edits still fail closed. |
| Upgrade-safe hold policy | ❌ No | ✅ Yes (policy schema 4, path schema 3) | Installs the full hold policy once on upgrade and keeps hold-open elements out of the policy fingerprint. |
| Proxy-only local PassWall jump support | ❌ No | ✅ Yes | Proof and verdict checks accept proxy-only local PassWall jumps. |
| LuCI control, config schema, defaults, and translations | ❌ No | ✅ Yes (en/fa/ja/ru/zh-cn) | Enables and documents the direct-hold and foreign-hold options in the Proxy Guard overview. |
| LF-normalized IPK text payloads | ❌ No (uses checkout line endings) | ✅ Yes | Prevents CRLF line endings from breaking `fw4` on OpenWrt. |
| Local build helper (`tools/build_local.py`) | ❌ No | ✅ Yes | Builds an IPK from the precompiled translation catalogs. |
| Added hold, scope, and watcher tests | ❌ No (upstream suite only) | ✅ Yes | Covers bounded hold, direct/foreign hold, split preservation, and watcher ownership. |

## 1. Bounded recovery hold

Committed before the working changes in this branch:

- `d7ccb24` - add an opt-in maximum hold to fast-state so protection cannot block forever
- `590ca1d` - pass bounded hold settings to the fast watcher
- `1e8bebe` - release the full probe gate at the hold limit
- `77c490c` - install the hold-open policy on upgrade
- `3e7a890` - exclude hold-open elements from the policy fingerprint
- `1949993` - accept proxy-only local PassWall jumps in proof and verdict checks
- `a11e843` - preserve direct traffic during PassWall outage holds
- `7404557` - initial fork documentation

## 2. Direct-only outage hold for PassWall / PassWall2

New opt-in option: `proxy_guard.main.passwall_direct_hold` (default `0` / off).

When enabled and Proxy Guard has blocked the router during a PassWall outage,
the fast watcher leases the protected interfaces into a short-lived
`direct_hold_ifaces` set. The lease is renewed while the hold is active. The
new `direct_hold` nftables prerouting hook (priority `-160`, before PassWall)
then runs only traffic arriving on those leased interfaces through the last
verified split policy:

- destinations classified as direct by the verified PassWall split are accepted;
- proxy destinations and unclassified traffic remain dropped;
- DNS is left to the normal protection policy;
- replies belonging to the lease are accepted by a matching output rule;
- the lease expires on its own if the guard stops renewing it.

This keeps direct connections such as remote-desktop sessions alive during a
PassWall hold without turning the guard into an open firewall.

### Main changes

- Configuration: `passwall_direct_hold` added to the UCI config defaults,
  schema validation, LuCI overview checkbox, and en/fa/ja/ru/zh-cn catalogs.
- Core: installs `direct_hold_ifaces` in `proxy_guard`, adds the leased
  direct-hold rules and safety releases before the normal gate.
- Fast watcher: leases `c.interfaces` while the gate is closed and direct hold
  is armed, clears the lease when healthy, and releases the lease at the hold
  limit.
- PassWall path: adds `direct_hold`, `hold_gate4/6`, `hold4/6` chains and
  the path copy of `direct_hold_ifaces`; bumps the policy schema to `4` and
  PassWall path schema to `2`.
- Proof/scope checks: treats the direct-hold chains and set as part of the
  permanent private path scope and verifies their exact shape before a split
  policy is considered ready.
- Worker: publishes `direct_hold` to the fast watcher through the fast config
  and clears the new runtime files during reset/cleanup.

## 2a. Foreign-only outage hold (optional)

In PassWall global (proxy-all) mode, PassWall's verified split classifies
nearly every destination as proxied, so `passwall_direct_hold` alone keeps
the hold effectively block-all. That remains the default.

New opt-in option: `proxy_guard.main.passwall_foreign_hold` (default `0` / off).
When enabled, while the fast watcher has leased `direct_hold_ifaces` during an
outage hold, the private `proxy_guard_path` policy also accepts:

- destinations in `@domestic4` / `@domestic6` from PassWall's installed
  `chnroute` / `chnroute6` files (PassWall2 rules directory preferred, with
  PassWall fallback); and
- the existing verified direct split destinations.

The domestic rules require the active `@direct_hold_ifaces` lease in
`gate4/6` and `hold_gate4/6`, so they have no effect when the guard is healthy,
when the option is off, or after the 6-second lease expires. Other forwarded
TCP/UDP traffic stays dropped; ICMP, external DNS and local proxy ports keep
their existing rules.

Implementation:

- `core.lua`, `config-schema.lua`, default UCI files and LuCI `overview.js`
  add `passwall_foreign_hold` (plus en/zh-cn/ja/ru/fa translations).
- `passwall-path.lua` declares `domestic4/6` interval sets with auto-merge,
  adds the `domestic_hold` accept rules, validates/deduplicates file lines
  through `core.cidr` (capped at 65536 per family), and loads them with the
  install transaction rather than the size-limited persistent fw4 include.
- `worker.lua` publishes `passwall_foreign_hold` and arms `direct_hold` when
  either hold option is enabled with a verified PassWall path; enables the
  loader only for `passwall_foreign_hold`; and bumps the path policy schema
  to `3` so existing installs rebuild the private path layout.
- `passwall-proof.uc` validates the new sets and rule counts; path
  reconciliation preserves the domestic sets and rejects name conflicts.
- `passwall_direct_hold` remains observation-only in the policy stamp;
  toggling `passwall_foreign_hold` changes the stamp so the path ranges are
  loaded or cleared.

## 3. Preserve the verified split during a PassWall stop/restart

During testing, stopping PassWall deleted its nftables table and invalidated
the sole scope token. Proxy Guard then flushed `split4/split6`, leaving the
direct-hold hook with nothing to accept. Direct traffic was dropped until
PassWall recovered.

The fix separates two conditions:

- `pw-native-change` - PassWall's own nftables table/chain churn. This triggers
  a fresh audit but does **not** invalidate the preserved split.
- `pw-scope-change` - Proxy Guard's own permanent scope. Changes here still
  force a fail-closed flush.

`passwall-hold.uc` now checks the stored Guard scope when deciding whether the
last verified split can be preserved. The decision records both the combined
scope token and the Guard-only `guard_scope`. Preservation still requires:

- direct hold is enabled;
- the PassWall configuration identity is unchanged;
- epoch, family and control generation are unchanged;
- the Guard scope is unchanged;
- the previous decision was not already flushed.

On a configuration edit, Guard scope change, or non-preservable failure, the
split is still flushed and the router fails closed. Both tokens are removed by
`firewall-sync.uc` and `worker.lua` cleanup paths.

## 4. Build and packaging fixes

- `tools/build_ipk.py` normalizes text package payloads to LF before building
  the IPK. This prevents CRLF line endings in files such as
  `20-proxy-guard.nft` or shell fragments from breaking `fw4` on the router.
- `tools/build_local.py` builds the IPK from the precompiled translation
  catalogs without requiring `po2lmo`.

## 5. Tests and verification

Added or updated tests:

- `tests/passwall_hold_test.uc` - configuration identity, control/epoch/family
  and Guard-scope preservation assertions, including native-generation churn
  versus changed Guard scope.
- `tests/core_test.lua`, `tests/fast_config_test.lua`,
  `tests/fast_state_test.uc`, `tests/nft_inventory_fallback_test.lua`,
  `tests/passwall_proof_test.uc` - direct-hold policy, config publishing,
  bounded hold, and scope assertions.

Verified on the router on 2026-12-16:

| Check | Result |
|---|---|
| Unit suites on router | all passing: core 230, fast-config, inventory 30, hold 15, proof 47, verdict 48, PassWall2 verdict 53, fast-state 398, reconcile 83, watcher ownership 32 |
| Hold while PassWall stopped | `split4` retained 10 rules; decision `closed=true, preserved=true` |
| Direct traffic from PC during hold | `https://223.5.5.5` returned 404 in 0.19s |
| Proxied traffic from PC during hold | `https://www.google.com` timed out after 3s |
| Recovery | PassWall back with 4 xray processes; Guard `healthy`; final direct 404 and proxied 200 |
| Router config after test | `enabled=1`, `mode=guard`, `passwall_direct_hold=1` |

Verified for the foreign-only hold change on 2026-12-16 (isolated source copy on
the router; live router configuration unchanged):

| Check | Result |
|---|---|
| Unit suites on router | all passing: core 244, fast-config, proof 51, hold 15, verdict 48, PassWall2 verdict 53, REDIRECT 17, runtime profile 15, lock 9, fast-state 399, reconcile 83, inventory 30, rule-wait 26, runtime-binding 12 |
| Default/off behavior | both hold options stay off with a verified path; omitted `direct_hold` never leases path interfaces; option-off clears both domestic sets; missing or unusable chnroute files load nothing |
| Path policy schema | policy stamp requires schema 4 plus path schema 3 only when a verified PassWall path exists; proof rejects a missing gate or hold rule |
| Real chnroute files on router | IPv4 4314/4314 lines (67,173 bytes) and IPv6 2132/2132 lines (37,337 bytes) accepted; `domestic()` output 111,134 bytes in 0.075 s |
| Full domestic set transaction | `nft -c -f` passed; isolated unhooked temporary table `pg_fh_validation` applied the 111,342-byte script and was deleted cleanly |
| Schema-3 upgrade replay | isolated unhooked table `pg_fh_upgrade_check`: legacy layout without domestic sets/rules upgraded in place atomically; 4 domestic-hold rules, both sets loaded (domestic4 set 71,426 bytes, domestic6 set 52,799 bytes), lease initially empty, 1s test lease armed then expired, option-off transaction flushed both sets, temporary table removed |
| Live router | no Guard or PassWall configuration change, no service restart, no routes or hooks altered |

## 6. Operational notes and limits

- Direct hold is opt-in and stays off by default; foreign-only holds are also opt-in and keep the existing block-all behavior when off.
- Bounded hold is opt-in and stays off by default.
- If PassWall's configuration or Proxy Guard's scope changes while PassWall is
  unavailable, the split is flushed to fail closed; the preserved path is only
  for unchanged-configuration outages.
- During the hold, DNS may be unavailable because PassWall/DNS services are
  down; test with literal IPs or cached DNS if validating recovery.
- Only traffic that actually crosses the router is protected.
- The deployed router files have backups under
  `/root/backups/fix-native-scope-20261216/`.
