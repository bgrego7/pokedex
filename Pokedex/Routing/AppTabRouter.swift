//
//  AppTabRouter.swift
//  Pokedex
//
//  Created by Branimir Gregov on 04.11.2025..
//

import Foundation

enum AppTab: Hashable {
    case pokemon
    case items
    case search
}

@Observable
class AppTabRouter {
    var selectedTab: AppTab = .pokemon
}
