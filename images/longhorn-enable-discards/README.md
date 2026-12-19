# longhorn-enable-discards

Enables discards (TRIM) on open LUKS volumes named `pvc-*` so that Longhorn's filesystem trim can return freed blocks to the node disk. Run as a DaemonSet with:

- a privileged security context
- the host `/dev` mounted at `/dev`
- the encryption passphrase mounted at `/crypto/CRYPTO_KEY_VALUE`
- the host `/run/cryptsetup` (a `hostPath` of type `DirectoryOrCreate`) mounted at `/run/cryptsetup`, where `cryptsetup` keeps its device locks. Sharing it with the host means these runs are serialised against the cryptsetup calls Longhorn makes on the host

It runs once at startup, then again whenever a device appears in `/dev/mapper`, so new volumes get discards before their first trim. It also runs every `RESYNC_SECONDS` to retry failures and catch missed events.

| Variable | Default | Meaning |
| --- | --- | --- |
| `RESYNC_SECONDS` | `86400` | Longest wait between runs when no devices appear. Retries failed volumes and catches missed events. |
| `SETTLE_SECONDS` | `3` | Quiet period after the last device event before running, so a volume still being set up is not modified mid-attach. |
| `ENABLE_TIMEOUT_SECONDS` | `60` | Maximum time a volume can take to enable trimming. |

This is a relaxation in security for the convenience of reclaiming disk space. Running this means an adversary can tell how much space inside of an encrypted volume is used/allocated.
