import SwiftUI

/// The tabs of Settings; the selected one is stored, so other windows can open a given tab.
enum SettingsTab: String {
    case general, editor, appearance, library, images

    static let key = "settingsTab"
}

/// Settings: as few items as possible (ADR 0006).
struct SettingsView: View {
    @AppStorage(SettingsTab.key) private var tab = SettingsTab.general

    var body: some View {
        TabView(selection: $tab) {
            GeneralSettingsView()
                .tabItem { Label("General", systemImage: "gearshape") }
                .tag(SettingsTab.general)
            EditorSettingsView()
                .tabItem { Label("Editor", systemImage: "character.cursor.ibeam") }
                .tag(SettingsTab.editor)
            AppearanceSettingsView()
                .tabItem { Label("Appearance", systemImage: "paintpalette") }
                .tag(SettingsTab.appearance)
            LibrarySettingsView()
                .tabItem { Label("Library", systemImage: "books.vertical") }
                .tag(SettingsTab.library)
            ImagesSettings()
                .tabItem { Label("Images", systemImage: "photo") }
                .tag(SettingsTab.images)
        }
        .frame(width: 520)
        .scenePadding()
    }
}

private struct ImagesSettings: View {
    @AppStorage(ImageSettings.perDocumentFolderKey) private var perDocumentFolder = false
    @AppStorage(ImageSettings.loadsRemoteImagesKey) private var loadsRemoteImages = true

    var body: some View {
        Form {
            Picker("Store pasted and dropped images in:", selection: $perDocumentFolder) {
                Text("assets/ next to the document").tag(false)
                Text("<document name>.assets/").tag(true)
            }
            .pickerStyle(.radioGroup)
            Toggle("Load remote images in the preview", isOn: $loadsRemoteImages)
            Text("A remote image tells its server that you opened the document. Local images always show.")
                .font(.caption)
        }
        .formStyle(.columns)
    }
}
