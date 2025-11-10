//
//  ViewController.swift
//  StockApp
//
//  Created by Harun İrge on 28.09.2025.
//

import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore

class MainVC: UIViewController, UITableViewDataSource, UITableViewDelegate {
    // MARK: - UI Elements
   
    @IBOutlet weak var stockSearchTxtField: UITextField!
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet  var activityIndicator: UIActivityIndicatorView!
    
    
    // MARK: - Properties
    let apiService : ApiService = ApiService()
    var stocks : [Result] = []
    var filteredStocks: [Result] = []
    

    

    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        
        
        
        tableView.delegate = self
        tableView.dataSource = self
        
        // Indicator oluştur
           activityIndicator = UIActivityIndicatorView(style: .large)
           activityIndicator.center = view.center
           activityIndicator.hidesWhenStopped = true
           view.addSubview(activityIndicator)
           
           // Göster (başlat)
           activityIndicator.startAnimating()
           tableView.isHidden = true  // tabloyu gizle
        
        
        // AŞĞIDAKİ FONKSİYONDA KULLANICININ TEXTFIELDA HERHANGİ BİR ŞEY YAZIP YAZMADIĞI KONTROL EDİLİR.
        stockSearchTxtField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        
        
        apiService.fetcStocks {  result in
            DispatchQueue.main.async {
                   if let result = result {
                       self.stocks = result
                       self.filteredStocks = result   // ✅ filtre listesi de dolsun
                       self.tableView.reloadData()
                       self.activityIndicator.stopAnimating()
                       self.tableView.isHidden = false
                   } else {
                       print("Veri alınamadı.")
                   }
               }
            
            
            
            
            /*DispatchQueue.main.async {
                  if let result = result {
                      self.stocks = result
                      self.tableView.reloadData()
                  } else {
                      print("Veri alınamadı.")
                  }
              }*/
          }
        
        
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredStocks.count
    }
    

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "StockCell", for: indexPath) as! StockCell
            let stock = filteredStocks[indexPath.row]
            cell.stockNameLbl.text = stock.name
            cell.valueLbl.text = stock.pricestr
            return cell
        /*let cell = tableView.dequeueReusableCell(withIdentifier: "StockCell", for: indexPath) as! StockCell
        cell.stockNameLbl.text = stocks[indexPath.row].name
        cell.valueLbl.text = stocks[indexPath.row].pricestr
        return cell*/
    }
    
    
    /* AŞAĞIDAKİ FONKSİYONDA
     1. Kullanıcı textFielda yazıyorsa - event tetikleniyor.
     2. textFieldDidChange çağrılıyor.
     3. Eğer text boşsa - tüm liste gösteriliyor.
     4. Eğer text doluysa - filtre uygulanıyor.
     5. Sonra tablo yeniden yükleniyor.
     */
    @objc func textFieldDidChange(_ textField: UITextField) {
        guard let query = textField.text?.lowercased(), !query.isEmpty else {
            filteredStocks = stocks
            tableView.reloadData()
            return
        }

        filteredStocks = stocks.filter { stock in
            stock.name.lowercased().contains(query)
        }

        tableView.reloadData()
    }
    
    @IBAction func tappedLogOut(_ sender: UIBarButtonItem) {
        do {
             try Auth.auth().signOut()
             
             // Kullanıcı çıkış yaptıktan sonra login ekranına yönlendir
             let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let loginVC = storyboard.instantiateViewController(withIdentifier: "LoginVC") as? LoginVC {
                 loginVC.modalPresentationStyle = .fullScreen
                 present(loginVC, animated: true, completion: nil)
             }
             
         } catch let signOutError as NSError {
             print("Çıkış hatası: %@", signOutError)
         }
    }
    
    
}



extension MainVC {
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let favoriteAction = UIContextualAction(style: .normal, title: "Favori") { [weak self] _, _, completion in
            guard let self = self else { return }
            let selectedStock = self.filteredStocks[indexPath.row]
            self.addToFavorites(stock: selectedStock)
            completion(true)
        }
        favoriteAction.backgroundColor = .systemYellow
        return UISwipeActionsConfiguration(actions: [favoriteAction])
    }
    
    func addToFavorites(stock: Result) {
        guard let user = Auth.auth().currentUser else {
            print("Kullanıcı giriş yapmamış.")
            return
        }
        
        let db = Firestore.firestore()
        let favRef = db.collection("users").document(user.uid).collection("favorites").document(stock.name)
        
        favRef.setData([
            "name": stock.name,
            "price": stock.pricestr
        ]) { error in
            if let error = error {
                print("Favori ekleme hatası: \(error.localizedDescription)")
            } else {
                print("\(stock.name) favorilere eklendi.")
            }
        }
    }
    
    
    
}
