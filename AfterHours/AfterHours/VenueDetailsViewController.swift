//
//  VenueDetailsViewController.swift
//  AfterHours
//
//  Created by Savleen Kaur on 2026-12-03.
//


import UIKit
import MapKit
import CoreLocation

class VenueDetailsViewController: UIViewController {

    @IBOutlet var lblID: UILabel!
    @IBOutlet var lblName: UILabel!
    @IBOutlet var lblLatitude: UILabel!
    @IBOutlet var lblLongitude: UILabel!
    @IBOutlet var myMapView: MKMapView!

    var selectedVenue: VenueData?

    let regionRadius: CLLocationDistance = 1000

    override func viewDidLoad() {
        super.viewDidLoad()

        displayVenue()
    }

    func displayVenue() {

        if let venue = selectedVenue {

            lblID.text = "ID: \(venue.id)"
            lblName.text = "Name: \(venue.name)"
            lblLatitude.text = "Latitude: \(venue.latitude)"
            lblLongitude.text = "Longitude: \(venue.longitude)"

            let location = CLLocation(
                latitude: venue.latitude,
                longitude: venue.longitude)

            centerMapOnLocation(location: location)

            myMapView.removeAnnotations(
                myMapView.annotations)

            let dropPin = MKPointAnnotation()

            dropPin.coordinate = location.coordinate
            dropPin.title = venue.name

            myMapView.addAnnotation(dropPin)

            myMapView.selectAnnotation(
                dropPin, animated: true)
        }
    }

    func centerMapOnLocation(location: CLLocation) {

        let coordinateRegion = MKCoordinateRegion(
            center: location.coordinate,
            latitudinalMeters: regionRadius * 2.0,
            longitudinalMeters: regionRadius * 2.0)

        myMapView.setRegion(
            coordinateRegion, animated: true)
    }
}
