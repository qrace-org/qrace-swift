# Contributing

Issues are welcome in this repository. Pull requests from the general public are not accepted yet.

The code is developed in [qrace](https://github.com/qrace-org/qrace), which has this package, the Rust libraries under it and the
packages of the other languages. Each release of qrace writes all files here, so a change made here would be lost with the next
one.

| To change | Go to |
| --- | --- |
| `Sources/QraceSDK` | [`qrace-sdk/bindings/swift`](https://github.com/qrace-org/qrace/tree/main/qrace-sdk/bindings/swift) |
| `Sources/QraceControl` | [`qrace-control/bindings/swift`](https://github.com/qrace-org/qrace/tree/main/qrace-control/bindings/swift) |
| `Sources/QraceTuner` | [`qrace-tuner/bindings/swift`](https://github.com/qrace-org/qrace/tree/main/qrace-tuner/bindings/swift) |
| `docs` | The page that is named in the first line of each |
| Anything else | [`tools/release/swift`](https://github.com/qrace-org/qrace/tree/main/tools/release/swift) |

[qrace's CONTRIBUTING.md](https://github.com/qrace-org/qrace/blob/main/CONTRIBUTING.md) says how to build and test it.

## Layout

| Folder | What is in it |
| --- | --- |
| `Sources` | The products, one folder for each component of qrace, with its generated layer over the C library |
| `docs` | The guides and the reference |
| `Examples` | Programs, and in `data` the files that they read |
| `Tests` | A test of each product |

The C libraries are files of [qrace's releases](https://github.com/qrace-org/qrace/releases), which `Package.swift` names.

## Tests

```shell
swift test
swift build --package-path Examples
```

The tests use each product once, the instruments and the chip being simulated. The unit tests are in qrace, and pass before each
release.
