extension String {
    func capitalize() -> String {
        guard let firstChar = first else { return "" }
        return firstChar.uppercased() + dropFirst().lowercased()
    }
}
