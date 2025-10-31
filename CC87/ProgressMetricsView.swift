import SwiftUI

struct ProgressMetricsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var gameManager = GameManager.shared
    @State private var showResetAlert = false
    @State private var animateStats = false
    
    var body: some View {
        ZStack {
            AnimatedBackground()
            
            ScrollView {
                VStack(spacing: 24) {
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
                        
                        Text("Progress Metrics")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        // Invisible spacer for balance
                        Color.clear
                            .frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    
                    // Main stats card
                    VStack(spacing: 24) {
                        // Total Focus Sparks
                        VStack(spacing: 12) {
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(Color(hex: "0AF2FF"))
                                    .frame(width: 16, height: 16)
                                    .shadow(color: Color(hex: "0AF2FF"), radius: 10)
                                
                                Text("Total Focus Sparks")
                                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            
                            Text("\(gameManager.totalFocusSparks)")
                                .font(.system(size: 64, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: "0AF2FF"))
                                .opacity(animateStats ? 1 : 0)
                                .scaleEffect(animateStats ? 1 : 0.5)
                        }
                        .padding(.top, 12)
                        
                        Divider()
                            .background(Color.white.opacity(0.2))
                            .padding(.horizontal, 20)
                        
                        // Stats grid
                        HStack(spacing: 20) {
                            StatCard(
                                title: "Best Reaction",
                                subtitle: "Streak",
                                value: "\(gameManager.bestReactionStreak)",
                                icon: "target",
                                color: "FFEB00",
                                animateStats: animateStats
                            )
                            
                            StatCard(
                                title: "Longest Chain",
                                subtitle: "Pattern",
                                value: "\(gameManager.longestMemoryChain)",
                                icon: "circle.hexagongrid",
                                color: "FF006E",
                                animateStats: animateStats
                            )
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)
                    }
                    .padding(.vertical, 24)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white.opacity(0.05))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(Color(hex: "0AF2FF").opacity(0.3), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    
                    // Achievements/Info section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Training Summary")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                        
                        VStack(spacing: 12) {
                            AchievementRow(
                                icon: "bolt.fill",
                                title: "Precision Strike",
                                description: "Test reflexes and timing",
                                color: "FFEB00"
                            )
                            
                            AchievementRow(
                                icon: "brain.head.profile",
                                title: "Pattern Drift",
                                description: "Master memory sequences",
                                color: "0AF2FF"
                            )
                            
                            AchievementRow(
                                icon: "chart.line.uptrend.xyaxis",
                                title: "Focus Training",
                                description: "Build awareness over time",
                                color: "00F5A0"
                            )
                        }
                        .padding(.horizontal, 24)
                    }
                    .padding(.top, 12)
                    
                    // Reset button
                    VStack(spacing: 12) {
                        Button(action: {
                            showResetAlert = true
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 18, weight: .semibold))
                                
                                Text("Reset Progress")
                                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                            }
                            .foregroundColor(Color(hex: "FF006E"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color(hex: "FF006E").opacity(0.5), lineWidth: 2)
                            )
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 24)
                    }
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2)) {
                animateStats = true
            }
        }
        .alert("Reset Progress", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                gameManager.resetProgress()
            }
        } message: {
            Text("Are you sure you want to reset all your progress? This action cannot be undone.")
        }
    }
}

struct StatCard: View {
    let title: String
    let subtitle: String
    let value: String
    let icon: String
    let color: String
    let animateStats: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(Color(hex: color))
            
            Text(value)
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .opacity(animateStats ? 1 : 0)
                .offset(y: animateStats ? 0 : 10)
            
            VStack(spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                
                Text(subtitle)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.5))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.03))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(hex: color).opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct AchievementRow: View {
    let icon: String
    let title: String
    let description: String
    let color: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color(hex: color))
                .frame(width: 48, height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: color).opacity(0.1))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.03))
        )
    }
}

