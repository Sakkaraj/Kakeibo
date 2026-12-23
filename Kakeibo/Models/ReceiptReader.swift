//
//  ReceiptReader.swift
//  Kakeibo
//
//  Created by Sakkaraj Tuwajit on 18/11/26.
//

import Foundation
import Vision

struct ReceiptDraft {
    var amount: Decimal?
    var note: String
    var rawText: String
}

enum ReceiptLanguage: String, CaseIterable, Identifiable{
    case thai, japanese, english
    
    var id: String { rawValue }
    var label: String {
        switch self {
        case .thai: "Thai"
        case .japanese: "Japanese"
        case .english: "English"
        }
    }
    
    nonisolated static var fromDevice: ReceiptLanguage {
        let preferred = Locale.preferredLanguages.first ?? "en"
        let code = Locale(identifier: preferred).language.languageCode?.identifier
        
        switch code {
        case "th": return .thai
        case "ja": return .japanese
        default: return .english
        }
    }
    
    var recognitionLanguage: [Locale.Language] {
        switch self {
        case .thai:
            [Locale.Language(identifier: "th"), Locale.Language(identifier: "en")]
        case .japanese:
            [Locale.Language(identifier: "ja"), Locale.Language(identifier: "en")]
        case .english:
            [Locale.Language(identifier: "en")]
        }
    }
    
    var customWords: [String] {
        switch self {
        case .thai:
            ["รวม", "บาท"]
        case .japanese:
            ["合計", "税込", "税抜", "円", "¥"]
        case .english:
            ["TOTAL", "AMOUNT"]
        }
    }
}

enum ReceiptReader {
    static func read(imageData: Data, language: ReceiptLanguage = .fromDevice) async throws -> ReceiptDraft {
        var request = RecognizeDocumentsRequest()
        request.textRecognitionOptions.automaticallyDetectLanguage = true
        request.textRecognitionOptions.recognitionLanguages = language.recognitionLanguage
        request.textRecognitionOptions.customWords = language.customWords
        
        let observations = try await request.perform(on: imageData)
        guard let document = observations.first?.document else {
            return ReceiptDraft(amount: nil, note: "", rawText: "")
        }
        
        let rawText = document.text.transcript
        let note = document.title?.transcript ?? ""
        
        return ReceiptDraft(amount: guessAmount(from: rawText),note: note, rawText: rawText)
    }
    
    static func readAll(imageDataList: [Data], language: ReceiptLanguage = .fromDevice) async -> [ReceiptDraft] {
        var drafts: [ReceiptDraft] = []
        for data in imageDataList {
            if let draft = try? await read(imageData: data, language: language) {
                drafts.append(draft)
            }
        }
        return drafts
    }
    
    private static func guessAmount(from text: String) -> Decimal? {
        let pattern = #/(\d{1,3}(?:,\d{3})*(?:\.\d{2})|\d+\.\d{2})/#
        let values = text.matches(of: pattern).compactMap { match -> Decimal? in
            Decimal(string: String(match.output.1).replacingOccurrences(of: ",", with: ""))
        }
        return values.max()
    }
}
