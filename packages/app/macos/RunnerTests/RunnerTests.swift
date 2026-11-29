// Copyright (c) 2026 Alessio Attilio and the litzy contributors
import Cocoa
import Testing

struct RunnerTests {
  @Test func applicationBundleUsesDeclaredIdentifier() {
    #expect(Bundle(identifier: "org.litzy.app") != nil)
  }
}
