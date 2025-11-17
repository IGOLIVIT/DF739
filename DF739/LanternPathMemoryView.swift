//
//  LanternPathMemoryView.swift
//  DF739
//

import SwiftUI
import Combine

struct LanternPathMemoryView: View {
    @EnvironmentObject var progressStore: JourneyProgressStore
    @Environment(\.dismiss) var dismiss
    @StateObject private var gameState = LanternPathMemoryGameState()
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Instructions
                    if !gameState.isShowingSequence && !gameState.isPlayerTurn && !gameState.isGameOver {
                        VStack(spacing: 12) {
                            Text("Watch the tiles light up, then tap them in the same order!")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color("TextSecondary"))
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .padding(.horizontal, 24)
                                .padding(.top, 20)
                        }
                    }
                    
                    // Status text
                    if gameState.isShowingSequence {
                        Text("Watch carefully...")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color("HighlightYellow"))
                            .padding(.top, 20)
                    } else if gameState.isPlayerTurn {
                        VStack(spacing: 4) {
                            Text("Your turn!")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color("AccentGreen"))
                            
                            Text("\(gameState.playerSequence.count) / \(gameState.sequence.count)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color("TextSecondary"))
                        }
                        .padding(.top, 20)
                    }
                    
                    // Game grid
                    VStack(spacing: 12) {
                        ForEach(0..<4, id: \.self) { row in
                            HStack(spacing: 12) {
                                ForEach(0..<4, id: \.self) { col in
                                    let index = row * 4 + col
                                    let isHighlighted = gameState.highlightedTile == index
                                    let isInSequence = gameState.sequence.contains(index)
                                    
                                    Button(action: {
                                        if gameState.isPlayerTurn {
                                            gameState.playerTapped(index)
                                        }
                                    }) {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(
                                                    isHighlighted
                                                    ? Color("HighlightYellow")
                                                    : Color("SecondaryBackground")
                                                )
                                            
                                            if isHighlighted {
                                                Text("🏮")
                                                    .font(.system(size: 30))
                                                    .scaleEffect(isHighlighted ? 1.1 : 1.0)
                                            }
                                        }
                                        .frame(height: 70)
                                        .scaleEffect(isHighlighted ? 1.05 : 1.0)
                                        .shadow(
                                            color: isHighlighted ? Color("HighlightYellow").opacity(0.6) : Color.clear,
                                            radius: isHighlighted ? 12 : 0
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(
                                                    gameState.isPlayerTurn && isInSequence
                                                    ? Color("SoftOrange").opacity(0.5)
                                                    : Color.clear,
                                                    lineWidth: 2
                                                )
                                        )
                                    }
                                    .disabled(!gameState.isPlayerTurn)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: 400)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    
                    // Level indicator
                    if gameState.isPlaying || gameState.isGameOver {
                        Text("Level \(gameState.currentLevel)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color("TextPrimary"))
                            .padding(.top, 20)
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
                                if gameState.hasWon {
                                    Text("🎉 Amazing!")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(Color("AccentGreen"))
                                    
                                    Text("You earned \(gameState.earnedFeathers) sparks and \(gameState.earnedLanterns) lanterns!")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(Color("TextPrimary"))
                                        .multilineTextAlignment(.center)
                                        .lineLimit(2)
                                } else {
                                    Text("Good try!")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(Color("SoftOrange"))
                                    
                                    Text("You reached level \(gameState.currentLevel)")
                                        .font(.system(size: 17, weight: .medium))
                                        .foregroundColor(Color("TextSecondary"))
                                }
                            }
                            .padding(.top, 12)
                            
                            Button(action: {
                                if gameState.hasWon || gameState.currentLevel > 1 {
                                    progressStore.addFeathers(gameState.earnedFeathers)
                                    progressStore.addLanterns(gameState.earnedLanterns)
                                    progressStore.addCrossing()
                                    progressStore.updateBestStreak(gameIndex: 1, newStreak: gameState.currentLevel)
                                }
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
                Text("Lantern Path Memory")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color("TextPrimary"))
            }
        }
    }
}

class LanternPathMemoryGameState: ObservableObject {
    @Published var isPlaying = false
    @Published var isShowingSequence = false
    @Published var isPlayerTurn = false
    @Published var isGameOver = false
    @Published var hasWon = false
    @Published var currentLevel = 1
    @Published var sequence: [Int] = []
    @Published var playerSequence: [Int] = []
    @Published var highlightedTile: Int? = nil
    @Published var earnedFeathers = 0
    @Published var earnedLanterns = 0
    
    func startGame() {
        isPlaying = true
        isGameOver = false
        hasWon = false
        currentLevel = 1
        earnedFeathers = 0
        earnedLanterns = 0
        startLevel()
    }
    
    func startLevel() {
        sequence = []
        playerSequence = []
        highlightedTile = nil
        isPlayerTurn = false
        
        // Generate sequence (3 + level length)
        let sequenceLength = min(3 + currentLevel - 1, 8)
        for _ in 0..<sequenceLength {
            sequence.append(Int.random(in: 0...15))
        }
        
        // Show sequence
        showSequence()
    }
    
    func showSequence() {
        isShowingSequence = true
        
        var delay = 0.5
        for tile in sequence {
            // Показываем карточку
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                self?.highlightedTile = tile
            }
            
            // Скрываем карточку через 0.8 секунды после показа
            DispatchQueue.main.asyncAfter(deadline: .now() + delay + 0.8) { [weak self] in
                self?.highlightedTile = nil
            }
            
            // Следующая карточка показывается через 1.2 секунды (0.8 показа + 0.4 паузы)
            delay += 1.2
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay + 0.3) { [weak self] in
            self?.isShowingSequence = false
            self?.isPlayerTurn = true
        }
    }
    
    func playerTapped(_ tile: Int) {
        guard isPlayerTurn else { return }
        
        playerSequence.append(tile)
        
        // Flash the tile - показываем на 0.5 секунды
        highlightedTile = tile
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.highlightedTile = nil
        }
        
        // Check if correct
        let currentIndex = playerSequence.count - 1
        if playerSequence[currentIndex] != sequence[currentIndex] {
            // Wrong!
            endGame(won: false)
            return
        }
        
        // Check if sequence complete
        if playerSequence.count == sequence.count {
            // Level complete!
            if currentLevel >= 5 {
                // Won the game
                endGame(won: true)
            } else {
                // Next level
                currentLevel += 1
                isPlayerTurn = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                    self?.startLevel()
                }
            }
        }
    }
    
    func endGame(won: Bool) {
        isPlaying = false
        isPlayerTurn = false
        isGameOver = true
        hasWon = won
        
        if won {
            earnedFeathers = 15
            earnedLanterns = 3
        } else if currentLevel > 1 {
            earnedFeathers = (currentLevel - 1) * 3
            earnedLanterns = max(1, currentLevel - 1)
        }
    }
    
    func resetGame() {
        isPlaying = false
        isShowingSequence = false
        isPlayerTurn = false
        isGameOver = false
        hasWon = false
        currentLevel = 1
        sequence = []
        playerSequence = []
        highlightedTile = nil
        earnedFeathers = 0
        earnedLanterns = 0
    }
}

