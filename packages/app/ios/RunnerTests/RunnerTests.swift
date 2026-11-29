// Copyright (c) 2026 Alessio Attilio and the litzy contributors
import Testing
import UIKit

struct RunnerTests {
  @Test func applicationBundleUsesDeclaredIdentifier() {
    #expect(Bundle(identifier: "org.litzy.app") != nil)
  }
}
