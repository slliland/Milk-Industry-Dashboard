//  Sale.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 05/30/25.

import Foundation
import SwiftUI

struct Sale: Identifiable {
    let id = UUID()
    let sales: CGFloat
    let weekDay: String
    let periodCode: String
}
