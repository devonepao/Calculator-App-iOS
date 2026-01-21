# Calculator Pao

A modern, stateless, and testable Calculator application for iOS built with SwiftUI and adherence to MVVM architecture.

## Features

- **Standard Calculations**: Supports addition, subtraction, multiplication, and division.
- **History Tracking**: Keeps a record of all your past calculations. View them by tapping the clock icon.
- **Equation Display**: Shows the current expression (e.g., "5 + 3") above the main result, so you never lose context of what you are typing.
- **Input Retention**: Keeps the input numbers visible during calculation steps.
- **Modern UI**: Clean, Apple-like design with dark mode support.
- **Percentage & Sign Toggle**: Calculate percentages and toggle positive/negative signs easily.

## Architecture

This project follows the **MVVM (Model-View-ViewModel)** design pattern to ensure separation of concerns and testability.

### Model (`Calculator.swift`)
- **Pure & Stateless**: The core logic is contained in a struct that has no dependency on UI frameworks (UIKit/SwiftUI).
- **Testable**: Since it's a pure Swift struct, unit tests can verify every state transition and calculation result without spinning up a simulator.
- **History Management**: The model manages the storage of `HistoryItem`s.

### ViewModel (`CalculatorViewModel.swift`)
- **Observable**: Publishes changes to the View.
- **Bridge**: Translates UI intents (button taps) into Model actions (`send(_ input:)`).
- **Formatting**: Handles the preparation of data for display (e.g., formatting numbers, constructing expression strings).

### View (`CalculatorView.swift`)
- **Declarative**: Built entirely with SwiftUI.
- **Responsive**: Adapts layout based on available screen width.
- **Componentized**: uses subviews like `HistoryView` for specific features.

## How to Run

1.  Clone the repository.
2.  Open `CalculatorPao.xcodeproj` in Xcode.
3.  Select the `CalculatorPao` scheme.
4.  Choose a Simulator (e.g., iPhone 15 Pro).
5.  Press `Cmd + R` to run.

## Requirements

- iOS 15.0+
- Xcode 14.0+
- Swift 5.0+

## Usage

- **Tap Numbers**: Enter your values.
- **Tap Operators**: Select `+`, `−`, `×`, or `÷`. The currently typed expression will appear on top.
- **Tap Equals**: Compute the result. The calculation is saved to History.
- **View History**: Tap the clock icon in the top-left corner to see past calculations. Swipe down to dismiss.
- **Clear**: Tap `C` to reset the current calculation.
