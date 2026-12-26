import Foundation

final class ProfilePresenter: ProfilePresenterProtocol {
    
    // MARK: - Свойства
    weak var view: ProfileViewProtocol?
    private let networkClient: NetworkClient
    private var currentProfile: Profile?
    
    init(networkClient: NetworkClient = DefaultNetworkClient()) {
        self.networkClient = networkClient
    }
    
    // MARK: - ProfilePresenterProtocol
    func viewDidLoad() {
        loadProfile()
    }
    
    func didTapMyNFTs() {
        guard let profile = currentProfile else { return }
        view?.showLoading()
        
        let request = NftsRequest()
        networkClient.send(request: request, type: [Nft].self) { [weak self] result in
            guard let self = self else { return }
            self.view?.hideLoading()
            
            switch result {
            case .success(let allNfts):
                var myNfts = allNfts.filter { profile.nfts.contains($0.id) }
                
                // ОБХОД БАГА СЕРВЕРА
                if myNfts.isEmpty {
                    print("⚠️ Сервер вернул несуществующий ID. Показываем первые 3 NFT для теста.")
                    myNfts = Array(allNfts.prefix(3))
                    
                    let updatedProfile = Profile(
                        id: profile.id,
                        name: profile.name,
                        description: profile.description,
                        website: profile.website,
                        avatar: profile.avatar,
                        nfts: myNfts.map { $0.id },
                        likes: profile.likes
                    )
                    self.currentProfile = updatedProfile
                    self.view?.showProfile(updatedProfile)
                }
                
                self.view?.navigateToMyNfts(with: myNfts)
            case .failure(let error):
                print("ОШИБКА ЗАГРУЗКИ МОИХ NFT: \(error)")
                self.view?.showError(message: "Не удалось загрузить список NFT")
            }
        }
    }
    
    func didTapFavorites() {
        guard let profile = currentProfile else { return }
        view?.showLoading()
        
        let request = NftsRequest()
        networkClient.send(request: request, type: [Nft].self) { [weak self] result in
            guard let self = self else { return }
            self.view?.hideLoading()
            
            switch result {
            case .success(let allNfts):
                let favoriteNfts = allNfts.filter { profile.likes.contains($0.id) }
                
                if favoriteNfts.count != profile.likes.count {
                    let updatedProfile = Profile(
                        id: profile.id,
                        name: profile.name,
                        description: profile.description,
                        website: profile.website,
                        avatar: profile.avatar,
                        nfts: profile.nfts,
                        likes: favoriteNfts.map { $0.id }
                    )
                    self.currentProfile = updatedProfile
                    self.view?.showProfile(updatedProfile)
                }
                
                self.view?.navigateToFavorites(with: favoriteNfts)
            case .failure(let error):
                print("ОШИБКА ЗАГРУЗКИ ИЗБРАННЫХ NFT: \(error)")
                self.view?.showError(message: "Не удалось загрузить избранные NFT")
            }
        }
    }
    
    // МЕТОД ДЛЯ ЛАЙКОВ
    func didTapLike(nftId: String) {
        guard let profile = currentProfile else { return }
        var newLikes = profile.likes
        
        if let index = newLikes.firstIndex(of: nftId) {
            newLikes.remove(at: index)
        } else {
            newLikes.append(nftId)
        }
        
        let updatedProfile = Profile(
            id: profile.id,
            name: profile.name,
            description: profile.description,
            website: profile.website,
            avatar: profile.avatar,
            nfts: profile.nfts,
            likes: newLikes
        )
        self.currentProfile = updatedProfile
        self.view?.showProfile(updatedProfile)
        
        // Сервер не принимает пустой массив likes (406), поэтому не отправляем PUT
        if newLikes.isEmpty {
            print("⚠️ likes пустой — пропускаем PUT, чтобы не получить 406")
            return
        }
        
        let dto = UpdateProfileDto(likes: newLikes)
        let request = UpdateProfileRequest(dto: dto)
        
        networkClient.send(request: request, type: Profile.self) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                print("✅ Лайк успешно обновлен на сервере")
            case .failure(let error):
                print("⚠️ Ошибка обновления лайка на сервере: \(error)")
                self.currentProfile = profile
                self.view?.showProfile(profile)
                self.view?.showError(message: "Не удалось обновить лайк. Попробуйте позже.")
            }
        }
    }
    
    func didTapWebsite(urlString: String?) {
        view?.showWebsite(urlString: urlString)
    }
    
    func updateProfile(with newProfile: Profile) {
        self.currentProfile = newProfile
        view?.showProfile(newProfile)
    }
    
    func didTapEdit() {
        guard let profile = currentProfile else { return }
        view?.showEditScreen(with: profile)
    }
    
    // MARK: - Private Methods
    private func loadProfile() {
        view?.showLoading()
        let request = ProfileRequest()
        
        networkClient.send(request: request, type: Profile.self) { [weak self] result in
            guard let self = self else { return }
            self.view?.hideLoading()
            
            switch result {
            case .success(let profile):
                self.currentProfile = profile
                self.view?.showProfile(profile)
            case .failure(let error):
                print("ОШИБКА ЗАГРУЗКИ ПРОФИЛЯ: \(error)")
                self.view?.showError(message: "Не удалось загрузить профиль")
            }
        }
    }
}
