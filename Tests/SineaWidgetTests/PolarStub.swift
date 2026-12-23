import Foundation
import Synchronization

@testable import Sinea

nonisolated final class PolarStub: URLProtocol {
    struct Reply: Sendable {
        let status: Int
        let body: String

        static let offline = Reply(status: 0, body: "")
    }

    struct Sent: Sendable {
        let path: String
        let headers: [String: String]
        let body: [String: String]
    }

    private static let routes = Mutex<[String: @Sendable (Sent) -> Reply]>([:])
    private static let log = Mutex<[String: [Sent]]>([:])

    static func serve(_ reply: @escaping @Sendable (Sent) -> Reply) -> (api: URL, session: URLSession) {
        let host = "\(UUID().uuidString.lowercased()).polar.test"
        routes.withLock { $0[host] = reply }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [PolarStub.self]
        return (URL(string: "https://\(host)")!, URLSession(configuration: configuration))
    }

    static func client(reply: @escaping @Sendable (Sent) -> Reply) -> (PolarClient, URL) {
        let (api, session) = serve(reply)
        return (PolarClient(api: api, organizationID: "org-1", session: session), api)
    }

    static func sent(to api: URL) -> [Sent] {
        log.withLock { $0[api.host ?? ""] ?? [] }
    }

    static func remove(_ api: URL) {
        routes.withLock { $0[api.host ?? ""] = nil }
        log.withLock { $0[api.host ?? ""] = nil }
    }

    override static func canInit(with request: URLRequest) -> Bool {
        request.url?.host.map { host in routes.withLock { $0[host] != nil } } ?? false
    }

    override static func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let url = request.url, let host = url.host, let route = Self.routes.withLock({ $0[host] }) else { return }
        let data = request.httpBody ?? request.httpBodyStream.map(Self.read) ?? Data()
        let sent = Sent(
            path: url.path, headers: request.allHTTPHeaderFields ?? [:],
            body: (try? JSONSerialization.jsonObject(with: data)) as? [String: String] ?? [:])
        Self.log.withLock { $0[host, default: []].append(sent) }
        let reply = route(sent)
        guard reply.status > 0, let response = HTTPURLResponse(url: url, statusCode: reply.status, httpVersion: nil, headerFields: nil)
        else {
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(reply.body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}

    private static func read(_ stream: InputStream) -> Data {
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 4_096)
        while stream.hasBytesAvailable {
            let count = stream.read(&buffer, maxLength: buffer.count)
            guard count > 0 else { break }
            data.append(buffer, count: count)
        }
        return data
    }
}
