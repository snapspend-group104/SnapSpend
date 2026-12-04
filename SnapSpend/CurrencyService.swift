//
//  CurrencyService.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 12/3/26.
//

import Foundation

// Exchange rates from the Frankfurter API (free, no API key)
// https://api.frankfurter.dev/v1/latest?base=EUR&symbols=USD
enum CurrencyService {

    // Currencies the user can pick when adding an expense
    static let currencies = ["USD", "EUR", "GBP", "CAD", "MXN", "JPY", "BRL", "COP"]

    struct RatesResponse: Decodable {
        let amount: Double
        let base: String
        let date: String
        let rates: [String: Double]
    }

    enum CurrencyError: LocalizedError {
        case badResponse
        case unknownCurrency(String)

        var errorDescription: String? {
            switch self {
            case .badResponse: return "Couldn't get the exchange rate, try again."
            case .unknownCurrency(let code): return "Unknown currency \(code)."
            }
        }
    }

    // How much 1 unit of `from` is in `to`
    static func rate(from: String, to: String) async throws -> Double {
        if from == to { return 1 }

        var components = URLComponents(string: "https://api.frankfurter.dev/v1/latest")!
        components.queryItems = [
            URLQueryItem(name: "base", value: from),
            URLQueryItem(name: "symbols", value: to)
        ]

        let (data, response) = try await URLSession.shared.data(from: components.url!)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw CurrencyError.badResponse
        }

        let decoded = try JSONDecoder().decode(RatesResponse.self, from: data)
        guard let rate = decoded.rates[to] else {
            throw CurrencyError.unknownCurrency(to)
        }
        return rate
    }

    static func convert(_ amount: Double, from: String, to: String) async throws -> Double {
        let rate = try await rate(from: from.uppercased(), to: to.uppercased())
        return (amount * rate * 100).rounded() / 100
    }
}
