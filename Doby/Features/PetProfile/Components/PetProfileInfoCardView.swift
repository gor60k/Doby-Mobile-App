import SwiftUI

struct PetProfileInfoCardView: View {
    @Environment(PrimaryColorService.self) var primaryColorService
    
    let item: PetProfileInfoItem
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(item.title)
                .font(.system(.body, design: .rounded))
                .foregroundStyle(.secondary)
            Text(item.formattedValue)
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(primaryColorService.primaryColor.color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16).fill(primaryColorService.primaryColor.color.opacity(0.1))
        )
    }
}
