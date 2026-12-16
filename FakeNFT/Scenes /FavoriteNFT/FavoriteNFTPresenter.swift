import Foundation

final class FavoriteNFTPresenter: FavoriteNFTPresenterProtocol {
    weak var view: FavoriteNFTViewProtocol?
    private let nfts: [Nft]
    
    init(nfts: [Nft]) {
        self.nfts = nfts
    }
    
    func viewDidLoad() {
        view?.hideLoading()
        if nfts.isEmpty {
            view?.showEmptyState()
        } else {
            view?.showNfts(nfts)
        }
    }
}
