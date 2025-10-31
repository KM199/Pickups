# Pickups

An iOS app that tracks and displays how many times you unlock your iPhone each day on the Lock Screen using a WidgetKit widget.

## Features

- 📱 **Lock Screen Widget**: Shows pickup count in multiple formats (inline, circular, rectangular)
- 🔒 **Privacy First**: All data stays on your device - no network requests
- ⏰ **Daily Reset**: Automatically resets the count at midnight
- 🔄 **Background Updates**: Refreshes pickup count every 15 minutes
- 🎯 **ScreenTime Integration**: Uses FamilyControls API to track device pickups

## Requirements

- iOS 16.0+
- Xcode 15.0+
- Swift 5.9+

## Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/YOUR_USERNAME/Pickups.git
   cd Pickups
   ```

2. **Open in Xcode**
   ```bash
   open Pickups.xcodeproj
   ```

3. **Configure App Groups**
   - Select the "Pickups" target
   - Go to Signing & Capabilities
   - Ensure `group.com.rczz.pickups` is enabled for both the app and widget extension

4. **Configure Background Tasks**
   - Background task identifier is already configured: `com.rczz.pickups.refresh`
   - The Info.plist key is set via build settings

5. **Build and Run**
   - Select a simulator or device
   - Press ⌘R to build and run

## Usage

1. **Launch the app** and tap "Grant Permission"
2. **Allow ScreenTime access** when prompted
3. **Add the widget** to your Lock Screen:
   - Long press on Lock Screen
   - Tap "Customize"
   - Add "Pickups" widget
   - Choose your preferred size (inline, circular, or rectangular)

## Project Structure

```
Pickups/
├── Pickups/                    # Main app
│   ├── PickupsApp.swift       # App entry point with background tasks
│   ├── ContentView.swift      # Main UI with permission request
│   ├── ScreenTimeManager.swift # Singleton for pickup tracking
│   └── Pickups.entitlements   # App Group & FamilyControls
├── PickupsWidget/             # Widget extension
│   ├── PickupsWidget.swift    # Widget implementation
│   └── PickupsWidgetBundle.swift
└── DeviceActivityMonitorExtension.swift.example # Extension example
```

## Architecture

- **ScreenTimeManager**: Singleton that manages pickup counts, stores data in App Group UserDefaults, and handles daily reset
- **Widget**: Reads from App Group UserDefaults and displays count in multiple widget sizes
- **Background Tasks**: BGProcessingTask refreshes pickup count every ~15 minutes

## Future Enhancements

- Automatic pickup tracking via DeviceActivityMonitorExtension (see example file)
- Historical data visualization
- Customizable reset times
- Multiple widget configurations

## License

This project is available for use under the MIT License.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

