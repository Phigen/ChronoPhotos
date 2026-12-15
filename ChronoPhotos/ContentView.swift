import SwiftUI

struct PhotoPreviewItem: Identifiable {
    let id: Int
    let name: String
    let originalDate: Date
    var newDate: Date
    var newTitle: String = ""
}

enum TimeUnit: String, CaseIterable, Identifiable {
    case seconds = "Secondes"
    case minutes = "Minutes"
    case hours = "Heures"
    case days = "Jours"
    
    var id: String { rawValue }
    
    var multiplier: Int {
        switch self {
        case .seconds: return 1
        case .minutes: return 60
        case .hours: return 3600
        case .days: return 86400
        }
    }
}

struct ContentView: View {
    @State private var useCustomStartDate: Bool = false
    @State private var customStartDate: Date = Date()
    @State private var stepValue: Int = 1
    @State private var timeUnit: TimeUnit = .seconds
    @State private var reverseOrder: Bool = false
    @State private var updateTitle: Bool = true
    @State private var items: [PhotoPreviewItem] = []
    @State private var isLoading: Bool = false
    @State private var statusMessage: String = "Sélectionnez vos photos dans Apple Photos, puis cliquez sur Actualiser."
    @State private var isError: Bool = false

    private let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "dd/MM/yyyy HH:mm:ss"
        return df
    }()

    private let titleDateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd_HH'h'mm'm'ss"
        return df
    }()

    var body: some View {
        VStack(spacing: 0) {
            // En-tête
            HStack(spacing: 12) {
                Image(systemName: "clock.arrow.2.circlepath")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.blue)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("ChronoPhotos")
                        .font(.headline)
                    Text("Décalage chronologique séquentiel")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Label("Ouvrez Apple Photos et sélectionnez vos images avant d'actualiser", systemImage: "info.circle")
                        .font(.caption)
                        .foregroundStyle(.blue)
                        .padding(.top, 2)
                }
                
                Spacer()
                
                Button {
                    fetchSelection()
                } label: {
                    Label("Actualiser", systemImage: "arrow.clockwise")
                }
                .disabled(isLoading)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(.ultraThinMaterial)

            Divider()

            // Panneau de configuration sans ascenseur
            Form {
                Section("Date de départ (1re photo)") {
                    Toggle("Définir une nouvelle date/heure de départ", isOn: $useCustomStartDate)
                        .onChange(of: useCustomStartDate) { _, newValue in
                            if newValue, let firstDate = items.first?.originalDate {
                                customStartDate = firstDate
                            }
                            recalculateDates()
                        }
                    
                    if useCustomStartDate {
                        HStack {
                            DatePicker(
                                "Départ :",
                                selection: $customStartDate,
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .onChange(of: customStartDate) { _, _ in recalculateDates() }
                            
                            Stepper("\(Calendar.current.component(.second, from: customStartDate)) s", value: Binding(
                                get: { Calendar.current.component(.second, from: customStartDate) },
                                set: { newSec in
                                    if let updated = Calendar.current.date(bySetting: .second, value: newSec, of: customStartDate) {
                                        customStartDate = updated
                                        recalculateDates()
                                    }
                                }
                            ), in: 0...59)
                            .frame(width: 85)
                        }
                    }
                }

                Section("Paramètres de décalage et titre") {
                    HStack {
                        Text("Incrément :")
                        
                        Spacer()
                        
                        TextField("0", value: $stepValue, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .multilineTextAlignment(.trailing)
                            .monospacedDigit()
                            .frame(width: 65)
                            .onChange(of: stepValue) { _, _ in recalculateDates() }
                        
                        Stepper("", value: $stepValue, in: -99999...99999)
                            .labelsHidden()
                            .onChange(of: stepValue) { _, _ in recalculateDates() }
                        
                        Picker("", selection: $timeUnit) {
                            ForEach(TimeUnit.allCases) { unit in
                                Text(unit.rawValue).tag(unit)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 110)
                        .onChange(of: timeUnit) { _, _ in recalculateDates() }
                    }
                    
                    Toggle("Inverser l'ordre de la sélection", isOn: $reverseOrder)
                        .onChange(of: reverseOrder) { _, _ in fetchSelection() }

                    Toggle("Renommer le titre (AAAA-MM-JJ_HHhMMmSS_01)", isOn: $updateTitle)
                        .onChange(of: updateTitle) { _, _ in recalculateDates() }
                }
            }
            .formStyle(.grouped)
            .scrollDisabled(true)
            .fixedSize(horizontal: false, vertical: true)

            // Aperçu en direct
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Aperçu de la sélection (\(items.count) photo\(items.count > 1 ? "s" : ""))")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(.horizontal)

                if items.isEmpty {
                    ContentUnavailableView(
                        "Aucune sélection chargée",
                        systemImage: "photo.on.rectangle.angled",
                        description: Text("Surlignez des photos dans Apple Photos puis cliquez sur Actualiser.")
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    Table(items) {
                        TableColumn("#") { item in
                            Text("\(item.id)")
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                        .width(28)
                        
                        TableColumn("Fichier") { item in
                            Text(item.name)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                        
                        TableColumn("Origine") { item in
                            Text(dateFormatter.string(from: item.originalDate))
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                        .width(135)
                        
                        TableColumn("Nouvelle heure") { item in
                            Text(dateFormatter.string(from: item.newDate))
                                .monospacedDigit()
                                .fontWeight(.medium)
                                .foregroundStyle(item.newDate == item.originalDate ? Color.primary : Color.blue)
                        }
                        .width(135)

                        if updateTitle {
                            TableColumn("Nouveau titre") { item in
                                Text(item.newTitle)
                                    .monospacedDigit()
                                    .foregroundStyle(.green)
                                    .lineLimit(1)
                            }
                            .width(165)
                        }
                    }
                    .tableStyle(.inset(alternatesRowBackgrounds: true))
                }
            }
            .frame(minHeight: 220)

            Divider()

            // Barre d'action inférieure
            HStack {
                if isLoading {
                    ProgressView()
                        .controlSize(.small)
                        .padding(.trailing, 4)
                }
                
                Text(statusMessage)
                    .font(.caption)
                    .foregroundStyle(isError ? .red : .secondary)
                    .lineLimit(2)

                Spacer()

                Button("Appliquer à Photos") {
                    applyChanges()
                }
                .buttonStyle(.borderedProminent)
                .disabled(items.isEmpty || isLoading)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(.ultraThinMaterial)
        }
        .frame(width: updateTitle ? 720 : 580, height: 690)
        .animation(.easeInOut(duration: 0.2), value: updateTitle)
        .onAppear {
            fetchSelection()
        }
    }

    // Recalcule les dates et titres d'aperçu instantanément
    private func recalculateDates() {
        guard let firstOriginalDate = items.first?.originalDate else { return }
        let baseDate = useCustomStartDate ? customStartDate : firstOriginalDate
        let stepInSeconds = Double(stepValue * timeUnit.multiplier)
        let padDigits = max(2, String(items.count).count)

        for index in items.indices {
            let calculatedDate = baseDate.addingTimeInterval(Double(index) * stepInSeconds)
            items[index].newDate = calculatedDate

            let datePart = titleDateFormatter.string(from: calculatedDate)
            let indexPart = String(format: "%0\(padDigits)d", index + 1)
            items[index].newTitle = "\(datePart)_\(indexPart)"
        }
    }

    // Récupère la sélection actuelle depuis Apple Photos
    private func fetchSelection() {
        isLoading = true
        isError = false
        statusMessage = "Lecture de la sélection dans Photos..."

        let scriptSource = """
        if application "Photos" is not running then return ""
        tell application "Photos"
            set sel to selection
            set totalCount to count of sel
            if totalCount is 0 then return ""
            set outputList to {}
            repeat with i from 1 to totalCount
                set p to item i of sel
                set pName to filename of p
                set pDate to date of p
                set y to year of pDate as string
                set m to text -2 thru -1 of ("0" & ((month of pDate as integer) as string))
                set d to text -2 thru -1 of ("0" & (day of pDate as string))
                set h to text -2 thru -1 of ("0" & (hours of pDate as string))
                set min to text -2 thru -1 of ("0" & (minutes of pDate as string))
                set sec to text -2 thru -1 of ("0" & (seconds of pDate as string))
                set end of outputList to (pName & "|" & y & "-" & m & "-" & d & " " & h & ":" & min & ":" & sec)
            end repeat
            set AppleScript's text item delimiters to linefeed
            return outputList as string
        end tell
        """

        DispatchQueue.global(qos: .userInitiated).async {
            var error: NSDictionary?
            let script = NSAppleScript(source: scriptSource)
            let result = script?.executeAndReturnError(&error)

            DispatchQueue.main.async {
                isLoading = false
                if let error = error {
                    isError = true
                    statusMessage = "Erreur AppleScript : \(error[NSAppleScript.errorMessage] ?? "Inconnue")"
                    items = []
                    return
                }

                guard let rawString = result?.stringValue, !rawString.isEmpty else {
                    items = []
                    statusMessage = "Aucune photo sélectionnée dans Apple Photos."
                    return
                }

                let parser = DateFormatter()
                parser.dateFormat = "yyyy-MM-dd HH:mm:ss"

                var parsedItems: [PhotoPreviewItem] = []
                var lines = rawString.components(separatedBy: .newlines).filter { !$0.isEmpty }
                if reverseOrder { lines.reverse() }

                for (idx, line) in lines.enumerated() {
                    let parts = line.components(separatedBy: "|")
                    if parts.count == 2, let date = parser.date(from: parts[1]) {
                        parsedItems.append(PhotoPreviewItem(id: idx + 1, name: parts[0], originalDate: date, newDate: date))
                    }
                }

                items = parsedItems
                if let firstDate = items.first?.originalDate, !useCustomStartDate {
                    customStartDate = firstDate
                }
                recalculateDates()
                statusMessage = "\(items.count) photo(s) prête(s). Vérifiez l'aperçu avant d'appliquer."
            }
        }
    }

    // Applique les nouvelles dates et titres dans Apple Photos
    private func applyChanges() {
        guard let firstNewDate = items.first?.newDate else { return }

        isLoading = true
        isError = false
        statusMessage = "Mise à jour dans Apple Photos..."

        let stepInSeconds = stepValue * timeUnit.multiplier
        let reverseFlag = reverseOrder ? "true" : "false"
        let titleFlag = updateTitle ? "true" : "false"
        let padDigits = max(2, String(items.count).count)

        let cal = Calendar.current
        let year = cal.component(.year, from: firstNewDate)
        let month = cal.component(.month, from: firstNewDate)
        let day = cal.component(.day, from: firstNewDate)
        let hour = cal.component(.hour, from: firstNewDate)
        let minute = cal.component(.minute, from: firstNewDate)
        let second = cal.component(.second, from: firstNewDate)

        let scriptSource = """
        tell application "Photos"
            set sel to selection
            if \(reverseFlag) is true then
                set sel to reverse of sel
            end if
            set totalCount to count of sel
            if totalCount < 1 then return "Sélectionnez au moins 1 photo."

            set baseDate to (current date)
            set year of baseDate to \(year)
            set month of baseDate to \(month)
            set day of baseDate to \(day)
            set hours of baseDate to \(hour)
            set minutes of baseDate to \(minute)
            set seconds of baseDate to \(second)

            set zeros to "00000"
            repeat with i from 1 to totalCount
                set newD to (baseDate + ((i - 1) * \(stepInSeconds)))
                set date of item i of sel to newD

                if \(titleFlag) is true then
                    set y to year of newD as string
                    set m to text -2 thru -1 of ("0" & ((month of newD as integer) as string))
                    set d to text -2 thru -1 of ("0" & (day of newD as string))
                    set h to text -2 thru -1 of ("0" & (hours of newD as string))
                    set min to text -2 thru -1 of ("0" & (minutes of newD as string))
                    set sec to text -2 thru -1 of ("0" & (seconds of newD as string))
                    set idxStr to text -\(padDigits) thru -1 of (zeros & (i as string))
                    set newTitle to y & "-" & m & "-" & d & "_" & h & "h" & min & "m" & sec & "_" & idxStr
                    set name of item i of sel to newTitle
                end if
            end repeat
            return "Succès : " & totalCount & " photo(s) mise(s) à jour dans Photos."
        end tell
        """

        DispatchQueue.global(qos: .userInitiated).async {
            var error: NSDictionary?
            let script = NSAppleScript(source: scriptSource)
            let result = script?.executeAndReturnError(&error)

            DispatchQueue.main.async {
                isLoading = false
                if let error = error {
                    isError = true
                    statusMessage = "Erreur : \(error[NSAppleScript.errorMessage] ?? "Échec")"
                } else {
                    statusMessage = result?.stringValue ?? "Terminé."
                    useCustomStartDate = false
                    fetchSelection()
                }
            }
        }
    }
}
