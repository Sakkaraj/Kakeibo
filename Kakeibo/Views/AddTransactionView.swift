//
//  AddTransactionView.swift
//  Kakeibo
//
//  Created by Sakkaraj Tuwajit on 17/11/26.
//

import SwiftUI
import SwiftData

struct AddTransactionView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var amount: Decimal
    @State private var date: Date
    @State private var note: String
    @State private var pillar: KakeiboPillar
    
    init(draft: ReceiptDraft? = nil) {
        _amount = State(initialValue: draft?.amount ?? 0)
        _date = State(initialValue: .now)
        _note = State(initialValue: draft?.note ?? "")
        _pillar = State(initialValue: .needs)
    }
    var body: some View {
        NavigationStack {
            Form {
                TextField("Amount", value: $amount, format: .number)
                    .keyboardType(.decimalPad)
                DatePicker("Date", selection: $date, displayedComponents: .date)
                TextField("Note", text: $note)
                Picker("Pillar", selection: $pillar) {
                    ForEach(KakeiboPillar.allCases) { option in
                        Text(option.label).tag(option)
                    }
                }
            }
            .navigationTitle("New Transaction")
            .toolbar{
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save"){ save() }
                        .disabled(amount <= 0)
                }
            }
        }
    }
    private func save() {
        let transaction = Transaction(amount: amount, date: date, note: note, pillar: pillar)
        modelContext.insert(transaction)
        dismiss()
    }
}

#Preview {
    AddTransactionView()
}
