import Foundation

struct TaskSession: Codable, Identifiable {
    let id: UUID
    let taskName: String
    let duration: Int // seconds
    let timestamp: Date
    
    init(id: UUID = UUID(), taskName: String, duration: Int, timestamp: Date = Date()) {
        self.id = id
        self.taskName = taskName
        self.duration = duration
        self.timestamp = timestamp
    }
    
    var formattedDuration: String {
        let hours = duration / 3600
        let minutes = (duration % 3600) / 60
        let seconds = duration % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}

struct DailyTask: Identifiable {
    let id = UUID()
    let name: String
    let totalSeconds: Int
    
    var formattedTime: String {
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}
