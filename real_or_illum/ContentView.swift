//
//  ContentView.swift
//  real_or_illum
//
//  Created by 栁澤侃音 on 2025/12/11.
//

import SwiftUI
import Combine

// MARK: - Data Models

struct RealityLog: Identifiable, Codable {
    var id = UUID()
    let timestamp: Date
    let number: String
    let modeString: String // "User" or "Random"
}

// MARK: - ViewModel

class RealityManager: ObservableObject {
    @Published var isSessionActive: Bool = false
    @Published var activeNumber: String = ""
    @Published var activeMode: String = "" // "User" or "Random"
    @Published var logs: [RealityLog] = []
    
    // Persistence Keys
    private let kIsSessionActive = "kIsSessionActive"
    private let kActiveNumber = "kActiveNumber"
    private let kActiveMode = "kActiveMode"
    private let kLogs = "kLogs"
    
    init() {
        loadState()
    }
    
    func startUserMode(number: String) {
        startSession(number: number, mode: "User")
    }
    
    func startRandomMode() {
        let number = String(format: "%04d", Int.random(in: 0...9999))
        startSession(number: number, mode: "Random")
    }
    
    private func startSession(number: String, mode: String) {
        // Update State
        self.activeNumber = number
        self.activeMode = mode
        self.isSessionActive = true
        
        // Add Log
        let newLog = RealityLog(timestamp: Date(), number: number, modeString: mode)
        self.logs.insert(newLog, at: 0)
        
        saveState()
    }
    
    func stopSession() {
        self.isSessionActive = false
        self.activeNumber = ""
        self.activeMode = ""
        saveState()
    }
    
    private func saveState() {
        let defaults = UserDefaults.standard
        defaults.set(isSessionActive, forKey: kIsSessionActive)
        defaults.set(activeNumber, forKey: kActiveNumber)
        defaults.set(activeMode, forKey: kActiveMode)
        
        if let encoded = try? JSONEncoder().encode(logs) {
            defaults.set(encoded, forKey: kLogs)
        }
    }
    
    private func loadState() {
        let defaults = UserDefaults.standard
        self.isSessionActive = defaults.bool(forKey: kIsSessionActive)
        self.activeNumber = defaults.string(forKey: kActiveNumber) ?? ""
        self.activeMode = defaults.string(forKey: kActiveMode) ?? ""
        
        if let data = defaults.data(forKey: kLogs),
           let decoded = try? JSONDecoder().decode([RealityLog].self, from: data) {
            self.logs = decoded
        }
    }
}

// MARK: - UI Components

struct ContentView: View {
    @StateObject private var manager = RealityManager()
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            // Global Background
            Color.black.ignoresSafeArea()
            
            if manager.isSessionActive {
                ActiveRealityView(manager: manager)
                    .transition(.opacity.animation(.easeInOut))
            } else {
                TabView(selection: $selectedTab) {
                    HomeView(manager: manager)
                        .tabItem {
                            Image(systemName: "eye")
                            Text("Reality Check")
                        }
                        .tag(0)
                    
                    LogsView(manager: manager)
                        .tabItem {
                            Image(systemName: "list.bullet.clipboard")
                            Text("Logs")
                        }
                        .tag(1)
                }
                .accentColor(.purple)
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct HomeView: View {
    @ObservedObject var manager: RealityManager
    @State private var inputNumber: String = ""
    @State private var showInputError = false
    
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            VStack(spacing: 30) {
                Spacer()
                
                Text("REALITY CHECK")
                    .font(.system(size: 32, weight: .heavy, design: .monospaced))
                    .foregroundStyle(
                        LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing)
                    )
                    .shadow(color: .purple.opacity(0.5), radius: 10, x: 0, y: 0)
                
                // User Mode Card
                VStack(spacing: 20) {
                    Text("USER MODE")
                        .font(.headline)
                        .foregroundColor(.gray)
                    
                    TextField("0000", text: $inputNumber)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .font(.system(size: 40, weight: .bold, design: .monospaced))
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.purple.opacity(0.5), lineWidth: 1)
                        )
                        .frame(maxWidth: 200)
                        
                    Button(action: {
                        if inputNumber.count == 4, let _ = Int(inputNumber) {
                            withAnimation {
                                manager.startUserMode(number: inputNumber)
                                inputNumber = ""
                            }
                        } else {
                            showInputError = true // Simple feedback
                        }
                    }) {
                        Text("SET REALITY")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(colors: [.purple.opacity(0.8), .blue.opacity(0.8)], startPoint: .leading, endPoint: .trailing)
                            )
                            .cornerRadius(12)
                    }
                }
                .padding()
                .background(Material.ultraThin)
                .cornerRadius(20)
                
                Divider().background(Color.gray)
                
                // Random Mode Card
                VStack(spacing: 20) {
                    Text("RANDOM MODE")
                        .font(.headline)
                        .foregroundColor(.gray)
                    
                    Button(action: {
                        withAnimation {
                            manager.startRandomMode()
                        }
                    }) {
                        Text("GENERATE RANDOM")
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(radius: 5)
                    }
                }
                .padding()
                .background(Material.ultraThin)
                .cornerRadius(20)
                
                Spacer()
            }
            .padding()
        }
        .onTapGesture {
            UIApplication.shared.endEditing()
        }
    }
}

struct ActiveRealityView: View {
    @ObservedObject var manager: RealityManager
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            // Subtle animated background could go here
            
            VStack {
                Spacer()
                
                Text(manager.activeNumber)
                    .font(.system(size: 120, weight: .black, design: .monospaced))
                    .foregroundStyle(.white)
                    .shadow(color: .purple, radius: 20, x: 0, y: 0)
                    .shadow(color: .blue, radius: 40, x: 0, y: 0)
                
                Text("IS THIS REALITY?")
                    .font(.caption)
                    .tracking(5)
                    .foregroundColor(.gray)
                    .opacity(0.8)
                    .padding(.top, 20)
                
                Spacer()
                
                Button(action: {
                    withAnimation {
                        manager.stopSession()
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.white.opacity(0.3))
                }
                .padding(.bottom, 50)
            }
        }
    }
}

struct LogsView: View {
    @ObservedObject var manager: RealityManager
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                List {
                    ForEach(0..<manager.logs.count, id: \.self) { index in
                        let log = manager.logs[index]
                        HStack {
                            VStack(alignment: .leading) {
                                Text(log.number)
                                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white)
                                Text(log.modeString)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                            Text(log.timestamp.formatted(date: .numeric, time: .standard)) // Better formatting
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .listRowBackground(Color.white.opacity(0.05))
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Reality Logs")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Helpers

struct BackgroundGradient: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            RadialGradient(gradient: Gradient(colors: [Color.purple.opacity(0.3), Color.black]), center: .center, startRadius: 2, endRadius: 600)
                .ignoresSafeArea()
        }
    }
}

extension UIApplication {
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

#Preview {
    ContentView()
}
