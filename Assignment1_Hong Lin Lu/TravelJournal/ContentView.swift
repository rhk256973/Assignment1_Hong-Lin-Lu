//
//  ContentView.swift
//  TravelJournal
//
//  Created by HongLin Lu on 2025-09-22.
//

import SwiftUI


struct ContentView: View {
    // trip form
    @State private var titleText = ""
    @State private var locationText = ""
    @State private var startDate = Calendar.current.startOfDay(for: Date())
    @State private var endDate = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: Date()))!
    @State private var notesText = ""
    
    // validation flags
    private var isTitleValid: Bool {
        titleText.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2
    }
    
    private var isLocationValid: Bool {
        locationText.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2
    }
    
    private var areDatesValid: Bool {
        startDate <= endDate
    }
    
    private var areNotesValid: Bool {
        notesText.count <= 250
    }
    
    //combined flag: only when everything is valid can enable save
    private var isFormValid: Bool {
        isTitleValid && isLocationValid && areDatesValid && areNotesValid
    }
    
    // add state for the alert
    @State private var showSavedAlert = false
    
    // DateFormatter
    private static let df: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .none
        return df
    }()
    
    private var dateRangeString: String {
        "\(ContentView.df.string(from: startDate)) - \(ContentView.df.string(from: endDate))"
    }
    
    
    // Inclusive day count: start to end, min 1 day (Trip duration)
    private var tripDurationDays: Int {
        let cal = Calendar.current
        let s = cal.startOfDay(for: startDate)
        let e = cal.startOfDay(for: endDate)
        let delta = cal.dateComponents([.day], from: s, to: e).day ?? 0
        return max(1, delta + 1)
    }
    
    // Notes(truncated to 150 characters with "..." if longer)
    private var truncatedNotesForAlert: String {
        if notesText.count <= 150 { return notesText}
        let idx = notesText.index(notesText.startIndex, offsetBy: 150)
        return String(notesText[..<idx]) + "..."
    }
    
    // Build summary message
    private func summaryMessage() -> String {
        var lines: [String] = []
        lines.append("Title: \(titleText.trimmingCharacters(in: .whitespacesAndNewlines))")
        lines.append("Location: \(locationText.trimmingCharacters(in: .whitespacesAndNewlines))")
        lines.append("Dates: \(dateRangeString)")
        lines.append("Duration: \(tripDurationDays) day\(tripDurationDays == 1 ? "" : "s")")
        if !notesText.isEmpty {
            lines.append("Notes: \(truncatedNotesForAlert)")
        }
        return lines.joined(separator: "\n")
    }
    
    var body: some View {
        // scroolview lets the screen scroll on devices
        ScrollView {
            // Vertical stack lays out items top to bottom
            VStack(alignment: .leading, spacing: 16) {
                
                // --- Here's HEADER (1) ---
                VStack(alignment: .leading, spacing: 4) {
                    Text("Travel Journal")
                        .modifier(TitleStyle())
                    
                    Text("Enter trip details then save to preview in an alert.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                
                // --- Here's NEW TRIP FORM(INLINE) ---
                // use VStack with spacing, then apply CardStyle(second custom modifier)
                VStack(spacing: 16) {
                    
                    // --- Buttons row ---
                    HStack(spacing: 12) {
                        // "Reset"
                        Button("Reset") {
                            titleText = ""
                            locationText = ""
                            startDate = Calendar.current.startOfDay(for: Date())
                            endDate = Calendar.current.date(byAdding: .day, value: 1, to: startDate)!
                            notesText = ""
                        }
                        .buttonStyle(BorderlessButtonStyle())
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(Color(UIColor.secondarySystemBackground))
                        .cornerRadius(8)
                        
                        // Save (only enabled when all validation good passed)
                        Button("Save") {
                            showSavedAlert = true
                            print("Form passed validation.")
                        }
                        .disabled(!isFormValid)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(isFormValid ? Color.accentColor : Color.gray.opacity(0.4))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .opacity(isFormValid ? 1 : 0.7)
                        
                        Spacer(minLength: 0)
                    }
                    .padding(.top, 4)
                    
                    
                    // -- Title Field ---
                    VStack(alignment: .leading, spacing: 6) {
                        FieldLabel("Title")
                        TextField("e.g., Summer in Waterloo", text: $titleText)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .autocapitalization(.words) //Capitalize words
                            .disableAutocorrection(true) // Avoid auto-correct for proper nouns
                        
                        if !isTitleValid && !titleText.isEmpty {
                            HelperError("Title must be at least 2 characters.")
                        }
                        
                    }
                    
                    // --- Location Field ---
                    VStack(alignment: .leading, spacing: 6) {
                        FieldLabel("Location")
                        TextField("e.g., Waterloo, Canada", text: $locationText)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .autocapitalization(.words) //Capitalize words
                            .disableAutocorrection(true) // Avoid auto-correct for proper nouns
                        
                        if !isLocationValid && !locationText.isEmpty {
                            HelperError("Location must be at least 2 characters.")
                        }
                    }
                    
                    // --- Date: Start and End ---
                    VStack(alignment: .leading, spacing: 6) {
                        FieldLabel("Dates")
                        HStack(spacing: 12) {
                            
                            // "Validation"
                            if !areNotesValid {
                                HelperError("Start date must be earlier than or equal to end date.")
                            } else {
                                Text("Dates reach standard.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            // Start date column
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Start")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                // LabelsHidden() hides the built-in Label (own Start and End)
                                DatePicker("", selection: $startDate, displayedComponents: .date)
                                    .labelsHidden()
                            }
                            
                            // End date column
                            VStack(alignment: .leading, spacing: 2) {
                                Text("End")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                DatePicker("", selection: $endDate, in: startDate..., displayedComponents: .date)
                                    .labelsHidden()
                                // in: startDate...   this is for preventing picking an End earlier than start (UI)
                                // WILL ADD STEP3
                            }
                            
                            Spacer(minLength: 0) // pushed content left and keeps layout tidy
                        }
                    }
                // --- Notes editor with soft limit + live counter ---
                    VStack(alignment: .leading, spacing: 6) {
                        FieldLabel("Notes")
                        
                        ZStack(alignment: .topLeading) {
                            // manual placeholder (TextEditor doesn't have a native placeholder)
                            if notesText.isEmpty {
                                Text("Add any notes for this trip...")
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 10)
                            }
                            
                            TextEditor(text: $notesText)
                                .frame(minHeight: 120, maxHeight: 160) // reasonable text box
                                .padding(6) //inner padding so text doesn't touch the stroke
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.secondary.opacity(0.25), lineWidth: 1) // subtle border
                                )
                            //"Soft" limit:
                            // enforce the max length (<= 250) during validation (step3).
                            // safety below: long pastes to avoid performance issues
                                .onChange(of: notesText) { newValue in
                                    if newValue.count > 1000 {
                                        notesText = String(newValue.prefix(1000))
                                    }
                                }
                        }
                        
                        // live character counter
                        // simply show the count and turn it red when > 250
                        // In step, will make "save" disabled and show error
                        
                        // "Validation"
                        if !areNotesValid {
                            HelperError("Notes must be 250 characters or fewer.")
                        }
                        HStack {
                            Spacer()
                            Text("\(notesText.count)/250")
                                .font(.caption)
                                .foregroundColor(notesText.count <= 250 ? .secondary : .red)
                        }
                    }
            }
                .modifier(CardStyle()) // second custom modifier(container)
                .padding(.horizontal) // keep card away from screen edges
                .padding(.bottom, 24) // breathing room below the card
            }
            .padding(.top, 24) // top room under the status bar
            .alert(isPresented: $showSavedAlert) {
                Alert(
                    title: Text("Trip Saved"),
                    message: Text(summaryMessage()), // summary message
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }
}

// small helper view for field labels (keeps main code clean)
struct FieldLabel: View {
    let text: String
    init(_ text: String) { self.text = text}
    var body: some View {
        Text(text)
            .font(.subheadline).fontWeight(.semibold)
            .foregroundColor(.primary)
    }
}

// Second custom midifier for the assignment (card container look)
struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(UIColor.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
            )
    }
}

struct HelperError: View {
    let message: String
    init(_ message: String) { self.message = message }
    
    var body: some View {
        Text(message)
            .font(.caption)
            .foregroundColor(.red)
    }
}

// ---this is for custome modifier---
struct TitleStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 36, weight: .bold, design: .rounded))
            .foregroundColor(.primary)
            .padding(.top, 4)
    }
}

