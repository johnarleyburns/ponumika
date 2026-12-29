import Testing
@testable import PonumikaCore

@Suite struct ClockSpokenTests {
    @Test func zeroIsZeroSeconds() { #expect(ClockText.spoken(seconds: 0) == "0 seconds") }
    @Test func singularUnits() { #expect(ClockText.spoken(seconds: 3661) == "1 hour 1 minute 1 second") }
    @Test func skipsEmptyUnits() { #expect(ClockText.spoken(seconds: 3600) == "1 hour") }
    @Test func minutesAndSeconds() { #expect(ClockText.spoken(seconds: 754) == "12 minutes 34 seconds") }
    @Test func negativeIsZero() { #expect(ClockText.spoken(seconds: -5) == "0 seconds") }
}
