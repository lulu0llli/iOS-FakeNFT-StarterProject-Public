import UIKit
import Kingfisher

final class FavoriteNFTCell: UICollectionViewCell {
    static let identifier = "FavoriteNFTCell"
    
    var onLikeTapped: (() -> Void)?
    
    // MARK: - Constants
    private enum Constants {
        static let imageSize: CGFloat = 80
        static let imageCornerRadius: CGFloat = 12
        static let likeButtonSize: CGFloat = 30
        static let textLeadingPadding: CGFloat = 12
        static let starSize: CGFloat = 12
        static let stackSpacing: CGFloat = 4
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
        let image = UIImage(named: "LikeButtonIconActive")?.withRenderingMode(.alwaysOriginal)
        button.setImage(image, for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(didTapLike), for: .touchUpInside)
        return button
    }()
    
    private lazy var infoStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = Constants.stackSpacing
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
    
    private lazy var priceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "SFProText-Regular", size: 13) ?? .systemFont(ofSize: 13)
        label.textColor = UIColor(named: "YPBlack") ?? .black
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()
    
    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        nftImageView.image = nil
        nameLabel.text = nil
        priceLabel.text = nil
        starsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        onLikeTapped = nil
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        contentView.addSubview(nftImageView)
        contentView.addSubview(likeButton)
        contentView.addSubview(infoStackView)
        
        infoStackView.addArrangedSubview(nameLabel)
        infoStackView.addArrangedSubview(starsStackView)
        infoStackView.addArrangedSubview(priceLabel)
        
        NSLayoutConstraint.activate([
            nftImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            nftImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            nftImageView.widthAnchor.constraint(equalToConstant: Constants.imageSize),
            nftImageView.heightAnchor.constraint(equalToConstant: Constants.imageSize),
            
            likeButton.topAnchor.constraint(equalTo: nftImageView.topAnchor),
            likeButton.trailingAnchor.constraint(equalTo: nftImageView.trailingAnchor),
            likeButton.widthAnchor.constraint(equalToConstant: Constants.likeButtonSize),
            likeButton.heightAnchor.constraint(equalToConstant: Constants.likeButtonSize),
            
            infoStackView.leadingAnchor.constraint(equalTo: nftImageView.trailingAnchor, constant: Constants.textLeadingPadding),
            infoStackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            infoStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])
    }
    
    // MARK: - Configure
    func configure(with nft: Nft) {
        nameLabel.text = nft.name
        priceLabel.text = "\(nft.price) ETH"
        setupStars(rating: nft.rating)
        
        if let url = nft.images.first {
            nftImageView.kf.setImage(with: url)
        } else {
            nftImageView.image = nil
        }
    }
    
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
