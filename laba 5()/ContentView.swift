import SwiftUI

struct ContentView: View {
    @State private var imageData: NasaImage?
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if isLoading {
                    ProgressView("Завантаження...")
                        .padding()
                } else if let image = imageData {
                    AsyncImage(url: URL(string: image.url)) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                        case .success(let img):
                            img
                                .resizable()
                                .scaledToFit()
                                .cornerRadius(10)
                                .shadow(radius: 5)
                        case .failure:
                            Image(systemName: "photo")
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(.gray)
                                .padding()
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(maxHeight: 1000)
                    Text(image.title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Text(image.date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(image.explanation)
                        .font(.body)
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal)
                } else if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .padding()
                } else {
                    Text("Натисни кнопку, щоб завантажити зображення NASA 🚀")
                        .multilineTextAlignment(.center)
                        .padding()
                }
                
                Spacer()
                Button(action: {
                    Task { await fetchImageOfTheDay() }
                }) {
                    Text("Отримати зображення NASA")
                        .fontWeight(.bold)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.horizontal)
                }
            }
            .padding()
            .navigationTitle("NASA Image of the Day")
        }
    }
    
    struct NasaImage: Decodable {
        let title: String
        let explanation: String
        let url: String
        let date: String
        let media_type:String
        let hdurl: String
    }
    func fetchImageOfTheDay() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        let apiKey = "wPUAFm4EyBwWJtXm757MUoWzvkmRqnbHvRrPzYBh"
        let urlString = "https://api.nasa.gov/planetary/apod?count=1&api_key=\(apiKey)"
        
        guard let url = URL(string: urlString) else {
            errorMessage = "Невірна адреса запиту."
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let session = URLSession(configuration: .default)
        
        do {
            let (data, response) = try await session.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
                errorMessage = "Сервер повернув код: \(httpResponse.statusCode)"
                return
            }
            
            // Декодуємо масив і беремо перший елемент
            let decodedArray = try JSONDecoder().decode([NasaImage].self, from: data)
            if let firstImage = decodedArray.first {
                imageData = firstImage
            } else {
                errorMessage = "Немає доступних зображень."
            }
        } catch {
            errorMessage = "Помилка завантаження: \(error.localizedDescription)"
        }
    }
}
