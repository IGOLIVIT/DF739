//
//  ContentView.swift
//  DF739
//

import SwiftUI

struct ContentView: View {
    @StateObject private var progressStore = JourneyProgressStore()
    
    var body: some View {
        ZStack {
            if progressStore.hasCompletedOnboarding {
                MainHubView()
                    .environmentObject(progressStore)
            } else {
                OnboardingView()
                    .environmentObject(progressStore)
            }
        }
    }
}

#Preview {
    ContentView()
}
