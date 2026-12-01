//
//  AppInfoViewModel.swift
//
//  Copyright (c) 2026 STMicroelectronics.
//  All rights reserved.
//
//  This software is licensed under terms that can be found in the LICENSE file in
//  the root directory of this software component.
//  If no LICENSE file comes with this software, it is provided AS-IS.
//

import SwiftUI
import STBlueSDK
import STCore

final class AppInfoViewModel: ObservableObject {

    typealias CatalogUpdater = (CatalogEnvironment, @escaping (Catalog?, STError?) -> Void) -> Void

    @Published var showCatalogConfirmation = false
    @Published var showCatalogFeedback = false
    @Published private(set) var isUpdatingCatalog = false
    @Published private(set) var isBetaCatalogActivated: Bool
    @Published var alertTitle = ""
    @Published var alertMessage = ""
    @Published private(set) var selectedEnv: CatalogEnvironment?

    private var betaTapCounter = 0
    private let userDefaults: UserDefaults
    private let updateCatalog: CatalogUpdater

    init(userDefaults: UserDefaults = .standard,
         updateCatalog: @escaping CatalogUpdater = { environment, completion in
             BlueManager.shared.updateCatalog(with: environment, completion: completion)
         }) {
        self.userDefaults = userDefaults
        self.updateCatalog = updateCatalog
        isBetaCatalogActivated = userDefaults.bool(forKey: "isBetaCatalogActivated")
    }

    var appName: String {
        var name = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "App"
        if isBetaCatalogActivated {
            name += " (Beta)"
        }
        return name
    }

    var version: String {
        "v\(STCore.appShortVersion)"
    }

    var build: String {
        "Build \(STCore.appVersion)"
    }

    // MARK: - Secret Tap Combination
    func buildTapped() {
        guard !isUpdatingCatalog, !showCatalogConfirmation, !showCatalogFeedback else { return }
        betaTapCounter += 1

        if betaTapCounter == 5 {
            loadBetaAlert()
            betaTapCounter = 0
        }
    }

    // MARK: - Alert logic
    private func loadBetaAlert() {
        if isBetaCatalogActivated {
            alertTitle = "PROD Catalog"
            alertMessage = "Do you want to restore PRODUCTION Catalog?"
            selectedEnv = .prod
        } else {
            alertTitle = "BETA Catalog"
            alertMessage = "Do you want to use BETA Catalog? This may create issues."
            selectedEnv = .dev
        }

        showCatalogConfirmation = true
    }

    func cancelCatalogActivation() {
        selectedEnv = nil
        showCatalogConfirmation = false
    }

    func activateCatalog() {
        guard let env = selectedEnv, !isUpdatingCatalog else { return }
        selectedEnv = nil
        showCatalogConfirmation = false
        isUpdatingCatalog = true

        updateCatalog(env) { catalog, error in
            DispatchQueue.main.async {
                self.isUpdatingCatalog = false

                if let error {
                    self.alertTitle = "ERROR"
                    self.alertMessage = error.localizedDescription
                } else if catalog != nil {
                    let isBeta = (env == .dev)
                    self.userDefaults.set(isBeta, forKey: "isBetaCatalogActivated")
                    self.isBetaCatalogActivated = isBeta
                    self.alertTitle = isBeta ? "BETA Catalog" : "PROD Catalog"
                    self.alertMessage = isBeta ?
                        "BETA Catalog Activated" :
                        "Production Catalog Activated"
                } else {
                    self.alertTitle = "ERROR"
                    self.alertMessage = "The catalog could not be updated. Please try again."
                }
                self.showCatalogFeedback = true
            }
        }
    }
}
