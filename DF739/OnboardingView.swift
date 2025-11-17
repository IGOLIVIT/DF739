//
//  OnboardingView.swift
//  DF739
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var progressStore: JourneyProgressStore
    @State private var currentPage = 0
    @State private var animateContent = false
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    OnboardingPage1()
                        .tag(0)
                    
                    OnboardingPage2()
                        .tag(1)
                    
                    OnboardingPage3()
                        .tag(2)
                    
                    OnboardingPage4()
                        .tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))
                
                VStack(spacing: 16) {
                    if currentPage < 3 {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage = 3
                            }
                        }) {
                            Text("Skip")
                                .font(.system(size: 17, weight: .medium))
                                .foregroundColor(Color("TextSecondary"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color("SecondaryBackground"))
                                .cornerRadius(16)
                        }
                    }
                    
                    if currentPage == 3 {
                        Button(action: {
                            progressStore.completeOnboarding()
                        }) {
                            Text("Start the journey")
                                .font(.system(size: 19, weight: .semibold))
                                .foregroundColor(Color("PrimaryBackground"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    LinearGradient(
                                        colors: [Color("HighlightYellow"), Color("SoftOrange")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(16)
                        }
                    } else {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage += 1
                            }
                        }) {
                            Text("Continue")
                                .font(.system(size: 19, weight: .semibold))
                                .foregroundColor(Color("PrimaryBackground"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color("HighlightYellow"))
                                .cornerRadius(16)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
    }
}

struct OnboardingPage1: View {
    @State private var glowOffset: CGFloat = 0
    @State private var roadOffset: CGFloat = 0
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 60)
                
                ZStack {
                    // Road background with moving stripes
                    VStack(spacing: 12) {
                        ForEach(0..<5, id: \.self) { index in
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color("HighlightYellow").opacity(0.3))
                                .frame(width: 80, height: 6)
                                .offset(y: roadOffset)
                        }
                    }
                    
                    // Firefly icon
                    ZStack {
                        Circle()
                            .fill(Color("HighlightYellow").opacity(0.3))
                            .frame(width: 100, height: 100)
                            .blur(radius: 20)
                        
                        Text("✨")
                            .font(.system(size: 50))
                            .offset(y: glowOffset)
                    }
                }
                .frame(height: 280)
                .onAppear {
                    withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                        glowOffset = -8
                    }
                    withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                        roadOffset = 50
                    }
                }
                
                Spacer()
                    .frame(height: 40)
                
                VStack(spacing: 16) {
                    Text("Help the tiny fireflies cross the night road safely")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color("TextPrimary"))
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 32)
                    
                    Text("Guide them through glowing paths and peaceful crossings")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(Color("TextSecondary"))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal, 32)
                }
                
                Spacer()
                    .frame(height: 60)
            }
            .frame(maxWidth: 500)
            .frame(maxWidth: .infinity)
        }
    }
}

struct OnboardingPage2: View {
    @State private var animateIcons = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 60)
                
                // Game icons grid
                VStack(spacing: 20) {
                    HStack(spacing: 20) {
                        GameIconCard(icon: "🛣️", title: "Dash", delay: 0.0, animate: $animateIcons)
                        GameIconCard(icon: "🏮", title: "Memory", delay: 0.1, animate: $animateIcons)
                    }
                    
                    HStack(spacing: 20) {
                        GameIconCard(icon: "🎵", title: "Rhythm", delay: 0.2, animate: $animateIcons)
                        GameIconCard(icon: "🧩", title: "Puzzles", delay: 0.3, animate: $animateIcons)
                    }
                }
                .frame(height: 280)
                .padding(.horizontal, 40)
                .onAppear {
                    animateIcons = true
                }
                
                Spacer()
                    .frame(height: 40)
                
                VStack(spacing: 16) {
                    Text("Choose different paths")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color("TextPrimary"))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 32)
                    
                    Text("Quick dashes, memory paths, rhythm steps, and puzzles")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(Color("TextSecondary"))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal, 32)
                }
                
                Spacer()
                    .frame(height: 60)
            }
            .frame(maxWidth: 500)
            .frame(maxWidth: .infinity)
        }
    }
}

