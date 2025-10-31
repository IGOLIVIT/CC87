import SwiftUI

struct PatternDriftView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var gameManager = GameManager.shared
    
    @State private var gameState: GameState = .ready
    @State private var pattern: [Int] = []
    @State private var userPattern: [Int] = []
    @State private var currentLevel = 1
    @State private var score = 0
    @State private var highlightedShape: Int? = nil
    @State private var showingPattern = false
    @State private var isWrong = false
    @State private var selectedDifficulty: DifficultyLevel? = nil
    @State private var showDifficultySelection = true
    
    enum GameState {
        case ready, showing, input, result
    }
    
    enum DifficultyLevel: String, CaseIterable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
        case expert = "Expert"
        
        var displayTime: Double {
            switch self {
            case .easy: return 0.8
            case .medium: return 0.6
            case .hard: return 0.45
            case .expert: return 0.3
            }
        }
        
        var pauseBetween: Double {
            switch self {
            case .easy: return 0.4
            case .medium: return 0.3
            case .hard: return 0.2
            case .expert: return 0.1
            }
        }
        
        var startingLength: Int {
            switch self {
            case .easy: return 2
            case .medium: return 3
            case .hard: return 4
            case .expert: return 5
            }
        }
        
        var color: String {
            switch self {
            case .easy: return "00F5A0"
            case .medium: return "0AF2FF"
            case .hard: return "FFEB00"
            case .expert: return "FF006E"
            }
        }
        
        var icon: String {
            switch self {
            case .easy: return "leaf.fill"
            case .medium: return "bolt.fill"
            case .hard: return "flame.fill"
            case .expert: return "star.fill"
            }
        }
    }
    
    let shapes = ["circle.fill", "square.fill", "triangle.fill", "diamond.fill"]
    let colors = ["FFEB00", "0AF2FF", "FF006E", "00F5A0"]
    
    var body: some View {
        ZStack {
            AnimatedBackground()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color(hex: "0AF2FF"))
                            .frame(width: 44, height: 44)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 4) {
                        Text("Level \(currentLevel)")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Chain: \(pattern.count)")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color(hex: "0AF2FF"))
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 4) {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color(hex: "0AF2FF"))
                                .frame(width: 8, height: 8)
                            Text("\(score)")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: "0AF2FF"))
                        }
                        Text("Sparks")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 24)
                
                Spacer()
                
                // Game content
                if gameState == .ready {
                    if showDifficultySelection && selectedDifficulty == nil {
                        // Difficulty selection screen
                        VStack(spacing: 24) {
                            Image(systemName: "circle.hexagongrid")
                                .font(.system(size: 80, weight: .bold))
                                .foregroundColor(Color(hex: "0AF2FF"))
                            
                            Text("Pattern Drift")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            
                            Text("Choose your difficulty")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                                .padding(.bottom, 12)
                            
                            VStack(spacing: 16) {
                                ForEach(DifficultyLevel.allCases, id: \.self) { difficulty in
                                    PatternDifficultyButton(difficulty: difficulty) {
                                        selectedDifficulty = difficulty
                                        showDifficultySelection = false
                                    }
                                }
                            }
                            .padding(.horizontal, 40)
                        }
                    } else {
                        VStack(spacing: 24) {
                            Image(systemName: selectedDifficulty?.icon ?? "circle.hexagongrid")
                                .font(.system(size: 80, weight: .bold))
                                .foregroundColor(Color(hex: selectedDifficulty?.color ?? "0AF2FF"))
                            
                            Text(selectedDifficulty?.rawValue ?? "")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: selectedDifficulty?.color ?? "0AF2FF"))
                            
                            Text("Watch and repeat the pattern")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                            
                            VStack(spacing: 12) {
                                AnimatedButton(title: "Begin Training") {
                                    startGame()
                                }
                                .padding(.horizontal, 60)
                                
                                SecondaryAnimatedButton(title: "Change Difficulty") {
                                    selectedDifficulty = nil
                                    showDifficultySelection = true
                                }
                                .padding(.horizontal, 60)
                            }
                            .padding(.top, 20)
                        }
                    }
                } else if gameState == .result {
                    VStack(spacing: 24) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 80, weight: .bold))
                            .foregroundColor(Color(hex: "0AF2FF"))
                        
                        Text("Training Complete")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        VStack(spacing: 12) {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color(hex: "0AF2FF"))
                                    .frame(width: 12, height: 12)
                                Text("+\(score) Focus Sparks")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(hex: "0AF2FF"))
                            }
                            
                            Text("Max Chain: \(pattern.count - 1)")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .padding(.top, 12)
                        
                        VStack(spacing: 16) {
                            AnimatedButton(title: "Train Again") {
                                resetGame()
                                startGame()
                            }
                            .padding(.horizontal, 60)
                            
                            SecondaryAnimatedButton(title: "Return to Arena") {
                                dismiss()
                            }
                            .padding(.horizontal, 60)
                        }
                        .padding(.top, 20)
                    }
                } else {
                    VStack(spacing: 32) {
                        // Status text
                        Text(showingPattern ? "Watch carefully..." : "Repeat the pattern")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.bottom, 8)
                        
                        // Shape grid
                        VStack(spacing: 20) {
                            HStack(spacing: 20) {
                                ShapeButton(index: 0, icon: shapes[0], color: colors[0],
                                          isHighlighted: highlightedShape == 0,
                                          isWrong: isWrong && userPattern.last == 0,
                                          disabled: showingPattern) {
                                    selectShape(0)
                                }
                                
                                ShapeButton(index: 1, icon: shapes[1], color: colors[1],
                                          isHighlighted: highlightedShape == 1,
                                          isWrong: isWrong && userPattern.last == 1,
                                          disabled: showingPattern) {
                                    selectShape(1)
                                }
                            }
                            
                            HStack(spacing: 20) {
                                ShapeButton(index: 2, icon: shapes[2], color: colors[2],
                                          isHighlighted: highlightedShape == 2,
                                          isWrong: isWrong && userPattern.last == 2,
                                          disabled: showingPattern) {
                                    selectShape(2)
                                }
                                
                                ShapeButton(index: 3, icon: shapes[3], color: colors[3],
                                          isHighlighted: highlightedShape == 3,
                                          isWrong: isWrong && userPattern.last == 3,
                                          disabled: showingPattern) {
                                    selectShape(3)
                                }
                            }
                        }
                        .padding(.horizontal, 40)
                    }
                }
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
    }
    
    private func startGame() {
        guard let difficulty = selectedDifficulty else { return }
        gameState = .showing
        pattern = (0..<difficulty.startingLength).map { _ in Int.random(in: 0...3) }
        showPattern()
    }
    
    private func showPattern() {
        guard let difficulty = selectedDifficulty else { return }
        showingPattern = true
        userPattern = []
        
        var delay = 0.5
        for shapeIndex in pattern {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                highlightShape(shapeIndex)
            }
            delay += difficulty.displayTime + difficulty.pauseBetween
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay + 0.3) {
            highlightedShape = nil
            showingPattern = false
            gameState = .input
        }
    }
    
    private func highlightShape(_ index: Int) {
        guard let difficulty = selectedDifficulty else { return }
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        withAnimation(.easeInOut(duration: 0.2)) {
            highlightedShape = index
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + difficulty.displayTime) {
            withAnimation(.easeInOut(duration: 0.2)) {
                highlightedShape = nil
            }
        }
    }
    
    private func selectShape(_ index: Int) {
        guard gameState == .input else { return }
        
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        userPattern.append(index)
        highlightShape(index)
        
        // Check if correct
        if userPattern.count <= pattern.count {
            if userPattern[userPattern.count - 1] == pattern[userPattern.count - 1] {
                // Correct so far
                if userPattern.count == pattern.count {
                    // Pattern complete, advance level
                    score += pattern.count
                    currentLevel += 1
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        pattern.append(Int.random(in: 0...3))
                        showPattern()
                    }
                }
            } else {
                // Wrong answer
                let notificationFeedback = UINotificationFeedbackGenerator()
                notificationFeedback.notificationOccurred(.error)
                
                isWrong = true
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isWrong = false
                    endGame()
                }
            }
        }
    }
    
    private func endGame() {
        gameState = .result
        gameManager.addFocusSparks(score)
        gameManager.updateLongestMemoryChain(pattern.count)
    }
    
    private func resetGame() {
        gameState = .ready
        pattern = []
        userPattern = []
        currentLevel = 1
        score = 0
        highlightedShape = nil
        showingPattern = false
        isWrong = false
    }
}

