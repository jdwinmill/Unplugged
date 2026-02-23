import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var vm = PlayerViewModel()
    @Environment(\.modelContext) private var modelContext
    @State private var isLoaded = false

    var body: some View {
        ZStack {
            if isLoaded {
                MainChordView(vm: vm)

                // Overlays
                if vm.showSearch {
                    SearchHubView(playerVM: vm)
                        .transition(.opacity)
                        .zIndex(50)
                }

                if vm.showSettings {
                    SettingsView(vm: vm)
                        .transition(.opacity)
                        .zIndex(50)
                }

                if vm.showSpeedDialog {
                    SpeedDialogView(vm: vm)
                        .transition(.opacity)
                        .zIndex(60)
                }
            } else {
                Color.black.ignoresSafeArea()
                ProgressView()
                    .tint(.white)
            }
        }
        .animation(.easeOut(duration: 0.15), value: vm.showSearch)
        .animation(.easeOut(duration: 0.15), value: vm.showSettings)
        .animation(.easeOut(duration: 0.15), value: vm.showSpeedDialog)
        .preferredColorScheme(.dark)
        .task {
            await AppDatabase.shared.importDataIfNeeded()
            vm.loadChordCache()
            vm.loadSettings(from: modelContext)
            isLoaded = true
        }
    }
}
