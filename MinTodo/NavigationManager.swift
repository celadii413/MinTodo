import SwiftUI

class NavigationManager: ObservableObject {
    @Published var selectedTab: Int = 0
    @Published var showSideMenu: Bool = false
}
