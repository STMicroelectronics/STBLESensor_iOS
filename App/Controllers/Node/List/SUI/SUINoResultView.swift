//
//  SUINoResultView.swift
//
//  Copyright (c) 2026 STMicroelectronics.
//  All rights reserved.
//
//  This software is licensed under terms that can be found in the LICENSE file in
//  the root directory of this software component.
//  If no LICENSE file comes with this software, it is provided AS-IS.
//

import SwiftUI
import STUI
import STBlueSDK

struct SUINoResultView: View {
    var action: () -> Void

    var body: some View {
        NodeDiscoveryEmptyView(
            image: Image("img_discover_no_result", bundle: STUI.bundle),
            title: Localizer.Home.NoResultView.Text.title.localized,
            message: Localizer.Home.NoResultView.Text.description.localized,
            theme: NodeDiscoveryTheme(text: SUIColorLayout.stGray1.color)
        ) {
            Button(action: action) {
                Text("DISCOVER OUR PRODUCTS")
            }
            .applyButtonLayout(.standard.with(fullWidth: true))
        }
    }
}
