//
//  Transaction.swift
//  Kakeibo
//
//  Created by Sakkaraj Tuwajit on 18/11/26.
//

import Foundation
import SwiftData

enum KakeiboPillar: String, Codable, CaseIterable, Identifiable {
    case needs, wants, culture, unexpected
    
    var id: String { rawValue }
    
    var label: String {
        switch self {
        case .needs: "Needs"
        case .wants: "Wants"
        case .culture: "Culture"
        case .unexpected: "Unexpected"
        }
    }
}

@Model
final class Transaction {
    var amount: Decimal
    var date: Date
    var note: String
    var pillar: KakeiboPillar
    
    init(amount: Decimal, date: Date, note: String, pillar: KakeiboPillar) {
        self.amount = amount
        self.date = date
        self.note = note
        self.pillar = pillar
    }
}
