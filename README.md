# Milk Industry Dashboard UI

A SwiftUI-based dashboard app for visualizing milk industry sales data and forecasting trends with clean charts and intuitive navigation.  

[![Open Source Love](https://badges.frapsoft.com/os/v1/open-source.svg?v=102)](https://opensource.org/licenses/Apache-2.0)  
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](https://github.com/slliland/Milk-Dashboard-Backend/blob/main/LICENSE)

## Screenshots

<img src="https://drive.google.com/file/d/1DF3pAQwSvAKbfaRcOjc1H1_qSJIVH3kq/view?usp=drive_link" width="300"> <img src="https://drive.google.com/file/d/1Jkd6pDA6EI8oTfIEV9EqsvYWPko5REg_/view?usp=sharing" width="300">
<img src="https://drive.google.com/file/d/1H7feqokf_OO_Te75ani90Mph2buUTfPt/view?usp=sharing" width="300"><img src="https://drive.google.com/file/d/1iMTk0BCV7FKQFTlmG-0mJZ-HgjIYYMwS/view?usp=sharing" width="300">

## Features

- **Brand–Region Sales Charts**: Interactive bar and line charts showing historical and forecasted sales.  
- **Time-Series Forecasting**: AI-powered 12-month sales predictions using Prophet/Core ML.  
- **Custom Tab Bar**: Full-screen views for Home, Charts, Forecast, and Settings.  
- **SwiftUI-Only**: Built with SwiftUI 3.0+, no UIKit required.  
- **Offline & Online Modes**: On-device Core ML forecasting plus optional server API fallback.  
- **Light & Dark Themes**: Automatic support for both interface styles.  

## Getting Started

1. **Clone the repo**  
   ```bash
   git clone git@github.com:slliland/Milk-Dashboard-Backend.git
   cd Milk-Dashboard-Backend

2. **Backend Setup**

   * Populate your PostgreSQL database with `brand`, `region`, `period`, and `score` tables.
   * Run `server.js` for the `/api/forecast` endpoint.
3. **iOS App Setup**

   * Open `SaaSDashboard.xcodeproj` in Xcode.
   * Set your development team & bundle ID.
   * Build and run on an iOS 16+ device or simulator.

