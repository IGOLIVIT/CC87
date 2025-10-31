import SwiftUI

struct OnboardingView: View {
    @Binding var showOnboarding: Bool
    @State private var currentStep = 0
    @State private var opacity: Double = 0
    
    let steps = ["Enter the arena.", "Train awareness.", "Begin."]
    
    var body: some View {
        ZStack {
            AnimatedBackground()
            
            VStack(spacing: 0) {
                Spacer()
                
                // Main text with fade animation
                Text(steps[currentStep])
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .opacity(opacity)
                
                Spacer()
                
                // Start button (only on last step)
                if currentStep == steps.count - 1 {
                    AnimatedButton(title: "Start") {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            showOnboarding = false
                        }
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 60)
                    .opacity(opacity)
                }
            }
        }
        .onAppear {
            animateSteps()
        }
    }
    
    private func animateSteps() {
        withAnimation(.easeIn(duration: 0.8)) {
            opacity = 1
        }
        
        if currentStep < steps.count - 1 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                withAnimation(.easeOut(duration: 0.5)) {
                    opacity = 0
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    currentStep += 1
                    animateSteps()
                }
            }
        }
    }
}

