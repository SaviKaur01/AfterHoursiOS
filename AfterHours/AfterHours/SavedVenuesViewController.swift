//
//  SavedVenuesViewController.swift
//  AfterHours
//
//  Created by Savleen Kaur on 2026-12-03.
//


import UIKit

class SavedVenuesViewController: UITableViewController {

    let mainDelegate = UIApplication.shared.delegate as! AppDelegate

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Saved Venues"

        tableView.backgroundColor = UIColor(
            red: 48/255,
            green: 36/255,
            blue: 63/255,
            alpha: 1.0)

        tableView.overrideUserInterfaceStyle = .dark

        navigationController?.overrideUserInterfaceStyle = .dark

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Home",
            style: .plain,
            target: self,
            action: #selector(goHome))

        if let split = splitViewController {

            if split.style == .unspecified {

                split.preferredDisplayMode = .allVisible

            } else {

                split.preferredSplitBehavior = .tile
                split.preferredDisplayMode = .oneBesideSecondary
            }
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        mainDelegate.readDataFromDatabase()
        tableView.reloadData()
    }

    override func numberOfSections(
        in tableView: UITableView) -> Int {

        return 1
    }

    override func tableView(_ tableView: UITableView,
                            numberOfRowsInSection section: Int) -> Int {

        return mainDelegate.venues.count
    }

    override func tableView(_ tableView: UITableView,
                            heightForRowAt indexPath: IndexPath) -> CGFloat {

        return 65
    }

    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath)
                            -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "venuecell",
            for: indexPath)

        let venue = mainDelegate.venues[indexPath.row]

        cell.textLabel?.text = venue.name
        cell.detailTextLabel?.text = "ID: \(venue.id)"

        cell.textLabel?.textColor = .white
        cell.detailTextLabel?.textColor = .lightGray

        cell.backgroundColor = .clear
        cell.contentView.backgroundColor = .clear
        cell.accessoryType = .disclosureIndicator

        return cell
    }

    override func tableView(_ tableView: UITableView,
                            didSelectRowAt indexPath: IndexPath) {

        let venue = mainDelegate.venues[indexPath.row]

        if let split = splitViewController {

            var controller: UIViewController?

            if split.style == .unspecified {

                controller = split.viewControllers.last

            } else {

                controller = split.viewController(for: .secondary)
            }

            if let nav = controller as? UINavigationController {

                controller = nav.topViewController
            }

            if let details = controller as? VenueDetailsViewController {

                details.selectedVenue = venue

                if details.isViewLoaded {

                    details.displayVenue()
                }
            }
        }
    }

    @objc func goHome() {

        splitViewController?.dismiss(animated: true)
    }
}

