//
//  FeatherFlowRhythmView.swift
//  DF739
//

import SwiftUI
import Combine

struct FeatherFlowRhythmView: View {
    @EnvironmentObject var progressStore: JourneyProgressStore
    @Environment(\.dismiss) var dismiss
    @StateObject private var gameState = FeatherFlowRhythmGameState()
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Instructions
                    if !gameState.isPlaying && !gameState.isGameOver {
                        VStack(spacing: 12) {
                            Text("Tap when the glowing markers reach the safe zone!")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color("TextSecondary"))
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .padding(.horizontal, 24)
                                .padding(.top, 20)
                        }
                    }
                    
                    // Score display
                    if gameState.isPlaying {
                        VStack(spacing: 8) {
                            Text("Score: \(gameState.score)")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Color("TextPrimary"))
                            
                            HStack(spacing: 8) {
                                ScoreBadge(label: "Perfect", count: gameState.perfectCount, color: Color("AccentGreen"))
                                ScoreBadge(label: "Good", count: gameState.goodCount, color: Color("HighlightYellow"))
                                ScoreBadge(label: "Miss", count: gameState.missCount, color: Color("SoftOrange"))
                            }
                        }
                        .padding(.top, 20)
                    }
                    
                    // Game area
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color("SecondaryBackground"))
                        
                        VStack(spacing: 0) {
                            Spacer()
                            
                            // Safe zone indicator
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color("AccentGreen").opacity(0.3))
                                .frame(height: 80)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color("AccentGreen"), lineWidth: 3)
                                )
                                .overlay(
                                    Text("TAP ZONE")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(Color("AccentGreen"))
                                )
                            
                            Spacer()
                        }
                        
                        // Markers
                        ForEach(gameState.markers) { marker in
                            Circle()
                                .fill(
                                    marker.isTapped
                                    ? Color("TextSecondary").opacity(0.3)
                                    : Color("HighlightYellow")
                                )
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Circle()
                                        .stroke(Color("SoftOrange"), lineWidth: marker.isTapped ? 0 : 3)
                                )
                                .position(x: 200, y: marker.position)
                        }
                        
                        // Feedback text
                        if let feedback = gameState.feedbackText {
                            Text(feedback)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(
                                    feedback == "Perfect!" ? Color("AccentGreen") :
                                    feedback == "Good" ? Color("HighlightYellow") :
                                    Color("SoftOrange")
                                )
                                .opacity(gameState.feedbackOpacity)
                        }
                    }
                    .frame(height: 500)
                    .frame(maxWidth: 400)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if gameState.isPlaying {
                            gameState.playerTapped()
                        }
                    }
                    
                    // Control buttons
                    VStack(spacing: 16) {
                        if !gameState.isPlaying && !gameState.isGameOver {
                            Button(action: {
                                gameState.startGame()
                            }) {
                                Text("Start Game")
                                    .font(.system(size: 19, weight: .semibold))
                                    .foregroundColor(Color("PrimaryBackground"))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color("AccentGreen"))
                                    .cornerRadius(16)
                            }
                        }
                        
                        if gameState.isGameOver {
                            VStack(spacing: 12) {
                                Text("Round Complete!")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(Color("AccentGreen"))
                                
                                VStack(spacing: 4) {
                                    Text("Final Score: \(gameState.score)")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(Color("TextPrimary"))
                                    
                                    Text("You earned \(gameState.earnedFeathers) sparks!")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(Color("TextSecondary"))
                                }
                            }
                            .padding(.top, 12)
                            
                            Button(action: {
                                progressStore.addFeathers(gameState.earnedFeathers)
                                progressStore.addLanterns(gameState.earnedLanterns)
                                progressStore.addCrossing()
                                progressStore.updateBestStreak(gameIndex: 2, newStreak: gameState.score)
                                gameState.resetGame()
                            }) {
                                Text("Play Again")
                                    .font(.system(size: 19, weight: .semibold))
                                    .foregroundColor(Color("PrimaryBackground"))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color("HighlightYellow"))
                                    .cornerRadius(16)
                            }
                        }
                        
                        Button(action: {
                            dismiss()
                        }) {
                            Text("Back to Hub")
                                .font(.system(size: 17, weight: .medium))
                                .foregroundColor(Color("TextSecondary"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(Color("SecondaryBackground"))
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 32)
                    .frame(maxWidth: 400)
                }
                .frame(maxWidth: 500)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Spark Flow Rhythm")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color("TextPrimary"))
            }
        }
    }
}

