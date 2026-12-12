import SwiftUI
import Foundation

// 첫 화면이 영영 안 뜸 (메인 스레드를 계속 막음)
@main
struct HangApp: App {
  init() { while true { Thread.sleep(forTimeInterval: 1) } }
  var body: some Scene { WindowGroup { Text("never shown") } }
}
