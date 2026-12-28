# amazon-simple-notification-service

An unofficial interface for the Amazon API. Not affiliated with or endorsed by Amazon.

Amazon Simple Notification Service (SNS): checking that Amazon signed a message it delivered.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-interfaces/amazon-simple-notification-service", branch: "main")`
- `.product(name: "Amazon Simple Notification Service", package: "amazon-simple-notification-service")`

## Products

- `Amazon Simple Notification Service` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Left out

- The operations of the Simple Notification Service API (topics, subscriptions, publishing): this package checks the messages the service delivers over HTTP and HTTPS.
- The age of a message and a repeated delivery: a verified message may be an old one sent again. Compare `timestamp`, `id` and `topic` with what you expect.
- Messages in the shape AWS Lambda hands a function (`SigningCertUrl`): deliveries over HTTP and HTTPS are read.

## Notice

An unofficial package. Not affiliated with Amazon.

`Amazon.SimpleNotificationService.Verifier(client:trust:)` takes an `HTTP.Client` and a `TLS.Trust`, such as `TLS.Trust.platform()`. `verify(_:)` fetches the signing certificate only from `sns.<region>.amazonaws.com` over HTTPS (`sns.<region>.amazonaws.com.cn` in China), fetches its issuers from the address the certificate names, checks the chain (RFC 5280) under Amazon's certificate name and then the signature, and keeps the certificates for the next message.
