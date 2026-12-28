import Amazon_Simple_Notification_Service
import Testing

@Suite struct `Amazon.SimpleNotificationService.Certificate.Address Tests` {

    @Test(arguments: [
        ("https://sns.eu-west-1.amazonaws.com/SimpleNotificationService-a.pem", "eu-west-1"),
        ("https://sns.us-gov-west-1.amazonaws.com/a.pem", "us-gov-west-1"),
        ("https://sns.cn-north-1.amazonaws.com.cn/a.pem", "cn-north-1"),
    ])
    func `an address on a host of Amazon's own service is taken`(address: String, region: String) {
        #expect(Amazon.SimpleNotificationService.Certificate.Address(address)?.region == region)
    }

    @Test(arguments: [
        "http://sns.eu-west-1.amazonaws.com/a.pem",
        "https://sns.eu-west-1.amazonaws.com.invalid/a.pem",
        "https://sns.amazonaws.com/a.pem",
        "https://s3.eu-west-1.amazonaws.com/a.pem",
        "https://sns.s3.eu-west-1.amazonaws.com/a.pem",
        "https://sns.eu-west-1.amazonaws.com@invalid.example/a.pem",
        "https://user@sns.eu-west-1.amazonaws.com/a.pem",
        "https://sns.eu-west-1.amazonaws.com:8443/a.pem",
        "https://sns.eu-west-1.amazonaws.com/a.pem?x=.pem",
        "https://sns.eu-west-1.amazonaws.com/a.pem#x",
        "https://sns.eu-west-1.amazonaws.com/../a.txt",
        "https://sns.eu-west-1.amazonaws.com\\@invalid.example/a.pem",
        "https://sns.eu-west-1.amazonaws.com.cn/a.pem",
        "https://sns.cn-north-1.amazonaws.com/a.pem",
        "https://SNS.EU-WEST-1.amazonaws.com/a.pem",
        "",
    ])
    func `every other address is refused`(address: String) {
        #expect(Amazon.SimpleNotificationService.Certificate.Address(address) == nil)
    }
}
