import Combine
import Foundation
import SwiftUI

struct MapLocationGroup: Identifiable {
    let location: CampusLocation
    let tasks: [CampusTask]

    var id: String { location.id }
}

@MainActor
final class MapViewModel: ObservableObject {
    let locations = CampusLocation.allLocations

    func activeLocationGroups(from tasks: [CampusTask]) -> [MapLocationGroup] {
        locations.compactMap { location in
            let matchingTasks = tasks.filter { !$0.isArchived && $0.location.id == location.id }
            guard !matchingTasks.isEmpty else { return nil }
            return MapLocationGroup(location: location, tasks: matchingTasks)
        }
    }
}
