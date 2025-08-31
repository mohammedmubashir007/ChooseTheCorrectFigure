import SwiftUI

struct ContentView: View {
    
    // MARK: - State
    @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    @State private var currentImageIndex = 0
    @State private var targetIndex = Int.random(in: 0..<3)
    @State private var score = 0
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showAlert = false
    @State private var isGameRunning = true
    @State private var difficulty: Difficulty = .easy
    
    // MARK: - Constants
    private let possibleImages = ["apple", "dog", "egg"]
    
    // MARK: - Difficulty Enum
    enum Difficulty: Double, CaseIterable {
        case easy = 1, medium = 0.5, hard = 0.1
        
        var title: String {
            switch self {
            case .easy: return "Easy"
            case .medium: return "Medium"
            case .hard: return "Hard"
            }
        }
    }
    
    // MARK: - Body
    var body: some View {
        VStack {
            headerView
            
            Image(possibleImages[currentImageIndex])
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 300)
                .onTapGesture { handleTap() }
            
            Text(possibleImages[targetIndex])
                .font(.headline)
                .padding(.top)
            
            if !isGameRunning {
                restartButton
            }
        }
        .onReceive(timer) { _ in
            changeImage()
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
        .onChange(of: difficulty) { newDifficulty in
            resetTimer(for: newDifficulty)
        }
    }
    
    // MARK: - Subviews
    private var headerView: some View {
        HStack {
            Menu("Difficulty") {
                ForEach(Difficulty.allCases, id: \.self) { level in
                    Button(level.title) { difficulty = level }
                }
            }
            Spacer()
            Text("Score: \(score)")
        }
        .padding(.horizontal)
    }
    
    private var restartButton: some View {
        Button("Restart Game") {
            restartGame()
        }
        .padding(.top)
    }
    
    // MARK: - Logic
    private func handleTap() {
        timer.upstream.connect().cancel()
        isGameRunning = false
        
        if currentImageIndex == targetIndex {
            score += 1
            alertTitle = "Success"
            alertMessage = "You got the correct answer!"
        } else {
            alertTitle = "Wrong"
            alertMessage = "That was the wrong answer."
        }
        
        showAlert = true
    }
    
    private func restartGame() {
        isGameRunning = true
        targetIndex = Int.random(in: 0..<possibleImages.count)
        resetTimer(for: difficulty)
    }
    
    private func resetTimer(for difficulty: Difficulty) {
        timer = Timer.publish(every: difficulty.rawValue, on: .main, in: .common).autoconnect()
    }
    
    private func changeImage() {
        currentImageIndex = (currentImageIndex + 1) % possibleImages.count
    }
}

#Preview {
    ContentView()
}
