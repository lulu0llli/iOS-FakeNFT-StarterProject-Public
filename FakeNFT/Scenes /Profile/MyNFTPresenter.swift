import Foundation

final class MyNFTPresenter: MyNFTPresenterProtocol {
    
    weak var view: MyNFTViewProtocol?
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
