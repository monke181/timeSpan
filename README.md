# TimeSpan

A minimal, always-on-top stopwatch for macOS to track time spent on tasks throughout your day.

<img width="283" height="329" alt="TimeSpan screenshot" src="https://github.com/user-attachments/assets/73307d72-18a4-46e0-8806-60a4ae56d379" />

## Features

- **Floating window** that stays on top of all apps and follows you across spaces
- **Task naming** to label what you're working on
- **Daily task history** with automatic time aggregation per task
- **Keyboard shortcuts** for hands-free control
- **Auto-cleanup** of sessions older than 7 days
- **Zero dependencies** - pure SwiftUI, no third-party libraries

## Requirements

- macOS 13.0+
- Xcode 16.0+

## Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/monke181/TimeSpan.git
   ```
2. Open `TimeSpan.xcodeproj` in Xcode
3. Build and run (`Cmd + R`)

## Usage

| Action | Shortcut |
|--------|----------|
| Start / Pause | `Space` |
| Finish & save task | `F` |
| Reset timer | `R` |

1. Type a task name in the text field (defaults to "Untitled Task")
2. Press **Space** to start the timer
3. Press **F** to finish - the session is saved and the timer resets
4. View your aggregated task times in the **Today's Tasks** section
5. Delete any task by clicking the trash icon

## How It Works

TimeSpan uses a simple MVVM architecture:

- **TaskModel** - `TaskSession` (persisted) and `DailyTask` (computed aggregate) data models
- **StopwatchViewModel** - timer logic, session persistence via `UserDefaults`, and daily aggregation
- **ContentView** - SwiftUI interface with collapsible task history
- **TimeSpanApp** - window configuration for floating, always-on-top behavior

Data is stored locally using `UserDefaults` and automatically cleaned up after 7 days.

## Contributing

Contributions are welcome! Feel free to open an issue or submit a pull request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/my-feature`)
3. Commit your changes (`git commit -m 'Add my feature'`)
4. Push to the branch (`git push origin feature/my-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
