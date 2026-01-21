import Foundation
import Combine

@MainActor
final class CalculatorViewModel: ObservableObject {
    @Published private(set) var display: String = "0"
    @Published private(set) var currentExpression: String = ""
    @Published private(set) var history: [HistoryItem] = []

    private var model = Calculator()

    init() {
        updateDisplay()
    }

    func handleInput(_ input: CalculatorInput) {
        model.send(input)
        updateDisplay()
    }

    func reset() {
        model.reset()
        updateDisplay()
    }
    
    func deleteHistory() {
        model.clearHistory()
        updateDisplay()
    }

    private func updateDisplay() {
        display = model.currentDisplay()
        currentExpression = model.expressionDescription
        history = model.history
    }
}
