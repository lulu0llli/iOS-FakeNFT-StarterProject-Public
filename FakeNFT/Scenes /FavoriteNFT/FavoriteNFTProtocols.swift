import Foundation

protocol FavoriteNFTViewProtocol: AnyObject {
    func showLoading()
    func hideLoading()
    func showNfts(_ nfts: [Nft])
    func showEmptyState()
}

protocol FavoriteNFTPresenterProtocol: AnyObject {
    var view: FavoriteNFTViewProtocol? { get set }
    func viewDidLoad()
}
