extension String {
    var menuTitle: String {
        let line = split(whereSeparator: \.isNewline).first.map(String.init) ?? self
        return line.count > 48 ? line.prefix(47) + "…" : line
    }
}
