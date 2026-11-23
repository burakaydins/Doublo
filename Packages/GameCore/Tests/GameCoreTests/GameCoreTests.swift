import Testing
@testable import GameCore

@Test func moduleLoads() {
    #expect(!GameCore.version.isEmpty)
}
