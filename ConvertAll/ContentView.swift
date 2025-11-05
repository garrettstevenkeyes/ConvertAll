//
//  ContentView.swift
//  ConvertAll
//
//  Created by Garrett Keyes on 11/4/25.
//

import SwiftUI

struct ContentView: View {
    @State private var amount = 0.0
    @State private var selectedInputType: String = "Temp"
    @State private var selectedInputSubType: String = "Celsius"
    @State private var selectedOutputSubType: String = "Celsius"
    @FocusState private var inputAmountFocused: Bool
    @FocusState private var outputAmountFocused: Bool
    
    let conversionTypes = ["Temp", "Length", "Time", "Volume"]
    let temperatureOptions: [String] = ["Celsius", "Fahrenheit", "Kelvin"]
    let lengthOptions: [String] = ["Meters", "Kilometers", "Feet", "Yards", "Miles"]
    let timeOptions: [String] = ["Seconds", "Minutes", "Hours"]
    let volumeOptions: [String] = ["Milliliters", "Liters", "Cups", "Gallons"]
    
    // MARK: - Conversion Helpers
    private func convertTemperature(_ value: Double, from input: String, to output: String) -> Double {
        // Normalize to Celsius first
        let celsius: Double
        switch input {
        case "Celsius":
            celsius = value
        case "Fahrenheit":
            celsius = (value - 32) * 5 / 9
        case "Kelvin":
            celsius = value - 273.15
        default:
            celsius = value
        }
        // Convert from Celsius to target
        switch output {
        case "Celsius":
            return celsius
        case "Fahrenheit":
            return celsius * 9 / 5 + 32
        case "Kelvin":
            return celsius + 273.15
        default:
            return celsius
        }
    }

    private func convertLength(_ value: Double, from input: String, to output: String) -> Double {
        // Normalize to meters
        func toMeters(_ v: Double, unit: String) -> Double {
            switch unit {
            case "Meters": return v
            case "Kilometers": return v * 1_000
            case "Feet": return v * 0.3048
            case "Yards": return v * 0.9144
            case "Miles": return v * 1609.344
            default: return v
            }
        }
        func fromMeters(_ meters: Double, unit: String) -> Double {
            switch unit {
            case "Meters": return meters
            case "Kilometers": return meters / 1_000
            case "Feet": return meters / 0.3048
            case "Yards": return meters / 0.9144
            case "Miles": return meters / 1609.344
            default: return meters
            }
        }
        let meters = toMeters(value, unit: input)
        return fromMeters(meters, unit: output)
    }

    private func convertTime(_ value: Double, from input: String, to output: String) -> Double {
        // Normalize to seconds
        func toSeconds(_ v: Double, unit: String) -> Double {
            switch unit {
            case "Seconds": return v
            case "Minutes": return v * 60
            case "Hours": return v * 3600
            default: return v
            }
        }
        func fromSeconds(_ seconds: Double, unit: String) -> Double {
            switch unit {
            case "Seconds": return seconds
            case "Minutes": return seconds / 60
            case "Hours": return seconds / 3600
            default: return seconds
            }
        }
        let seconds = toSeconds(value, unit: input)
        return fromSeconds(seconds, unit: output)
    }

    private func convertVolume(_ value: Double, from input: String, to output: String) -> Double {
        // Normalize to milliliters
        func toMilliliters(_ v: Double, unit: String) -> Double {
            switch unit {
            case "Milliliters": return v
            case "Liters": return v * 1_000
            case "Cups": return v * 236.5882365 // US cup
            case "Gallons": return v * 3785.411784 // US gallon
            default: return v
            }
        }
        func fromMilliliters(_ ml: Double, unit: String) -> Double {
            switch unit {
            case "Milliliters": return ml
            case "Liters": return ml / 1_000
            case "Cups": return ml / 236.5882365
            case "Gallons": return ml / 3785.411784
            default: return ml
            }
        }
        let ml = toMilliliters(value, unit: input)
        return fromMilliliters(ml, unit: output)
    }

