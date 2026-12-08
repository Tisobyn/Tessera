import SwiftUI

enum TopNavSection: String, CaseIterable, Identifiable {
    case learn = "Learn"
    case practice = "Practice"
    case cheatsheets = "Reference"
    case challenges = "Challenges"
    case progress = "Progress"

    var id: String { rawValue }
}

struct RecentLessonEntry: Codable, Equatable, Identifiable {
    var id: String { lessonId }
    let lessonId: String
    var stepIndex: Int
}

@Observable
final class AppState {
    let chapters: [Chapter]
    let allLessons: [Lesson]
    let totalStepsCount: Int

    var activeSection: TopNavSection = .learn
    var currentLessonId: String = "big-o"
    var currentStepIndex: Int = 0
    var appearance: AppAppearance = .dark
    var isDrawerOpen: Bool = false
    var isSearchOpen: Bool = false
    var expandedChapterIds: Set<String> = ["01"]

    var completedLessonIds: Set<String> = []
    var recentLessons: [RecentLessonEntry] = []
    var toastMessage: String? = nil

    var isPlaying: Bool = false
    var playbackSpeed: Double = 1.0

    private var toastTask: Task<Void, Never>?
    private var playbackTask: Task<Void, Never>?

    init() {
        let builtChapters = Curriculum.allChapters
        self.chapters = builtChapters
        let flat = builtChapters.flatMap(\.lessons)
        self.allLessons = flat
        self.totalStepsCount = flat.reduce(0) { $0 + $1.steps.count }
        loadPersistedState()
    }

    var theme: TesseraTheme {
        TesseraTheme(isDark: appearance.isDark)
    }

    var currentLesson: Lesson {
        allLessons.first(where: { $0.id == currentLessonId }) ?? allLessons[0]
    }

    var currentChapter: Chapter {
        chapters.first(where: { $0.id == currentLesson.chapterId }) ?? chapters[0]
    }

    var currentStep: LessonStep {
        let steps = currentLesson.steps
        let clamped = max(0, min(currentStepIndex, steps.count - 1))
        return steps[clamped]
    }

    var nextLesson: Lesson? {
        guard let idx = allLessons.firstIndex(where: { $0.id == currentLesson.id }),
              idx + 1 < allLessons.count else { return nil }
        return allLessons[idx + 1]
    }

    var canGoBack: Bool {
        currentStepIndex > 0
    }

    var isLastStep: Bool {
        currentStepIndex >= currentLesson.steps.count - 1
    }

    func selectLesson(_ lessonId: String, step: Int = 0) {
        stopPlayback()
        guard let lesson = allLessons.first(where: { $0.id == lessonId }) else { return }
        withAnimation(.easeInOut(duration: 0.22)) {
            activeSection = .learn
            currentLessonId = lesson.id
            currentStepIndex = max(0, min(step, lesson.steps.count - 1))
            expandedChapterIds.insert(lesson.chapterId)
            isDrawerOpen = false
            isSearchOpen = false
        }
        recordVisit(lessonId: lesson.id, step: currentStepIndex)
        checkCompletion()
        persistState()
    }

