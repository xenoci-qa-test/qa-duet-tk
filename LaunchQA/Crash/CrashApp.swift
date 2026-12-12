import SwiftUI

// 첫 화면 전에 바로 죽음
@main
struct CrashApp: App {
  init() { fatalError("QA crash before first screen") }
  var body: some Scene { WindowGroup { Text("never shown") } }
}
