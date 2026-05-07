# ClockPin - NowGit

## Project Status: Active Development

## Repository
- **GitHub**: https://github.com/asunnyboy861/ClockPin
- **Bundle ID**: com.zzoutuo.ClockPin
- **Platform**: iOS 17.0+
- **Language**: Swift 5.9+ / SwiftUI
- **Architecture**: MVVM + SwiftData

## Quick Start
1. Clone: `git clone https://github.com/asunnyboy861/ClockPin.git`
2. Open: `ClockPin/ClockPin.xcodeproj`
3. Build: Select "ClockPin" scheme → iPhone simulator → Run

## Project Structure
```
ClockPin/
├── ClockPin/                    # Main app target
│   ├── ClockPinApp.swift        # App entry point + SwiftData container
│   ├── ContentView.swift        # Root view with TabView
│   ├── Models/                  # SwiftData models
│   │   ├── Company.swift
│   │   ├── Employee.swift
│   │   ├── JobSite.swift
│   │   └── TimeEntry.swift
│   ├── Services/                # Business logic
│   │   ├── LocationManager.swift
│   │   ├── GeofenceManager.swift
│   │   ├── FaceVerificationManager.swift
│   │   ├── SubscriptionManager.swift
│   │   ├── OvertimeAlertEngine.swift
│   │   ├── ExportManager.swift
│   │   └── FeedbackService.swift
│   ├── Views/                   # SwiftUI views
│   │   ├── Clock/ClockInView.swift
│   │   ├── Hours/HoursView.swift
│   │   ├── Map/TeamMapView.swift
│   │   ├── Team/TeamListView.swift
│   │   ├── Sites/JobSiteListView.swift
│   │   ├── Settings/SettingsView.swift
│   │   └── Onboarding/OnboardingView.swift
│   ├── Utilities/
│   │   ├── Constants.swift
│   │   ├── Extensions.swift
│   │   └── Haversine.swift
│   ├── Info.plist
│   └── Assets.xcassets/
├── ClockPinTests/
├── ClockPinUITests/
└── docs/                        # Policy pages for GitHub Pages
    ├── privacy.html
    ├── terms.html
    └── support.html
```

## Features
- GPS clock-in/out with location verification
- Face ID verification to prevent buddy punching
- Geofencing for job sites
- Team map with real-time locations
- Timesheet hours tracking with weekly summaries
- CSV export
- Overtime alerts
- Subscription management (StoreKit 2)
- Offline-first architecture

## Subscription Tiers
| Tier | Price | Max Employees |
|------|-------|---------------|
| Free | $0 | 3 |
| Pro | $9.99/mo | 15 |
| Business | $24.99/mo | 50 |

## Policy Pages
- Privacy Policy: https://asunnyboy861.github.io/ClockPin/privacy
- Terms of Service: https://asunnyboy861.github.io/ClockPin/terms
- Support: https://asunnyboy861.github.io/ClockPin/support

## Contact
- Email: iocompile67692@gmail.com
- GitHub: @asunnyboy861

## Build Status
- Last successful build: 2026-05-07
- Xcode version: 26.4.1
- Simulator tested: iPhone XS Max (iOS 18.4)
