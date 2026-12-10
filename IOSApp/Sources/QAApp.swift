import SwiftUI

@main
struct QAApp: App {
  var body: some Scene {
    WindowGroup { ContentView() }
  }
}

struct ContentView: View {
  var body: some View { Text(Greeting.text).padding() }
}

enum Greeting {
  static let text = "XenoCI QA"
}
