import Foundation
import Combine

final class APIService {
    static let shared = APIService()
    private init() {}

    private let baseURL = URL(string: "http://localhost:4000/api")!

    /// A JSON decoder that turns snake_case keys into camelCase properties
    private let decoder: JSONDecoder = {
      let d = JSONDecoder()
      return d
    }()


    func fetchBrands() -> AnyPublisher<[Brand], Error> {
        let url = baseURL.appendingPathComponent("brands")
        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: [Brand].self, decoder: decoder)
            .eraseToAnyPublisher()
    }

    func fetchRegions() -> AnyPublisher<[Region], Error> {
        let url = baseURL.appendingPathComponent("regions")
        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: [Region].self, decoder: decoder)
            .eraseToAnyPublisher()
    }

    func fetchPeriods() -> AnyPublisher<[Period], Error> {
        let url = baseURL.appendingPathComponent("periods")
        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: [Period].self, decoder: decoder)
            .eraseToAnyPublisher()
    }

    func fetchScores() -> AnyPublisher<[Score], Error> {
        let url = baseURL.appendingPathComponent("scores")
        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: [Score].self, decoder: decoder)
            .eraseToAnyPublisher()
    }
}
