import Foundation

enum Operation {
    case add, subtract, multiply, divide

    var symbol: String {
        switch self {
        case .add: return "+"
        case .subtract: return "−"
        case .multiply: return "×"
        case .divide: return "÷"
        }
    }
}

struct HistoryItem: Identifiable {
    let id = UUID()
    let expression: String
    let result: String
}

enum CalculatorInput {
    case digit(Int)
    case decimalPoint
    case operation(Operation)
    case equals
    case clear
    case plusMinus
    case percent
}

enum CalculatorError: Error {
    case divisionByZero
}

/// Pure calculation model. Stateless from a UI perspective (no UI types) and fully testable.
struct Calculator {
    private var accumulator: Decimal? = nil
    private var currentEntry: String = "" // user-entered digits, empty means no entry
    private var pendingOperation: Operation? = nil
    private var lastOperand: Decimal? = nil // for repeated equals
    private var lastOperation: Operation? = nil
    private var error: CalculatorError? = nil

    private(set) var history: [HistoryItem] = []
    
    // Helper to describe the current state for the "equation" view
    var expressionDescription: String {
        var output = ""
        // If we have an accumulator, start with that
        if let acc = accumulator {
            output += formatted(decimal: acc)
        }
        
        // If there is a pending operation, append it
        if let op = pendingOperation {
             output += " " + op.symbol
        }
        
        // If there is a current entry that is actively being typed, append it
        // BUT: if we just hit an operator, currentEntry might be empty, so we don't show it yet.
        if !currentEntry.isEmpty {
             output += " " + formatted(entry: currentEntry)
        }
        
        return output
    }

    init() {}

    mutating func reset() {
        accumulator = nil
        currentEntry = ""
        pendingOperation = nil
        lastOperand = nil
        lastOperation = nil
        error = nil
        // We typically don't clear history on 'AC' unless explicitly requested, 
        // but 'clear' action usually just clears current state. 
        // If user wants to clear history, that would be a separate action.
    }

    mutating func clearHistory() {
        history.removeAll()
    }

    mutating func send(_ input: CalculatorInput) {
        if case .clear = input {
            reset()
            return
        }

        // If we are in error state, any non-clear resets first
        if error != nil {
            // Any input other than clear starts fresh
            reset()
        }

        switch input {
        case .digit(let d):
            appendDigit(d)
        case .decimalPoint:
            appendDecimalPoint()
        case .operation(let op):
            applyPendingIfNeeded()
            pendingOperation = op
        case .equals:
            _ = performEquals()
        case .plusMinus:
            toggleSign()
        case .percent:
            applyPercent()
        case .clear:
            break // handled above
        }
    }

    func currentDisplay() -> String {
        if error != nil {
            return "Error"
        }
        if !currentEntry.isEmpty {
            return formatted(entry: currentEntry)
        }
        if let acc = accumulator {
            return formatted(decimal: acc)
        }
        return "0"
    }

    // MARK: - Internal helpers

    private mutating func appendDigit(_ d: Int) {
        // Prevent leading zeros like "00"
        if currentEntry == "0" {
            currentEntry = "\(d)"
            return
        }
        currentEntry.append("\(d)")
    }

    private mutating func appendDecimalPoint() {
        if currentEntry.contains(".") {
            return
        }
        if currentEntry.isEmpty {
            currentEntry = "0."
        } else {
            currentEntry.append(".")
        }
    }

    private mutating func applyPendingIfNeeded() {
        guard let op = pendingOperation else {
            // No pending op. If there's an entry, move it to accumulator
            if let value = decimal(from: currentEntry) {
                accumulator = value
                currentEntry = ""
            }
            return
        }

        // There is a pending operation
        if let entryValue = decimal(from: currentEntry), let acc = accumulator {
            do {
                let result = try perform(op: op, lhs: acc, rhs: entryValue)
                accumulator = result
                lastOperand = entryValue
                lastOperation = op
                currentEntry = ""
            } catch let calcError as CalculatorError {
                error = calcError
            } catch {
                self.error = .divisionByZero
            }
            return
        }

        // No entry but have accumulator: nothing to do (user changed operator)
    }

