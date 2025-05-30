//
//  Brand.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 5/23/25.
//

import Foundation

struct Brand: Codable, Identifiable {
  let id: Int
  let name: String
  var nameCn: String { name }
}
