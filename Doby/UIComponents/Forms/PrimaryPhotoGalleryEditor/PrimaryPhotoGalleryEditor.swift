import PhotosUI
import SwiftUI
import UIKit

enum PhotoGalleryEditorItem: Identifiable, Equatable {
    case remote(id: Int, url: URL?, isMain: Bool)
    case local(id: UUID, image: UIImage, isMain: Bool)

    var id: String {
        switch self {
        case .remote(let id, _, _):
            return "remote-\(id)"
        case .local(let id, _, _):
            return "local-\(id.uuidString)"
        }
    }

    var remoteId: Int? {
        guard case .remote(let id, _, _) = self else { return nil }
        return id
    }

    var localId: UUID? {
        guard case .local(let id, _, _) = self else { return nil }
        return id
    }

    var isMain: Bool {
        switch self {
        case .remote(_, _, let isMain), .local(_, _, let isMain):
            return isMain
        }
    }

    static func == (lhs: PhotoGalleryEditorItem, rhs: PhotoGalleryEditorItem) -> Bool {
        switch (lhs, rhs) {
        case let (.remote(lId, lURL, lMain), .remote(rId, rURL, rMain)):
            return lId == rId && lURL == rURL && lMain == rMain
        case let (.local(lId, _, lMain), .local(rId, _, rMain)):
            return lId == rId && lMain == rMain
        default:
            return false
        }
    }
}

/// Переиспользуемая секция управления фотографиями для настроек пользователя, питомца и создания питомца.
/// Показывает сетку 4:5 превью, бейдж «Главное», удаление выбранного фото и добавление новых фото.
struct PrimaryPhotoGalleryEditor: View {
    private enum GridSlot: Identifiable {
        case photo(PhotoGalleryEditorItem)
        case add
        case spacer(Int)

        var id: String {
            switch self {
            case .photo(let item):
                return item.id
            case .add:
                return "add-photo-slot"
            case .spacer(let index):
                return "spacer-\(index)"
            }
        }
    }

    // MARK: - Environment

