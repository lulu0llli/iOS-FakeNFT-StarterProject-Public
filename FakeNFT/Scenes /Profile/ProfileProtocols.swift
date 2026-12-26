import Foundation

protocol ProfileViewProtocol: AnyObject {
    func showLoading()
    func hideLoading()
    func showProfile(_ profile: Profile)
    func showError(message: String)
    func showEditScreen(with profile: Profile)
    func navigateToMyNfts(with nfts: [Nft])
    func navigateToFavorites(with nfts: [Nft])
    func showWebsite(urlString: String?)
}

protocol ProfilePresenterProtocol: AnyObject {
    var view: ProfileViewProtocol? { get set }
    func viewDidLoad()
    func didTapMyNFTs()
    func didTapFavorites()
    func didTapEdit()
    func didTapWebsite(urlString: String?)
    func updateProfile(with newProfile: Profile)
    func didTapLike(nftId: String)
}
