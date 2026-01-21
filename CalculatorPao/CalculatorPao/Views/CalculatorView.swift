import SwiftUI

struct CalcButton: Identifiable {
    let id = UUID()
    let title: String
    let action: () -> Void
    let background: Color
    let foreground: Color
}

struct CalculatorView: View {
    @StateObject private var vm = CalculatorViewModel()
    @State private var showHistory = false

    let buttons: [[(title: String, input: CalculatorInput?)]] = [
        [("C", .clear), ("+/-", .plusMinus), ("%", .percent), ("÷", .operation(.divide))],
        [("7", .digit(7)), ("8", .digit(8)), ("9", .digit(9)), ("×", .operation(.multiply))],
        [("4", .digit(4)), ("5", .digit(5)), ("6", .digit(6)), ("−", .operation(.subtract))],
        [("1", .digit(1)), ("2", .digit(2)), ("3", .digit(3)), ("+", .operation(.add))],
        [("0", .digit(0)), (".", .decimalPoint), ("=", .equals), ("", nil)]
    ]

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Button(action: { showHistory = true }) {
                    Image(systemName: "clock")
                        .font(.title2)
                        .foregroundColor(.primary)
                }
                Spacer()
                Text(vm.currentExpression)
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            .padding(.top)
            .padding(.horizontal)
            
            Spacer()
            HStack {
                Spacer()
                Text(vm.display)
                    .font(.system(size: 64))
                    .lineLimit(1)
                    .minimumScaleFactor(0.3)
                    .padding()
            }

            ForEach(buttons.indices, id: \.self) { rowIndex in
                let row = buttons[rowIndex]
                HStack(spacing: 12) {
                    ForEach(row.indices, id: \.self) { itemIndex in
                        let item = row[itemIndex]
                        Button(action: {
                            if let input = item.input {
                                vm.handleInput(input)
                            }
                        }) {
                            Text(item.title)
                                .font(.title)
                                .frame(width: self.width(for: item.title), height: 72)
                                .background(Color(UIColor.secondarySystemFill))
                                .foregroundColor(.primary)
                                .cornerRadius(36)
                        }
                    }
                }
            }
        }
        .padding()
        .sheet(isPresented: $showHistory) {
            HistoryView(vm: vm, isPresented: $showHistory)
        }
    }

    private func width(for title: String) -> CGFloat {
        if title == "0" { return UIScreen.main.bounds.width / 2 - 24 }
        return UIScreen.main.bounds.width / 4 - 24
    }
}

struct CalculatorView_Previews: PreviewProvider {
    static var previews: some View {
        CalculatorView()
    }
}

struct HistoryView: View {
    @ObservedObject var vm: CalculatorViewModel
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            List {
                ForEach(vm.history) { item in
                    VStack(alignment: .trailing) {
                        Text(item.expression)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text("= " + item.result)
                            .font(.headline)
                            .foregroundColor(.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
            .navigationTitle("History")
            .navigationBarItems(
                leading: Button("Clear") {
                    vm.deleteHistory()
                },
                trailing: Button("Done") {
                    isPresented = false
                }
            )
        }
    }
}
