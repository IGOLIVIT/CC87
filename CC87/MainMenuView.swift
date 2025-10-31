import SwiftUI

struct MainMenuView: View {
    @StateObject private var gameManager = GameManager.shared
    @State private var animateButtons = false
    
    var body: some View {
        ZStack {
            AnimatedBackground()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header with Focus Sparks
                    VStack(spacing: 12) {
                        Text("Silent Impact Arena")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: "0AF2FF"))
                                .frame(width: 12, height: 12)
                                .shadow(color: Color(hex: "0AF2FF"), radius: 8)
                            
                            Text("\(gameManager.totalFocusSparks)")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: "0AF2FF"))
                            
                            Text("Focus Sparks")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .padding(.top, 60)
                    .padding(.bottom, 20)
                    
                    // Game buttons
                    VStack(spacing: 20) {
                        NavigationLink(destination: PrecisionStrikeView()) {
                            GameMenuButtonContent(
                                title: "Precision Strike",
                                subtitle: "Test your reflexes",
                                icon: "target",
                                delay: 0
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        NavigationLink(destination: PatternDriftView()) {
                            GameMenuButtonContent(
                                title: "Pattern Drift",
                                subtitle: "Master memory sequences",
                                icon: "circle.hexagongrid",
                                delay: 0.1
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        NavigationLink(destination: ProgressMetricsView()) {
                            GameMenuButtonContent(
                                title: "Progress Metrics",
                                subtitle: "View your statistics",
                                icon: "chart.bar.fill",
                                delay: 0.2
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct GameMenuButtonContent: View {
    let title: String
    let subtitle: String
    let icon: String
    let delay: Double
    
    @State private var isPressed = false
    @State private var appear = false
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(Color(hex: "0C0C0D"))
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(Color(hex: "FFEB00"))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(subtitle)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
                    .lineLimit(1)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Color(hex: "0AF2FF"))
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .frame(height: 100)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(hex: "0AF2FF").opacity(0.3), lineWidth: 1)
                )
                .shadow(color: Color(hex: "FFEB00").opacity(isPressed ? 0.3 : 0.1), radius: isPressed ? 20 : 10)
        )
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 20)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(delay)) {
                appear = true
            }
        }
    }
}