    @discardableResult
    private mutating func performEquals() -> Bool {
        if let op = pendingOperation {
            // If we have a pending operation and an entry, perform it
            if let entryValue = decimal(from: currentEntry), let acc = accumulator {
                do {
                    let result = try perform(op: op, lhs: acc, rhs: entryValue)
                    
                    // Record history
                    let exprString = "\(formatted(decimal: acc)) \(op.symbol) \(formatted(decimal: entryValue))"
                    let resultString = formatted(decimal: result)
                    history.append(HistoryItem(expression: exprString, result: resultString))

                    accumulator = result
                    lastOperand = entryValue
                    lastOperation = op
                    pendingOperation = nil
                    currentEntry = ""
                    return true
                } catch let calcError as CalculatorError {
                    error = calcError
                    return false
                } catch {
                    self.error = .divisionByZero
                    return false
                }
            } else {
                // If no entry but accumulator exists, nothing to do
                pendingOperation = nil
                return true
            }
        }

        // No pending operation: support repeated equals (re-apply lastOperation with lastOperand)
        if let lastOp = lastOperation, let lastOpnd = lastOperand, let acc = accumulator {
            do {
                let result = try perform(op: lastOp, lhs: acc, rhs: lastOpnd)
                
                // Record history for repeated equals
                let exprString = "\(formatted(decimal: acc)) \(lastOp.symbol) \(formatted(decimal: lastOpnd))"
                let resultString = formatted(decimal: result)
                history.append(HistoryItem(expression: exprString, result: resultString))

                accumulator = result
                return true
            } catch let calcError as CalculatorError {
                error = calcError
                return false
            } catch {
                self.error = .divisionByZero
                return false
            }
        }

        return false
    }

    private mutating func toggleSign() {
        if !currentEntry.isEmpty {
            if currentEntry.hasPrefix("-") {
                currentEntry.removeFirst()
            } else {
                currentEntry = "-" + currentEntry
            }
            return
        }
        if let acc = accumulator {
            accumulator = acc * Decimal(-1)
        }
    }

    private mutating func applyPercent() {
        if !currentEntry.isEmpty {
            if let value = decimal(from: currentEntry) {
                let percent = value / Decimal(100)
                currentEntry = nsDecimalToString(percent)
            }
            return
        }
        if let acc = accumulator {
            accumulator = acc / Decimal(100)
        }
    }

    private func formatted(decimal: Decimal) -> String {
        return nsDecimalToString(decimal)
    }

    private func formatted(entry: String) -> String {
        // Remove leading "+" if any and normalize pointless ".0"
        return entry
    }

    private func decimal(from entry: String) -> Decimal? {
        if entry.isEmpty { return nil }
        return Decimal(string: entry)
    }

    private func nsDecimalToString(_ d: Decimal) -> String {
        // Use NumberFormatter for human-friendly formatting but avoid locale surprises
        let nf = NumberFormatter()
        nf.usesGroupingSeparator = false
        nf.maximumFractionDigits = 10
        nf.minimumFractionDigits = 0
        nf.numberStyle = .decimal
        nf.locale = Locale(identifier: "en_US_POSIX")
        let ns = d as NSDecimalNumber
        if let s = nf.string(from: ns) {
            return s
        }
        return ns.stringValue
    }

    private func perform(op: Operation, lhs: Decimal, rhs: Decimal) throws -> Decimal {
        switch op {
        case .add:
            return lhs + rhs
        case .subtract:
            return lhs - rhs
        case .multiply:
            return lhs * rhs
        case .divide:
            if rhs == Decimal(0) { throw CalculatorError.divisionByZero }
            return lhs / rhs
        }
    }
}
