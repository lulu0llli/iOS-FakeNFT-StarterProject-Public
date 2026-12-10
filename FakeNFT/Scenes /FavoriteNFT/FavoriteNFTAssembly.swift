import UIKit

final class FavoriteNFTAssembly {
    static func assemble(with nfts: [Nft]) -> UIViewController {
        let presenter = FavoriteNFTPresenter(nfts: nfts)
        let viewController = FavoriteNFTViewController(presenter: presenter)
        presenter.view = viewController
        return viewController
    }
}
