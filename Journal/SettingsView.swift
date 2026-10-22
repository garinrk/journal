import SwiftUI

/// Settings page shown on the content side when the phone is open.
struct SettingsView: View {
    @AppStorage(SettingsKey.tableOfContentsSide) private var tableOfContentsSide: TableOfContentsSide = .left
    @AppStorage(SettingsKey.syncWithICloud) private var syncWithICloud = true

    /// Whether the device is signed in to iCloud and the app may use it.
    private var isICloudAvailable: Bool {
        FileManager.default.ubiquityIdentityToken != nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("settings")
                    .font(.largeTitle)
                    .foregroundStyle(Color.ink)
                    .padding(.bottom, 40)

                section("handedness") {
                    Text("table of contents")
                        .font(.body)
                        .foregroundStyle(Color.ink)

                    HStack(spacing: 28) {
                        ForEach(TableOfContentsSide.allCases) { side in
                            sideOption(side)
                        }
                    }
                    .padding(.top, 4)
                }

                section("sync") {
                    Toggle(isOn: $syncWithICloud) {
                        Text("store entries in iCloud")
                            .font(.body)
                            .foregroundStyle(Color.ink)
                    }
                    .tint(Color.ink)

                    Text(syncStatus)
                        .font(.subheadline)
                        .foregroundStyle(Color.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, 40)
            .padding(.top, 48)
            .padding(.bottom, 40)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var syncStatus: LocalizedStringResource {
        if !syncWithICloud {
            "entries are kept only on this device."
        } else if isICloudAvailable {
            "entries sync to your other devices signed in to iCloud."
        } else {
            "iCloud isn’t available. sign in to iCloud in the Settings app to sync. until then, entries stay on this device."
        }
    }

    private func section<Content: View>(
        _ title: LocalizedStringResource,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .textCase(.uppercase)
                .font(.caption.weight(.medium))
                .tracking(0.5)
                .foregroundStyle(Color.inkSecondary)

            content()
        }
        .padding(.bottom, 40)
    }

    /// A text option that is underlined in full ink when selected.
    private func sideOption(_ side: TableOfContentsSide) -> some View {
        let isSelected = tableOfContentsSide == side
        return Button {
            tableOfContentsSide = side
        } label: {
            Text(side.label)
                .font(.title3)
                .foregroundStyle(isSelected ? Color.ink : Color.inkSecondary)
                .padding(.bottom, 4)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(isSelected ? Color.ink : .clear)
                        .frame(height: 1)
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    SettingsView()
        .background(Color.paper)
}
