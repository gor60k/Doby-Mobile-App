import SwiftUI

struct PrimaryPicker<Option: Hashable>: View {
    @Binding var selection: Option
    let options: [Option]
    let title: (Option) -> String

    var body: some View {
        DSSegmentedControl(
            selection: $selection,
            options: options,
            title: title
        )
    }
}
