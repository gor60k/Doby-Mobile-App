import SwiftUI

struct PetProfileInfoCardView: View {
    let item: PetProfileInfoItem

    var body: some View {
        DSStatTile(
            label: item.title,
            value: item.formattedValue,
            variant: .warmTint
        )
    }
}
