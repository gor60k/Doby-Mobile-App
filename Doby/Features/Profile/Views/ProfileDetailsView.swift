import SwiftUI

struct ProfileDetailsView<Selection: Hashable>: View {
    @Binding var selection: Selection

    let aboutValue: Selection
    let feedbackValue: Selection
    let options: [Selection]
    let title: (Selection) -> String
    let bio: String
    let buttonAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            PrimaryPicker(
                selection: $selection,
                options: options,
                title: title
            )

            switch selection {
            case aboutValue:
                ProfileAboutView(
                    bio: bio,
                    action: buttonAction
                )
            case feedbackValue:
                VStack(spacing: DSSpacing.sm) {
                    ForEach(0..<3, id: \.self) { _ in
                        PrimaryFeedback()
                    }
                }
            default:
                EmptyView()
            }
        }
    }
}
