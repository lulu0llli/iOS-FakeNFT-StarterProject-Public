import UIKit

final class MyNFTAssembly {
    static func assemble(with nfts: [Nft],
                         likes: [String],
                         onLikeTapped: @escaping (String) -> Void) -> UIViewController {
        let presenter = MyNFTPresenter(nfts: nfts)
        let viewController = MyNFTViewController(
            presenter: presenter,
            likes: likes,
            onLikeTapped: onLikeTapped
        )
        presenter.view = viewController
        return viewController
    }
}
