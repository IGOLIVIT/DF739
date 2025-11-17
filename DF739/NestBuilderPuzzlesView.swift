//
//  NestBuilderPuzzlesView.swift
//  DF739
//

import SwiftUI
import Combine
import UniformTypeIdentifiers

struct NestBuilderPuzzlesView: View {
    @EnvironmentObject var progressStore: JourneyProgressStore
    @Environment(\.dismiss) var dismiss
    @StateObject private var gameState = NestBuilderPuzzlesGameState()
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Instructions
                    if !gameState.isPlaying && !gameState.isGameOver {
                        VStack(spacing: 12) {
                            Text("Drag road tiles to connect the firefly to its home!")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color("TextSecondary"))
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .padding(.horizontal, 24)
                                .padding(.top, 20)
                        }
                    }
                    
                    // Hint for tap control
                    if gameState.isPlaying && !gameState.isPuzzleComplete && !gameState.isGameOver {
                        VStack(spacing: 4) {
                            if gameState.selectedTileIndex != nil {
                                Text("Tap on a road slot to place the tile")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color("AccentGreen"))
                            } else {
                                Text("Tap a tile below, then tap where to place it")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color("TextSecondary"))
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                    }
                    
                    // Level indicator
                    if gameState.isPlaying || gameState.isGameOver {
                        Text("Puzzle \(gameState.currentLevel)")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color("TextPrimary"))
                            .padding(.top, 20)
                    }
                    
                    // Puzzle area (road with empty slots)
                    VStack(spacing: 12) {
                        // Start (firefly)
                        HStack {
                            Spacer()
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color("AccentGreen").opacity(0.3))
                                    .frame(width: 80, height: 80)
                                
                                Circle()
                                    .fill(Color("HighlightYellow").opacity(0.3))
                                    .frame(width: 60, height: 60)
                                    .blur(radius: 10)
                                
                                Text("✨")
                                    .font(.system(size: 40))
                            }
                            Spacer()
                        }
                        
                        // Road slots
                        ForEach(0..<gameState.roadSlots.count, id: \.self) { index in
                            RoadSlot(
                                tileType: gameState.roadSlots[index],
                                isEmpty: gameState.roadSlots[index] == nil,
                                onTap: {
                                    // Если выбран тайл снизу - размещаем его сюда
                                    if let selectedIndex = gameState.selectedTileIndex,
                                       let selectedTile = gameState.availableTiles[selectedIndex] {
                                        gameState.placeTile(tileType: selectedTile, atSlot: index, fromTileIndex: selectedIndex)
                                        gameState.selectedTileIndex = nil
                                    } else {
                                        // Иначе убираем тайл отсюда
                                        gameState.removeTile(fromSlot: index)
                                    }
                                }
                            )
                            .onDrop(of: [.text], delegate: DropDelegate(
                                slotIndex: index,
                                gameState: gameState
                            ))
                        }
                        
                        // End (home)
                        HStack {
                            Spacer()
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color("HighlightYellow").opacity(0.3))
                                    .frame(width: 80, height: 80)
                                
                                Text("🏡")
                                    .font(.system(size: 40))
                            }
                            Spacer()
                        }
                    }
                    .frame(maxWidth: 400)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    
                    // Available tiles
                    if gameState.isPlaying && !gameState.isPuzzleComplete {
                        VStack(spacing: 12) {
                            Text("Available Tiles")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color("TextSecondary"))
                                .padding(.top, 24)
                            
                            HStack(spacing: 12) {
                                ForEach(gameState.availableTiles.indices, id: \.self) { index in
                                    if let tileType = gameState.availableTiles[index] {
                                        DraggableTile(
                                            tileType: tileType, 
                                            tileIndex: index,
                                            isSelected: gameState.selectedTileIndex == index
                                        )
                                        .environmentObject(gameState)
                                        .onTapGesture {
                                            // Выбираем/отменяем выбор тайла
                                            if gameState.selectedTileIndex == index {
                                                gameState.selectedTileIndex = nil
                                            } else {
                                                gameState.selectedTileIndex = index
                                            }
                                        }
                                    } else {
                                        Rectangle()
                                            .fill(Color.clear)
                                            .frame(width: 70, height: 70)
                                    }
                                }
                            }
                        }
                    }
                    
                    // Control buttons
                    VStack(spacing: 16) {
                        if gameState.isPuzzleComplete && !gameState.isGameOver {
                            Button(action: {
                                gameState.submitPuzzle()
                            }) {
                                Text("Check Solution")
                                    .font(.system(size: 19, weight: .semibold))
                                    .foregroundColor(Color("PrimaryBackground"))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color("AccentGreen"))
                                    .cornerRadius(16)
                            }
                        }
                        
                        if !gameState.isPlaying && !gameState.isGameOver {
                            Button(action: {
                                gameState.startGame()
                            }) {
                                Text("Start Puzzle")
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
                                    Text("🎉 Excellent!")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(Color("AccentGreen"))
                                    
                                    Text("You earned \(gameState.earnedFeathers) sparks and \(gameState.earnedLanterns) lanterns!")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(Color("TextPrimary"))
                                        .multilineTextAlignment(.center)
                                        .lineLimit(2)
                                } else {
                                    Text("Not quite right")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(Color("SoftOrange"))
                                    
                                    Text("Try a different arrangement")
                                        .font(.system(size: 17, weight: .medium))
                                        .foregroundColor(Color("TextSecondary"))
                                }
                            }
                            .padding(.top, 12)
                            
                            Button(action: {
                                if gameState.hasWon {
                                    progressStore.addFeathers(gameState.earnedFeathers)
                                    progressStore.addLanterns(gameState.earnedLanterns)
                                    progressStore.addCrossing()
                                    progressStore.updateBestStreak(gameIndex: 3, newStreak: gameState.currentLevel)
                                }
                                gameState.resetOrNextLevel()
                            }) {
                                Text(gameState.hasWon ? (gameState.currentLevel < 3 ? "Next Puzzle" : "Play Again") : "Try Again")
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
                Text("Nest Builder Puzzles")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color("TextPrimary"))
            }
        }
    }
}

