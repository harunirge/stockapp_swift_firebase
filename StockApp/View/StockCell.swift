//
//  StockCell.swift
//  StockApp
//
//  Created by Harun İrge on 8.10.2025.
//

import Foundation
import UIKit

class StockCell : UITableViewCell {
    @IBOutlet weak var valueLbl: UILabel!
    
    @IBOutlet weak var stockNameLbl: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    func configure(with stock: Result) {
            // Örn: name ve price label’larını doldur
        stockNameLbl.text = stock.name
        valueLbl.text = "\(stock.price)"
        }
    
}
