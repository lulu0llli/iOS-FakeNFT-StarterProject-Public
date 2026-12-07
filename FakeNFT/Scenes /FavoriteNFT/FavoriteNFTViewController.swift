import UIKit

final class FavoriteNFTViewController: UIViewController, FavoriteNFTViewProtocol {
    
    private let presenter: FavoriteNFTPresenterProtocol
    private var nfts: [Nft] = []
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        // Отступы между ячейками 12, как в макете
        layout.minimumInteritemSpacing = 12
        layout.minimumLineSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.register(FavoriteNFTCell.self, forCellWithReuseIdentifier: FavoriteNFTCell.identifier)
        collection.backgroundColor = .clear
        collection.dataSource = self
        collection.delegate = self
        collection.translatesAutoresizingMaskIntoConstraints = false
        return collection
    }()
    
    private lazy var emptyLabel: UILabel = {
        let label = UILabel()
        label.text = "У Вас ещё нет избранных NFT"
        label.font = UIFont(name: "SFProText-Bold", size: 17) ?? .systemFont(ofSize: 17, weight: .bold)
        label.textColor = UIColor(named: "YPBlack") ?? .black
        label.textAlignment = .center
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    init(presenter: FavoriteNFTPresenterProtocol) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        hidesBottomBarWhenPushed = true
        setupNavigationBar()
        setupUI()
        presenter.viewDidLoad()
    }
    
    private func setupNavigationBar() {
        let backButton = UIBarButtonItem(
            image: UIImage(systemName: "chevron.backward"),
            style: .plain,
            target: self,
            action: #selector(didTapBack)
        )
        backButton.tintColor = UIColor(named: "YPBlack") ?? .black
        navigationItem.leftBarButtonItem = backButton
        navigationItem.hidesBackButton = true
        
        let titleLabel = UILabel()
        titleLabel.text = "Избранные NFT"
        titleLabel.font = UIFont(name: "SFProText-Bold", size: 17) ?? .systemFont(ofSize: 17, weight: .bold)
        titleLabel.textColor = UIColor(named: "YPBlack") ?? .black
        titleLabel.textAlignment = .center
        navigationItem.titleView = titleLabel
    }
    
    @objc private func didTapBack() {
        navigationController?.popViewController(animated: true)
    }
    
    private func setupUI() {
        view.addSubview(collectionView)
        view.addSubview(emptyLabel)
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    // MARK: - View Protocol
    func showLoading() {}
    func hideLoading() {}
    
    func showNfts(_ nfts: [Nft]) {
        self.nfts = nfts
        collectionView.isHidden = false
        emptyLabel.isHidden = true
        collectionView.reloadData()
    }
    
    func showEmptyState() {
        collectionView.isHidden = true
        emptyLabel.isHidden = false
    }
}

// MARK: - UICollectionViewDataSource
extension FavoriteNFTViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        nfts.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: FavoriteNFTCell.identifier, for: indexPath) as? FavoriteNFTCell else {
            return UICollectionViewCell()
        }
        cell.configure(with: nfts[indexPath.item])
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension FavoriteNFTViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // Высчитываем ширину: (ширина экрана - отступы 16 слева + 16 справа - 12 между ячейками) / 2
        let padding: CGFloat = 16 + 16 + 12
        let availableWidth = view.bounds.width - padding
        let width = availableWidth / 2
        return CGSize(width: width, height: 80) // Высота из макета
    }
}
