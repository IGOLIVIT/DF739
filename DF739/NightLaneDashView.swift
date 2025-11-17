//
//  NightLaneDashView.swift
//  DF739
//

import SwiftUI
import Combine

struct NightLaneDashView: View {
    @EnvironmentObject var progressStore: JourneyProgressStore
    @Environment(\.dismiss) var dismiss
    @StateObject private var gameState = NightLaneDashGameState()
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Instructions
                    if !gameState.isPlaying && !gameState.isGameOver {
                        VStack(spacing: 12) {
                            Text("Swipe or tap arrows to move between lanes. Avoid obstacles and reach the nest!")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color("TextSecondary"))
                                .multilineTextAlignment(.center)
                                .lineLimit(3)
                                .padding(.horizontal, 24)
                                .padding(.top, 20)
                        }
                    }
                    
                    // Game area
                    GeometryReader { geometry in
                        ZStack {
                            // Road background
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color("SecondaryBackground"))
                            
                            // Lane dividers
                            HStack(spacing: 0) {
                                ForEach(0..<2, id: \.self) { _ in
                                    Spacer()
                                    Rectangle()
                                        .fill(Color("TextSecondary").opacity(0.3))
                                        .frame(width: 2)
                                }
                                Spacer()
                            }
                            
                            // Obstacles
                            ForEach(gameState.obstacles) { obstacle in
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color("SoftOrange"))
                                    .frame(width: 50, height: 50)
                                    .position(
                                        x: geometry.size.width * (CGFloat(obstacle.lane) + 0.5) / 3.0,
                                        y: obstacle.position
                                    )
                            }
                            
                            // Player firefly
                            ZStack {
                                Circle()
                                    .fill(Color("AccentGreen").opacity(0.3))
                                    .frame(width: 50, height: 50)
                                
                                Text("✨")
                                    .font(.system(size: 30))
                            }
                            .position(
                                x: geometry.size.width * (CGFloat(gameState.playerLane) + 0.5) / 3.0,
                                y: geometry.size.height - 60
                            )
                            
                            // Progress bar at top
                            if gameState.isPlaying {
                                VStack {
                                    HStack(spacing: 8) {
                                        Text("Progress")
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundColor(Color("TextSecondary"))
                                        
                                        GeometryReader { progressGeometry in
                                            ZStack(alignment: .leading) {
                                                RoundedRectangle(cornerRadius: 4)
                                                    .fill(Color("TextSecondary").opacity(0.2))
                                                
                                                RoundedRectangle(cornerRadius: 4)
                                                    .fill(Color("AccentGreen"))
                                                    .frame(width: progressGeometry.size.width * gameState.progress)
                                            }
                                        }
                                        .frame(height: 8)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.top, 12)
                                    
                                    Spacer()
                                }
                            }
                        }
                        .gesture(
                            DragGesture(minimumDistance: 20)
                                .onEnded { value in
                                    if gameState.isPlaying {
                                        if value.translation.width > 0 {
                                            gameState.moveRight()
                                        } else {
                                            gameState.moveLeft()
                                        }
                                    }
                                }
                        )
                    }
                    .frame(height: 500)
                    .frame(maxWidth: 400)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    
                    // Control buttons
                    if gameState.isPlaying {
                        HStack(spacing: 16) {
                            Button(action: {
                                gameState.moveLeft()
                            }) {
                                Image(systemName: "arrow.left.circle.fill")
                                    .font(.system(size: 50))
                                    .foregroundColor(Color("HighlightYellow"))
                            }
                            .frame(maxWidth: .infinity)
                            
                            Button(action: {
                                gameState.moveRight()
                            }) {
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.system(size: 50))
                                    .foregroundColor(Color("HighlightYellow"))
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                    }
                    
                    // Start/Result buttons
                    VStack(spacing: 16) {
                        if !gameState.isPlaying && !gameState.isGameOver {
                            Button(action: {
                                gameState.startGame()
                            }) {
                                Text("Start Run")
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
                                if gameState.hasWon {
                                    Text("🎉 Success!")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(Color("AccentGreen"))
                                    
                                    Text("You earned \(gameState.earnedFeathers) sparks!")
                                        .font(.system(size: 17, weight: .medium))
                                        .foregroundColor(Color("TextPrimary"))
                                } else {
                                    Text("Try Again")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(Color("SoftOrange"))
                                    
                                    Text("The firefly needs to be more careful")
                                        .font(.system(size: 17, weight: .medium))
                                        .foregroundColor(Color("TextSecondary"))
                                }
                            }
                            .padding(.top, 12)
                            
                            Button(action: {
                                if gameState.hasWon {
                                    progressStore.addFeathers(gameState.earnedFeathers)
                                    progressStore.addLanterns(1)
                                    progressStore.addCrossing()
                                }
                                gameState.resetGame()
                            }) {
                                Text(gameState.hasWon ? "Play Again" : "Try Again")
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
                Text("Night Lane Dash")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color("TextPrimary"))
            }
        }
    }
}

