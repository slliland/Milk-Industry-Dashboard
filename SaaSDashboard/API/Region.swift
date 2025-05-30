//
//  Region.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 5/23/25.
//

import Foundation

struct Region: Codable, Identifiable {
  let id: Int
  let name: String  // matches JSON "name"
  var nameCn: String { name }
}
