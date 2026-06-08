# BDD Studio

BDD Studio is a macOS app built with Xcode 15.0 and targeted at macOS 14.0.
This checkout is on Linux, so `xcodebuild` cannot run here; the build scripts
below are meant for a Mac with Xcode installed.

## Baseline

- Xcode baseline: 15.0
- macOS deployment target: 14.0
- Marketing version: 0.1.0

## Build

```bash
./scripts/build.sh
```

## Test

```bash
./scripts/test.sh
```

## Package

`scripts/package.sh` currently creates an Xcode archive for later signing and
notarization steps. It does not produce a finished distributable yet.

```bash
./scripts/package.sh
```

## Release

Signing, notarized release packaging, and published release automation are
implemented in later tasks. For now, use the build, test, and archive scripts
on macOS to verify the project baseline.

## Contributing

- Keep changes focused and preserve the current scaffold unless a task asks for
  a wider edit.
- Run the build, test, and archive scripts on macOS before opening a change
  that touches project settings or release wiring.
- Do not commit Xcode user data, derived data, or build outputs.

## License

BDD Studio is distributed under the terms of the MIT License.
