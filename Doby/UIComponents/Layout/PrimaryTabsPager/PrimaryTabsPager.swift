import SwiftUI

struct PrimaryTabsPager<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Binding var selectedIndex: Int
    let pageCount: Int
    let content: Content

    @State private var dragOffset: CGFloat = 0
    @State private var isHorizontalDrag: Bool?
    @GestureState private var isDragging = false

    init(
        selectedIndex: Binding<Int>,
        pageCount: Int,
        @ViewBuilder content: () -> Content
    ) {
        self._selectedIndex = selectedIndex
        self.pageCount = pageCount
        self.content = content()
    }

    var body: some View {
        GeometryReader { geometry in
            let pageWidth = max(geometry.size.width, 1)
            let maxIndex = max(pageCount - 1, 0)

            HStack(spacing: 0) {
                content
                    .frame(width: geometry.size.width)
            }
            .offset(x: -CGFloat(selectedIndex) * pageWidth + dragOffset)
            .animation(
                DSMotion.resolved(DSMotion.standard, reduceMotion: reduceMotion),
                value: selectedIndex
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 16)
                    .updating($isDragging) { _, state, _ in
                        state = true
                    }
                    .onChanged { value in
                        let dx = value.translation.width
                        let dy = value.translation.height

                        if isHorizontalDrag == nil {
                            guard abs(dx) > 6 || abs(dy) > 6 else { return }
                            isHorizontalDrag = abs(dx) > abs(dy) * 1.15
                        }

                        guard isHorizontalDrag == true else { return }

                        let isPullingPastEdge = (selectedIndex == 0 && dx > 0)
                            || (selectedIndex >= maxIndex && dx < 0)
                        dragOffset = isPullingPastEdge ? dx * 0.28 : dx
                    }
                    .onEnded { value in
                        let wasHorizontal = isHorizontalDrag == true
                        isHorizontalDrag = nil

                        guard wasHorizontal else {
                            if dragOffset != 0 {
                                DSMotion.withMotion(DSMotion.standard, reduceMotion: reduceMotion) {
                                    dragOffset = 0
                                }
                            }
                            return
                        }

                        let dx = value.translation.width
                        let predictedDx = value.predictedEndTranslation.width
                        let distanceThreshold = pageWidth * 0.28
                        let velocityThreshold = pageWidth * 0.45

                        var targetIndex = selectedIndex
                        if (dx < -distanceThreshold || predictedDx < -velocityThreshold),
                           selectedIndex < maxIndex {
                            targetIndex = selectedIndex + 1
                        } else if (dx > distanceThreshold || predictedDx > velocityThreshold),
                                  selectedIndex > 0 {
                            targetIndex = selectedIndex - 1
                        }

                        DSMotion.withMotion(DSMotion.standard, reduceMotion: reduceMotion) {
                            selectedIndex = targetIndex
                            dragOffset = 0
                        }
                    }
            )
        }
        .clipped()
        .onChange(of: isDragging) { _, active in
            if !active, isHorizontalDrag != nil || dragOffset != 0 {
                isHorizontalDrag = nil
                DSMotion.withMotion(DSMotion.standard, reduceMotion: reduceMotion) {
                    dragOffset = 0
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selectedIndex)
    }
}