    func goToStep(_ index: Int, fromPlayback: Bool = false) {
        if !fromPlayback {
            stopPlayback()
        }
        let clamped = max(0, min(index, currentLesson.steps.count - 1))
        withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
            currentStepIndex = clamped
        }
        recordVisit(lessonId: currentLesson.id, step: clamped)
        checkCompletion()
        persistState()
    }

    func togglePlayback() {
        if isPlaying {
            stopPlayback()
            return
        }
        if isLastStep {
            goToStep(0, fromPlayback: true)
        }
        isPlaying = true
        schedulePlaybackLoop()
    }

    func stopPlayback() {
        playbackTask?.cancel()
        playbackTask = nil
        isPlaying = false
    }

    func cyclePlaybackSpeed() {
        let speeds: [Double] = [0.75, 1.0, 1.5, 2.0]
        if let idx = speeds.firstIndex(of: playbackSpeed) {
            playbackSpeed = speeds[(idx + 1) % speeds.count]
        } else {
            playbackSpeed = 1.0
        }
        if isPlaying {
            schedulePlaybackLoop()
        }
    }

    var playbackSpeedLabel: String {
        if playbackSpeed == floor(playbackSpeed) {
            return "\(Int(playbackSpeed))x"
        }
        return String(format: "%.2gx", playbackSpeed)
    }

    private func schedulePlaybackLoop() {
        playbackTask?.cancel()
        playbackTask = Task { @MainActor in
            while !Task.isCancelled && isPlaying {
                let interval = max(0.65, 2.1 / playbackSpeed)
                try? await Task.sleep(for: .seconds(interval))
                guard !Task.isCancelled && isPlaying else { break }
                if currentStepIndex < currentLesson.steps.count - 1 {
                    goToStep(currentStepIndex + 1, fromPlayback: true)
                } else {
                    stopPlayback()
                    break
                }
            }
        }
    }

    func nextStepOrLesson() {
        if currentStepIndex < currentLesson.steps.count - 1 {
            goToStep(currentStepIndex + 1)
        } else if let next = nextLesson {
            completedLessonIds.insert(currentLesson.id)
            selectLesson(next.id, step: 0)
        }
    }

    func previousStep() {
        if currentStepIndex > 0 {
            goToStep(currentStepIndex - 1)
        }
    }

    func toggleTheme() {
        withAnimation(.easeInOut(duration: 0.2)) {
            appearance = appearance.isDark ? .light : .dark
        }
        persistState()
    }

    func toggleDrawer() {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.88)) {
            isDrawerOpen.toggle()
        }
    }

    func toggleSearch() {
        if !isSearchOpen { stopPlayback() }
        withAnimation(.easeInOut(duration: 0.16)) {
            isSearchOpen.toggle()
        }
    }

    func toggleChapter(_ chapterId: String) {
        withAnimation(.easeInOut(duration: 0.18)) {
            if expandedChapterIds.contains(chapterId) {
                expandedChapterIds.remove(chapterId)
            } else {
                expandedChapterIds.insert(chapterId)
            }
        }
    }

    func completedCount(in chapter: Chapter) -> Int {
        chapter.lessons.filter { completedLessonIds.contains($0.id) }.count
    }

    func resetProgress() {
        completedLessonIds.removeAll()
        recentLessons.removeAll()
        persistState()
        showToast("Curriculum progress reset.")
    }

    func showToast(_ message: String) {
        toastTask?.cancel()
        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
            toastMessage = message
        }
        toastTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.4))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.2)) {
                toastMessage = nil
            }
        }
    }

    private func recordVisit(lessonId: String, step: Int) {
        recentLessons.removeAll { $0.lessonId == lessonId }
        recentLessons.insert(RecentLessonEntry(lessonId: lessonId, stepIndex: step), at: 0)
        if recentLessons.count > 6 {
            recentLessons = Array(recentLessons.prefix(6))
        }
    }

    private func checkCompletion() {
        if currentStepIndex == currentLesson.steps.count - 1 {
            completedLessonIds.insert(currentLesson.id)
        }
    }

    // MARK: - Persistence

    private let kCompletedKey = "Tessera.completedLessons"
    private let kRecentKey = "Tessera.recentLessons"
    private let kAppearanceKey = "Tessera.appearance"
    private let kCurrentLessonKey = "Tessera.currentLesson"
    private let kCurrentStepKey = "Tessera.currentStep"

    private func persistState() {
        let d = UserDefaults.standard
        d.set(Array(completedLessonIds), forKey: kCompletedKey)
        if let data = try? JSONEncoder().encode(recentLessons) {
            d.set(data, forKey: kRecentKey)
        }
        d.set(appearance.rawValue, forKey: kAppearanceKey)
        d.set(currentLessonId, forKey: kCurrentLessonKey)
        d.set(currentStepIndex, forKey: kCurrentStepKey)
    }

    private func loadPersistedState() {
        let d = UserDefaults.standard
        if let saved = d.stringArray(forKey: kCompletedKey) {
            completedLessonIds = Set(saved)
        }
        if let data = d.data(forKey: kRecentKey),
           let decoded = try? JSONDecoder().decode([RecentLessonEntry].self, from: data) {
            recentLessons = decoded
        }
        if let rawApp = d.string(forKey: kAppearanceKey),
           let parsed = AppAppearance(rawValue: rawApp) {
            appearance = parsed
        }
        if let savedLesson = d.string(forKey: kCurrentLessonKey),
           let lesson = allLessons.first(where: { $0.id == savedLesson }) {
            currentLessonId = lesson.id
            let savedStep = d.integer(forKey: kCurrentStepKey)
            currentStepIndex = max(0, min(savedStep, lesson.steps.count - 1))
            expandedChapterIds = [lesson.chapterId]
        }
    }
}
