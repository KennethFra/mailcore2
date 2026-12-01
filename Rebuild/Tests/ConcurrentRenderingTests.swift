import Foundation
import MailCore
import XCTest

final class ConcurrentRenderingTests: XCTestCase {
    func testConcurrentRendersPreserveEachMessageBody() throws {
        let fixtures = try (0..<8).map { index in
            // One long line crosses several of the encoder's 2,000-byte buffer boundaries.
            let text = String(repeating: "fixture-\(index)-<&>", count: 1_000)
            let escaped = String(repeating: "fixture-\(index)-&lt;&amp;&gt;", count: 1_000)
            let message = [
                "From: sender@example.test",
                "To: reader@example.test",
                "Date: Thu, 05 Nov 2026 12:00:00 +0000",
                "Subject: Rendering fixture \(index)",
                "MIME-Version: 1.0",
                "Content-Type: text/plain; charset=utf-8",
                "",
                text
            ].joined(separator: "\r\n")
            let data = Data(message.utf8)
            let parser = try XCTUnwrap(MCOMessageParser(data: data))
            let html = try XCTUnwrap(parser.htmlRendering(with: nil))
            XCTAssertTrue(html.contains(escaped), "The reference must contain the complete escaped body")
            return (data, html)
        }

        DispatchQueue.concurrentPerform(iterations: 256) { iteration in
            autoreleasepool {
                let (data, reference) = fixtures[iteration % fixtures.count]
                let html = MCOMessageParser(data: data)?.htmlRendering(with: nil)
                XCTAssertTrue(html == reference, "The rendered body differed at iteration \(iteration)")
            }
        }
    }
}
