# ebay-oauth

An unofficial interface for the eBay API. Not affiliated with or endorsed by eBay.

Sign in to eBay's APIs and sign their requests, in Swift.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-interfaces/ebay-oauth", branch: "main")`
- `.product(name: "Ebay OAuth", package: "ebay-oauth")`
- `.product(name: "Ebay OAuth Signature", package: "ebay-oauth")`, which needs `traits: ["Signature"]` on the `.package` line
- `.product(name: "Ebay OAuth Test Support", package: "ebay-oauth")`

## Products

- `Ebay OAuth` (library)
- `Ebay OAuth Signature` (library)
- `Ebay OAuth Test Support` (library)

## Traits

- `Signature`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Left out

- No call of this package spends or moves money.
- Making a signing key and its `x-ebay-signature-key` value: that is eBay's Key Management API. `Ebay.OAuth.Signer` takes both as values.
- Which calls eBay wants signed: the package that makes the call says so, by sending it through `client.signed(by:wall:where:)`, whose last argument chooses among the calls of one client.
- A narrower scope on a refresh: a refreshed token has the scopes the user consented to.
- eBay's sign-in with an identity token (`id_token`).

## Notice

- The tests hold test keys and a signed example of https://github.com/eBay/digital-signature-verification-ebay-api, commit 19545f91aa2b370bf833b8998a2670b25e651cf7, Copyright 2022 eBay Inc., Apache License 2.0. `Tests/Fixtures/NOTICE.md` says which, and `Tests/Fixtures/LICENSE.md` holds the licence.
