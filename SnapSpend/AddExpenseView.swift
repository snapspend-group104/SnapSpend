//
//  AddExpenseView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI
import PhotosUI

struct AddExpenseView: View {

    @Environment(AuthManager.self) var authManager
    @Environment(ExpenseManager.self) var expenseManager
    @Environment(\.dismiss) private var dismiss

    // nil when adding a new expense, the expense when editing one
    var expenseToEdit: Expense?

    @State private var receiptImage: UIImage?
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showCamera: Bool = false
    // So editing an expense doesn't compress the same photo again
    @State private var photoChanged: Bool = false

    // To save where the expense was added
    @State private var locationManager = LocationManager()

    // Reading the receipt with OCR
    @State private var isScanning: Bool = false
    @State private var scanMessage: String?

    @State private var amountText: String = ""
    @State private var merchant: String = ""
    @State private var category: Category = .food
    @State private var date: Date = .now

    // Currency of the receipt, it's converted to USD with the Frankfurter API
    @State private var currency: String = "USD"
    @State private var amountInUSD: Double?
    @State private var rateError: String?

    private var amount: Double? {
        Double(amountText.replacingOccurrences(of: ",", with: "."))
    }

    init(expenseToEdit: Expense? = nil) {
        self.expenseToEdit = expenseToEdit

        // When editing, the form starts with the values of the expense
        if let expense = expenseToEdit {
            _amountText = State(initialValue: String(format: "%.2f", expense.amount))
            _merchant = State(initialValue: expense.merchant)
            _category = State(initialValue: expense.category)
            _date = State(initialValue: expense.date)
            if let original = expense.originalAmount, let code = expense.originalCurrency {
                _amountText = State(initialValue: String(format: "%.2f", original))
                _currency = State(initialValue: code)
                _amountInUSD = State(initialValue: expense.amount)
            }
            if let data = expense.receiptImage {
                _receiptImage = State(initialValue: UIImage(data: data))
            }
        }
    }

    private var canSave: Bool {
        amount != nil && !merchant.trimmingCharacters(in: .whitespaces).isEmpty
            && (currency == "USD" || amountInUSD != nil)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Receipt") {
                    receiptSection
                }

