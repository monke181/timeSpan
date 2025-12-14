import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = StopwatchViewModel()
    @State private var showHistory = true
    
    var body: some View {
        VStack(spacing: 8) {
            // Time display
            Text(viewModel.formattedTime)
                .font(.system(size: 32, weight: .bold, design: .monospaced))
                .padding(.top, 8)
            
            // Task input
            TextField("Task name", text: Binding(
                get: { viewModel.currentTaskName },
                set: { viewModel.updateTaskName($0) }
            ))
            .textFieldStyle(.plain)
            .font(.system(size: 13))
            .padding(6)
            .background(Color.secondary.opacity(0.1))
            .cornerRadius(4)
            .padding(.horizontal, 12)
            
            // Buttons
            HStack(spacing: 10) {
                Button(action: { viewModel.startPause() }) {
                    Text(viewModel.isRunning ? "Pause" : "Start")
                        .frame(width: 70)
                }
                .keyboardShortcut(.space, modifiers: [])
                
                Button(action: {
                    viewModel.finish()
                    showHistory = true
                }) {
                    Text("Finish")
                        .frame(width: 70)
                }
                .keyboardShortcut("f", modifiers: [])
                .disabled(viewModel.currentSeconds == 0)
                
                Button(action: { viewModel.reset() }) {
                    Text("Reset")
                        .frame(width: 70)
                }
                .keyboardShortcut("r", modifiers: [])
            }
            .buttonStyle(.bordered)
            .padding(.horizontal)
            
            // Toggle history view
            Button(action: { showHistory.toggle() }) {
                HStack {
                    Text(showHistory ? "Hide" : "Show")
                    Image(systemName: showHistory ? "chevron.up" : "chevron.down")
                }
                .font(.system(size: 11))
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
            .padding(.top, 4)
            
            if showHistory {
                Divider()
                    .padding(.horizontal, 12)
                
                Text("Today's Tasks")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.top, 4)
                
                // Today's tasks
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        if viewModel.dailyTasks.isEmpty {
                            Text("No tasks today")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                                .padding(.vertical, 8)
                        } else {
                            ForEach(viewModel.dailyTasks) { task in
                                HStack(spacing: 8) {
                                    Text(task.name)
                                        .font(.system(size: 12))
                                        .lineLimit(1)
                                    Spacer()
                                    Text(task.formattedTime)
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundColor(.secondary)
                                    Button(action: {
                                        viewModel.deleteTask(taskName: task.name)
                                    }) {
                                        Image(systemName: "trash")
                                            .font(.system(size: 12))
                                            .foregroundColor(.red)
                                    }
                                    .buttonStyle(.plain)
                                    .help("Delete task")
                                }
                                .padding(.vertical, 4)
                                .padding(.horizontal, 8)
                                .background(Color.secondary.opacity(0.05))
                                .cornerRadius(4)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                }
                .frame(height: min(CGFloat(viewModel.dailyTasks.count) * 40 + 20, 200))
                .padding(.bottom, 8)
            }
        }
        .padding(.vertical, 8)
        .frame(width: 280)
    }
}

#Preview {
    ContentView()
}
