import UIKit
import Kingfisher

final class MyNFTCell: UITableViewCell {
    static let identifier = "MyNFTCell"
    
    // Замыкание для передачи нажатия на лайк
    var onLikeTapped: (() -> Void)?
    private var nftId: String?
    
    private enum Constants {
        static let imageSize: CGFloat = 108
        static let likeButtonSize: CGFloat = 40
        static let imageCornerRadius: CGFloat = 12
        static let horizontalPadding: CGFloat = 16
        static let textLeadingPadding: CGFloat = 4
        static let priceTrailingPadding: CGFloat = 55
        static let starSize: CGFloat = 12
    }
    
    // MARK: - UI Элементы
    private lazy var nftImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = Constants.imageCornerRadius
        imageView.layer.masksToBounds = true
        imageView.backgroundColor = .systemGray6
        imageView.contentMode = .scaleAspectFill
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private lazy var likeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.translatesAutoresizingMaskIntoConstraints = false
        // Обработчик нажатия
        button.addTarget(self, action: #selector(didTapLike), for: .touchUpInside)
        return button
    }()
    
    private lazy var infoStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 4
        stack.alignment = .leading
        stack.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "SFProText-Bold", size: 17) ?? .systemFont(ofSize: 17, weight: .bold)
        label.textColor = UIColor(named: "YPBlack") ?? .black
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingTail
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return label
    }()
    
    private lazy var starsStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 2
        return stack
    }()
    
    private lazy var authorLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(named: "YPBlack") ?? .black
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingTail
        return label
    }()
    
    private lazy var priceStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 2
        stack.alignment = .leading
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private lazy var priceTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Цена"
        label.font = UIFont(name: "SFProText-Regular", size: 13) ?? .systemFont(ofSize: 13)
        label.textColor = UIColor(named: "YPBlack") ?? .black
        return label
    }()
    
    private lazy var priceValueLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "SFProText-Bold", size: 17) ?? .systemFont(ofSize: 17, weight: .bold)
        label.textColor = UIColor(named: "YPBlack") ?? .black
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()
    
    // MARK: - Init
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    override func prepareForReuse() {
        super.prepareForReuse()
        nftImageView.image = nil
        nameLabel.text = nil
        authorLabel.attributedText = nil
        priceValueLabel.text = nil
        starsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        likeButton.setImage(nil, for: .normal)
        onLikeTapped = nil
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        contentView.addSubview(nftImageView)
        contentView.addSubview(likeButton)
        contentView.addSubview(infoStackView)
        
        infoStackView.addArrangedSubview(nameLabel)
        infoStackView.addArrangedSubview(starsStackView)
        infoStackView.addArrangedSubview(authorLabel)
        
        priceStackView.addArrangedSubview(priceTitleLabel)
        priceStackView.addArrangedSubview(priceValueLabel)
        contentView.addSubview(priceStackView)
        
        NSLayoutConstraint.activate([
            nftImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.horizontalPadding),
            nftImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            nftImageView.widthAnchor.constraint(equalToConstant: Constants.imageSize),
            nftImageView.heightAnchor.constraint(equalToConstant: Constants.imageSize),
            
            likeButton.topAnchor.constraint(equalTo: nftImageView.topAnchor),
            likeButton.trailingAnchor.constraint(equalTo: nftImageView.trailingAnchor),
            likeButton.widthAnchor.constraint(equalToConstant: Constants.likeButtonSize),
            likeButton.heightAnchor.constraint(equalToConstant: Constants.likeButtonSize),
            
            infoStackView.leadingAnchor.constraint(equalTo: nftImageView.trailingAnchor, constant: Constants.textLeadingPadding),
            infoStackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            infoStackView.trailingAnchor.constraint(lessThanOrEqualTo: priceStackView.leadingAnchor, constant: -8),
            
            priceStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.priceTrailingPadding),
            priceStackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    // MARK: - Configure
    // Метод configure
    func configure(with nft: Nft, isLiked: Bool) {
        self.nftId = nft.id
        nameLabel.text = nft.name
        
        let authorText = "от \(nft.author)"
        let attributedString = NSMutableAttributedString(string: authorText)
        attributedString.addAttribute(.font, value: UIFont(name: "SFProText-Regular", size: 15) ?? .systemFont(ofSize: 15), range: NSRange(location: 0, length: 2))
        attributedString.addAttribute(.font, value: UIFont(name: "SFProText-Regular", size: 13) ?? .systemFont(ofSize: 13), range: NSRange(location: 3, length: authorText.count - 3))
        authorLabel.attributedText = attributedString
        
        priceValueLabel.text = "\(nft.price) ETH"
        setupStars(rating: nft.rating)
        
        // Меняем картинку сердечка
        let imageName = isLiked ? "LikeButtonIconActive" : "LikeButtonIconNoActive"
        let image = UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal)
        likeButton.setImage(image, for: .normal)
        
        if let url = nft.images.first {
            nftImageView.kf.setImage(with: url)
        }
    }
    
    // Обработчик нажатия на сердечко
    @objc private func didTapLike() {
        onLikeTapped?()
    }
    
    private func setupStars(rating: Int) {
        starsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for i in 1...5 {
            let starImageView = UIImageView()
            starImageView.contentMode = .scaleAspectFit
            starImageView.translatesAutoresizingMaskIntoConstraints = false
            starImageView.widthAnchor.constraint(equalToConstant: Constants.starSize).isActive = true
            starImageView.heightAnchor.constraint(equalToConstant: Constants.starSize).isActive = true
            
            if i <= rating {
                starImageView.image = UIImage(named: "StarActive")
            } else {
                starImageView.image = UIImage(named: "StarNoActive")
            }
            starsStackView.addArrangedSubview(starImageView)
        }
    }
}