                Section("Details") {
                    HStack {
                        if currency == "USD" {
                            Text("$")
                                .foregroundStyle(.secondary)
                        }
                        TextField("Amount", text: $amountText)
                            .keyboardType(.decimalPad)
                            .accessibilityIdentifier("amountField")
                        Picker("Currency", selection: $currency) {
                            ForEach(CurrencyService.currencies, id: \.self) { code in
                                Text(code).tag(code)
                            }
                        }
                        .labelsHidden()
                        .fixedSize()
                        .accessibilityIdentifier("currencyPicker")
                    }
                    if currency != "USD" {
                        if let amountInUSD {
                            Label("\(amountInUSD.formatted(.currency(code: "USD"))) with today's rate", systemImage: "arrow.left.arrow.right")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .accessibilityIdentifier("convertedAmount")
                        } else if let rateError {
                            Text(rateError)
                                .font(.footnote)
                                .foregroundStyle(.red)
                        } else {
                            ProgressView()
                        }
                    }
                    TextField("Merchant", text: $merchant)
                        .accessibilityIdentifier("merchantField")
                    Picker("Category", selection: $category) {
                        ForEach(Category.allCases) { category in
                            Label(category.rawValue, systemImage: category.icon).tag(category)
                        }
                    }
                    .accessibilityIdentifier("categoryPicker")
                    DatePicker("Date", selection: $date, in: ...Date.now, displayedComponents: .date)
                }
            }
            .navigationTitle(expenseToEdit == nil ? "New Expense" : "Edit Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .bold()
                    .disabled(!canSave)
                    .accessibilityIdentifier("saveExpenseButton")
                }
            }
            .onChange(of: selectedPhoto) {
                loadSelectedPhoto()
            }
            .onAppear {
                if expenseToEdit == nil {
                    locationManager.requestLocation()
                }
            }
            .task(id: "\(amountText)-\(currency)") {
                await convertToUSD()
            }
            .onChange(of: receiptImage) {
                photoChanged = true
                scanReceipt()
            }
            .fullScreenCover(isPresented: $showCamera) {
                CameraView(image: $receiptImage)
                    .ignoresSafeArea()
            }
        }
    }

    @ViewBuilder
    private var receiptSection: some View {
        if let receiptImage {
            Image(uiImage: receiptImage)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 220)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .accessibilityIdentifier("receiptPreview")

            if isScanning {
                HStack(spacing: 8) {
                    ProgressView()
                    Text("Reading the receipt...")
                        .foregroundStyle(.secondary)
                }
            } else if let scanMessage {
                Label(scanMessage, systemImage: "text.viewfinder")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("scanMessage")
            }
        }

        // The simulator doesn't have a camera, so the button only shows on a real phone
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            Button {
                showCamera = true
            } label: {
                Label(receiptImage == nil ? "Take Photo" : "Retake Photo", systemImage: "camera")
            }
        }

        PhotosPicker(selection: $selectedPhoto, matching: .images) {
            Label("Choose from Library", systemImage: "photo.on.rectangle")
        }
        .accessibilityIdentifier("choosePhotoButton")
    }

    private func loadSelectedPhoto() {
        Task {
            if let data = try? await selectedPhoto?.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                receiptImage = image
            }
        }
    }

    // Reads the total and the store from the photo and fills the form, the user can still change them
    private func scanReceipt() {
        guard let receiptImage else { return }
        isScanning = true
        scanMessage = nil

        Task {
            let scan = await ReceiptScanner.scan(receiptImage)
            isScanning = false

            if let total = scan.total {
                amountText = String(format: "%.2f", total)
            }
            if let store = scan.merchant, merchant.isEmpty {
                merchant = store
                if let guess = Category.guess(for: store) {
                    category = guess
                }
            }

            if scan.total == nil && scan.merchant == nil {
                scanMessage = "Couldn't read this receipt, type the details below"
            } else {
                scanMessage = "Filled in from the receipt, check that it's right"
            }
        }
    }

    // Asks the Frankfurter API how much the amount is in dollars
    private func convertToUSD() async {
        rateError = nil
        guard currency != "USD", let amount else {
            amountInUSD = nil
            return
        }
        // Wait a moment so it doesn't call the API for every number typed
        try? await Task.sleep(for: .milliseconds(400))
        guard !Task.isCancelled else { return }

        do {
            amountInUSD = try await CurrencyService.convert(amount, from: currency, to: "USD")
        } catch {
            if !Task.isCancelled {
                amountInUSD = nil
                rateError = error.localizedDescription
            }
        }
    }

    private func save() {
        guard let amount, let userId = authManager.userId else { return }
        let isUSD = currency == "USD"

        let expense = Expense(
            id: expenseToEdit?.id ?? UUID().uuidString,
            userId: userId,
            merchant: merchant.trimmingCharacters(in: .whitespaces),
            amount: isUSD ? amount : (amountInUSD ?? amount),
            category: category,
            date: date,
            receiptImage: photoChanged ? receiptImage?.compressedForUpload() : expenseToEdit?.receiptImage,
            createdAt: expenseToEdit?.createdAt ?? .now,
            latitude: expenseToEdit?.latitude ?? locationManager.location?.coordinate.latitude,
            longitude: expenseToEdit?.longitude ?? locationManager.location?.coordinate.longitude,
            originalAmount: isUSD ? nil : amount,
            originalCurrency: isUSD ? nil : currency
        )

        if expenseToEdit == nil {
            expenseManager.addExpense(expense)
        } else {
            expenseManager.updateExpense(expense)
        }
        dismiss()
    }
}

extension UIImage {
    // Firestore documents can't be bigger than 1 MB, so the photo is resized and compressed
    func compressedForUpload(maxSide: CGFloat = 900) -> Data? {
        let scale = min(1, maxSide / max(size.width, size.height))
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let resized = UIGraphicsImageRenderer(size: newSize).image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
        return resized.jpegData(compressionQuality: 0.5)
    }
}

#Preview {
    AddExpenseView()
        .environment(AuthManager(isMocked: true))
        .environment(ExpenseManager(isMocked: true))
}
