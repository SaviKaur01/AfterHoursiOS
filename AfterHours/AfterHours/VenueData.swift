//
//  VenueData.swift
//  AfterHours
//
//  Created by Savleen Kaur on 2026-12-03.
//

import Foundation

class VenueData: NSObject {

    var id: Int = 0
    var name: String = ""
    var latitude: Double = 0.0
    var longitude: Double = 0.0

    func initWithData(theRow: Int,
                      theName: String,
                      theLatitude: Double,
                      theLongitude: Double) {

        id = theRow
        name = theName
        latitude = theLatitude
        longitude = theLongitude
    }
}
