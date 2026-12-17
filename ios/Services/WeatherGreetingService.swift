import CoreLocation
import Foundation
import SwiftUI

enum FraxWeatherMood: String {
    case sunnyMorning
    case brightDay
    case goldenAfternoon
    case clearNight
    case partlyCloudy
    case rainy
    case stormy

    var label: String {
        switch self {
        case .sunnyMorning: return "Pagi Cerah"
        case .brightDay: return "Cerah"
        case .goldenAfternoon: return "Senja Hangat"
        case .clearNight: return "Malam Cerah"
        case .partlyCloudy: return "Berawan"
        case .rainy: return "Hujan"
        case .stormy: return "Badai Petir"
        }
    }
}

private struct OpenMeteoResponse: Decodable {
    struct Current: Decodable {
        let temperature_2m: Double
        let weather_code: Int
        let is_day: Int
    }
    let current: Current
}

/// Real-Time Local Weather + Time-of-Day Interactive Greeting Engine
/// - Uses CoreLocation (coarse kilometer accuracy, zero battery drain) + CLGeocoder city + free Open-Meteo API
/// - Falls back seamlessly to exact local time-of-day if offline or permission is pending
/// - 20-minute cache so opening Frax stays instant & butter-smooth
@MainActor
final class WeatherGreetingService: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let shared = WeatherGreetingService()

    @Published private(set) var mood: FraxWeatherMood = .sunnyMorning
    @Published private(set) var cityName: String? = nil
    @Published private(set) var temperatureC: Int? = nil
    @Published private(set) var messageIndex: Int = 0

    private let locationManager = CLLocationManager()
    private var lastFetchDate: Date?
    private var isFetching = false

    private override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
        applyTimeFallback()
    }

    var timeOfDayLabel: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<11: return "Selamat pagi"
        case 11..<15: return "Selamat siang"
        case 15..<18: return "Selamat sore"
        default: return "Selamat malam"
        }
    }

    var weatherBadgeText: String {
        var parts: [String] = []
        if let city = cityName, !city.isEmpty { parts.append(city) }
        if let temp = temperatureC { parts.append("\(temp)°") }
        parts.append(mood.label)
        return parts.joined(separator: " · ")
    }

    var interactiveLine: String {
        let lines = contextualLines(for: mood)
        return lines[messageIndex % lines.count]
    }

    func cycleInteractiveGreeting() {
        messageIndex = (messageIndex + 1) % contextualLines(for: mood).count
        refreshIfNeeded(force: false)
    }

    func refreshIfNeeded(force: Bool = false) {
        if ProcessInfo.processInfo.arguments.contains("-UITestShowcase") {
            cityName = "Ende"
            temperatureC = 28
            mood = .sunnyMorning
            return
        }

        applyTimeFallbackIfUnfetched()

        if !force, let last = lastFetchDate, Date().timeIntervalSince(last) < 1200 {
            return
        }
        guard !isFetching else { return }

        let status = locationManager.authorizationStatus
        switch status {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            isFetching = true
            locationManager.requestLocation()
        default:
            applyTimeFallback()
        }
    }

    private func applyTimeFallbackIfUnfetched() {
        if lastFetchDate == nil {
            applyTimeFallback()
        }
    }

    private func applyTimeFallback() {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<11: mood = .sunnyMorning
        case 11..<15: mood = .brightDay
        case 15..<18: mood = .goldenAfternoon
        default: mood = .clearNight
        }
    }

    // MARK: - CLLocationManagerDelegate
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            let st = manager.authorizationStatus
            if st == .authorizedWhenInUse || st == .authorizedAlways {
                self.isFetching = true
                manager.requestLocation()
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        Task { @MainActor in
            await self.fetchWeatherAndCity(for: loc)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            self.isFetching = false
            self.applyTimeFallbackIfUnfetched()
        }
    }

    private func fetchWeatherAndCity(for location: CLLocation) async {
        defer { isFetching = false }

        // 1. Reverse-geocode local city name asynchronously
        let geocoder = CLGeocoder()
        if let placemarks = try? await geocoder.reverseGeocodeLocation(location),
           let place = placemarks.first {
            self.cityName = place.locality ?? place.subAdministrativeArea ?? place.administrativeArea
        }

        // 2. Fetch live local weather from Open-Meteo (zero API key, fast JSON)
        let lat = String(format: "%.4f", location.coordinate.latitude)
        let lon = String(format: "%.4f", location.coordinate.longitude)
        guard let url = URL(string: "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current=temperature_2m,weather_code,is_day&timezone=auto") else {
            return
        }

        do {
            var req = URLRequest(url: url)
            req.timeoutInterval = 8
            let (data, _) = try await URLSession.shared.data(for: req)
            let decoded = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
            self.temperatureC = Int(round(decoded.current.temperature_2m))
            self.mood = Self.mapWMO(code: decoded.current.weather_code, isDay: decoded.current.is_day == 1)
            self.lastFetchDate = Date()
        } catch {
            applyTimeFallbackIfUnfetched()
        }
    }

    private static func mapWMO(code: Int, isDay: Bool) -> FraxWeatherMood {
        let hour = Calendar.current.component(.hour, from: Date())
        switch code {
        case 95, 96, 99:
            return .stormy
        case 51...67, 80...82:
            return .rainy
        case 2, 3, 45, 48:
            return .partlyCloudy
        default:
            if !isDay || hour >= 18 || hour < 5 { return .clearNight }
            if hour < 11 { return .sunnyMorning }
            if hour >= 15 { return .goldenAfternoon }
            return .brightDay
        }
    }

    private func contextualLines(for mood: FraxWeatherMood) -> [String] {
        switch mood {
        case .sunnyMorning:
            return [
                "Pagi cerah buat mulai hari & cek arus kas.",
                "Semangat pagi — kopi sudah aman di anggaran?",
                "Langkah kecil hari ini jaga ritme tabunganmu."
            ]
        case .brightDay:
            return [
                "Siang terik di luar, tetap santai pantau saldo.",
                "Makan siang enak tetap hemat sesuai batas harian.",
                "Semua rekening & pengeluaranmu terpantau rapi."
            ]
        case .goldenAfternoon:
            return [
                "Sore hangat — waktunya cek pengeluaran hari ini.",
                "Menjelang senja, pastikan arus kas tetap seimbang.",
                "Rehat sebentar, saldo & targetmu masih di jalur."
            ]
        case .clearNight:
            return [
                "Malam tenang — ringkasan brankasmu sudah rapi.",
                "Waktunya istirahat, transaksi hari ini tercatat aman.",
                "Tutup hari dengan tenang & persiapan esok lebih baik."
            ]
        case .partlyCloudy:
            return [
                "Langit teduh dan nyaman buat atur rencana pekan ini.",
                "Cuaca adem, cocok evaluasi target tabunganmu.",
                "Hari yang tenang untuk jaga pengeluaran tetap tipis."
            ]
        case .rainy:
            return [
                "Hujan turun di luar — tetap hangat & aman di dalam.",
                "Lagi hujan, jangan lupa catat kalau pesan makanan hangat.",
                "Nikmati suasana hujan, keuanganmu tetap terkendali."
            ]
        case .stormy:
            return [
                "Hujan petir di luar — jaga keselamatan & tetap di dalam.",
                "Cuaca lagi kurang bersahabat, santai saja di rumah dulu.",
                "Semua dompet & catatanmu aman terlindungi."
            ]
        }
    }
}
