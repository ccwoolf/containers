# longhorn-enable-discards

Enables discards (TRIM) on open LUKS volumes named `pvc-*` so that Longhorn's filesystem trim can return freed blocks to the node disk. Run as a privileged pod with `/dev` mounted and the encryption passphrase mounted as a file (default `/crypto/CRYPTO_KEY_VALUE`).

This is a relaxation in security for the convenience of reclaiming disk space. Running this means an adversary can tell how much space inside of an encrypted volume is used/allocated.
