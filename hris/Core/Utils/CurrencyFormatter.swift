import Foundation

enum CurrencyFormatter {
    private static let rupiahFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "id_ID")
        formatter.numberStyle = .currency
        formatter.currencySymbol = "Rp "
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 0
        return formatter
    }()

    static func formatRupiah(_ amount: Double) -> String {
        rupiahFormatter.string(from: NSNumber(value: amount)) ?? "Rp \(Int(amount))"
    }

    static func tryFormatRupiah(_ amount: String?) -> String {
        guard let amount, !amount.isEmpty else { return "-" }
        guard let parsed = Double(amount) else { return amount }
        return formatRupiah(parsed)
    }
}
