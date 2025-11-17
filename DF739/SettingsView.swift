//
//  SettingsView.swift
//  DF739
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var progressStore: JourneyProgressStore
    @Environment(\.dismiss) var dismiss
    @State private var showResetAlert = false
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Statistics Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Statistics")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color("TextPrimary"))
                            .padding(.horizontal, 24)
                            .padding(.top, 20)
                        
                        VStack(spacing: 12) {
                            StatRow(
                                icon: "⭐",
                                label: "Total Sparks Collected",
                                value: "\(progressStore.totalFeathers)",
                                color: Color("SoftOrange")
                            )
                            
                            StatRow(
                                icon: "🏮",
                                label: "Total Lanterns Collected",
                                value: "\(progressStore.totalLanterns)",
                                color: Color("HighlightYellow")
                            )
                            
                            StatRow(
                                icon: "✨",
                                label: "Total Crossings Completed",
                                value: "\(progressStore.totalCrossingsCompleted)",
                                color: Color("AccentGreen")
                            )
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    // Best Streaks Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Best Performance")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color("TextPrimary"))
                            .padding(.horizontal, 24)
                        
                        VStack(spacing: 12) {
                            GameStatRow(
                                gameIcon: "🛣️",
                                gameName: "Night Lane Dash",
                                statLabel: "Longest Run",
                                value: progressStore.bestStreaks[0] > 0 ? "\(progressStore.bestStreaks[0]) wins" : "Not played yet"
                            )
                            
                            GameStatRow(
                                gameIcon: "🏮",
                                gameName: "Lantern Path Memory",
                                statLabel: "Highest Level",
                                value: progressStore.bestStreaks[1] > 0 ? "Level \(progressStore.bestStreaks[1])" : "Not played yet"
                            )
                            
                            GameStatRow(
                                gameIcon: "🎵",
                                gameName: "Spark Flow Rhythm",
                                statLabel: "Best Score",
                                value: progressStore.bestStreaks[2] > 0 ? "\(progressStore.bestStreaks[2]) points" : "Not played yet"
                            )
                            
                            GameStatRow(
                                gameIcon: "🧩",
                                gameName: "Nest Builder Puzzles",
                                statLabel: "Puzzles Solved",
                                value: progressStore.bestStreaks[3] > 0 ? "\(progressStore.bestStreaks[3]) puzzles" : "Not played yet"
                            )
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    // Progress Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Progress")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color("TextPrimary"))
                            .padding(.horizontal, 24)
                        
                        VStack(spacing: 12) {
                            Button(action: {
                                showResetAlert = true
                            }) {
                                HStack {
                                    Image(systemName: "arrow.counterclockwise.circle.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(Color("SoftOrange"))
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Reset Journey")
                                            .font(.system(size: 17, weight: .semibold))
                                            .foregroundColor(Color("TextPrimary"))
                                        
                                        Text("Clear all progress and start over")
                                            .font(.system(size: 13, weight: .regular))
                                            .foregroundColor(Color("TextSecondary"))
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.8)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Color("TextSecondary"))
                                }
                                .padding(16)
                                .background(Color("SecondaryBackground"))
                                .cornerRadius(16)
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    Spacer()
                        .frame(height: 32)
                }
                .frame(maxWidth: 500)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Settings")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color("TextPrimary"))
            }
        }
        .alert("Reset Journey?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                progressStore.resetAllProgress()
            }
        } message: {
            Text("This will clear all your progress, including sparks, lanterns, crossings, and best scores. This action cannot be undone.")
        }
    }
}

struct StatRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Text(icon)
                    .font(.system(size: 24))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color("TextSecondary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                Text(value)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color("TextPrimary"))
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color("SecondaryBackground"))
        .cornerRadius(16)
    }
}

struct GameStatRow: View {
    let gameIcon: String
    let gameName: String
    let statLabel: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Text(gameIcon)
                .font(.system(size: 32))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(gameName)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color("TextPrimary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                Text(statLabel)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color("TextSecondary"))
            }
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Color("HighlightYellow"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(14)
        .background(Color("SecondaryBackground"))
        .cornerRadius(14)
    }
}