class NightLaneDashGameState: ObservableObject {
    @Published var isPlaying = false
    @Published var isGameOver = false
    @Published var hasWon = false
    @Published var playerLane: Int = 1
    @Published var obstacles: [Obstacle] = []
    @Published var progress: CGFloat = 0.0
    @Published var earnedFeathers = 0
    
    private var gameTimer: Timer?
    private var obstacleSpawnTimer: Timer?
    private let gameDuration: TimeInterval = 15.0
    private var gameStartTime: Date?
    
    struct Obstacle: Identifiable {
        let id = UUID()
        var lane: Int
        var position: CGFloat
    }
    
    func startGame() {
        isPlaying = true
        isGameOver = false
        hasWon = false
        playerLane = 1
        obstacles = []
        progress = 0.0
        earnedFeathers = 0
        gameStartTime = Date()
        
        // Main game timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { [weak self] _ in
            self?.updateGame()
        }
        
        // Obstacle spawn timer
        obstacleSpawnTimer = Timer.scheduledTimer(withTimeInterval: 1.2, repeats: true) { [weak self] _ in
            self?.spawnObstacle()
        }
    }
    
    func updateGame() {
        guard let startTime = gameStartTime else { return }
        
        let elapsed = Date().timeIntervalSince(startTime)
        progress = CGFloat(elapsed / gameDuration)
        
        // Move obstacles
        obstacles = obstacles.map { obstacle in
            var updated = obstacle
            updated.position += 3.5
            return updated
        }.filter { $0.position < 550 }
        
        // Check collision
        for obstacle in obstacles {
            if obstacle.lane == playerLane && abs(obstacle.position - 440) < 40 {
                endGame(won: false)
                return
            }
        }
        
        // Check win condition
        if elapsed >= gameDuration {
            endGame(won: true)
        }
    }
    
    func spawnObstacle() {
        let lane = Int.random(in: 0...2)
        let obstacle = Obstacle(lane: lane, position: -50)
        obstacles.append(obstacle)
    }
    
    func endGame(won: Bool) {
        isPlaying = false
        isGameOver = true
        hasWon = won
        gameTimer?.invalidate()
        obstacleSpawnTimer?.invalidate()
        
        if won {
            earnedFeathers = 10
        }
    }
    
    func moveLeft() {
        if playerLane > 0 {
            playerLane -= 1
        }
    }
    
    func moveRight() {
        if playerLane < 2 {
            playerLane += 1
        }
    }
    
    func resetGame() {
        isPlaying = false
        isGameOver = false
        hasWon = false
        playerLane = 1
        obstacles = []
        progress = 0.0
        earnedFeathers = 0
        gameTimer?.invalidate()
        obstacleSpawnTimer?.invalidate()
    }
}

