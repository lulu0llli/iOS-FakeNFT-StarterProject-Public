import UIKit

final class MyNFTAssembly {
    static func assemble(with nfts: [Nft]) -> UIViewController {
        let presenter = MyNFTPresenter(nfts: nfts)
        let viewController = MyNFTViewController(presenter: presenter)
        presenter.view = viewController
        return viewController
    }
}
