import SwiftUI

struct PrecisionStrikeView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var gameManager = GameManager.shared
    
    @State private var targets: [Target] = []
    @State private var score = 0
    @State private var currentStreak = 0
    @State private var gameActive = false
    @State private var timeRemaining = 30
    @State private var timer: Timer?
    @State private var showResult = false
    @State private var selectedDifficulty: DifficultyLevel? = nil
    @State private var showDifficultySelection = true
    
    enum DifficultyLevel: String, CaseIterable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
        case expert = "Expert"
        
        var targetLifetime: Double {
            switch self {
            case .easy: return 1.5
            case .medium: return 1.0
            case .hard: return 0.7
            case .expert: return 0.5
            }
        }
        
        var targetSize: CGFloat {
            switch self {
            case .easy: return 80
            case .medium: return 70
            case .hard: return 55
            case .expert: return 40
            }
        }
        
        var spawnDelay: Double {
            switch self {
            case .easy: return 0.3
            case .medium: return 0.2
            case .hard: return 0.1
            case .expert: return 0.05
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
    
    struct Target: Identifiable {
        let id = UUID()
        var position: CGPoint
        var opacity: Double = 1.0
        var scale: Double = 0.0
        var size: CGFloat = 70
    }
    
    var body: some View {
        ZStack {
            AnimatedBackground()
            
            VStack {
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
                        Text("Time: \(timeRemaining)s")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Streak: \(currentStreak)")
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
                
                Spacer()
                
                // Game area
                ZStack {
                    if showDifficultySelection && selectedDifficulty == nil {
                        // Difficulty selection screen
                        VStack(spacing: 24) {
                            Image(systemName: "target")
                                .font(.system(size: 80, weight: .bold))
                                .foregroundColor(Color(hex: "FFEB00"))
                            
                            Text("Precision Strike")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            
                            Text("Choose your difficulty")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                                .padding(.bottom, 12)
                            
                            VStack(spacing: 16) {
                                ForEach(DifficultyLevel.allCases, id: \.self) { difficulty in
                                    DifficultyButton(difficulty: difficulty) {
                                        selectedDifficulty = difficulty
                                        showDifficultySelection = false
                                    }
                                }
                            }
                            .padding(.horizontal, 40)
                        }
                    } else if !gameActive && !showResult {
                        VStack(spacing: 24) {
                            Image(systemName: selectedDifficulty?.icon ?? "target")
                                .font(.system(size: 80, weight: .bold))
                                .foregroundColor(Color(hex: selectedDifficulty?.color ?? "FFEB00"))
                            
                            Text(selectedDifficulty?.rawValue ?? "")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: selectedDifficulty?.color ?? "FFEB00"))
                            
                            Text("Tap targets as quickly as possible")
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
                    } else if showResult {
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
                                
                                Text("Best Streak: \(currentStreak)")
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
                        // Active game targets
                        GeometryReader { geometry in
                            ForEach(targets) { target in
                                TargetView(target: target) {
                                    hitTarget(target)
                                }
                                .position(target.position)
                            }
                        }
                    }
                }
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
    }
    
    private func startGame() {
        gameActive = true
        showResult = false
        score = 0
        currentStreak = 0
        timeRemaining = 30
        
        spawnTarget()
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            timeRemaining -= 1
            if timeRemaining <= 0 {
                endGame()
            }
        }
    }
    
    private func spawnTarget() {
        guard gameActive, let difficulty = selectedDifficulty else { return }
        
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        
        let padding: CGFloat = 60
        let x = CGFloat.random(in: padding...(screenWidth - padding))
        let y = CGFloat.random(in: (screenHeight * 0.2)...(screenHeight * 0.7))
        
        let newTarget = Target(
            position: CGPoint(x: x, y: y),
            size: difficulty.targetSize
        )
        targets.append(newTarget)
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            if let index = targets.firstIndex(where: { $0.id == newTarget.id }) {
                targets[index].scale = 1.0
            }
        }
        
        // Remove target after difficulty-specific lifetime if not hit
        DispatchQueue.main.asyncAfter(deadline: .now() + difficulty.targetLifetime) {
            removeTarget(newTarget)
        }
    }
    
    private func hitTarget(_ target: Target) {
        guard let index = targets.firstIndex(where: { $0.id == target.id }) else { return }
        
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        // Animate out
        withAnimation(.easeOut(duration: 0.2)) {
            targets[index].opacity = 0
            targets[index].scale = 1.5
        }
        
        score += 1
        currentStreak += 1
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            targets.removeAll { $0.id == target.id }
            spawnTarget()
        }
    }
    
    private func removeTarget(_ target: Target) {
        guard let difficulty = selectedDifficulty else { return }
        
        if let index = targets.firstIndex(where: { $0.id == target.id }) {
            withAnimation(.easeOut(duration: 0.2)) {
                targets[index].opacity = 0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                targets.removeAll { $0.id == target.id }
                if gameActive {
                    DispatchQueue.main.asyncAfter(deadline: .now() + difficulty.spawnDelay) {
                        spawnTarget()
                    }
                }
            }
        }
    }
    
    private func endGame() {
        timer?.invalidate()
        timer = nil
        gameActive = false
        targets.removeAll()
        showResult = true
        
        gameManager.addFocusSparks(score)
        gameManager.updateBestReactionStreak(currentStreak)
    }
    
    private func resetGame() {
        showResult = false
        targets.removeAll()
    }
}

struct DifficultyButton: View {
    let difficulty: PrecisionStrikeView.DifficultyLevel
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

struct TargetView: View {
    let target: PrecisionStrikeView.Target
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(Color(hex: "FFEB00"))
                    .frame(width: target.size, height: target.size)
                    .shadow(color: Color(hex: "FFEB00").opacity(0.6), radius: 15)
                
                Circle()
                    .fill(Color(hex: "0C0C0D"))
                    .frame(width: target.size * 0.71, height: target.size * 0.71)
                
                Circle()
                    .fill(Color(hex: "0AF2FF"))
                    .frame(width: target.size * 0.43, height: target.size * 0.43)
                    .shadow(color: Color(hex: "0AF2FF"), radius: 10)
            }
        }
        .opacity(target.opacity)
        .scaleEffect(target.scale)
    }
}

