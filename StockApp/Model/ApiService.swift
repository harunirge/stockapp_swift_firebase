//
//  ApiService.swift
//  StockApp
//
//  Created by Harun İrge on 7.10.2025.
//

import Foundation
import Foundation
import FirebaseAuth
import FirebaseFirestore

final class ApiService {
    private var cachedStocks: [Result]? // Tek seferlik cache
    
    func fetcStocks(completion: @escaping ([Result]?) -> Void) {
        // Eğer önceden çekildiyse tekrar API çağrısı yapma
        if let cached = cachedStocks {
            completion(cached)
            return
        }
        
        let headers = [
            "content-type": "application/json",
            "authorization": "apikey 69YLfupH6pvWQMD7r1uO2n:5jZyOC1Un8OpWa16HWypA4"
        ]

        let request = NSMutableURLRequest(
            url: NSURL(string: "https://api.collectapi.com/economy/liveBorsa")! as URL,
            cachePolicy: .useProtocolCachePolicy,
            timeoutInterval: 10.0
        )
        request.httpMethod = "GET"
        request.allHTTPHeaderFields = headers

        let dataTask = URLSession.shared.dataTask(with: request as URLRequest) { data, response, error in
            let jsonDecoder = JSONDecoder()
            if let data = data,
               let stocks = try? jsonDecoder.decode(Stock.self, from: data) {
                self.cachedStocks = stocks.result
                completion(stocks.result)
            } else {
                completion(nil)
            }
        }
        dataTask.resume()
    }
    
    func fetchAllStocks(completion: @escaping ([Result]) -> Void) {
        fetcStocks { results in
            DispatchQueue.main.async {
                completion(results ?? [])
            }
        }
    }
    
    func fetchStockByName(_ name: String, completion: @escaping (Result?) -> Void) {
        fetcStocks { results in
            guard let results = results else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            let matchedStock = results.first { $0.name.lowercased() == name.lowercased() }
            DispatchQueue.main.async { completion(matchedStock) }
        }
    }
    
    // Firestore favori ekleme
    func addStockToFavorites(_ stockName: String, completion: @escaping (Bool) -> Void) {
        guard let user = Auth.auth().currentUser else { completion(false); return }
        let favRef = Firestore.firestore()
            .collection("users")
            .document(user.uid)
            .collection("favorites")
            .document(stockName)
        
        favRef.setData(["name": stockName]) { error in
            completion(error == nil)
        }
    }
    
    // Firestore favori silme
    func removeStockFromFavorites(_ stockName: String, completion: @escaping (Bool) -> Void) {
        guard let user = Auth.auth().currentUser else { completion(false); return }
        let favRef = Firestore.firestore()
            .collection("users")
            .document(user.uid)
            .collection("favorites")
            .document(stockName)
        
        favRef.delete { error in
            completion(error == nil)
        }
    }
}


/*
struct ApiService {
    
    func fetcStocks(completion: @escaping ([Result]?) -> Void){
        
        let headers = [
          "content-type": "application/json",
          "authorization": "apikey 69YLfupH6pvWQMD7r1uO2n:5jZyOC1Un8OpWa16HWypA4"
        ]

        let request = NSMutableURLRequest(url: NSURL(string: "https://api.collectapi.com/economy/liveBorsa")! as URL, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 10.0)
        request.httpMethod = "GET"
        request.allHTTPHeaderFields = headers

        
        let dataTask = URLSession.shared.dataTask(with: request as URLRequest, completionHandler: { (data, response, error) -> Void in
            let jsonDecoder = JSONDecoder()
            if let data = data {
                if var stocks = try? jsonDecoder.decode(Stock.self, from: data) {
                    completion(stocks.result)
                    
                }else {
                    completion(nil)
                }
            }else{
                completion(nil)
            }
            
        })

        dataTask.resume()
    }

    
    
    
    
    // Favori listede kullanılacak: Belirli bir hisseyi ada göre getirir
    func fetchStockByName(_ name: String, completion: @escaping (Result?) -> Void) {
        fetcStocks { results in
            guard let results = results else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            let matchedStock = results.first { $0.name.lowercased() == name.lowercased() }
            DispatchQueue.main.async { completion(matchedStock) }
        }
    }
    
    
    
    
    
    
}

*/
