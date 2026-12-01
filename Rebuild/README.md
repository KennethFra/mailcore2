# Building the MailCore 2 binary package

On an Apple silicon Mac with Xcode selected, run:

```sh
bash Rebuild/build.sh
cp Rebuild/output/MailCore2.xcframework.zip bin/MailCore2.xcframework.zip
```

The release archive contains arm64 for iOS 15 and later, arm64 and x86_64 for iOS Simulator, and x86_64 for macOS 10.10 and later. Every slice builds MailCore from the upstream revision matching the original framework headers, using this fork's `src/core/basetypes/MCString.cpp` for the HTML encoder.

The arm64 simulator requires source builds of ctemplate, tidy, Cyrus SASL, and libetpan. Other slices use the corresponding upstream dependency archives, verified by SHA-256. Licenses for the bundled libraries are in `Notices/`.

The `MailCoreRenderingTests` package tests exercise the public MIME renderer in the packaged binary. From the package root, run the simulator test using an installed destination, for example:

```sh
xcodebuild -scheme MailCore2 -destination 'platform=iOS Simulator,id=<simulator-udid>' test
```

On a physical iPad, add the same XCTest source to an application-hosted test target that links the packaged framework. Xcode requires a host application for device tests.
