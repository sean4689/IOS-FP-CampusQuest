import Foundation

struct CampusLocation: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let latitude: Double
    let longitude: Double
    let mapX: Double
    let mapY: Double

    static let allLocations: [CampusLocation] = [
        CampusLocation(id: "library", name: "總圖書館", latitude: 25.0180, longitude: 121.5420, mapX: 0.28, mapY: 0.30),
        CampusLocation(id: "admin", name: "行政大樓", latitude: 25.0173, longitude: 121.5408, mapX: 0.52, mapY: 0.24),
        CampusLocation(id: "gym", name: "體育館", latitude: 25.0164, longitude: 121.5431, mapX: 0.74, mapY: 0.40),
        CampusLocation(id: "science", name: "理學院", latitude: 25.0158, longitude: 121.5419, mapX: 0.37, mapY: 0.58),
        CampusLocation(id: "cafeteria", name: "學生餐廳", latitude: 25.0169, longitude: 121.5399, mapX: 0.62, mapY: 0.68),
        CampusLocation(id: "dorm", name: "學生宿舍", latitude: 25.0151, longitude: 121.5407, mapX: 0.20, mapY: 0.78)
    ]
}
