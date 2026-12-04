import UIKit
import Kingfisher

final class MyNFTCell: UITableViewCell {
    static let identifier = "MyNFTCell"
    
    // MARK: - UI Элементы
    private lazy var nftImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 12
        imageView.layer.masksToBounds = true
        imageView.backgroundColor = .systemGray6
        imageView.contentMode = .scaleAspectFill
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    // Иконка сердечка поверх картинки
    private lazy var likeButton: UIButton = {
        let button = UIButton(type: .custom)
        let image = UIImage(named: "LikeButtonIconNoActive")?.withRenderingMode(.alwaysOriginal)
        button.setImage(image, for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private lazy var infoStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 4
        stack.alignment = .leading
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "SFProText-Bold", size: 17) ?? .systemFont(ofSize: 17, weight: .bold)
        label.textColor = UIColor(named: "YPBlack") ?? .black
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
            nftImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            nftImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            nftImageView.widthAnchor.constraint(equalToConstant: 108),
            nftImageView.heightAnchor.constraint(equalToConstant: 108),
            
            // Сердечко в правом верхнем углу картинки
            likeButton.topAnchor.constraint(equalTo: nftImageView.topAnchor),
            likeButton.trailingAnchor.constraint(equalTo: nftImageView.trailingAnchor),
            likeButton.widthAnchor.constraint(equalToConstant: 40),
            likeButton.heightAnchor.constraint(equalToConstant: 40),
            
            infoStackView.leadingAnchor.constraint(equalTo: nftImageView.trailingAnchor, constant: 4),
            infoStackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
                  
            
            infoStackView.trailingAnchor.constraint(lessThanOrEqualTo: priceStackView.leadingAnchor, constant: -8),
                  
            
            priceStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -55),
            priceStackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    // MARK: - Configure
    func configure(with nft: Nft) {
        nameLabel.text = nft.name
        
        let authorText = "от \(nft.author)"
        let attributedString = NSMutableAttributedString(string: authorText)
        attributedString.addAttribute(.font, value: UIFont(name: "SFProText-Regular", size: 15) ?? .systemFont(ofSize: 15), range: NSRange(location: 0, length: 2))
        attributedString.addAttribute(.font, value: UIFont(name: "SFProText-Regular", size: 13) ?? .systemFont(ofSize: 13), range: NSRange(location: 3, length: authorText.count - 3))
        authorLabel.attributedText = attributedString
        
        priceValueLabel.text = "\(nft.price) ETH"
        setupStars(rating: nft.rating)
        
        if let url = nft.images.first {
            nftImageView.kf.setImage(with: url)
        }
    }
    
    private func setupStars(rating: Int) {
        starsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for i in 1...5 {
            let starImageView = UIImageView()
            starImageView.contentMode = .scaleAspectFit
            starImageView.translatesAutoresizingMaskIntoConstraints = false
            starImageView.widthAnchor.constraint(equalToConstant: 12).isActive = true
            starImageView.heightAnchor.constraint(equalToConstant: 12).isActive = true
            
            if i <= rating {
                starImageView.image = UIImage(named: "StarActive")
            } else {
                starImageView.image = UIImage(named: "StarNoActive")
            }
            starsStackView.addArrangedSubview(starImageView)
        }
    }
}
