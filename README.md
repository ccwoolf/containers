# containers

Minimal container images built with Nix and published to `ghcr.io/ccwoolf/<image>`.

## Layout

- `images/<name>/default.nix` returns a `dockerTools` image.
- `flake.lock` pins nixpkg versions.

The flake discovers every directory under `images/` and exposes them as `packages.x86_64-linux.<name>`.

## Building

```sh
nix build .#<name>
podman load -i result
```

## Releasing

Merges to main triggers CI that builds and pushes each image. Image tags are mutable so dependency updates doesn't require bumping any tags. Tags are semver style so auto updaters like Renovate can track and pin them for you.

Builds are reproducible so the same `flake.lock` and inputs create exactly the same image.

## Status and support

These images exist for my own use. They are published publicly in case they are useful, but mainly because it's convenient for my uses.

There is no support, no stability guarantee, no security response, and no commitment to keep any image, tag, or version working or available. Only the latest build is maintained. Use at your own risk.

You have been warned.

## Licence

[MIT](LICENSE). Provided as is, without warranty of any kind.
