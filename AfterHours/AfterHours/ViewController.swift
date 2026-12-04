//
//  ViewController.swift
//  AfterHours
//
//  Created by Savleen Kaur on 2026-12-03.
//

import UIKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        for item in view.subviews {

            if let button = item as? UIButton {

                button.addTarget(
                    self,
                    action: #selector(buttonPressed(_:)),
                    for: .touchDown)

                button.addTarget(
                    self,
                    action: #selector(buttonReleased(_:)),
                    for: [.touchUpInside, .touchUpOutside,
                          .touchCancel, .touchDragExit])
            }
        }
    }

    @objc func buttonPressed(_ sender: UIButton) {
        sender.alpha = 0.55
    }

    @objc func buttonReleased(_ sender: UIButton) {
        sender.alpha = 1.0
    }

    @IBAction func unwindToHome(sender: UIStoryboardSegue) {

    }
}
