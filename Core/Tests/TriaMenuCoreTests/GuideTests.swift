import CoreGraphics
import XCTest
@testable import TriaMenuCore

/// 0.4.7: the bigger view of a guide picture. All sizes are invented.
final class GuideTests: XCTestCase {
    func testGuideZoomIsOneAndAHalfWithRoomAndShrinksToFitButNotUnderHalf() {
        XCTAssertEqual(GuideZoom.forScreen(natural: CGSize(width: 316, height: 42), lines: 5, screen: CGSize(width: 1728, height: 1080)), 1.5)
        XCTAssertTrue(GuideZoom.linesBeside(CGSize(width: 300, height: 404)))
        XCTAssertEqual(GuideZoom.forScreen(natural: CGSize(width: 300, height: 600), lines: 6, screen: CGSize(width: 1312, height: 815)),
                       (815 - 150) / 600, accuracy: 0.001)
        XCTAssertEqual(GuideZoom.forScreen(natural: CGSize(width: 300, height: 404), lines: 6, screen: CGSize(width: 300, height: 300)), 0.5)
    }
}
