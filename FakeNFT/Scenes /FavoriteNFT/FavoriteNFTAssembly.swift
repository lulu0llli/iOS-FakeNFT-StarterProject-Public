import UIKit

final class FavoriteNFTAssembly {
    
    static func assemble(with nfts: [Nft],
                         likes: [String],
                         onUnlikeTapped: @escaping (String) -> Void) -> UIViewController {
        let presenter = FavoriteNFTPresenter(nfts: nfts)
        let viewController = FavoriteNFTViewController(
            presenter: presenter,
            likes: likes,
            onUnlikeTapped: onUnlikeTapped
        )
        presenter.view = viewController
        return viewController
    }
}
