# M-Ratex iOS 

**m-ratex-ios** is an iOS mobile application that provides up-to-date foreign exchange rates for Myanmar Kyat (MMK) against various currencies.  
This project is built with **Swift**, following the **MVVM architecture**, uses **Alamofire** for networking, and employs **Storyboard** for UI layout.

---

## Features

- Fetch latest forex rates from the Central Bank of Myanmar API  
- Display rates in a searchable, sortable list  
- Supports filtering by currency code and sorting by alphabetical order, highest and lowest rates  
- Clean MVVM architecture for maintainability and testability  
- Network layer using Alamofire with proper error handling  

---
## Screenshots

## Splash Screen
<img src="screenshots/splash.png" alt="Splash Screen" width="400" />

---

## Rates List
<img src="screenshots/home.png"  alt="Showing Currency list" width="400"/>

---
## Requirements

- iOS 12.0+  
- Xcode 15 or newer  
- Swift 5.7+  
- CocoaPods (for dependency management)  

---

## Installation

1. Clone the repo  
   ```bash
   $ git clone https://github.com/tz-thantzin/m-ratex-ios.git
   cd m-ratex-ios

2. Clone the repo  
   ```bash
   $ pod install
   
3. Open workspace
   ```bash
   $ open m-ratex-ios.xcworkspace
