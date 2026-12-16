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
        // Отправляем лайки в виде строки через запятую (как ожидает form-urlencoded)
        return ["likes": likes.joined(separator: ",")]
    }
}
