//
//  AppDelegate.swift
//  AfterHours
//
//  Created by Savleen Kaur on 2026-12-03.
//

import UIKit
import SQLite3

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var databaseName = "Venues.db"
    var databasePath = ""
    var venues: [VenueData] = []

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let documentPaths = NSSearchPathForDirectoriesInDomains(
            .documentDirectory, .userDomainMask, true)

        let documentsDir = documentPaths[0]

        databasePath = documentsDir.appending("/" + databaseName)

        checkAndCreateDatabase()
        readDataFromDatabase()

        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
    
    func checkAndCreateDatabase() {

        let fileManager = FileManager.default

        if fileManager.fileExists(atPath: databasePath) {
            return
        }

        if let databasePathFromApp = Bundle.main.resourcePath?
            .appending("/" + databaseName) {

            try? fileManager.copyItem(
                atPath: databasePathFromApp,
                toPath: databasePath)
        }
    }
    
    func readDataFromDatabase() {

        venues.removeAll()

        var db: OpaquePointer? = nil

        if sqlite3_open(databasePath, &db) == SQLITE_OK {

            var queryStatement: OpaquePointer? = nil
            let query = "SELECT * FROM venues"

            if sqlite3_prepare_v2(db, query, -1,
                                 &queryStatement, nil) == SQLITE_OK {

                while sqlite3_step(queryStatement) == SQLITE_ROW {

                    let id = Int(sqlite3_column_int(queryStatement, 0))

                    let name = String(cString:
                        sqlite3_column_text(queryStatement, 1))

                    let latitude = sqlite3_column_double(queryStatement, 2)

                    let longitude = sqlite3_column_double(queryStatement, 3)

                    let data = VenueData()

                    data.initWithData(
                        theRow: id,
                        theName: name,
                        theLatitude: latitude,
                        theLongitude: longitude)

                    venues.append(data)

                    print("\(id) | \(name) | \(latitude) | \(longitude)")
                }
            }

            sqlite3_finalize(queryStatement)
        }

        sqlite3_close(db)
    }
    
    func insertIntoDatabase(venue: VenueData) -> Bool {

        var db: OpaquePointer? = nil
        var returnCode = false

        if sqlite3_open(databasePath, &db) == SQLITE_OK {

            var insertStatement: OpaquePointer? = nil

            let query = "INSERT INTO venues VALUES (NULL, ?, ?, ?)"

            if sqlite3_prepare_v2(db, query, -1,
                                 &insertStatement, nil) == SQLITE_OK {

                let transient = unsafeBitCast(
                    -1, to: sqlite3_destructor_type.self)

                sqlite3_bind_text(insertStatement, 1,
                                  venue.name, -1, transient)

                sqlite3_bind_double(insertStatement, 2,
                                    venue.latitude)

                sqlite3_bind_double(insertStatement, 3,
                                    venue.longitude)

                if sqlite3_step(insertStatement) == SQLITE_DONE {

                    print("Successfully inserted venue.")
                    returnCode = true
                }
            }

            sqlite3_finalize(insertStatement)
        }

        sqlite3_close(db)

        if returnCode {
            readDataFromDatabase()
        }

        return returnCode
    }

}

