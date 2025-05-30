//
//  Score.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 5/23/25.
//

import Foundation

struct Score: Decodable {
  let brand: String
  let region: String
  let period: String
  let numericScore: Double

  private enum CodingKeys: String, CodingKey {
    case brand, region, period
    case numericScore = "numeric_score"
  }

  init(from decoder: Decoder) throws {
    let c = try decoder.container(keyedBy: CodingKeys.self)
    brand        = try c.decode(String.self, forKey: .brand)
    region       = try c.decode(String.self, forKey: .region)
    period       = try c.decode(String.self, forKey: .period)

    // numeric_score is a *string* in JSON:
    let raw = try c.decode(String.self, forKey: .numericScore)
    numericScore = Double(raw) ?? 0
  }
}
