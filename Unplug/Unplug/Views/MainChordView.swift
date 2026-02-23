import SwiftUI

struct MainChordView: View {
    @Bindable var vm: PlayerViewModel

    // Gesture state
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging = false

    var body: some View {
        GeometryReader { geo in
            let diagramScale = min(0.92, (geo.size.width - 40) / 310)

            ZStack {
                // Background
                Color.black.ignoresSafeArea()

                // Ambient glow
                AmbientGlowView(color: vm.typeColor)

                // Single unified layout
                VStack(spacing: 0) {
                    // Top bar area
                    TopBarView(vm: vm)

                    // Song info
                    if let song = vm.activeSong {
                        SongInfoView(song: song)
                            .padding(.top, 12)
                    }

                    Spacer(minLength: 16)

                    // Chord name + type badge
                    ChordDisplayView(
                        chordKey: vm.currentChordKey,
                        chord: vm.currentChord,
                        typeColor: vm.typeColor,
                        animationKey: vm.animationKey
                    )
                    .animation(.easeOut(duration: 0.2), value: vm.animationKey)

                    // Chord diagram — scaled to fit
                    ChordDiagramView(
                        chord: vm.currentChord,
                        accentColor: vm.typeColor.accent,
                        animationKey: vm.animationKey,
                        leftHanded: vm.leftHanded
                    )
                    .scaleEffect(diagramScale)
                    .frame(height: 380 * diagramScale)

                    Spacer(minLength: 20)

                    // Section label
                    if let section = vm.currentSection {
                        SectionLabelView(name: section)
                            .animation(.easeOut(duration: 0.3), value: section)
                            .padding(.bottom, 12)
                    }

                    // Progress bar
                    ProgressBarView(
                        progress: vm.progress,
                        accentColor: vm.typeColor.accent
                    )
                    .padding(.bottom, 20)

                    // Conveyor belt
                    ConveyorBeltView(vm: vm, typeColor: vm.typeColor)
                        .padding(.bottom, 20)

                    // Transport controls
                    TransportControlsView(vm: vm)
                        .padding(.bottom, geo.safeAreaInsets.bottom > 0 ? 16 : 32)
                }
                .padding(.bottom, geo.safeAreaInsets.bottom > 0 ? geo.safeAreaInsets.bottom : 0)
            }
            .offset(x: dragOffset)
            .animation(isDragging ? nil : .easeOut(duration: 0.3), value: dragOffset)
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .onChanged { value in
                        guard !vm.showSettings && !vm.showSearch else { return }
                        isDragging = true
                        dragOffset = value.translation.width * 0.4
                    }
                    .onEnded { value in
                        isDragging = false
                        if value.translation.width < -40 {
                            vm.stopPlayback()
                            vm.goNext()
                        } else if value.translation.width > 40 {
                            vm.stopPlayback()
                            vm.goPrev()
                        }
                        dragOffset = 0
                    }
            )
            .onTapGesture { location in
                if vm.showSettings || vm.showSearch { return }
                let tapX = location.x
                if tapX > geo.size.width * 0.6 {
                    vm.goNext()
                } else if tapX < geo.size.width * 0.4 {
                    vm.goPrev()
                }
            }
        }
    }
}