    private var result: Double {
        switch selectedInputType {
        case "Temp":
            return convertTemperature(amount, from: selectedInputSubType, to: selectedOutputSubType)
        case "Length":
            return convertLength(amount, from: selectedInputSubType, to: selectedOutputSubType)
        case "Time":
            return convertTime(amount, from: selectedInputSubType, to: selectedOutputSubType)
        case "Volume":
            return convertVolume(amount, from: selectedInputSubType, to: selectedOutputSubType)
        default:
            return amount
        }
    }
    
    private func defaultUnit(for type: String) -> String {
        switch type {
        case "Temp":   return temperatureOptions.first ?? "Celsius"
        case "Length": return lengthOptions.first ?? "Meters"
        case "Time":   return timeOptions.first ?? "Seconds"
        case "Volume": return volumeOptions.first ?? "Milliliters"
        default:       return ""
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                
                Section("What are you converting from?"){
                    TextField("Amount", value: $amount, format: .number.precision(.fractionLength(0...2)))
                        .keyboardType(.decimalPad)
                        .focused($inputAmountFocused)
                
                    Picker("Conversion Type", selection: $selectedInputType){
                        ForEach(conversionTypes, id: \.self){
                            Text($0)
                        }
                    }
                    .onChange(of: selectedInputType) { _, newValue in
                        let unit = defaultUnit(for: newValue)
                        selectedInputSubType = unit
                        selectedOutputSubType = unit
                    }
                    .pickerStyle(.segmented)
                    
                    if selectedInputType == "Temp" {
                        Picker("Temperature Unit", selection: $selectedInputSubType){
                            ForEach(temperatureOptions, id: \.self){
                                Text($0)
                            }
                        }
                    } else if selectedInputType == "Length" {
                        Picker("Length Unit", selection: $selectedInputSubType){
                            ForEach(lengthOptions, id: \.self){
                                Text($0)
                            }
                        }
                    } else if selectedInputType == "Time" {
                        Picker("Time Unit", selection: $selectedInputSubType){
                            ForEach(timeOptions, id: \.self){
                                Text($0)
                            }
                        }
                    } else {
                        Picker("Volume Unit", selection: $selectedInputSubType){
                            ForEach(volumeOptions, id: \.self){
                                Text($0)
                            }
                        }
                    }
                }
                Section("What are you converting to?"){
                    if selectedInputType == "Temp" {
                        HStack {
                            Spacer()
                            Picker("", selection: $selectedOutputSubType) {
                                ForEach(temperatureOptions, id: \.self) { Text($0) }
                            }
                            .labelsHidden()
                            .pickerStyle(.segmented) // or .menu
                        }
                    } else if selectedInputType == "Length" {
                        HStack {
                            Spacer()
                            Picker("", selection: $selectedOutputSubType) {
                                ForEach(lengthOptions, id: \.self) { Text($0) }
                            }
                            .labelsHidden()
                            .pickerStyle(.segmented) // or .menu
                        }
                    } else if selectedInputType == "Time" {
                        HStack {
                            Spacer()
                            Picker("", selection: $selectedOutputSubType) {
                                ForEach(timeOptions, id: \.self) { Text($0) }
                            }
                            .labelsHidden()
                            .pickerStyle(.segmented)
                        }
                    } else {
                        HStack {
                            Spacer()
                            Picker("", selection: $selectedOutputSubType) {
                                ForEach(volumeOptions, id: \.self) { Text($0) }
                            }
                            .labelsHidden()
                            .pickerStyle(.segmented)
                        }
                    }
                }
                Section(header: Text("Result")) {
                    Text("\(result, specifier: "%.2f") \(selectedOutputSubType)")
                }
            }
            .navigationTitle("ConvertAll")
        }
    }
}
    

#Preview {
    ContentView()
}