struct GameIconCard: View {
    let icon: String
    let title: String
    let delay: Double
    @Binding var animate: Bool
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color("SecondaryBackground"))
                
                Text(icon)
                    .font(.system(size: 40))
            }
            .frame(height: 100)
            .scaleEffect(scale)
            .opacity(opacity)
            
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color("TextSecondary"))
                .opacity(opacity)
        }
        .onChange(of: animate) { newValue in
            if newValue {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(delay)) {
                    scale = 1.0
                    opacity = 1.0
                }
            }
        }
    }
}

struct OnboardingPage3: View {
    @State private var sparkOffsets: [CGFloat] = [0, 0, 0, 0, 0]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 60)
                
                ZStack {
                    // Stylized road map
                    VStack(spacing: 16) {
                        HStack(spacing: 20) {
                            MapDot(color: Color("AccentGreen"))
                            DashedLine()
                            MapDot(color: Color("HighlightYellow"))
                        }
                        .frame(height: 30)
                        
                        HStack(spacing: 20) {
                            MapDot(color: Color("SoftOrange"))
                            DashedLine()
                            MapDot(color: Color("AccentGreen"))
                        }
                        .frame(height: 30)
                        
                        HStack(spacing: 20) {
                            MapDot(color: Color("HighlightYellow"))
                            DashedLine()
                            MapDot(color: Color("SoftOrange"))
                        }
                        .frame(height: 30)
                    }
                    .padding(.horizontal, 40)
                    
                    // Floating sparks
                    ForEach(0..<5, id: \.self) { index in
                        Text("⭐")
                            .font(.system(size: 24))
                            .offset(y: sparkOffsets[index])
                            .offset(x: CGFloat(index - 2) * 40)
                    }
                }
                .frame(height: 280)
                .onAppear {
                    for index in 0..<5 {
                        withAnimation(
                            .easeInOut(duration: Double.random(in: 2.0...3.0))
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.2)
                        ) {
                            sparkOffsets[index] = -40
                        }
                    }
                }
                
                Spacer()
                    .frame(height: 40)
                
                VStack(spacing: 16) {
                    Text("Collect glowing sparks and lanterns")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color("TextPrimary"))
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 32)
                    
                    Text("Watch the journey map fill up with every crossing")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(Color("TextSecondary"))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal, 32)
                }
                
                Spacer()
                    .frame(height: 60)
            }
            .frame(maxWidth: 500)
            .frame(maxWidth: .infinity)
        }
    }
}

struct MapDot: View {
    let color: Color
    
    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 16, height: 16)
            .overlay(
                Circle()
                    .stroke(color.opacity(0.5), lineWidth: 8)
            )
    }
}

struct DashedLine: View {
    var body: some View {
        Rectangle()
            .fill(Color("TextSecondary").opacity(0.3))
            .frame(height: 2)
            .overlay(
                GeometryReader { geometry in
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 1))
                        path.addLine(to: CGPoint(x: geometry.size.width, y: 1))
                    }
                    .stroke(style: StrokeStyle(lineWidth: 2, dash: [5, 5]))
                    .foregroundColor(Color("TextSecondary").opacity(0.5))
                }
            )
    }
}

struct OnboardingPage4: View {
    @State private var glowOpacity: Double = 0.3
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 60)
                
                ZStack {
                    Circle()
                        .fill(Color("HighlightYellow").opacity(glowOpacity))
                        .frame(width: 180, height: 180)
                        .blur(radius: 40)
                    
                    VStack(spacing: 12) {
                        Text("🌙")
                            .font(.system(size: 80))
                        
                        Text("✨")
                            .font(.system(size: 30))
                    }
                }
                .frame(height: 280)
                .onAppear {
                    withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                        glowOpacity = 0.8
                    }
                }
                
                Spacer()
                    .frame(height: 40)
                
                VStack(spacing: 16) {
                    Text("Take a short break anytime")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color("TextPrimary"))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 32)
                    
                    Text("Play a few rounds and train your timing and focus")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(Color("TextSecondary"))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal, 32)
                }
                
                Spacer()
                    .frame(height: 60)
            }
            .frame(maxWidth: 500)
            .frame(maxWidth: .infinity)
        }
    }
}

