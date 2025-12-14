import Foundation
import Combine

class StopwatchViewModel: ObservableObject {
    @Published var currentMilliseconds: Int = 0
    @Published var isRunning: Bool = false
    @Published var currentTaskName: String = "Untitled Task"
    @Published var dailyTasks: [DailyTask] = []
    @Published var sessions: [TaskSession] = []
    
    private var timer: AnyCancellable?
    private let sessionsKey = "task_sessions"
    private let lastCleanupKey = "last_cleanup_date"
    
    var currentSeconds: Int {
        currentMilliseconds / 1000
    }
    
    init() {
        loadSessions()
        cleanupOldSessions()
        updateDailyTasks()
    }
    
    var formattedTime: String {
        let totalSeconds = currentMilliseconds / 1000
        let ms = (currentMilliseconds % 1000) / 10
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d:%02d.%02d", hours, minutes, seconds, ms)
    }
    
    func startPause() {
        isRunning.toggle()
        
        if isRunning {
            timer = Timer.publish(every: 0.01, on: .main, in: .common)
                .autoconnect()
                .sink { [weak self] _ in
                    self?.currentMilliseconds += 10
                }
        } else {
            timer?.cancel()
            timer = nil
        }
    }
    
    func finish() {
        if currentSeconds > 0 {
            let session = TaskSession(
                taskName: currentTaskName,
                duration: currentSeconds,
                timestamp: Date()
            )
            sessions.append(session)
            saveSessions()
            updateDailyTasks()
        }
        
        timer?.cancel()
        timer = nil
        isRunning = false
        currentMilliseconds = 0
        currentTaskName = "Untitled Task"
    }
    
    func reset() {
        timer?.cancel()
        timer = nil
        isRunning = false
        currentMilliseconds = 0
    }
    
    func deleteTask(taskName: String) {
        sessions.removeAll { $0.taskName == taskName && Calendar.current.isDateInToday($0.timestamp) }
        saveSessions()
        updateDailyTasks()
    }
    
    func updateTaskName(_ name: String) {
        currentTaskName = name.isEmpty ? "Untitled Task" : name
    }
    
    private func saveSessions() {
        if let encoded = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(encoded, forKey: sessionsKey)
        }
    }
    
    private func loadSessions() {
        if let data = UserDefaults.standard.data(forKey: sessionsKey),
           let decoded = try? JSONDecoder().decode([TaskSession].self, from: data) {
            sessions = decoded
        }
    }
    
    private func cleanupOldSessions() {
        let calendar = Calendar.current
        let now = Date()
        
        // Check if we need daily cleanup
        if let lastCleanup = UserDefaults.standard.object(forKey: lastCleanupKey) as? Date {
            if calendar.isDateInToday(lastCleanup) {
                // Already cleaned up today
                return
            }
        }
        
        // Remove sessions older than 7 days
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: now)!
        sessions.removeAll { $0.timestamp < sevenDaysAgo }
        saveSessions()
        
        // Mark cleanup as done today
        UserDefaults.standard.set(now, forKey: lastCleanupKey)
    }
    
    private func updateDailyTasks() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Filter today's sessions
        let todaySessions = sessions.filter { session in
            calendar.isDateInToday(session.timestamp)
        }
        
        // Group by task name and sum durations
        var taskMap: [String: Int] = [:]
        for session in todaySessions {
            taskMap[session.taskName, default: 0] += session.duration
        }
        
        // Convert to DailyTask array (reverse order so newest is at bottom)
        dailyTasks = taskMap.map { name, totalSeconds in
            DailyTask(name: name, totalSeconds: totalSeconds)
        }.sorted { task1, task2 in
            // Get the latest timestamp for each task
            let timestamp1 = todaySessions.filter { $0.taskName == task1.name }.map { $0.timestamp }.max() ?? Date.distantPast
            let timestamp2 = todaySessions.filter { $0.taskName == task2.name }.map { $0.timestamp }.max() ?? Date.distantPast
            return timestamp1 < timestamp2
        }
    }
}