struct RoadSlot: View {
    let tileType: TileType?
    let isEmpty: Bool
    let onTap: () -> Void
    
    var body: some View {
        HStack {
            Spacer()
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(isEmpty ? Color("SecondaryBackground") : Color("SoftOrange").opacity(0.3))
                    .frame(width: 80, height: 80)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                isEmpty ? Color("TextSecondary").opacity(0.3) : Color("SoftOrange"),
                                style: StrokeStyle(lineWidth: 2, dash: isEmpty ? [5, 5] : [])
                            )
                    )
                
                if let type = tileType {
                    Text(type.emoji)
                        .font(.system(size: 40))
                }
            }
            .onTapGesture {
                onTap()
            }
            Spacer()
        }
    }
}

struct DraggableTile: View {
    let tileType: TileType
    let tileIndex: Int
    let isSelected: Bool
    @EnvironmentObject var gameState: NestBuilderPuzzlesGameState
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(isSelected ? Color("AccentGreen").opacity(0.3) : Color("HighlightYellow").opacity(0.2))
                .frame(width: 70, height: 70)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? Color("AccentGreen") : Color.clear, lineWidth: 3)
                )
            
            Text(tileType.emoji)
                .font(.system(size: 36))
        }
        .scaleEffect(isSelected ? 1.1 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
        .onDrag {
            gameState.draggedTileIndex = tileIndex
            return NSItemProvider(object: "\(tileIndex)" as NSString)
        }
    }
}

struct DropDelegate: SwiftUI.DropDelegate {
    let slotIndex: Int
    let gameState: NestBuilderPuzzlesGameState
    
    func performDrop(info: DropInfo) -> Bool {
        guard let draggedIndex = gameState.draggedTileIndex,
              let tileType = gameState.availableTiles[draggedIndex] else {
            return false
        }
        
        gameState.placeTile(tileType: tileType, atSlot: slotIndex, fromTileIndex: draggedIndex)
        gameState.draggedTileIndex = nil
        return true
    }
}

enum TileType: String, CaseIterable {
    case straight
    case lantern
    case curve
    
    var emoji: String {
        switch self {
        case .straight: return "🛣️"
        case .lantern: return "🏮"
        case .curve: return "↪️"
        }
    }
}

