import Amazon_Simple_Notification_Service
import JSON
import Testing

@Suite struct `Amazon.SimpleNotificationService.Message.signed Tests` {

    @Test
    func `a notification signs its members in order, its subject only where it has one`() {
        #expect(
            Invented.notification().signed
                == "Message\ntwo\nlines\nMessageId\n00000000-0000-0000-0000-000000000001\nSubject\nInvented\n"
                + "Timestamp\n2030-01-01T00:00:00.000Z\nTopicArn\narn:aws:sns:eu-west-1:000000000000:invented\nType\nNotification\n"
        )
        #expect(Invented.notification(subject: nil).signed?.contains("Subject") == false)
    }

    @Test(arguments: [Amazon.SimpleNotificationService.Message.Kind.subscriptionConfirmation, .unsubscribeConfirmation])
    func `a confirmation signs its address and its token`(kind: Amazon.SimpleNotificationService.Message.Kind) {
        #expect(
            Invented.confirmation(kind).signed
                == "Message\nConfirm\nMessageId\n00000000-0000-0000-0000-000000000002\n"
                + "SubscribeURL\nhttps://sns.eu-west-1.amazonaws.com/?Action=ConfirmSubscription\n"
                + "Timestamp\n2030-01-01T00:00:00.000Z\nToken\ninvented-token\n"
                + "TopicArn\narn:aws:sns:eu-west-1:000000000000:invented\nType\n\(kind.rawValue)\n"
        )
    }

    @Test
    func `a missing token or a line break in a member signs nothing`() {
        var untold = Invented.confirmation(.subscriptionConfirmation)
        untold.token = nil
        #expect(untold.signed == nil)
        var split = Invented.notification()
        split.topic += "\nType\nNotification"
        #expect(split.signed == nil)
    }

    @Test
    func `a delivery of an unknown type or signature version is not read`() {
        for (type, version) in [("Other", "1"), ("Notification", "3")] {
            #expect(throws: JSON.Error.self) {
                try Amazon.SimpleNotificationService.Message.coder.parse(
                    #"{"Type":"\#(type)","MessageId":"1","TopicArn":"a","Message":"m","Timestamp":"t","SignatureVersion":"\#(version)","Signature":"s","SigningCertURL":"u"}"#
                )
            }
        }
    }

    @Test
    func `the body of a delivery is read, and members it does not sign are passed over`() throws {
        let message = try Amazon.SimpleNotificationService.Message.coder.parse(
            #"{"Type":"Notification","MessageId":"1","TopicArn":"a","Message":"m","Timestamp":"t","SignatureVersion":"1","Signature":"s","SigningCertURL":"u","UnsubscribeURL":"v","MessageAttributes":{"k":{"Type":"String","Value":"x"}}}"#
        )
        #expect(message.kind == .notification)
        #expect(message.certificate == "u")
        #expect(message.subject == nil)
        #expect(message.unsubscribe == "v")
    }
}
