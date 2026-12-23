//
//  TransactionListView.swift
//  Kakeibo
//
//  Created by Sakkaraj Tuwajit on 17/11/26.
//

import SwiftUI
import SwiftData
import PhotosUI

struct TransactionListView: View {
    @State private var showingAdd = false
    @State private var showingChooser = false
    @State private var showingPhotosPicker = false
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var drafts: [ReceiptDraft] = []
    @State private var showingReview = false
    
    @AppStorage("receiptLanguage") private var receiptLanguage: ReceiptLanguage = .fromDevice
    
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]

    var body: some View {
        KakeiboScreen("Transactions") {
            ZStack(alignment: .bottomTrailing) {
                List {
                    if transactions.isEmpty {
                        Text("No transaction yet")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(transactions) { transaction in
                            VStack(alignment: .leading) {
                                Text(transaction.amount, format: .number)
                                Text(transaction.pillar.label)
                                if !transaction.note.isEmpty {
                                    Text(transaction.note)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
                
                VStack(alignment: .trailing, spacing: 12) {
                    if showingChooser {
                        Button {
                            showingChooser = false
                            showingAdd = true
                        } label: {
                            Label("Manual", systemImage: "square.and.pencil")
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .glassEffect(.regular.interactive(), in: .capsule)
                        
                        Button {
                            showingChooser = false
                            showingPhotosPicker = true
                        } label: {
                            Label("Photos", systemImage: "photo")
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .glassEffect(.regular.interactive(), in: .capsule)
                    }
                    Button {
                        withAnimation(.snappy) { showingChooser.toggle() }
                    } label: {
                        Image(systemName: showingChooser ? "xmark" : "plus")
                            .font(.title2)
                            .padding(16)
                            .contentTransition(.symbolEffect(.replace))
                    }
                    .glassEffect(.regular.interactive(), in: .circle)
                }
                .padding()
            }
            .sheet(isPresented: $showingAdd) {
                AddTransactionView()
            }
            .photosPicker(isPresented: $showingPhotosPicker, selection: $selectedPhotos, maxSelectionCount: 5, matching: .images)
            .onChange(of: selectedPhotos) {_, items in
                guard !items.isEmpty else { return }
                Task {
                    var dataList: [Data] = []
                    for item in items {
                        if let data = try? await item.loadTransferable(type: Data.self) {
                            dataList.append(data)
                        }
                    }
                    drafts = await ReceiptReader.readAll(imageDataList: dataList, language: receiptLanguage)
                    selectedPhotos = []
                    showingReview = true
                }
            }
            .sheet(isPresented: $showingReview) {
                ReviewReceiptsView(drafts: drafts)
            }
        }
    }
}

#Preview {
    TransactionListView()
        .modelContainer(for: Transaction.self, inMemory: true)
}
