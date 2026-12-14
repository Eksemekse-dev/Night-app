import SwiftUI
import CoreLocation

struct ClockAction: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var symbol: String
}

@MainActor
final class LocalWeather: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var summary = "Pobieranie pogody…"
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
    }

    func load() {
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        summary = "Pogoda niedostępna"
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let point = locations.first else { return }
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(point.coordinate.latitude)&longitude=\(point.coordinate.longitude)&current=temperature_2m,weather_code&timezone=auto"
        guard let url = URL(string: urlString) else { return }
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                let result = try JSONDecoder().decode(MeteoResponse.self, from: data)
                summary = "\(Int(result.current.temperature_2m.rounded()))°C · \(weatherName(result.current.weather_code))"
            } catch {
                summary = "Pogoda niedostępna"
            }
        }
    }

    private func weatherName(_ code: Int) -> String {
        switch code {
        case 0: return "Bezchmurnie"
        case 1...3: return "Zachmurzenie"
        case 45, 48: return "Mgła"
        case 51...67: return "Opady"
        case 71...77: return "Śnieg"
        case 80...82: return "Przelotny deszcz"
        case 95...99: return "Burza"
        default: return "Warunki pogodowe"
        }
    }
}

struct MeteoResponse: Decodable {
    struct Current: Decodable {
        let temperature_2m: Double
        let weather_code: Int
    }
    let current: Current
}

struct ClockView: View {
    @AppStorage("sleepHour") private var sleepHour = 22
    @AppStorage("sleepMinute") private var sleepMinute = 0
    @AppStorage("wakeHour") private var wakeHour = 7
    @AppStorage("wakeMinute") private var wakeMinute = 0
    @AppStorage("dimLevel") private var dimLevel = 0.82
    @AppStorage("savedActions") private var savedActions = ""
    @StateObject private var weather = LocalWeather()
    @State private var actions: [ClockAction] = [
        ClockAction(title: "Alarm", symbol: "alarm"),
        ClockAction(title: "Timer", symbol: "timer"),
        ClockAction(title: "Kalendarz", symbol: "calendar")
    ]
    @State private var showingAdd = false
    @State private var showingSettings = false
    @State private var newTitle = ""
    @State private var newSymbol = "star"
    @State private var selectedAction: ClockAction?
    @State private var now = Date()
    @State private var showingMorning = false

