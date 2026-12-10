final class MyNFTPresenter: MyNFTPresenterProtocol {
    weak var view: MyNFTViewProtocol?
    private let nfts: [Nft]
    private let likes: [String]
    
    init(nfts: [Nft], likes: [String]) {
        self.nfts = nfts
        self.likes = likes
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
