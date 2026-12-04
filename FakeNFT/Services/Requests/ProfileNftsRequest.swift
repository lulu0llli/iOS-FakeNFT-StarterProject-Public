import Foundation

struct ProfileNftsRequest: NetworkRequest {
    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/nft")
    }
    var httpMethod: HttpMethod { .get }
    var dto: Dto? { nil }
}
