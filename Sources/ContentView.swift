import SwiftUI

struct SimApp: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
}

struct ContentView: View {
    @State private var activeApp: SimApp? = nil

    let apps: [SimApp] = [
        SimApp(name: "Music", icon: "music.note", color: .pink),
        SimApp(name: "Contacts", icon: "person.crop.circle.fill", color: .brown),
        SimApp(name: "Photos", icon: "photo.on.rectangle.angled", color: .orange),
        SimApp(name: "Safari", icon: "safari.fill", color: .blue),
        SimApp(name: "Weather", icon: "cloud.sun.fill", color: .cyan),
        SimApp(name: "Notes", icon: "note.text", color: .yellow),
        SimApp(name: "Clock", icon: "clock.fill", color: .black),
        SimApp(name: "Settings", icon: "gear", color: .gray)
    ]

    let dockApps: [SimApp] = [
        SimApp(name: "Phone", icon: "phone.fill", color: .green),
        SimApp(name: "Safari", icon: "safari.fill", color: .blue),
        SimApp(name: "Music", icon: "music.note", color: .pink),
        SimApp(name: "Photos", icon: "photo.on.rectangle.angled", color: .orange)
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue.opacity(0.85), Color.purple.opacity(0.75)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Cupertino").font(.headline)
                        Text("72°").font(.system(size: 40, weight: .light))
                        Text("Mostly Sunny").font(.caption)
                    }
                    Spacer()
                    Image(systemName: "sun.max.fill")
                        .font(.system(size: 44))
                        .foregroundColor(.yellow)
                }
                .foregroundColor(.white)
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .padding(.horizontal, 20)
                .padding(.top, 12)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 20) {
                    ForEach(apps) { app in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                activeApp = app
                            }
                        } label: {
                            VStack(spacing: 6) {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(app.color.gradient)
                                    .frame(width: 60, height: 60)
                                    .overlay(
                                        Image(systemName: app.icon)
                                            .font(.title2)
                                            .foregroundColor(.white)
                                    )
                                Text(app.name)
                                    .font(.caption2)
                                    .foregroundColor(.white)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)

                Spacer()

                HStack(spacing: 22) {
                    ForEach(dockApps) { app in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                activeApp = app
                            }
                        } label: {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(app.color.gradient)
                                .frame(width: 58, height: 58)
                                .overlay(
                                    Image(systemName: app.icon)
                                        .font(.title2)
                                        .foregroundColor(.white)
                                )
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .padding(.bottom, 12)
            }

            if let app = activeApp {
                VStack(spacing: 0) {
                    Group {
                        switch app.name {
                        case "Music":
                            RealMusicView()
                        case "Contacts", "Phone":
                            RealContactsView()
                        case "Photos":
                            RealPhotosView()
                        case "Safari":
                            RealSafariView()
                        default:
                            VStack {
                                HStack {
                                    Text(app.name).font(.largeTitle.bold())
                                    Spacer()
                                }
                                .padding()
                                Spacer()
                                Text("\(app.name) Simulator View").foregroundColor(.secondary)
                                Spacer()
                            }
                        }
                    }

                    VStack {
                        Capsule()
                            .fill(Color.primary.opacity(0.4))
                            .frame(width: 135, height: 5)
                            .padding(.vertical, 10)
                    }
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemBackground))
                    .onTapGesture {
                        withAnimation { activeApp = nil }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemBackground))
                .transition(.scale(scale: 0.92).combined(with: .opacity))
                .ignoresSafeArea(edges: .bottom)
            }
        }
    }
}
