//
//  SearchViewController.swift
//  AfterHours
//
//  Created by Savleen Kaur on 2026-12-03.
//

import UIKit
import CoreLocation
import MapKit

class SearchViewController: UIViewController,
                            UITextFieldDelegate,
                            UITableViewDelegate,
                            UITableViewDataSource,
                            MKMapViewDelegate {

    @IBOutlet var myMapView: MKMapView!
    @IBOutlet var tbLocEntered: UITextField!
    @IBOutlet var suggestionsTable: UITableView!

    @IBOutlet var btnAll: UIButton!
    @IBOutlet var btnLGBTQ: UIButton!
    @IBOutlet var btnComedy: UIButton!
    @IBOutlet var btnBars: UIButton!

    let mainDelegate = UIApplication.shared.delegate as! AppDelegate

    let initialLocation = CLLocation(
        latitude: 43.6426,
        longitude: -79.3871)

    let regionRadius: CLLocationDistance = 1000

    var allVenues = [
        ("Woody's", "467 Church Street, Toronto", 1),
        ("Crews & Tangos", "508 Church Street, Toronto", 1),
        ("Pegasus on Church", "489B Church Street, Toronto", 1),

        ("Comedy Bar", "945 Bloor Street West, Toronto", 2),
        ("Yuk Yuk's", "224 Richmond Street West, Toronto", 2),

        ("The Drake Hotel", "1150 Queen Street West, Toronto", 3),
        ("Bar Raval", "505 College Street, Toronto", 3)
    ]

    var displayedVenues: [(String, String, Int)] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        tbLocEntered.delegate = self
        
        tbLocEntered.attributedPlaceholder = NSAttributedString(
            string: "Search a venue...",
            attributes: [.foregroundColor: UIColor.lightGray]
        )

        suggestionsTable.delegate = self
        suggestionsTable.dataSource = self
        
        suggestionsTable.backgroundColor = UIColor(
            red: 48/255,
            green: 36/255,
            blue: 63/255,
            alpha: 1.0)

        suggestionsTable.overrideUserInterfaceStyle = .dark
        
        displayedVenues = allVenues

        updateButtons(selected: 0)

        centerMapOnLocation(location: initialLocation)

        let dropPin = MKPointAnnotation()
        dropPin.coordinate = initialLocation.coordinate
        dropPin.title = "CN Tower"

        myMapView.addAnnotation(dropPin)
        myMapView.selectAnnotation(dropPin, animated: true)
    }

    func centerMapOnLocation(location: CLLocation) {

        let coordinateRegion = MKCoordinateRegion(
            center: location.coordinate,
            latitudinalMeters: regionRadius * 2.0,
            longitudinalMeters: regionRadius * 2.0)

        myMapView.setRegion(coordinateRegion, animated: true)
    }

    @IBAction func categoryClicked(_ sender: UIButton) {

        displayedVenues.removeAll()

        for venue in allVenues {

            if sender.tag == 0 || venue.2 == sender.tag {
                displayedVenues.append(venue)
            }
        }

        updateButtons(selected: sender.tag)
        suggestionsTable.reloadData()
    }

    func updateButtons(selected: Int) {

        btnAll.alpha = 0.5
        btnLGBTQ.alpha = 0.5
        btnComedy.alpha = 0.5
        btnBars.alpha = 0.5

        if selected == 0 {
            btnAll.alpha = 1.0
        } else if selected == 1 {
            btnLGBTQ.alpha = 1.0
        } else if selected == 2 {
            btnComedy.alpha = 1.0
        } else if selected == 3 {
            btnBars.alpha = 1.0
        }
    }

    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {

        return displayedVenues.count
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "suggestioncell",
            for: indexPath)

        cell.textLabel?.text = displayedVenues[indexPath.row].0
        cell.textLabel?.textColor = .white
        cell.backgroundColor = .clear
        cell.contentView.backgroundColor = .clear
        cell.accessoryType = .disclosureIndicator

        return cell
    }

    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath) {

        tbLocEntered.text = displayedVenues[indexPath.row].0

        tableView.deselectRow(at: indexPath, animated: true)
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {

        textField.resignFirstResponder()

        return false
    }

    @IBAction func findNewLocation(sender: Any) {

        let enteredText = tbLocEntered.text ?? ""

        if enteredText.isEmpty {
            showMessage(message: "Please enter a location.")
            return
        }

        tbLocEntered.resignFirstResponder()

        var searchText = enteredText
        var venueName = ""

        for venue in allVenues {

            if venue.0.lowercased() == enteredText.lowercased() {
                searchText = venue.1
                venueName = venue.0
            }
        }

        let geocoder = CLGeocoder()

        geocoder.geocodeAddressString(searchText,
            completionHandler: { (placemarks, error) in

            if error != nil {
                self.showMessage(message: "Location not found.")
                return
            }

            if let placemark = placemarks?.first,
               let location = placemark.location {

                let coordinates = location.coordinate

                if venueName.isEmpty {
                    venueName = placemark.name ?? enteredText
                }

                self.centerMapOnLocation(location: location)

                self.myMapView.removeAnnotations(
                    self.myMapView.annotations)

                let dropPin = MKPointAnnotation()

                dropPin.coordinate = coordinates
                dropPin.title = venueName

                self.myMapView.addAnnotation(dropPin)

                self.myMapView.selectAnnotation(
                    dropPin, animated: true)

                let data = VenueData()

                data.initWithData(
                    theRow: 0,
                    theName: venueName,
                    theLatitude: coordinates.latitude,
                    theLongitude: coordinates.longitude)

                if self.mainDelegate.insertIntoDatabase(venue: data) {

                    self.showMessage(
                        message: "\(venueName) has been saved.")

                } else {

                    self.showMessage(
                        message: "Unable to save location.")
                }

            } else {

                self.showMessage(message: "Location not found.")
            }
        })
    }

    func showMessage(message: String) {

        let alert = UIAlertController(
            title: "AfterHours",
            message: message,
            preferredStyle: .alert)

        alert.addAction(UIAlertAction(
            title: "OK", style: .default))

        present(alert, animated: true)
    }
}
