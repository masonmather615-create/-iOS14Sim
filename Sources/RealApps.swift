import SwiftUI
import Contacts
import MediaPlayer
import PhotosUI

struct RealMusicView: View {
    @State private var songs: [MPMediaItem] = Array()
    @State private var currentSongTitle: String = "Not Playing"
    @State private var isPlaying: Bool = false
    @State private var statusMessage: String = "Tap below to load your Apple Music library"
    let player = MPMusicPlayerController.applicationMusicPlayer

    var body: some View {
        NavigationView {
            VStack {
                if songs.isEmpty {
                    Spacer()
                    Image(systemName: "music.note.list")
                        .font(.system(size: 50))
                        .foregroundColor(.pink)
                        .padding(.bottom, 8)
                    Text(statusMessage)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    Button("Load Apple Music Library") { requestMusicAccess() }
                        .buttonStyle(.borderedProminent)
                        .tint(.pink)
                        .padding(.top, 8)
                    Spacer()
                } else {
                    List(songs, id: \.persistentID) { song in
                        Button { playSong(song) } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(song.title ?? "Unknown Title").font(.headline).foregroundColor(.primary)
                                    Text(song.artist ?? "Unknown Artist").font(.caption).foregroundColor(.secondary)
                                }
                                Spacer()
                                Image(systemName: "play.circle.fill").foregroundColor(.pink).font(.title2)
                            }
                        }
                    }
                    .listStyle(.plain)
                }

                HStack {
                    Image(systemName: "music.note")
                        .padding(8)
                        .background(Color.pink.opacity(0.2))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    Text(currentSongTitle).font(.subheadline.bold()).lineLimit(1)
                    Spacer()
                    Button {
                        if isPlaying { player.pause(); isPlaying = false }
                        else { player.play(); isPlaying = true }
                    } label: {
                        Image(systemName: isPlaying ? "pause.fill" : "play.fill").font(.title3).foregroundColor(.primary)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
            }
            .navigationTitle("Library")
        }
    }

    func requestMusicAccess() {
        MPMediaLibrary.requestAuthorization { status in
            DispatchQueue.main.async {
                if status == .authorized {
                    self.songs = MPMediaQuery.songs().items ?? Array()
                    if self.songs.isEmpty { self.statusMessage = "No downloaded songs found in your Music library." }
                } else {
                    self.statusMessage = "Music permission denied. Enable it in iOS Settings."
                }
            }
        }
    }

    func playSong(_ song: MPMediaItem) {
        player.setQueue(with: MPMediaItemCollection(items: [song]))
        player.play()
        currentSongTitle = song.title ?? "Playing"
        isPlaying = true
    }
}

struct RealContactsView: View {
    @State private var contacts: [CNContact] = Array()
    @State private var searchText: String = ""
    @State private var statusMessage: String = "Loading contacts..."

    var filteredContacts: [CNContact] {
        if searchText.isEmpty { return contacts }
        return contacts.filter { "\($0.givenName) \($0.familyName)".localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationView {
            VStack {
                if contacts.isEmpty {
                    Spacer()
                    Text(statusMessage).foregroundColor(.secondary).multilineTextAlignment(.center).padding()
                    Spacer()
                } else {
                    List(filteredContacts, id: \.identifier) { contact in
                        HStack {
                            VStack(alignment: .leading) {
                                Text("\(contact.givenName) \(contact.familyName)").font(.headline)
                                if let phone = contact.phoneNumbers.first?.value.stringValue {
                                    Text(phone).font(.caption).foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                            if let phone = contact.phoneNumbers.first?.value.stringValue,
                               let url = URL(string: "tel://\(phone.filter { $0.isNumber })") {
                                Link(destination: url) {
                                    Image(systemName: "phone.fill")
                                        .foregroundColor(.green)
                                        .padding(8)
                                        .background(Color.green.opacity(0.15))
                                        .clipShape(Circle())
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .searchable(text: $searchText, prompt: "Search Contacts")
                }
            }
            .navigationTitle("Contacts")
            .onAppear(perform: fetchContacts)
        }
    }

    func fetchContacts() {
        let store = CNContactStore()
        store.requestAccess(for: .contacts) { granted, _ in
            DispatchQueue.main.async {
                if granted {
                    let keys = [CNContactGivenNameKey, CNContactFamilyNameKey, CNContactPhoneNumbersKey] as [CNKeyDescriptor]
                    let request = CNContactFetchRequest(keysToFetch: keys)
                    request.sortOrder = .givenName
                    var loaded: [CNContact] = Array()
                    try? store.enumerateContacts(with: request) { contact, _ in loaded.append(contact) }
                    self.contacts = loaded
                    if loaded.isEmpty { self.statusMessage = "No contacts found on this device." }
                } else {
                    self.statusMessage = "Contacts access denied. Enable it in iOS Settings."
                }
            }
        }
    }
}

struct RealPhotosView: View {
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImage: Image? = nil

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Spacer()
                if let selectedImage {
                    selectedImage.resizable().scaledToFit().frame(maxHeight: 350).clipShape(RoundedRectangle(cornerRadius: 16)).padding()
                } else {
                    Image(systemName: "photo.on.rectangle.angled").font(.system(size: 60)).foregroundColor(.orange)
                    Text("View photos from your real Camera Roll").foregroundColor(.secondary)
                }
                PhotosPicker(selection: $selectedItem, matching: .images) {
                    Label("Open Photo Library", systemImage: "photo.stack").font(.headline)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                Spacer()
            }
            .navigationTitle("Photos")
            .onChange(of: selectedItem) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self), let uiImage = UIImage(data: data) {
                        selectedImage = Image(uiImage: uiImage)
                    }
                }
            }
        }
    }
}

struct RealSafariView: View {
    @State private var urlText: String = "https://apple.com"

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "lock.fill").foregroundColor(.secondary)
                TextField("Search or enter website", text: $urlText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if let url = URL(string: urlText) { Link("Go", destination: url).bold() }
            }
            .padding(10)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal)
            .padding(.top, 12)
            Spacer()
            Text("Enter any URL above and tap Go to open in Safari").font(.caption).foregroundColor(.secondary)
            Spacer()
        }
    }
}
