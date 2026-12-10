import UIKit

final class MyNFTAssembly {
    static func assemble(with nfts: [Nft], likes: [String], onLikeTapped: @escaping (String) -> Void) -> UIViewController {
        let presenter = MyNFTPresenter(nfts: nfts, likes: likes)
        let viewController = MyNFTViewController(presenter: presenter)
        viewController.likes = likes
        viewController.onLikeTapped = onLikeTapped
        presenter.view = viewController
        return viewController
    }
}
