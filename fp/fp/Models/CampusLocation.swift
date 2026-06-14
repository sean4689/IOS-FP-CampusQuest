import Foundation

struct CampusLocation: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let latitude: Double
    let longitude: Double
    let mapX: Double
    let mapY: Double

    // Resolution: 1450 x 1085
    // mapX = pixelX / 1450, mapY = pixelY / 1085
    static let allLocations: [CampusLocation] = [
        CampusLocation(id: "library",         name: "張靜愚紀念圖書館", latitude: 24.9573, longitude: 121.2405, mapX: 0.2069, mapY: 0.5161),
        CampusLocation(id: "admin",           name: "行政大樓",       latitude: 24.9568, longitude: 121.2410, mapX: 0.3966, mapY: 0.6175),
        CampusLocation(id: "gym",             name: "體育館",         latitude: 24.9580, longitude: 121.2395, mapX: 0.2552, mapY: 0.1521),
        CampusLocation(id: "science_hall",    name: "科學館",         latitude: 24.9572, longitude: 121.2412, mapX: 0.4379, mapY: 0.4424),
        CampusLocation(id: "science_bldg",    name: "理學大樓",       latitude: 24.9571, longitude: 121.2415, mapX: 0.5103, mapY: 0.4378),
        CampusLocation(id: "chemistry",       name: "化學館",         latitude: 24.9571, longitude: 121.2420, mapX: 0.5966, mapY: 0.4470),
        CampusLocation(id: "activity_center", name: "活動中心",       latitude: 24.9576, longitude: 121.2400, mapX: 0.1966, mapY: 0.3779),
        CampusLocation(id: "enci_bldg",       name: "恩慈樓",         latitude: 24.9567, longitude: 121.2408, mapX: 0.3241, mapY: 0.6590),
        CampusLocation(id: "enhui_bldg",      name: "恩惠樓",         latitude: 24.9577, longitude: 121.2422, mapX: 0.6414, mapY: 0.2627),
        CampusLocation(id: "weiche_bldg",     name: "維澈樓",         latitude: 24.9563, longitude: 121.2410, mapX: 0.3966, mapY: 0.7788),
        CampusLocation(id: "zhenzhi_bldg",    name: "真知教學大樓",    latitude: 24.9564, longitude: 121.2418, mapX: 0.5310, mapY: 0.7558),
        CampusLocation(id: "duxin_bldg",      name: "篤信大樓",       latitude: 24.9565, longitude: 121.2423, mapX: 0.6138, mapY: 0.7005),
        CampusLocation(id: "zhongzheng_bldg", name: "中正樓",         latitude: 24.9569, longitude: 121.2425, mapX: 0.7448, mapY: 0.5207),
        CampusLocation(id: "zhuangjing_bldg", name: "莊敬大樓",       latitude: 24.9569, longitude: 121.2430, mapX: 0.8276, mapY: 0.5023),
        CampusLocation(id: "business",        name: "商學大樓·管理大樓", latitude: 24.9575, longitude: 121.2428, mapX: 0.7103, mapY: 0.3134),
        CampusLocation(id: "design_commerce", name: "商設館",         latitude: 24.9571, longitude: 121.2428, mapX: 0.7069, mapY: 0.4516),
        CampusLocation(id: "engineering",     name: "工學館",         latitude: 24.9574, longitude: 121.2435, mapX: 0.8276, mapY: 0.3502),
        CampusLocation(id: "civil_eng",       name: "土木館",         latitude: 24.9572, longitude: 121.2440, mapX: 0.9379, mapY: 0.4240),
        CampusLocation(id: "yousheng",        name: "祐生建築中心",    latitude: 24.9565, longitude: 121.2427, mapX: 0.7724, mapY: 0.6774),
        CampusLocation(id: "design_school",   name: "設計學院",       latitude: 24.9562, longitude: 121.2438, mapX: 0.9103, mapY: 0.7558),
        CampusLocation(id: "info_design",     name: "資設館",         latitude: 24.9569, longitude: 121.2442, mapX: 0.9517, mapY: 0.5253),
        CampusLocation(id: "landscape",       name: "景觀館",         latitude: 24.9566, longitude: 121.2442, mapX: 0.9483, mapY: 0.6406),
        CampusLocation(id: "bioscience",      name: "生科館",         latitude: 24.9573, longitude: 121.2390, mapX: 0.0586, mapY: 0.4654),
        CampusLocation(id: "quanren",         name: "全人村",         latitude: 24.9577, longitude: 121.2407, mapX: 0.4207, mapY: 0.2627),
        CampusLocation(id: "zhuangjing_teach",name: "莊敬教學大樓",    latitude: 24.9570, longitude: 121.2432, mapX: 0.8276, mapY: 0.5023),
        CampusLocation(id: "lixing_dorm",     name: "力行宿舍",       latitude: 24.9578, longitude: 121.2392, mapX: 0.1069, mapY: 0.2627),
        CampusLocation(id: "liangshan_dorm",  name: "良善宿舍",       latitude: 24.9561, longitude: 121.2426, mapX: 0.7241, mapY: 0.8479),
        CampusLocation(id: "enci_dorm",       name: "恩慈宿舍",       latitude: 24.9560, longitude: 121.2428, mapX: 0.7724, mapY: 0.8756),
        CampusLocation(id: "recheng_dorm",    name: "熱誠宿舍",       latitude: 24.9580, longitude: 121.2435, mapX: 0.8345, mapY: 0.2028),
        CampusLocation(id: "xinshi_dorm",     name: "信實宿舍",       latitude: 24.9580, longitude: 121.2440, mapX: 0.9241, mapY: 0.1982),
        CampusLocation(id: "youbike",         name: "YouBike中原站",  latitude: 24.9565, longitude: 121.2388, mapX: 0.1034, mapY: 0.7005),
    ]
}
