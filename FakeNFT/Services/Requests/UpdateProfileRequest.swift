import Foundation

struct UpdateProfileRequest: NetworkRequest {
    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/profile/1")
    }
    var httpMethod: HttpMethod { .put }
    var dto: Dto?
}

struct UpdateProfileDto: Dto {
    let likes: [String]
    
    func asDictionary() -> [String: String] {
        if likes.isEmpty {
            return ["likes": "[]"]
        }
        return ["likes": likes.joined(separator: ",")]
    }
}
