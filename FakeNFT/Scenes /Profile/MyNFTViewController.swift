import UIKit

final class MyNFTViewController: UIViewController, MyNFTViewProtocol {
    
    // MARK: - Constants
    private enum Constants {
        static let rowHeight: CGFloat = 140
        static let sortButtonSize: CGFloat = 42
        static let sortIconWidth: CGFloat = 21
        static let sortIconHeight: CGFloat = 12.6
    }
    
    // MARK: - Properties
    private let presenter: MyNFTPresenterProtocol
    private var nfts: [Nft] = []
    
    // Массив лайков и замыкание для передачи нажатий
    var likes: [String] = []
    var onLikeTapped: ((String) -> Void)?
    
    // MARK: - UI Элементы
    private lazy var tableView: UITableView = {
        let tableView = UITableView()
        tableView.register(MyNFTCell.self, forCellReuseIdentifier: MyNFTCell.identifier)
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    private lazy var emptyLabel: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString("Empty.myNFTs", comment: "У вас пока нет NFT")
        label.font = UIFont(name: "SFProText-Bold", size: 17) ?? .systemFont(ofSize: 17, weight: .bold)
        label.textColor = UIColor(named: "YPBlack") ?? .black
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Init
    init(presenter: MyNFTPresenterProtocol) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Жизненный цикл
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        hidesBottomBarWhenPushed = true
        setupNavigationBar()
        setupUI()
        presenter.viewDidLoad()
    }
    
    // MARK: - Setup UI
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
        
        let sortButtonView = makeSortButton()
        let sortBarButtonItem = UIBarButtonItem(customView: sortButtonView)
        navigationItem.rightBarButtonItem = sortBarButtonItem
        
        let titleLabel = UILabel()
        titleLabel.text = NSLocalizedString("Profile.myNFTs", comment: "Мои NFT")
        titleLabel.font = UIFont(name: "SFProText-Bold", size: 17) ?? .systemFont(ofSize: 17, weight: .bold)
        titleLabel.textColor = UIColor(named: "YPBlack") ?? .black
        titleLabel.textAlignment = .center
        navigationItem.titleView = titleLabel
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
        view.addSubview(tableView)
        view.addSubview(emptyLabel)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    // MARK: - Actions
    @objc private func didTapBack() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func didTapSort() {
        let alert = UIAlertController(title: NSLocalizedString("Sort.title", comment: "Сортировка"), message: nil, preferredStyle: .actionSheet)
        
        for sortType in NftSortType.allCases {
            let action = UIAlertAction(title: sortType.title, style: .default) { [weak self] _ in
                self?.applySorting(type: sortType)
            }
            alert.addAction(action)
        }
        
        alert.addAction(UIAlertAction(title: NSLocalizedString("Sort.close", comment: "Отмена"), style: .cancel))
        
        if let popover = alert.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItem
        }
        
        present(alert, animated: true)
    }
    
    private func applySorting(type: NftSortType) {
        switch type {
        case .byPrice:
            nfts.sort { $0.price > $1.price }
        case .byRating:
            nfts.sort { $0.rating > $1.rating }
        case .byName:
            nfts.sort { $0.name < $1.name }
        }
        tableView.reloadData()
    }
    
    // MARK: - MyNFTViewProtocol
    func showLoading() {}
    func hideLoading() {}
    
    func showNfts(_ nfts: [Nft]) {
        self.nfts = nfts
        tableView.isHidden = false
        emptyLabel.isHidden = true
        tableView.reloadData()
    }
    
    func showEmptyState() {
        tableView.isHidden = true
        emptyLabel.isHidden = false
    }
}

// MARK: - UITableViewDataSource
extension MyNFTViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        nfts.count
    }
    
    // Настройка ячейки
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: MyNFTCell.identifier, for: indexPath) as? MyNFTCell else {
            return UITableViewCell()
        }
        
        let nft = nfts[indexPath.row]
        let isLiked = likes.contains(nft.id)
        
        cell.configure(with: nft, isLiked: isLiked)
        
        // Нажатие на сердечко
        cell.onLikeTapped = { [weak self] in
            guard let self = self else { return }
            
            // 1. Локально переключаем лайк (чтобы UI обновился мгновенно)
            if let index = self.likes.firstIndex(of: nft.id) {
                self.likes.remove(at: index)
            } else {
                self.likes.append(nft.id)
            }
            
            // 2. Обновляем только эту ячейку
            self.tableView.reloadRows(at: [indexPath], with: .none)
            
            // 3. Сообщаем презентеру, чтобы он отправил запрос на сервер
            self.onLikeTapped?(nft.id)
        }
        
        cell.selectionStyle = .none
        return cell
    }
}

// MARK: - UITableViewDelegate
extension MyNFTViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        Constants.rowHeight
    }
}
