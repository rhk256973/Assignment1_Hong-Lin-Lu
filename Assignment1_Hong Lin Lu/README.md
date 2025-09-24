Travel Journal (single screen with SwiftUI)

// Form Fields and Validation
** Title: (TextField) - must be >= 2 characters(trimmed); shows red helper invalid
** Location: (TextField) - must be >= 2 characters(trimmed); shows red helper when invalid
** Start Date: (DatePicker) - must be <= End Date; shows red helper when invalid
** End Date: (DatePicker) - constrained in UI to "in: startDate..." and validated again in code
** Notes: (TextEditor) - soft limit <= 250 characters. Live counter "current/250"; red when over, red helper text shown


// Button
** Save Button: is disabled until "all" validations pass
** Reset Button: restores defaults (clears text fields, sets Start=Today, End=Tomorrow, clears notes)


// Alert summary (shown on save)
Alert title: "Trip Saved", Button: "OK"


// Message includes
** Title and Location
** Date range: using a static "DateFormatter"
** Trip duration: in days, inclusive, minimum 1 --->   'tripDurationDays = max(1, dayBetween + 1)'
** Notes: truncated to 150 characters with ('...') if longer


// Implementation helpers
- 'dateRangeString' formats: 'MMM d, yyyy - MMM d, yyyy'
- 'tripDurationDays' uses 'Calendar' day components (inclusive)
- 'truncatedNotesForAlert' returns first 150 characters + '...'
- 'summaryMessage()' joins the lines into the alert text


// Design Notes
- Layout: ScrollView + VStack/HStack/ZStack (no List/Navigation)
- Custom modifiers: TitleStyle (header), CardStyle (form container)
- Semantic colors (.primary / .secondary / secondarySystemBackground) for light/dark mode
- Inline comments explain validation and formatting

