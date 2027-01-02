# amazon-simple-notification-service

An unofficial interface for the Amazon API. Not affiliated with or endorsed by Amazon.

Amazon Simple Notification Service (SNS): checking that Amazon signed a message it delivered.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-interfaces/amazon-simple-notification-service", branch: "main")`
- `.product(name: "Amazon Simple Notification Service", package: "amazon-simple-notification-service")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `HTTP` here has the same name as the one of Zewo/zewo, and no alias is known to build both into one app.

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

Module `XML` here has the same name as the one of apple/swift-mmio, and no alias is known to build both into one app.

## Start

`Amazon.SimpleNotificationService.Verifier(client:trust:)` takes an `HTTP.Client` and a `TLS.Trust`, such as `TLS.Trust.platform()`. `verify(_:)` fetches the signing certificate only from `sns.<region>.amazonaws.com` over HTTPS (`sns.<region>.amazonaws.com.cn` in China), fetches its issuers from the address the certificate names, checks the chain (RFC 5280) under Amazon's certificate name and then the signature, and keeps the certificates for the next message.

## Products

- `Amazon Simple Notification Service` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Amazon_Simple_Notification_Service

- `Amazon.SimpleNotificationService` (enum)
- `Amazon.SimpleNotificationService.Certificate` (enum)
- `Amazon.SimpleNotificationService.Certificate.Address` (struct)
- `Amazon.SimpleNotificationService.Message` (struct)
- `Amazon.SimpleNotificationService.Message.Kind` (enum)
- `Amazon.SimpleNotificationService.Message.Timestamp` (struct)
- `Amazon.SimpleNotificationService.Message.Version` (enum)
- `Amazon.SimpleNotificationService.Verifier` (class)
- `Amazon.SimpleNotificationService.Verifier.Error` (enum)

## Left out

- The operations of the Simple Notification Service API (topics, subscriptions, publishing): this package checks the messages the service delivers over HTTP and HTTPS.
- The age of a message and a repeated delivery: a verified message may be an old one sent again. Compare `timestamp`, `id` and `topic` with what you expect.
- Messages in the shape AWS Lambda hands a function (`SigningCertUrl`): deliveries over HTTP and HTTPS are read.

## Notice

An unofficial package. Not affiliated with Amazon.
