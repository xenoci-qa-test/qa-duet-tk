import SwiftUI
import Foundation

// 첫 화면이 30초 늦게 뜸 (메인 스레드를 30초 막음)
@main
struct SlowApp: App {
  init() { Thread.sleep(forTimeInterval: 30) }
  var body: some Scene { WindowGroup { Text("slow launch: 30s").padding() } }
}
