//
//  JourneyMapView.swift
//  DF739
//

import SwiftUI

struct JourneyMapView: View {
    @EnvironmentObject var progressStore: JourneyProgressStore
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Header stats
                    VStack(spacing: 16) {
                        Text("Your Journey")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Color("TextPrimary"))
                            .padding(.top, 20)
                        
                        HStack(spacing: 12) {
                            StatCard(
                                icon: "⭐",
                                value: "\(progressStore.totalFeathers)",
                                label: "Sparks",
                                color: Color("SoftOrange")
                            )
                            
                            StatCard(
                                icon: "🏮",
                                value: "\(progressStore.totalLanterns)",
                                label: "Lanterns",
                                color: Color("HighlightYellow")
                            )
                            
                            StatCard(
                                icon: "✨",
                                value: "\(progressStore.totalCrossingsCompleted)",
                                label: "Crossings",
                                color: Color("AccentGreen")
                            )
                        }
                        .padding(.horizontal, 24)
                    }
                    .padding(.bottom, 32)
                    
                    // Road map with milestones
                    VStack(spacing: 0) {
                        ForEach(milestones.indices, id: \.self) { index in
                            let milestone = milestones[index]
                            let isReached = progressStore.totalCrossingsCompleted >= milestone.requirement
                            
                            // Milestone nest
                            HStack {
                                if index % 2 == 0 {
                                    Spacer()
                                        .frame(width: 40)
                                }
                                
                                MilestoneNest(
                                    milestone: milestone,
                                    isReached: isReached,
                                    alignment: index % 2 == 0 ? .leading : .trailing
                                )
                                
                                if index % 2 == 1 {
                                    Spacer()
                                        .frame(width: 40)
                                }
                            }
                            .padding(.horizontal, 24)
                            
                            // Road connector
                            if index < milestones.count - 1 {
                                RoadConnector(isCompleted: isReached, isLeftAligned: index % 2 == 0)
                                    .frame(height: 60)
                                    .padding(.horizontal, 24)
                            }
                        }
                    }
                    .padding(.bottom, 24)
                    
                    // Motivational text
                    if let nextMilestone = milestones.first(where: { progressStore.totalCrossingsCompleted < $0.requirement }) {
                        VStack(spacing: 8) {
                            Text("Next Milestone")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color("TextSecondary"))
                            
                            Text(nextMilestone.title)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color("TextPrimary"))
                                .multilineTextAlignment(.center)
                            
                            Text("\(nextMilestone.requirement - progressStore.totalCrossingsCompleted) more crossings to go")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Color("AccentGreen"))
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 32)
                    } else {
                        VStack(spacing: 8) {
                            Text("🎉")
                                .font(.system(size: 40))
                            
                            Text("All milestones reached!")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Color("AccentGreen"))
                            
                            Text("Keep playing to collect more sparks")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Color("TextSecondary"))
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 32)
                    }
                }
                .frame(maxWidth: 500)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Journey Map")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color("TextPrimary"))
            }
        }
    }
    
    private let milestones = [
        Milestone(requirement: 5, title: "First Steps", emoji: "🪺", description: "Complete 5 crossings"),
        Milestone(requirement: 15, title: "Night Explorer", emoji: "🌙", description: "Complete 15 crossings"),
        Milestone(requirement: 30, title: "Road Master", emoji: "✨", description: "Complete 30 crossings"),
        Milestone(requirement: 50, title: "Lantern Guardian", emoji: "🏮", description: "Complete 50 crossings"),
        Milestone(requirement: 100, title: "Sky Legend", emoji: "⭐", description: "Complete 100 crossings")
    ]
}

struct Milestone {
    let requirement: Int
    let title: String
    let emoji: String
    let description: String
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(icon)
                .font(.system(size: 28))
            
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Color("TextPrimary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Color("TextSecondary"))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(color.opacity(0.15))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.3), lineWidth: 2)
        )
    }
}

struct MilestoneNest: View {
    let milestone: Milestone
    let isReached: Bool
    let alignment: HorizontalAlignment
    
    var body: some View {
        VStack(alignment: alignment, spacing: 8) {
            ZStack {
                Circle()
                    .fill(isReached ? Color("AccentGreen").opacity(0.2) : Color("SecondaryBackground"))
                    .frame(width: 80, height: 80)
                
                Circle()
                    .stroke(
                        isReached ? Color("AccentGreen") : Color("TextSecondary").opacity(0.3),
                        lineWidth: 3
                    )
                    .frame(width: 80, height: 80)
                
                Text(milestone.emoji)
                    .font(.system(size: 36))
                    .grayscale(isReached ? 0 : 0.8)
                    .opacity(isReached ? 1.0 : 0.5)
            }
            
            VStack(alignment: alignment, spacing: 4) {
                Text(milestone.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(isReached ? Color("TextPrimary") : Color("TextSecondary"))
                
                Text(milestone.description)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color("TextSecondary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: 150)
        }
    }
}

struct RoadConnector: View {
    let isCompleted: Bool
    let isLeftAligned: Bool
    
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                let startX = isLeftAligned ? geometry.size.width * 0.2 : geometry.size.width * 0.8
                let endX = isLeftAligned ? geometry.size.width * 0.8 : geometry.size.width * 0.2
                let midY = geometry.size.height / 2
                
                path.move(to: CGPoint(x: startX, y: 0))
                path.addCurve(
                    to: CGPoint(x: endX, y: geometry.size.height),
                    control1: CGPoint(x: startX, y: midY),
                    control2: CGPoint(x: endX, y: midY)
                )
            }
            .stroke(
                style: StrokeStyle(
                    lineWidth: 4,
                    lineCap: .round,
                    dash: isCompleted ? [] : [8, 8]
                )
            )
            .foregroundColor(isCompleted ? Color("HighlightYellow").opacity(0.6) : Color("TextSecondary").opacity(0.3))
        }
    }
}

