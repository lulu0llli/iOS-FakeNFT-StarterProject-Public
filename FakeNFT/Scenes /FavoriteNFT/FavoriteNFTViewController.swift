import UIKit

final class FavoriteNFTViewController: UIViewController, FavoriteNFTViewProtocol {
    
    private enum Constants {
        static let sortButtonSize: CGFloat = 42
        static let sortIconWidth: CGFloat = 21
        static let sortIconHeight: CGFloat = 12.6
        static let interitemSpacing: CGFloat = 12
        static let lineSpacing: CGFloat = 12
        static let sectionInset: CGFloat = 16
        static let itemHeight: CGFloat = 80
    }
    
    private enum UserDefaultsKeys {
        static let sortType = "favoriteNFTSortType"
    }
    
    private let presenter: FavoriteNFTPresenterProtocol
    private var nfts: [Nft] = []
    private var currentSortType: NftSortType = .byRating
    
    // Лайки и замыкание для удаления
    private var likes: [String]
    private let onUnlikeTapped: (String) -> Void
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = Constants.interitemSpacing
        layout.minimumLineSpacing = Constants.lineSpacing
        layout.sectionInset = UIEdgeInsets(
            top: Constants.sectionInset,
            left: Constants.sectionInset,
            bottom: Constants.sectionInset,
            right: Constants.sectionInset
        )
        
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
        label.text = NSLocalizedString("Empty.favoriteNFTs", comment: "У Вас ещё нет избранных NFT")
        label.font = UIFont(name: "SFProText-Bold", size: 17) ?? .systemFont(ofSize: 17, weight: .bold)
        label.textColor = UIColor(named: "YPBlack") ?? .black
        label.textAlignment = .center
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // Инициализатор с likes и onUnlikeTapped
    init(presenter: FavoriteNFTPresenterProtocol,
         likes: [String],
         onUnlikeTapped: @escaping (String) -> Void) {
        self.presenter = presenter
        self.likes = likes
        self.onUnlikeTapped = onUnlikeTapped
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        if let savedRaw = UserDefaults.standard.value(forKey: UserDefaultsKeys.sortType) as? Int,
           let savedType = NftSortType(rawValue: savedRaw) {
            currentSortType = savedType
        }
        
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
        titleLabel.text = NSLocalizedString("Profile.favoriteNFTs", comment: "Избранные NFT")
        titleLabel.font = UIFont(name: "SFProText-Bold", size: 17) ?? .systemFont(ofSize: 17, weight: .bold)
        titleLabel.textColor = UIColor(named: "YPBlack") ?? .black
        titleLabel.textAlignment = .center
        navigationItem.titleView = titleLabel
        
        let sortButtonView = makeSortButton()
        let sortBarButtonItem = UIBarButtonItem(customView: sortButtonView)
        navigationItem.rightBarButtonItem = sortBarButtonItem
    }
    
    private func makeSortButton() -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.widthAnchor.constraint(equalToConstant: Constants.sortButtonSize).isActive = true
        button.heightAnchor.constraint(equalToConstant: Constants.sortButtonSize).isActive = true
        button.addTarget(self, action: #selector(didTapSort), for: .touchUpInside)
        
        let iconView = UIImageView()
        iconView.image = UIImage(named: "SortIcon")
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.isUserInteractionEnabled = false
        
        button.addSubview(iconView)
        
        NSLayoutConstraint.activate([
            iconView.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: Constants.sortIconWidth),
            iconView.heightAnchor.constraint(equalToConstant: Constants.sortIconHeight)
        ])
        
        return button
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
    
    @objc private func didTapSort() {
        let alert = UIAlertController(title: NSLocalizedString("Sort.title", comment: "Сортировка"), message: nil, preferredStyle: .actionSheet)
        
        for sortType in NftSortType.allCases {
            let action = UIAlertAction(title: sortType.title, style: .default) { [weak self] _ in
                self?.applySorting(type: sortType)
            }
            alert.addAction(action)
        }
        
        alert.addAction(UIAlertAction(title: NSLocalizedString("Sort.close", comment: "Закрыть"), style: .cancel))
        
        if let popover = alert.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItem
        }
        
        present(alert, animated: true)
    }
    
    private func applySorting(type: NftSortType) {
        currentSortType = type
        UserDefaults.standard.set(type.rawValue, forKey: UserDefaultsKeys.sortType)
        
        switch type {
        case .byPrice:
            nfts.sort { $0.price > $1.price }
        case .byRating:
            nfts.sort { $0.rating > $1.rating }
        case .byName:
            nfts.sort { $0.name < $1.name }
        }
        collectionView.reloadData()
    }
    
    @objc private func didTapBack() {
        navigationController?.popViewController(animated: true)
    }
    
    // MARK: - View Protocol
    func showLoading() {}
    func hideLoading() {}
    
    func showNfts(_ nfts: [Nft]) {
        self.nfts = nfts
        collectionView.isHidden = false
        emptyLabel.isHidden = true
        applySorting(type: currentSortType)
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
    
    // Обратотка нажатия на сердечко
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: FavoriteNFTCell.identifier, for: indexPath) as? FavoriteNFTCell else {
            return UICollectionViewCell()
        }
        
        let nft = nfts[indexPath.item]
        cell.configure(with: nft)
        
        cell.onLikeTapped = { [weak self] in
            guard let self else { return }
            
            // 1. Обновляем данные
            self.nfts.removeAll { $0.id == nft.id }
            self.likes.removeAll { $0 == nft.id }
            
            // 2. Перезагружаем коллекцию (просто и безопасно)
            self.collectionView.reloadData()
            
            // 3. Если пусто — показываем заглушку
            if self.nfts.isEmpty {
                self.showEmptyState()
            }
            
            // 4. Сообщаем наверх (PUT-запрос)
            self.onUnlikeTapped(nft.id)
        }
        
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension FavoriteNFTViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let padding = Constants.sectionInset + Constants.sectionInset + Constants.interitemSpacing
        let availableWidth = view.bounds.width - padding
        let width = availableWidth / 2
        return CGSize(width: width, height: Constants.itemHeight)
    }
}
