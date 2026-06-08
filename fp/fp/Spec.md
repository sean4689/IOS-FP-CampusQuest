# 📝 校園任務地圖 App - 功能與技術規格書 (Spec)

## 1. 專案概述 (Project Overview)

本專案是一款專為校園場景設計的任務管理 iOS 應用程式。使用者可以在自訂的學校地圖上檢視任務地點，自行建立任務與多項行動細項，並在手動勾選完成後由系統自動歸檔。

* **開發平台**：iOS (Xcode)
* **程式語言**：Swift
* **設計模式**：MVVM (Model-View-ViewModel)
* **資料儲存**：本地端儲存 (Local JSON 檔案讀寫)，不部署後端資料庫。

---

## 2. 系統架構與資料夾結構 (Architecture)

專案嚴格遵循 MVVM 架構，並透過 `DataManager` 統一處理本地端 JSON 檔案的 I/O 操作。

```text
CampusTaskApp/
│
├── Models/             # 資料模型 (定義 Codable 結構)
│   ├── Location.swift  # 校園地點模型
│   ├── Action.swift    # 任務子細項模型
│   └── Task.swift      # 主任務模型
│
├── ViewModels/         # 業務邏輯 (監聽狀態、篩選資料、呼叫 JSON 讀寫)
│   ├── MapViewModel.swift
│   └── TaskViewModel.swift
│
├── Views/              # UI 介面
│   ├── MainTabView.swift   # 四大分頁主導覽
│   ├── MapView.swift       # 地圖畫面
│   ├── TaskListView.swift  # 進行中任務清單與新增畫面
│   ├── HistoryView.swift   # 歷史收藏畫面
│   └── SettingsView.swift  # 系統設定畫面
│
└── Services/           # 資料服務層
    └── DataManager.swift   # 負責 FileManager 讀寫 tasks.json

```

---

## 3. 功能規格細節 (Functional Requirements)

### 3.1 地圖分頁 (Map View)

* **地圖圖資**：導入預先寫好的**學校地圖/建築物座標資料**（非任意位置釘選）。
* **地點主列表**：內建一組固定的校園建築物清單（例如：圖書館、行政大樓、體育館）。
* **地圖標記邏輯**：
* 地圖上**僅標示出「目前有未完成任務」的地點**。
* 點擊地點標記（Marker）時，彈出氣泡視窗（Popup/Callout），顯示在該地點的所有未完成任務。
* **防重疊機制**：若同一個地點有多個任務，點擊標記時須以「列表」形式呈現。



### 3.2 任務分頁 (Task Manager)

* **新增任務流程**：
1. **選擇地點**：使用者必須從系統內建的「校園地點主列表」中選擇一個地點（必填）。
2. **輸入名稱**：使用者自訂主任務名稱（必填）。
3. **設定行動細項 (Actions)**：使用者可自由新增多個子行動項目，並輸入具體文字內容（可多項）。


* **進行與結束判定**：
* 每個行動細項右側皆有核取方塊（Checkbox），由使用者手動勾選認證。
* **自動結案觸發**：當某任務下的**所有行動細項皆被標記為完成**時，系統判定該「任務結束」。
* **防呆機制**：若使用者建立任務時未設定任何行動細項，則任務本身即為唯一行動，勾選任務即代表結束。



### 3.3 收藏分頁 / 歷史任務 (History & Collection)

* **自動歸檔邏輯**：
* 當任務觸發「結案」後，系統**自動**將其狀態改為已歸檔（`isArchived = true`），並記錄完成時間。
* 該任務會即時從【地圖分頁】與【任務分頁】的進行中列表中隱藏。
* 該任務會移至【收藏分頁】中顯示。


* **介面展示**：
* 此分頁為「唯讀」歷史清單。
* 預設依據「完成時間」由新到舊（降冪）排序。
* 使用者可點擊單一歷史任務，展開查看當時完成的行動細項細節。



### 3.4 設定分頁 (Settings)

* **外觀主題切換**：
* 提供環境設定切換，支援：「淺色模式 (Light Mode)」、「深色模式 (Dark Mode)」以及「跟隨系統偏好 (System)」。



---

## 4. 資料模型與儲存規格 (Data & Storage)

### 4.1 JSON 儲存規格 (`tasks.json`)

資料將以 JSON 格式儲存於 iOS 設備的 `Documents` 資料夾中。其結構範例如下：

```json
[
  {
    "id": "A4F2E369-1234-4567-89AB-CDEF12345678",
    "name": "期末考準備",
    "location": {
      "id": "library",
      "name": "總圖書館",
      "latitude": 25.018,
      "longitude": 121.542
    },
    "actions": [
      {
        "id": "B1111111-2222-3333-4444-555555555555",
        "content": "還期末參考書",
        "isCompleted": true
      },
      {
        "id": "C2222222-3333-4444-5555-666666666666",
        "content": "借閱讀室 B20 位子",
        "isCompleted": true
      }
    ],
    "isArchived": true,
    "completedAt": "2026-06-08T09:00:00Z"
  }
]

```

### 4.2 核心 Model 屬性對照表

#### `Location` (地點)

| 欄位名稱 | 型態 | 說明 |
| --- | --- | --- |
| `id` | String | 唯一識別碼 (如 "gym", "admin") |
| `name` | String | 地點名稱 (如 "體育館") |
| `latitude` | Double | 緯度 |
| `longitude` | Double | 經度 |

#### `Action` (行動細項)

| 欄位名稱 | 型態 | 說明 |
| --- | --- | --- |
| `id` | UUID | 自動生成的唯一識別碼 |
| `content` | String | 行動文字內容 |
| `isCompleted` | Bool | 完成狀態 (True/False) |

#### `Task` (主 Apple 任務)

| 欄位名稱 | 型態 | 說明 |
| --- | --- | --- |
| `id` | UUID | 自動生成的唯一識別碼 |
| `name` | String | 任務主題名稱 |
| `location` | Location | 關聯的校園地點物件 |
| `actions` | [Action] | 子行動陣列 (一對多) |
| `isArchived` | Bool | 是否已歸檔至歷史紀錄 |
| `completedAt` | Date? | 可空值，完成時的時間戳記 |

---

## 5. 業務邏輯與資料流 (Data Flow & Logic)

1. **初始化**：App 啟動時，`DataManager` 自本地端讀取 `tasks.json`。若檔案不存在，則初始化為空陣列 `[]`。
2. **寫入時機**：每當使用者「新增任務」、「勾選/取消勾選行動細項」時，ViewModel 必須立即呼叫 `DataManager.shared.saveTasks()` 將最新狀態寫入 JSON 檔案，確保進度不遺失。
3. **自動封存邏輯檢驗**：
* 當 `Action.isCompleted` 被觸發改變時，ViewModel 需檢查該 Task 下的 `actions.allSatisfy { $0.isCompleted }`。
* 若為 `true`，則將該 Task 的 `isArchived` 設為 `true`，`completedAt` 設為當前時間，並發送 UI 更新訊號。
