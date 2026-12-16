import Foundation

struct NftsRequest: NetworkRequest {
    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/nft")
    }
    var httpMethod: HttpMethod { .get }
    var dto: Dto? { nil }
}