struct ScoreBadge: View {
    let label: String
    let count: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 2) {
            Text("\(count)")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(color)
            
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Color("TextSecondary"))
        }
        .frame(width: 70)
        .padding(.vertical, 6)
        .background(color.opacity(0.15))
        .cornerRadius(8)
    }
}

class FeatherFlowRhythmGameState: ObservableObject {
    @Published var isPlaying = false
    @Published var isGameOver = false
    @Published var markers: [Marker] = []
    @Published var score = 0
    @Published var perfectCount = 0
    @Published var goodCount = 0
    @Published var missCount = 0
    @Published var feedbackText: String? = nil
    @Published var feedbackOpacity: Double = 0.0
    @Published var earnedFeathers = 0
    @Published var earnedLanterns = 0
    
    private var gameTimer: Timer?
    private var spawnTimer: Timer?
    private let safeZoneCenter: CGFloat = 210.0
    private let perfectRange: CGFloat = 15.0
    private let goodRange: CGFloat = 35.0
    private var totalMarkers = 0
    private let maxMarkers = 20
    
    struct Marker: Identifiable {
        let id = UUID()
        var position: CGFloat
        var isTapped: Bool = false
    }
    
    func startGame() {
        isPlaying = true
        isGameOver = false
        markers = []
        score = 0
        perfectCount = 0
        goodCount = 0
        missCount = 0
        totalMarkers = 0
        earnedFeathers = 0
        earnedLanterns = 0
        
        // Main game timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { [weak self] _ in
            self?.updateGame()
        }
        
        // Spawn timer
        spawnTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in
            self?.spawnMarker()
        }
        
        // Spawn first marker immediately
        spawnMarker()
    }
    
    func updateGame() {
        // Move markers
        markers = markers.map { marker in
            var updated = marker
            updated.position += 2.5
            return updated
        }
        
        // Check for missed markers
        for (index, marker) in markers.enumerated() {
            if !marker.isTapped && marker.position > 450 {
                missCount += 1
                showFeedback("Miss")
                markers.remove(at: index)
                checkGameEnd()
                break
            }
        }
    }
    
    func spawnMarker() {
        if totalMarkers < maxMarkers {
            let marker = Marker(position: -50)
            markers.append(marker)
            totalMarkers += 1
        }
    }
    
    func playerTapped() {
        guard let closestMarkerIndex = findClosestUntappedMarker() else {
            return
        }
        
        let marker = markers[closestMarkerIndex]
        let distance = abs(marker.position - safeZoneCenter)
        
        if distance < perfectRange {
            // Perfect!
            score += 10
            perfectCount += 1
            showFeedback("Perfect!")
        } else if distance < goodRange {
            // Good
            score += 5
            goodCount += 1
            showFeedback("Good")
        } else {
            // Too far, count as miss
            missCount += 1
            showFeedback("Miss")
        }
        
        markers[closestMarkerIndex].isTapped = true
        
        // Remove tapped marker after a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.markers.removeAll { $0.id == marker.id }
        }
        
        checkGameEnd()
    }
    
    func findClosestUntappedMarker() -> Int? {
        var closestIndex: Int? = nil
        var closestDistance: CGFloat = .infinity
        
        for (index, marker) in markers.enumerated() {
            if !marker.isTapped {
                let distance = abs(marker.position - safeZoneCenter)
                if distance < closestDistance {
                    closestDistance = distance
                    closestIndex = index
                }
            }
        }
        
        return closestIndex
    }
    
    func showFeedback(_ text: String) {
        feedbackText = text
        feedbackOpacity = 1.0
        
        withAnimation(.easeOut(duration: 0.5)) {
            feedbackOpacity = 0.0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.feedbackText = nil
        }
    }
    
    func checkGameEnd() {
        if totalMarkers >= maxMarkers && markers.allSatisfy({ $0.isTapped || $0.position > 450 }) {
            endGame()
        }
    }
    
    func endGame() {
        isPlaying = false
        isGameOver = true
        gameTimer?.invalidate()
        spawnTimer?.invalidate()
        
        // Calculate rewards
        earnedFeathers = score
        earnedLanterns = perfectCount / 2
    }
    
    func resetGame() {
        isPlaying = false
        isGameOver = false
        markers = []
        score = 0
        perfectCount = 0
        goodCount = 0
        missCount = 0
        earnedFeathers = 0
        earnedLanterns = 0
        gameTimer?.invalidate()
        spawnTimer?.invalidate()
    }
}

