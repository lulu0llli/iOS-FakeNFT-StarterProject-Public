import Foundation

protocol MyNFTViewProtocol: AnyObject {
    func showLoading()
    func hideLoading()
    func showNfts(_ nfts: [Nft])
    func showEmptyState()
}

protocol MyNFTPresenterProtocol: AnyObject {
    var view: MyNFTViewProtocol? { get set }
    func viewDidLoad()
}
