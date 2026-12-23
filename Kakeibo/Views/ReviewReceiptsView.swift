//
//  ReviewReceiptsView.swift
//  Kakeibo
//
//  Created by Sakkaraj Tuwajit on 18/11/26.
//

import SwiftUI
import SwiftData

struct ReviewReceiptsView: View {
    let drafts: [ReceiptDraft]
    @State private var draftToEdit: ReceiptDraft?
    
    var body: some View {
        NavigationStack {
            List(drafts.indices, id: \.self) { index in
            let draft = drafts[index]
                Button {
                    draftToEdit = draft
                } label: {
                    VStack(alignment: .leading) {
                        Text(draft.amount ?? 0, format: .number)
                        if !draft.note.isEmpty {
                            Text(draft.note)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Review Receipts")
            .sheet(isPresented: Binding(
                get: {draftToEdit != nil },
                set: { if !$0 { draftToEdit = nil } }
            )) {
                AddTransactionView(draft: draftToEdit)
            }
        }
    }
}