class NestBuilderPuzzlesGameState: ObservableObject {
    @Published var isPlaying = false
    @Published var isGameOver = false
    @Published var hasWon = false
    @Published var currentLevel = 1
    @Published var roadSlots: [TileType?] = []
    @Published var availableTiles: [TileType?] = []
    @Published var isPuzzleComplete = false
    @Published var draggedTileIndex: Int? = nil
    @Published var selectedTileIndex: Int? = nil  // Для тап-управления
    @Published var earnedFeathers = 0
    @Published var earnedLanterns = 0
    
    private var correctSolution: [TileType] = []
    
    func startGame() {
        isPlaying = true
        isGameOver = false
        hasWon = false
        currentLevel = 1
        earnedFeathers = 0
        earnedLanterns = 0
        setupLevel()
    }
    
    func setupLevel() {
        isPuzzleComplete = false
        roadSlots = []
        availableTiles = []
        
        // Setup puzzle based on level
        switch currentLevel {
        case 1:
            // Простой паззл: нужно поставить 2 straight
            roadSlots = [nil, nil]
            correctSolution = [.straight, .straight]
            availableTiles = [.straight, .lantern, .straight, .curve]
        case 2:
            // Средний паззл: нужно поставить straight, lantern, straight
            roadSlots = [nil, nil, nil]
            correctSolution = [.straight, .lantern, .straight]
            availableTiles = [.straight, .lantern, .curve, .straight, .lantern]
        case 3:
            // Сложный паззл: нужна правильная последовательность
            roadSlots = [nil, nil, nil, nil]
            correctSolution = [.straight, .lantern, .straight, .lantern]
            availableTiles = [.straight, .lantern, .curve, .straight, .lantern]
        default:
            roadSlots = [nil, nil]
            correctSolution = [.straight, .straight]
            availableTiles = [.straight, .lantern, .straight, .curve]
        }
    }
    
    func placeTile(tileType: TileType, atSlot slotIndex: Int, fromTileIndex: Int) {
        guard slotIndex < roadSlots.count else { return }
        
        // Если в слоте уже есть тайл, возвращаем его обратно
        if let existingTile = roadSlots[slotIndex] {
            returnTileToAvailable(existingTile)
        }
        
        roadSlots[slotIndex] = tileType
        availableTiles[fromTileIndex] = nil
        
        checkIfPuzzleComplete()
    }
    
    func removeTile(fromSlot slotIndex: Int) {
        guard slotIndex < roadSlots.count,
              let tileType = roadSlots[slotIndex] else { return }
        
        // Возвращаем тайл в доступные
        returnTileToAvailable(tileType)
        
        // Убираем из слота
        roadSlots[slotIndex] = nil
        isPuzzleComplete = false
    }
    
    func returnTileToAvailable(_ tileType: TileType) {
        // Находим первый пустой слот в availableTiles и возвращаем туда тайл
        if let emptyIndex = availableTiles.firstIndex(where: { $0 == nil }) {
            availableTiles[emptyIndex] = tileType
        }
    }
    
    func checkIfPuzzleComplete() {
        isPuzzleComplete = roadSlots.allSatisfy { $0 != nil }
    }
    
    func submitPuzzle() {
        let playerSolution = roadSlots.compactMap { $0 }
        
        if playerSolution == correctSolution {
            // Correct!
            hasWon = true
            isGameOver = true
            earnedFeathers = 10 + (currentLevel * 5)
            earnedLanterns = currentLevel
        } else {
            // Incorrect
            hasWon = false
            isGameOver = true
        }
    }
    
    func resetOrNextLevel() {
        if hasWon && currentLevel < 3 {
            // Go to next level
            currentLevel += 1
            isGameOver = false
            setupLevel()
        } else {
            // Reset game
            resetGame()
        }
    }
    
    func resetGame() {
        isPlaying = false
        isGameOver = false
        hasWon = false
        currentLevel = 1
        roadSlots = []
        availableTiles = []
        isPuzzleComplete = false
        draggedTileIndex = nil
        earnedFeathers = 0
        earnedLanterns = 0
    }
}

