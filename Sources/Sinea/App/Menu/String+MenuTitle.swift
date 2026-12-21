extension String {
    var menuTitle: String {
        let line = split(whereSeparator: \.isNewline).first.map(String.init) ?? self
        return line.count > 40 ? line.prefix(40) + "…" : line
    }
}