    private let symbols = ["alarm", "timer", "calendar", "music.note", "moon", "sun.max", "cloud.sun", "book", "heart", "star", "bell", "bolt"]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.035, green: 0.045, blue: 0.09), .black], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 28) {
                HStack {
                    Label("NIGHT", systemImage: "moon.stars.fill")
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                        .tracking(3)
                    Spacer()
                    Text(weather.summary)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.75))
                        .lineLimit(1)
                    Button { showingSettings = true } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.title3)
                            .padding(10)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 34)

                Spacer(minLength: 10)

                VStack(spacing: 4) {
                    Text(now, format: .dateTime.weekday(.wide).day().month(.wide))
                        .font(.system(size: 24, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.65))
                    Text(now, format: .dateTime.hour().minute())
                        .font(.system(size: 112, weight: .ultraLight, design: .rounded).monospacedDigit())
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                    Text("Twój spokojny punkt nocy")
                        .font(.title3)
                        .foregroundStyle(.white.opacity(0.55))
                }

                Spacer(minLength: 10)

                HStack(spacing: 18) {
                    timeCard(title: "Czas snu", hour: sleepHour, minute: sleepMinute, icon: "moon.fill")
                    timeCard(title: "Pobudka", hour: wakeHour, minute: wakeMinute, icon: "sunrise.fill")
                }
                .padding(.horizontal, 34)

                HStack(spacing: 14) {
                    ForEach(actions) { action in
                        Button {
                            selectedAction = action
                        } label: {
                            VStack(spacing: 10) {
                                Image(systemName: action.symbol)
                                    .font(.system(size: 25, weight: .medium))
                                Text(action.title)
                                    .font(.system(.subheadline, design: .rounded))
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 19)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
                            .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.12)))
                        }
                        .buttonStyle(.plain)
                    }
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.title2.weight(.semibold))
                            .frame(width: 68, height: 82)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 34)

                Spacer(minLength: 12)
            }
            .padding(.vertical, 26)

            if isNightTime {
                Color.black.opacity(dimLevel)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            if showingMorning {
                VStack(spacing: 14) {
                    Image(systemName: "sun.max.fill").font(.system(size: 48))
                    Text("Dzień dobry")
                        .font(.system(size: 48, weight: .semibold, design: .rounded))
                }
                .padding(48)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 32))
                .overlay(RoundedRectangle(cornerRadius: 32).stroke(.white.opacity(0.25)))
                .transition(.opacity)
            }
        }
        .foregroundStyle(.white)
        .onAppear {
            weather.load()
            if let data = Data(base64Encoded: savedActions), let decoded = try? JSONDecoder().decode([ClockAction].self, from: data) {
                actions = decoded
            }
        }
        .onChange(of: actions) { _, updated in
            saveActions(updated)
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { date in
            now = date
            let c = Calendar.current.dateComponents([.hour, .minute], from: date)
            showingMorning = c.hour == wakeHour && c.minute == wakeMinute
        }
        .sheet(isPresented: $showingAdd) {
            NavigationStack {
                Form {
                    TextField("Nazwa przycisku", text: $newTitle)
                    Picker("Ikona systemowa", selection: $newSymbol) {
                        ForEach(symbols, id: \.self) { symbol in
                            Label(symbol, systemImage: symbol).tag(symbol)
                        }
                    }
                }
                .navigationTitle("Nowy przycisk")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Anuluj") { showingAdd = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Dodaj") {
                            let title = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                            if !title.isEmpty { actions.append(ClockAction(title: title, symbol: newSymbol)) }
                            newTitle = ""
                            showingAdd = false
                        }
                        .disabled(newTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showingSettings) {
            NavigationStack {
                Form {
                    DatePicker("Godzina zaśnięcia", selection: sleepTimeBinding, displayedComponents: .hourAndMinute)
                    DatePicker("Godzina pobudki", selection: wakeTimeBinding, displayedComponents: .hourAndMinute)
                    VStack(alignment: .leading) {
                        Text("Przyciemnienie nocne")
                        Slider(value: $dimLevel, in: 0.3...0.98)
                        Text("\(Int(dimLevel * 100))%")
                            .foregroundStyle(.secondary)
                    }
                }
                .navigationTitle("Ustawienia")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Gotowe") { showingSettings = false }
                    }
                }
            }
            .presentationDetents([.medium])
        }
        .alert(item: $selectedAction) { action in
            Alert(
                title: Text(action.title),
                message: Text(Date.now.formatted(date: .complete, time: .shortened)),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    private func saveActions(_ updated: [ClockAction]) {
        do {
            let data = try JSONEncoder().encode(updated)
            savedActions = data.base64EncodedString()
        } catch {
            print("Nie udało się zapisać przycisków: \\(error)")
        }
    }

    private var sleepTimeBinding: Binding<Date> {
        Binding(
            get: { Calendar.current.date(from: DateComponents(hour: sleepHour, minute: sleepMinute)) ?? Date() },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                sleepHour = parts.hour ?? sleepHour
                sleepMinute = parts.minute ?? sleepMinute
            }
        )
    }

    private var wakeTimeBinding: Binding<Date> {
        Binding(
            get: { Calendar.current.date(from: DateComponents(hour: wakeHour, minute: wakeMinute)) ?? Date() },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                wakeHour = parts.hour ?? wakeHour
                wakeMinute = parts.minute ?? wakeMinute
            }
        )
    }

    private var isNightTime: Bool {
        let c = Calendar.current.dateComponents([.hour, .minute], from: now)
        let current = (c.hour ?? 0) * 60 + (c.minute ?? 0)
        let sleep = sleepHour * 60 + sleepMinute
        let wake = wakeHour * 60 + wakeMinute
        return sleep > wake ? (current >= sleep || current < wake) : (current >= sleep && current < wake)
    }

    private func timeCard(title: String, hour: Int, minute: Int, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.65))
            Text(String(format: "%02d:%02d", hour, minute))
                .font(.system(size: 30, weight: .medium, design: .rounded).monospacedDigit())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.1)))
    }
}