    @Environment(\.dsPalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - Properties

    let title: String
    let subtitle: String
    let items: [PhotoGalleryEditorItem]
    let placeholderIcon: DSIcon
    let isRequired: Bool
    let maxCount: Int
    let isEnabled: Bool
    let isUploading: Bool
    let deletingItemIDs: Set<String>
    let requiresDeleteConfirmation: Bool
    let onAddPhotos: ([PhotosPickerItem]) async -> Void
    let onDeleteItem: (PhotoGalleryEditorItem) async -> Void

    // MARK: - Local State

    @State private var pickerSelection: [PhotosPickerItem] = []
    @State private var pendingDeleteItem: PhotoGalleryEditorItem?

    private let columnsCount = 3

    init(
        title: String,
        subtitle: String,
        items: [PhotoGalleryEditorItem],
        placeholderIcon: DSIcon,
        isRequired: Bool = false,
        maxCount: Int = 10,
        isEnabled: Bool = true,
        isUploading: Bool = false,
        deletingItemIDs: Set<String> = [],
        requiresDeleteConfirmation: Bool = true,
        onAddPhotos: @escaping ([PhotosPickerItem]) async -> Void,
        onDeleteItem: @escaping (PhotoGalleryEditorItem) async -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.items = items
        self.placeholderIcon = placeholderIcon
        self.isRequired = isRequired
        self.maxCount = maxCount
        self.isEnabled = isEnabled
        self.isUploading = isUploading
        self.deletingItemIDs = deletingItemIDs
        self.requiresDeleteConfirmation = requiresDeleteConfirmation
        self.onAddPhotos = onAddPhotos
        self.onDeleteItem = onDeleteItem
    }

    // MARK: - Computed

    private var remainingSlots: Int {
        max(0, maxCount - items.count)
    }

    private var canAddMore: Bool {
        isEnabled && remainingSlots > 0 && !isUploading && deletingItemIDs.isEmpty
    }

    private var gridRows: [[GridSlot]] {
        var slots = items.map(GridSlot.photo)
        if remainingSlots > 0 || isUploading {
            slots.append(.add)
        }

        var rows: [[GridSlot]] = []
        var index = 0
        while index < slots.count {
            var row = Array(slots[index..<min(index + columnsCount, slots.count)])
            while row.count < columnsCount {
                row.append(.spacer(rows.count * columnsCount + row.count))
            }
            rows.append(row)
            index += columnsCount
        }
        return rows
    }

    // MARK: - Body

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: DSSpacing.sm) {
                headerSubtitleRow

                if items.isEmpty && !isUploading {
                    emptyAddCard
                } else {
                    VStack(spacing: DSSpacing.xs) {
                        ForEach(Array(gridRows.enumerated()), id: \.offset) { _, row in
                            HStack(spacing: DSSpacing.xs) {
                                ForEach(row) { slot in
                                    slotView(for: slot)
                                        .frame(maxWidth: .infinity)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.vertical, DSSpacing.xs)
            .onChange(of: pickerSelection) { _, newSelection in
                guard !newSelection.isEmpty else { return }
                let selected = newSelection
                pickerSelection = []
                Task {
                    await onAddPhotos(selected)
                }
            }
            .confirmationDialog(
                "Удалить фотографию?",
                isPresented: Binding(
                    get: { pendingDeleteItem != nil },
                    set: { isPresented in
                        if !isPresented {
                            pendingDeleteItem = nil
                        }
                    }
                ),
                titleVisibility: .visible
            ) {
                Button("Удалить", role: .destructive) {
                    guard let item = pendingDeleteItem else { return }
                    pendingDeleteItem = nil
                    Task {
                        await onDeleteItem(item)
                    }
                }
                Button("Отмена", role: .cancel) {
                    pendingDeleteItem = nil
                }
            } message: {
                Text("Фотография будет удалена из профиля.")
            }
            .animation(
                DSMotion.resolved(DSMotion.standard, reduceMotion: reduceMotion),
                value: items
            )
            .listRowBackground(DSColors.bgSurface)
        } header: {
            HStack {
                PrimaryFormSectionHeader(title: title, isRequired: isRequired)
                Spacer()
                Text("\(items.count) / \(maxCount)")
                    .dsTextStyle(.caption1, color: DSColors.textMuted)
                    .monospacedDigit()
            }
        }
    }

    // MARK: - Subviews

    private var headerSubtitleRow: some View {
        HStack(spacing: DSSpacing.xs) {
            Text(subtitle)
                .dsTextStyle(.footnote, color: DSColors.textSecondary)

            Spacer(minLength: 0)

            if isUploading {
                ProgressView()
                    .controlSize(.small)
                    .tint(palette.ink)
            }
        }
    }

    private var emptyAddCard: some View {
        PhotosPicker(
            selection: $pickerSelection,
            maxSelectionCount: max(1, remainingSlots),
            matching: .images
        ) {
            HStack(spacing: DSSpacing.sm) {
                ZStack {
                    RoundedRectangle.ds(DSRadius.sm)
                        .fill(palette.soft)
                        .frame(width: 48, height: 48)

                    DSIconView(placeholderIcon, size: 22)
                        .foregroundStyle(palette.ink)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Добавить фото")
                        .dsTextStyle(.headline, color: DSColors.textPrimary)
                    Text("Можно выбрать сразу несколько снимков")
                        .dsTextStyle(.caption1, color: DSColors.textSecondary)
                }

                Spacer(minLength: 0)

                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(palette.primary)
            }
            .padding(DSSpacing.sm)
            .background(
                RoundedRectangle.ds(DSRadius.md)
                    .fill(DSColors.bgGrouped.opacity(0.6))
            )
            .overlay(
                RoundedRectangle.ds(DSRadius.md)
                    .strokeBorder(
                        palette.primary.opacity(0.35),
                        style: StrokeStyle(lineWidth: 1, dash: [5, 4])
                    )
            )
            .contentShape(RoundedRectangle.ds(DSRadius.md))
        }
        .buttonStyle(.plain)
        .disabled(!canAddMore)
    }

    @ViewBuilder
    private func slotView(for slot: GridSlot) -> some View {
        switch slot {
        case .photo(let item):
            photoCard(for: item)
        case .add:
            addTile
        case .spacer:
            Color.clear
                .aspectRatio(4.0 / 5.0, contentMode: .fit)
                .allowsHitTesting(false)
        }
    }

    private func photoCard(for item: PhotoGalleryEditorItem) -> some View {
        let isDeleting = deletingItemIDs.contains(item.id)

        return Color.clear
            .aspectRatio(4.0 / 5.0, contentMode: .fit)
            .overlay {
                photoMedia(for: item)
            }
            .clipShape(RoundedRectangle.ds(DSRadius.md))
            .overlay {
                RoundedRectangle.ds(DSRadius.md)
                    .stroke(DSColors.borderHairline, lineWidth: 1)
            }
            .overlay {
                if isDeleting {
                    RoundedRectangle.ds(DSRadius.md)
                        .fill(Color.black.opacity(0.45))
                    ProgressView()
                        .tint(.white)
                }
            }
            .overlay(alignment: .bottomLeading) {
                if item.isMain {
                    Text("Главное")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Color.black.opacity(0.62), in: Capsule())
                        .padding(6)
                        .allowsHitTesting(false)
                }
            }
            .overlay(alignment: .topTrailing) {
                Button {
                    handleDeleteTap(for: item)
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(Color.black.opacity(0.64), in: Circle())
                        .frame(width: 36, height: 36, alignment: .topTrailing)
                        .padding(5)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!isEnabled || isDeleting || isUploading)
                .accessibilityLabel("Удалить фото")
            }
    }

    @ViewBuilder
    private func photoMedia(for item: PhotoGalleryEditorItem) -> some View {
        switch item {
        case .remote(_, let url, _):
            DSRemoteImage(url: url, contentMode: .fill) {
                ZStack {
                    DSColors.bgGrouped
                    ProgressView()
                        .controlSize(.small)
                        .tint(palette.ink)
                }
            } fallback: {
                ZStack {
                    DSColors.bgGrouped
                    DSIconView(placeholderIcon, size: 24)
                        .foregroundStyle(DSColors.textMuted)
                }
            }
        case .local(_, let image, _):
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        }
    }

    private var addTile: some View {
        PhotosPicker(
            selection: $pickerSelection,
            maxSelectionCount: max(1, remainingSlots),
            matching: .images
        ) {
            ZStack {
                RoundedRectangle.ds(DSRadius.md)
                    .fill(DSColors.bgGrouped.opacity(0.75))

                VStack(spacing: DSSpacing.xxs) {
                    if isUploading {
                        ProgressView()
                            .tint(palette.ink)
                        Text("Загрузка")
                            .dsTextStyle(.caption1, color: DSColors.textSecondary)
                    } else {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(palette.ink)
                        Text("Добавить")
                            .dsTextStyle(.caption1, color: palette.ink)
                    }
                }
            }
            .aspectRatio(4.0 / 5.0, contentMode: .fit)
            .overlay(
                RoundedRectangle.ds(DSRadius.md)
                    .strokeBorder(
                        palette.primary.opacity(0.4),
                        style: StrokeStyle(lineWidth: 1, dash: [5, 4])
                    )
            )
            .contentShape(RoundedRectangle.ds(DSRadius.md))
        }
        .buttonStyle(.plain)
        .disabled(!canAddMore)
        .accessibilityLabel("Добавить фото")
    }

    // MARK: - Actions

    private func handleDeleteTap(for item: PhotoGalleryEditorItem) {
        if requiresDeleteConfirmation {
            pendingDeleteItem = item
        } else {
            Task {
                await onDeleteItem(item)
            }
        }
    }
}

#Preview("С фото") {
    Form {
        PrimaryPhotoGalleryEditor(
            title: "Фото профиля",
            subtitle: "Отображается в вашем профиле и чатах",
            items: [
                .remote(id: 1, url: nil, isMain: true),
                .remote(id: 2, url: nil, isMain: false),
                .remote(id: 3, url: nil, isMain: false)
            ],
            placeholderIcon: .tabProfile,
            onAddPhotos: { _ in },
            onDeleteItem: { _ in }
        )
    }
    .scrollContentBackground(.hidden)
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}

#Preview("Пустой") {
    Form {
        PrimaryPhotoGalleryEditor(
            title: "Фотографии",
            subtitle: "Первое фото отображается в паспорте питомца",
            items: [],
            placeholderIcon: .petAbout,
            isRequired: true,
            onAddPhotos: { _ in },
            onDeleteItem: { _ in }
        )
    }
    .scrollContentBackground(.hidden)
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
