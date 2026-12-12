# GenFw static Linux builds

Automated, statically linked (musl) builds of edk2's `GenFw` tool from
[tianocore/edk2](https://github.com/tianocore/edk2) master, for Linux hosts:

- x86_64
- aarch64
- riscv64

The binaries have no runtime dependencies and run on any Linux distribution.

## How it works

[`.github/workflows/build.yml`](.github/workflows/build.yml):

1. **resolve** finds the current edk2 `master` commit, so every arch builds
   the same source, and checks whether a release for it already exists.
2. **build** sparse-fetches that commit (`BaseTools/Source/C` and
   `MdePkg/Include` only) and runs [`build.sh`](build.sh) inside an Alpine
   container of the target architecture: native runners for x86_64 and
   aarch64, QEMU user emulation for riscv64. Alpine's gcc links against musl,
   and `-static` gives a static-pie executable.
3. **release** (pushes to `master`, daily schedule, manual runs) publishes a
   GitHub release tagged `edk2-<commit>` with the three binaries, `SHA256SUMS`
   and edk2's license. Scheduled runs are skipped when edk2 has not moved.

## Building locally

With Docker or Podman (and `qemu-user-static` for foreign arches):

```sh
git clone --depth 1 --filter=blob:none --sparse https://github.com/tianocore/edk2.git
git -C edk2 sparse-checkout set BaseTools/Source/C MdePkg/Include
docker run --rm --platform linux/riscv64 -v "$PWD:/work" -w /work alpine:3.25 sh ./build.sh edk2 dist/GenFw-linux-riscv64
```

Run `git -C edk2 clean -fdx` between arches, since edk2 builds in-tree.

## License

The build scripts here are trivial; GenFw itself is licensed under
BSD-2-Clause-Patent by the edk2 project.
