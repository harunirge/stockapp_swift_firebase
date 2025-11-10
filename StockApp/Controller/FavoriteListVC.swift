import UIKit
import FirebaseAuth
import FirebaseFirestore

import UIKit
import FirebaseAuth
import FirebaseFirestore

class FavoriteListVC: UIViewController, UITableViewDataSource, UITableViewDelegate {

    @IBOutlet weak var tableView: UITableView!
    
    var favorites: [Result] = []
    let db = Firestore.firestore()
    let apiService = ApiService()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        observeFavoritesRealtime()
    }

    func observeFavoritesRealtime() {
        guard let user = Auth.auth().currentUser else { return }
        let favRef = db.collection("users").document(user.uid).collection("favorites")
        
        favRef.addSnapshotListener { snapshot, error in
            guard let snapshot = snapshot else { return }
            
            // 1️⃣ Firestore’daki favori isimlerini al
            let favoriteNames = snapshot.documents.compactMap { $0.data()["name"] as? String }
            
            // 2️⃣ Tek seferde tüm hisseleri API’den al
            self.apiService.fetchAllStocks { allStocks in
                // 3️⃣ Favori isimlerle eşleşenleri filtrele
                let filtered = allStocks.filter { favoriteNames.contains($0.name) }
                self.favorites = filtered.sorted { $0.name < $1.name }
                
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
            }
        }
    }
    
    // MARK: - TableView
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        favorites.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "StockCell", for: indexPath) as! StockCell
        let stock = favorites[indexPath.row]
        cell.configure(with: stock)
        return cell
    }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let stockToDelete = favorites[indexPath.row]
            favorites.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
            
            // Firestore’dan sil
            guard let user = Auth.auth().currentUser else { return }
            let favRef = db.collection("users").document(user.uid).collection("favorites").document(stockToDelete.name)
            favRef.delete { error in
                if let error = error {
                    print("Favoriden silinirken hata oluştu: \(error.localizedDescription)")
                } else {
                    print("\(stockToDelete.name) favorilerden silindi.")
                }
            }
        }
    }
}
/*
class FavoriteListVC: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    @IBOutlet weak var tableView: UITableView!
    
    var favorites: [Result] = []
    let db = Firestore.firestore()
    let apiService = ApiService()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        observeFavoritesRealtime()
    }
    
    func observeFavoritesRealtime() {guard let user = Auth.auth().currentUser else { return }
        let favRef = db.collection("users").document(user.uid).collection("favorites")

        favRef.addSnapshotListener { snapshot, error in
            guard let snapshot = snapshot else { return }

            var updatedFavorites: [Result] = []
            let group = DispatchGroup()

            for document in snapshot.documents {
                let data = document.data()
                if let name = data["name"] as? String {
                    group.enter()
                    self.apiService.fetchStockByName(name) { stock in
                        if let stock = stock {
                            updatedFavorites.append(stock)
                        }
                        group.leave()
                    }
                }
            }

            // 🔥 DispatchGroup notify kısmını sadece main queue'de kullan
            group.notify(queue: .main) {
                // Favoriler tamamlandıktan sonra tabloyu yenile
                self.favorites = updatedFavorites.sorted { $0.name < $1.name }
                self.tableView.reloadData()
            }
        }
    }
    
    // MARK: - UITableViewDataSource
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return favorites.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "StockCell", for: indexPath) as! StockCell
        let stock = favorites[indexPath.row]
        cell.configure(with: stock)
        return cell
    }
    
}
*/
