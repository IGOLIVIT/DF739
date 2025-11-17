//
//  MainHubView.swift
//  DF739
//

import SwiftUI

struct MainHubView: View {
    @EnvironmentObject var progressStore: JourneyProgressStore
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 12) {
                        Text("Choose a challenge for tonight")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color("TextPrimary"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                            .padding(.top, 20)
                        
                        // Summary bar
                        HStack(spacing: 16) {
                            SummaryCard(
                                icon: "⭐",
                                value: "\(progressStore.totalFeathers)",
                                label: "Sparks"
                            )
                            
                            SummaryCard(
                                icon: "🏮",
                                value: "\(progressStore.totalLanterns)",
                                label: "Lanterns"
                            )
                            
                            SummaryCard(
                                icon: "✨",
                                value: "\(progressStore.totalCrossingsCompleted)",
                                label: "Crossings"
                            )
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                    }
                    .padding(.bottom, 24)
                    
                    // Game cards
                    VStack(spacing: 16) {
                        NavigationLink(destination: NightLaneDashView()) {
                            GameCard(
                                icon: "🛣️",
                                title: "Night Lane Dash",
                                description: "Guide your firefly across lanes of moving obstacles",
                                accentColor: Color("HighlightYellow")
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        NavigationLink(destination: LanternPathMemoryView()) {
                            GameCard(
                                icon: "🏮",
                                title: "Lantern Path Memory",
                                description: "Remember the glowing path and tap tiles in order",
                                accentColor: Color("SoftOrange")
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        NavigationLink(destination: FeatherFlowRhythmView()) {
                            GameCard(
                                icon: "🎵",
                                title: "Spark Flow Rhythm",
                                description: "Tap markers when they reach the safe zone",
                                accentColor: Color("AccentGreen")
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        NavigationLink(destination: NestBuilderPuzzlesView()) {
                            GameCard(
                                icon: "🧩",
                                title: "Nest Builder Puzzles",
                                description: "Arrange road tiles to connect firefly to home",
                                accentColor: Color("SoftOrange")
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 24)
                    
                    // Navigation links
                    VStack(spacing: 12) {
                        NavigationLink(destination: JourneyMapView()) {
                            HStack {
                                Image(systemName: "map.fill")
                                    .foregroundColor(Color("HighlightYellow"))
                                
                                Text("View journey map")
                                    .font(.system(size: 17, weight: .medium))
                                    .foregroundColor(Color("TextPrimary"))
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(Color("TextSecondary"))
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .padding(16)
                            .background(Color("SecondaryBackground"))
                            .cornerRadius(16)
                        }
                        
                        NavigationLink(destination: SettingsView()) {
                            HStack {
                                Image(systemName: "gear")
                                    .foregroundColor(Color("TextSecondary"))
                                
                                Text("Settings & Statistics")
                                    .font(.system(size: 17, weight: .medium))
                                    .foregroundColor(Color("TextPrimary"))
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(Color("TextSecondary"))
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .padding(16)
                            .background(Color("SecondaryBackground"))
                            .cornerRadius(16)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 32)
                }
                .frame(maxWidth: 500)
                .frame(maxWidth: .infinity)
            }
            .background(Color("PrimaryBackground").ignoresSafeArea())
        }
    }
}

struct SummaryCard: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 6) {
            Text(icon)
                .font(.system(size: 24))
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Color("TextPrimary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color("TextSecondary"))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color("SecondaryBackground"))
        .cornerRadius(12)
    }
}

struct GameCard: View {
    let icon: String
    let title: String
    let description: String
    let accentColor: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(accentColor.opacity(0.2))
                    .frame(width: 70, height: 70)
                
                Text(icon)
                    .font(.system(size: 36))
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("TextPrimary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                Text(description)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(Color("TextSecondary"))
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Image(systemName: "play.circle.fill")
                .font(.system(size: 32))
                .foregroundColor(accentColor)
        }
        .padding(16)
        .background(Color("SecondaryBackground"))
        .cornerRadius(20)
    }
}

