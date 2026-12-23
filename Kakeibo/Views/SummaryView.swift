//
//  SummaryView.swift
//  Kakeibo
//
//  Created by Sakkaraj Tuwajit on 17/11/26.
//

import SwiftUI
import SwiftData
import Charts

private enum SummaryPeriod: String, CaseIterable, Identifiable {
    case thisMonth, specificMonth, interval
    
    var id: String { rawValue }
    
    var label: String {
        switch self {
        case .thisMonth: "This Month"
        case .specificMonth: "Month"
        case .interval: "Interval"
        }
    }
}

struct SummaryView: View {
    @Query private var transactions: [Transaction]
    
    @State private var fromDate = Date.now
    @State private var toDate = Date.now
    @State private var period: SummaryPeriod = .thisMonth
    
    private var rangeStart: Date {
        let date: Date
        switch period {
        case .thisMonth: date = .now
        case .specificMonth: date = fromDate
        case .interval: date = min(fromDate, toDate)
        }
        return Calendar.current.dateInterval(of: .month, for: date)?.start ?? date
    }
    
    private var rangeEnd: Date {
        let date: Date
        switch period {
        case .thisMonth: date = .now
        case .specificMonth: date = fromDate
        case .interval: date = max(fromDate, toDate)
        }
        return Calendar.current.dateInterval(of: .month, for: date)?.end ?? date
    }
    
    private var inRange: [Transaction] {
        transactions.filter { $0.date >= rangeStart && $0.date < rangeEnd }
    }
    
    private var months: [Date] {
        var result: [Date] = []
        var day = rangeStart
        while day < rangeEnd {
            result.append(day)
            day = Calendar.current.date(byAdding: .month, value: 1, to: day) ?? rangeEnd
        }
        return result
    }
    
    private func total(for pillar: KakeiboPillar, in items: [Transaction] = []) -> Decimal {
        let source = items.isEmpty ? inRange : items
        return source.filter { $0.pillar == pillar }.reduce(0) { $0 + $1.amount}
    }
    
    private func amount(month: Date, pillar: KakeiboPillar) -> Double {
        let start = month
        let end = Calendar.current.date(byAdding: .month, value: 1, to: month) ?? month
        let sum = transactions
            .filter { $0.date >= start && $0.date < end && $0.pillar == pillar }
            .reduce(Decimal(0)) { $0 + $1.amount }
        return NSDecimalNumber(decimal: sum).doubleValue
    }
    
    var body: some View {
        KakeiboScreen("Summary") {
            List {
                Section("Period") {
                    Picker("Period", selection: $period) {
                        ForEach(SummaryPeriod.allCases) {option in
                            Text(option.label).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    
                    if period == .specificMonth {
                        DatePicker("Month", selection: $fromDate, displayedComponents: .date)
                    }
                    
                    if period == .interval {
                        DatePicker("From", selection: $fromDate, displayedComponents: .date)
                        DatePicker("To", selection: $toDate, displayedComponents: .date)
                    }
                }
                
                Section("Totals") {
                    ForEach(KakeiboPillar.allCases) {pillar in
                        HStack {
                            Text(pillar.label)
                            Spacer()
                            Text(total(for: pillar), format: .number)
                        }
                    }
                }
                Section("This month") {
                    Chart {
                        ForEach(months, id: \.self) { month in
                            ForEach(KakeiboPillar.allCases) { pillar in
                                BarMark(
                                    x: .value("Month", month, unit: .month),
                                    y: .value("Amount", amount(month: month, pillar: pillar))
                                )
                                .foregroundStyle(by: .value("Pillar", pillar.label))
                            }
                        }
                    }
                    .frame(height: 220)
                    .chartXAxis{
                        AxisMarks(values: .stride(by: .month)) { _ in
                            AxisGridLine()
                            AxisValueLabel(format: .dateTime.month(.abbreviated))
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    SummaryView()
        .modelContainer(for: Transaction.self, inMemory: true)
}
