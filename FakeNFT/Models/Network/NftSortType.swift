import Foundation

enum NftSortType: Int, CaseIterable {
    case byPrice, byRating, byName
    
    var title: String {
        switch self {
        case .byPrice: return NSLocalizedString("Sort.byPrice", comment: "По цене")
        case .byRating: return NSLocalizedString("Sort.byRating", comment: "По рейтингу")
        case .byName: return NSLocalizedString("Sort.byName", comment: "По названию")
        }
    }
}