struct PatternDifficultyButton: View {
    let difficulty: PatternDriftView.DifficultyLevel
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
            action()
        }) {
            HStack(spacing: 16) {
                Image(systemName: difficulty.icon)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color(hex: difficulty.color))
                    .frame(width: 40, height: 40)
                
                Text(difficulty.rawValue)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: difficulty.color))
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color(hex: difficulty.color).opacity(0.4), lineWidth: 2)
                    )
                    .shadow(color: Color(hex: difficulty.color).opacity(isPressed ? 0.4 : 0.2), radius: isPressed ? 15 : 8)
            )
            .scaleEffect(isPressed ? 0.96 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = false
                    }
                }
        )
    }
}

struct ShapeButton: View {
    let index: Int
    let icon: String
    let color: String
    let isHighlighted: Bool
    let isWrong: Bool
    let disabled: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            if !disabled {
                action()
            }
        }) {
            Image(systemName: icon)
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(isHighlighted ? Color(hex: "0C0C0D") : Color(hex: color))
                .frame(width: 120, height: 120)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isHighlighted ? Color(hex: color) : Color.white.opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color(hex: color).opacity(isWrong ? 1.0 : (isHighlighted ? 0 : 0.3)), lineWidth: isWrong ? 3 : 2)
                        )
                        .shadow(color: Color(hex: color).opacity(isHighlighted ? 0.8 : 0.2), radius: isHighlighted ? 25 : 10)
                )
                .scaleEffect(isPressed ? 0.9 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(disabled)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !disabled {
                        withAnimation(.easeInOut(duration: 0.1)) {
                            isPressed = true
                        }
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = false
                    }
                }
        )
    }
}

