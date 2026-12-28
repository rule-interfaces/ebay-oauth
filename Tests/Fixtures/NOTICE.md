# Notice

`Example.swift` in `Tests/Ebay OAuth Signature Tests` holds test values of eBay's own
open-source repository https://github.com/eBay/digital-signature-verification-ebay-api,
commit 19545f91aa2b370bf833b8998a2670b25e651cf7, read on 28 December 2026: the two test
keys (which are those of RFC 9421, appendix B.1), their two values of
`x-ebay-signature-key`, and the signed example request. Source files: `README.md` and
`src/test/java/com/ebay/signaturevalidation/ApplicationTests.java`.

Copyright 2022 eBay Inc. Licensed under the Apache License, Version 2.0; its text is in
`LICENSE.md` beside this file. Changed: the keys stand without their PEM armour and line
breaks, and the values are written as Swift text. The keys are test keys and open no account.
