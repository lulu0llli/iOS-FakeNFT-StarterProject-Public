import UIKit

enum NftSortType: Int, CaseIterable {
    case byPrice, byRating, byName
    
    var title: String {
        switch self {
        case .byPrice: return "По цене"
        case .byRating: return "По рейтингу"
        case .byName: return "По названию"
        }
    }
}

final class MyNFTViewController: UIViewController, MyNFTViewProtocol {
    
    private let presenter: MyNFTPresenterProtocol
    private var nfts: [Nft] = []
    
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
        label.text = "У вас пока нет NFT"
        label.font = UIFont(name: "SFProText-Bold", size: 17) ?? .systemFont(ofSize: 17, weight: .bold)
        label.textColor = UIColor(named: "YPBlack") ?? .black
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    init(presenter: MyNFTPresenterProtocol) {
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
        // Кастомная кнопка назад (черная стрелка)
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
        
        // Кастомный заголовок
        let titleLabel = UILabel()
        titleLabel.text = "Мои NFT"
        titleLabel.font = UIFont(name: "SFProText-Bold", size: 17) ?? .systemFont(ofSize: 17, weight: .bold)
        titleLabel.textColor = UIColor(named: "YPBlack") ?? .black
        titleLabel.textAlignment = .center
        navigationItem.titleView = titleLabel
    }
    
    private func makeSortButton() -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.widthAnchor.constraint(equalToConstant: 42).isActive = true
        button.heightAnchor.constraint(equalToConstant: 42).isActive = true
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
            iconView.widthAnchor.constraint(equalToConstant: 21),
            iconView.heightAnchor.constraint(equalToConstant: 12.6)
        ])
        
        return button
    }
    
    @objc private func didTapBack() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func didTapSort() {
        let alert = UIAlertController(title: "Сортировка", message: nil, preferredStyle: .actionSheet)
        
        for sortType in NftSortType.allCases {
            let action = UIAlertAction(title: sortType.title, style: .default) { [weak self] _ in
                self?.applySorting(type: sortType)
            }
            alert.addAction(action)
        }
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        
        // Для iPad (чтобы не крашилось)
        if let popover = alert.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItem
        }
        
        present(alert, animated: true)
    }
    
    private func applySorting(type: NftSortType) {
        switch type {
        case .byPrice:
            // По убыванию цены
            nfts.sort { $0.price > $1.price }
        case .byRating:
            // По убыванию рейтинга
            nfts.sort { $0.rating > $1.rating }
        case .byName:
            // По алфавиту (по возрастанию)
            nfts.sort { $0.name < $1.name }
        }
        
        // Сохраняем выбранную сортировку (по желанию, можно добавить UserDefaults)
        
        // Обновляем таблицу
        tableView.reloadData()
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
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: MyNFTCell.identifier, for: indexPath) as? MyNFTCell else {
            return UITableViewCell()
        }
        cell.configure(with: nfts[indexPath.row])
        cell.selectionStyle = .none
        return cell
    }
}

// MARK: - UITableViewDelegate
extension MyNFTViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 140 // Высота из макета
    }
}
