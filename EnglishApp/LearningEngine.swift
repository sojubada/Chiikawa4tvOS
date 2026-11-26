import Foundation

enum LearningCategory: String, CaseIterable, Codable, Identifiable {
    case days = "Days"
    case months = "Months"
    case school = "School"
    case feelings = "Feelings"
    case daily = "Daily & Fun"
    case nature = "Nature"

    var id: String { rawValue }

    var badgeEmoji: String {
        switch self {
        case .days: return "📅"
        case .months: return "🗓️"
        case .school: return "🎒"
        case .feelings: return "💖"
        case .daily: return "🎀"
        case .nature: return "🌈"
        }
    }
}

enum StudyFocusMode: String, CaseIterable, Codable {
    case smartMix = "Smart Mix"
    case calendarBoost = "Days & Months"
    case everydayWords = "Daily Words"

    var next: StudyFocusMode {
        switch self {
        case .smartMix: return .calendarBoost
        case .calendarBoost: return .everydayWords
        case .everydayWords: return .smartMix
        }
    }
}

struct VocabItem: Identifiable, Hashable {
    let id: String
    let category: LearningCategory
    let answer: String
    let prompt: String
    let hint: String
    let exampleSentence: String
    let distractors: [String]
}

struct ItemProgress: Codable {
    var masteryLevel: Int = 0      // 0 (new) to 5 (mastered)
    var correctCount: Int = 0
    var wrongCount: Int = 0
    var lastTurnSeen: Int = -100
    var needsImmediateReview: Bool = false
}

struct ActiveQuiz: Identifiable {
    let id = UUID()
    let item: VocabItem
    let choices: [String]
}

/// Adaptive Spaced-Repetition & Calendar-Priority Learning Algorithm for 9-10 year old learners
final class LearningEngine {
    static let curriculum: [VocabItem] = [
        // ============================================================
        // 1. DAYS OF THE WEEK (7 Core Items — High Priority)
        // ============================================================
        VocabItem(
            id: "day_mon", category: .days, answer: "Monday",
            prompt: "Which day is the first school day after Sunday?",
            hint: "Starts with M! Sun-day, then ___!",
            exampleSentence: "Monday is a fresh new start for school!",
            distractors: ["Tuesday", "Wednesday", "Friday"]
        ),
        VocabItem(
            id: "day_tue", category: .days, answer: "Tuesday",
            prompt: "What day comes right after Monday?",
            hint: "Think of TWO -> Tue-sday!",
            exampleSentence: "On Tuesday, I love drawing in my notebook.",
            distractors: ["Thursday", "Monday", "Saturday"]
        ),
        VocabItem(
            id: "day_wed", category: .days, answer: "Wednesday",
            prompt: "What day is right in the middle, between Tuesday and Thursday?",
            hint: "Spelled Wed-nes-day, right in the middle of the week!",
            exampleSentence: "Wednesday is the middle day of our school week!",
            distractors: ["Tuesday", "Thursday", "Sunday"]
        ),
        VocabItem(
            id: "day_thu", category: .days, answer: "Thursday",
            prompt: "What day comes right before Friday?",
            hint: "Starts with Th! Right after Wednesday.",
            exampleSentence: "Thursday comes right before fun Friday!",
            distractors: ["Tuesday", "Wednesday", "Saturday"]
        ),
        VocabItem(
            id: "day_fri", category: .days, answer: "Friday",
            prompt: "Which school day comes right before the weekend?",
            hint: "Starts with F! Yay, it is ___!",
            exampleSentence: "Friday afternoon feels so cheerful and bright!",
            distractors: ["Thursday", "Monday", "Sunday"]
        ),
        VocabItem(
            id: "day_sat", category: .days, answer: "Saturday",
            prompt: "Which day is the first day of the weekend?",
            hint: "Comes right after Friday!",
            exampleSentence: "On Saturday, we can eat sweet pancakes!",
            distractors: ["Sunday", "Friday", "Tuesday"]
        ),
        VocabItem(
            id: "day_sun", category: .days, answer: "Sunday",
            prompt: "Saturday and ___ make the two weekend days!",
            hint: "Named after the bright Sun!",
            exampleSentence: "Sunday is a cozy day to rest with friends.",
            distractors: ["Monday", "Saturday", "Wednesday"]
        ),

        // ============================================================
        // 2. MONTHS OF THE YEAR (12 Core Items — High Priority)
        // ============================================================
        VocabItem(
            id: "mon_jan", category: .months, answer: "January",
            prompt: "Which month is the 1st month of a brand new year?",
            hint: "Month #1! Starts with J.",
            exampleSentence: "Happy New Year! January is the first month.",
            distractors: ["February", "June", "July"]
        ),
        VocabItem(
            id: "mon_feb", category: .months, answer: "February",
            prompt: "Which short month is the 2nd month of the year?",
            hint: "Month #2! Valentine's Day is in this month.",
            exampleSentence: "February is the second month and has 28 days.",
            distractors: ["January", "March", "April"]
        ),
        VocabItem(
            id: "mon_mar", category: .months, answer: "March",
            prompt: "Which month is the 3rd month, when spring begins?",
            hint: "Month #3! Starts with M.",
            exampleSentence: "In March, warm spring breezes begin to blow!",
            distractors: ["May", "April", "February"]
        ),
        VocabItem(
            id: "mon_apr", category: .months, answer: "April",
            prompt: "What is the 4th month, right after March?",
            hint: "Month #4! Cherry blossoms bloom in ___.",
            exampleSentence: "April showers bring pretty spring flowers!",
            distractors: ["August", "March", "May"]
        ),
        VocabItem(
            id: "mon_may", category: .months, answer: "May",
            prompt: "Which short 3-letter month is the 5th month of the year?",
            hint: "Month #5! Children's Day is in ___.",
            exampleSentence: "May is full of sunshine and happy picnics!",
            distractors: ["March", "June", "April"]
        ),
        VocabItem(
            id: "mon_jun", category: .months, answer: "June",
            prompt: "What is the 6th month, right between May and July?",
            hint: "Month #6! Starts with Jun-.",
            exampleSentence: "June is the sixth month and early summer starts!",
            distractors: ["July", "January", "May"]
        ),
        VocabItem(
            id: "mon_jul", category: .months, answer: "July",
            prompt: "What is the 7th month, right after June?",
            hint: "Month #7! Hot summer days in ___.",
            exampleSentence: "In July, we drink cool lemonade in the sun!",
            distractors: ["June", "August", "January"]
        ),
        VocabItem(
            id: "mon_aug", category: .months, answer: "August",
            prompt: "Which month is the 8th month, right before September?",
            hint: "Month #8! Starts with Au-.",
            exampleSentence: "August is a great month for summer adventures!",
            distractors: ["April", "July", "October"]
        ),
        VocabItem(
            id: "mon_sep", category: .months, answer: "September",
            prompt: "Which month is the 9th month, when autumn starts?",
            hint: "Month #9! Starts with Sep-.",
            exampleSentence: "In September, the autumn sky turns crisp and blue.",
            distractors: ["November", "December", "August"]
        ),
        VocabItem(
            id: "mon_oct", category: .months, answer: "October",
            prompt: "Which month is the 10th month, famous for Halloween?",
            hint: "Month #10! Starts with Oct- (like octopus!).",
            exampleSentence: "October has colorful leaves and fun costumes!",
            distractors: ["September", "November", "August"]
        ),
        VocabItem(
            id: "mon_nov", category: .months, answer: "November",
            prompt: "What is the 11th month, right before December?",
            hint: "Month #11! Starts with Nov-.",
            exampleSentence: "November feels cozy with warm sweaters and cocoa.",
            distractors: ["October", "September", "December"]
        ),
        VocabItem(
            id: "mon_dec", category: .months, answer: "December",
            prompt: "Which month is the 12th and last month of the year?",
            hint: "Month #12! Christmas and snowflakes!",
            exampleSentence: "December is the last month of the year!",
            distractors: ["November", "January", "October"]
        ),

        // ============================================================
        // 3. SCHOOL & STUDY (9-10 yr old essentials)
        // ============================================================
        VocabItem(
            id: "sch_library", category: .school, answer: "library",
            prompt: "A quiet place filled with many books you can borrow!",
            hint: "You read storybooks here.",
            exampleSentence: "I found a magical storybook at the library!",
            distractors: ["kitchen", "playground", "bakery"]
        ),
        VocabItem(
            id: "sch_backpack", category: .school, answer: "backpack",
            prompt: "The bag you wear on your shoulders to carry books to school!",
            hint: "You wear it on your back!",
            exampleSentence: "My pink backpack is ready for school!",
            distractors: ["umbrella", "blanket", "suitcase"]
        ),
        VocabItem(
            id: "sch_notebook", category: .school, answer: "notebook",
            prompt: "A book with lined or blank pages for writing and drawing!",
            hint: "Note + book!",
            exampleSentence: "I wrote three new English words in my notebook.",
            distractors: ["calendar", "magazine", "postcard"]
        ),
        VocabItem(
            id: "sch_recess", category: .school, answer: "recess",
            prompt: "The fun break time at school when kids go outside to play!",
            hint: "Playtime between classes!",
            exampleSentence: "Let's jump rope together during recess!",
            distractors: ["homework", "science", "museum"]
        ),
        VocabItem(
            id: "sch_science", category: .school, answer: "science",
            prompt: "The school subject where we learn about plants, stars, and experiments!",
            hint: "Starts with Sc-!",
            exampleSentence: "Science class is super exciting today!",
            distractors: ["history", "music", "gym"]
        ),
        VocabItem(
            id: "sch_homework", category: .school, answer: "homework",
            prompt: "School practice work that you finish at home!",
            hint: "Home + work!",
            exampleSentence: "I finished my homework before dinner!",
            distractors: ["vacation", "festival", "concert"]
        ),

        // ============================================================
        // 4. FEELINGS & PERSONALITY (Expressive adjectives)
        // ============================================================
        VocabItem(
            id: "feel_curious", category: .feelings, answer: "curious",
            prompt: "When you really want to know and explore something new, you feel ___!",
            hint: "Asking lots of 'Why?' questions!",
            exampleSentence: "Chiikawa is curious about the shiny star.",
            distractors: ["sleepy", "hungry", "noisy"]
        ),
        VocabItem(
            id: "feel_brave", category: .feelings, answer: "brave",
            prompt: "When you try something scary and do not give up, you are ___!",
            hint: "Like a hero with courage!",
            exampleSentence: "You are so brave to speak English out loud!",
            distractors: ["shy", "tired", "tiny"]
        ),
        VocabItem(
            id: "feel_cheerful", category: .feelings, answer: "cheerful",
            prompt: "Full of happy smiles and bright energy!",
            hint: "Cheer + ful!",
            exampleSentence: "Hachiware has a warm and cheerful smile.",
            distractors: ["gloomy", "grumpy", "sleepy"]
        ),
        VocabItem(
            id: "feel_proud", category: .feelings, answer: "proud",
            prompt: "The great feeling you get when you work hard and succeed!",
            hint: "Starts with Pr-! 'I am ___ of you!'",
            exampleSentence: "I am so proud of you for learning new words!",
            distractors: ["bored", "dizzy", "cold"]
        ),
        VocabItem(
            id: "feel_gentle", category: .feelings, answer: "gentle",
            prompt: "Being very soft, kind, and careful with friends or pets!",
            hint: "Soft like a bunny's fur!",
            exampleSentence: "Please use gentle hands when petting Chiikawa.",
            distractors: ["loud", "rough", "wild"]
        ),
        VocabItem(
            id: "feel_excited", category: .feelings, answer: "excited",
            prompt: "Feeling super happy and unable to wait for something fun!",
            hint: "Like the night before a birthday!",
            exampleSentence: "I am so excited for our weekend trip!",
            distractors: ["worried", "quiet", "slow"]
        ),

        // ============================================================
        // 5. DAILY LIFE, HOBBIES & TREATS
        // ============================================================
        VocabItem(
            id: "day_diary", category: .daily, answer: "diary",
            prompt: "A special little book where you write about your day and secrets!",
            hint: "Starts with 'Dear ___,'!",
            exampleSentence: "I write happy memories in my secret diary.",
            distractors: ["dictionary", "ticket", "menu"]
        ),
        VocabItem(
            id: "day_bracelet", category: .daily, answer: "bracelet",
            prompt: "Pretty jewelry made of beads or ribbons that you wear on your wrist!",
            hint: "Worn around your wrist!",
            exampleSentence: "She made a cute beaded bracelet for her friend.",
            distractors: ["necklace", "earring", "helmet"]
        ),
        VocabItem(
            id: "day_ribbon", category: .daily, answer: "ribbon",
            prompt: "A soft colorful strip tied into a cute bow on hair or gifts!",
            hint: "Tied in a pretty bow!",
            exampleSentence: "That pink ribbon looks adorable on the gift box.",
            distractors: ["button", "zipper", "pocket"]
        ),
        VocabItem(
            id: "day_melody", category: .daily, answer: "melody",
            prompt: "A sweet tune of musical notes that you can hum or sing!",
            hint: "Starts with M! A pretty song tune.",
            exampleSentence: "Listen to that sweet melody from the music box!",
            distractors: ["riddle", "shadow", "recipe"]
        ),
        VocabItem(
            id: "day_puzzle", category: .daily, answer: "puzzle",
            prompt: "A fun game where you fit many small pieces together to make a picture!",
            hint: "Jigsaw ___!",
            exampleSentence: "We finished a 100-piece puzzle together!",
            distractors: ["balloon", "cushion", "candle"]
        ),
        VocabItem(
            id: "day_pancake", category: .daily, answer: "pancake",
            prompt: "A fluffy round breakfast cake topped with syrup and berries!",
            hint: "Pan + cake!",
            exampleSentence: "Warm pancakes with honey smell amazing!",
            distractors: ["sandwich", "pretzel", "noodle"]
        ),

        // ============================================================
        // 6. NATURE & WEATHER
        // ============================================================
        VocabItem(
            id: "nat_rainbow", category: .nature, answer: "rainbow",
            prompt: "A colorful arch with seven colors that appears after the rain!",
            hint: "Rain + bow!",
            exampleSentence: "Look up! A bright rainbow is in the sky!",
            distractors: ["thunder", "puddle", "volcano"]
        ),
        VocabItem(
            id: "nat_butterfly", category: .nature, answer: "butterfly",
            prompt: "A pretty insect with colorful wings that dances around flowers!",
            hint: "Butter + fly!",
            exampleSentence: "A yellow butterfly landed gently on the flower.",
            distractors: ["ladybug", "squirrel", "dolphin"]
        ),
        VocabItem(
            id: "nat_breeze", category: .nature, answer: "breeze",
            prompt: "A soft, cool, and gentle wind on a nice day!",
            hint: "Gentler than a storm!",
            exampleSentence: "A cool spring breeze feels wonderful!",
            distractors: ["blizzard", "earthquake", "icicle"]
        ),
        VocabItem(
            id: "nat_snowflake", category: .nature, answer: "snowflake",
            prompt: "A tiny, lacy crystal of white snow that falls in winter!",
            hint: "Snow + flake!",
            exampleSentence: "Every single snowflake has its own pretty shape.",
            distractors: ["raindrop", "sunbeam", "pebble"]
        ),
        VocabItem(
            id: "nat_sunshine", category: .nature, answer: "sunshine",
            prompt: "Warm, golden light shining down from the bright sun!",
            hint: "Sun + shine!",
            exampleSentence: "Morning sunshine makes the garden sparkle!",
            distractors: ["moonlight", "fog", "frost"]
        ),
        VocabItem(
            id: "nat_garden", category: .nature, answer: "garden",
            prompt: "A pretty yard where flowers, herbs, and strawberries grow!",
            hint: "Starts with G! Full of blooming flowers.",
            exampleSentence: "Let's water the sweet strawberries in the garden!",
            distractors: ["desert", "subway", "harbor"]
        )
    ]

    /// Picks the next quiz item using weighted spaced repetition:
    /// - Prioritizes Days & Months (2.4x boost until mastered)
    /// - Prioritizes missed items (`needsImmediateReview` -> 5.0x boost)
    /// - Applies recency cooldown so the same item doesn't repeat back-to-back
    static func pickNextQuiz(
        progressMap: [String: ItemProgress],
        currentTurn: Int,
        focusMode: StudyFocusMode
    ) -> ActiveQuiz {
        let pool: [VocabItem]
        switch focusMode {
        case .smartMix:
            pool = curriculum
        case .calendarBoost:
            pool = curriculum.filter { $0.category == .days || $0.category == .months }
        case .everydayWords:
            pool = curriculum.filter { $0.category != .days && $0.category != .months }
        }

        var weighted: [(VocabItem, Double)] = []
        var totalWeight = 0.0

        for item in pool {
            let p = progressMap[item.id] ?? ItemProgress()
            var weight = 10.0

            // Mastery gap: lower mastery = higher probability
            weight += Double(max(0, 5 - p.masteryLevel)) * 4.0

            // Mistakes boost
            weight += Double(p.wrongCount) * 5.0

            // Days & Months extra priority in Smart Mix
            if focusMode == .smartMix && (item.category == .days || item.category == .months) && p.masteryLevel < 4 {
                weight *= 2.4
            }

            // Immediate reinforcement if missed recently (wait at least 1 turn)
            let turnsAgo = currentTurn - p.lastTurnSeen
            if p.needsImmediateReview && turnsAgo >= 1 {
                weight *= 4.5
            } else if turnsAgo <= 2 {
                // Cooldown for recently seen items
                weight *= 0.12
            }

            weighted.append((item, weight))
            totalWeight += weight
        }

        let roll = Double.random(in: 0..<max(0.01, totalWeight))
        var running = 0.0
        var chosen = pool[0]
        for (item, w) in weighted {
            running += w
            if roll <= running {
                chosen = item
                break
            }
        }

        let options = ([chosen.answer] + chosen.distractors.prefix(3)).shuffled()
        return ActiveQuiz(item: chosen, choices: options)
    }

    static func calendarMasteryPercent(progressMap: [String: ItemProgress]) -> Int {
        let calItems = curriculum.filter { $0.category == .days || $0.category == .months }
        let maxPoints = calItems.count * 5
        let earned = calItems.reduce(0) { sum, item in
            sum + min(5, progressMap[item.id]?.masteryLevel ?? 0)
        }
        guard maxPoints > 0 else { return 0 }
        return Int((Double(earned) / Double(maxPoints)) * 100.0)
    }

    static func totalMasteredCount(progressMap: [String: ItemProgress]) -> Int {
        curriculum.filter { (progressMap[$0.id]?.masteryLevel ?? 0) >= 3 }.count
    }

    static func randomAmbientSentence(character: PetCharacter) -> String {
        let dayName = Calendar.current.weekdaySymbols[Calendar.current.component(.weekday, from: Date()) - 1]
        let monthName = Calendar.current.monthSymbols[Calendar.current.component(.month, from: Date()) - 1]
        let samples = [
            "Today is \(dayName)! What a cheerful day!",
            "We are in \(monthName) right now! Can you spell it?",
            "Monday, Tuesday, Wednesday... I love practicing days!",
            "January, February, March... Let's learn all 12 months!",
            "You are so brave and curious today!",
            "Let's take a gentle walk in the garden!",
            "Look! I think I saw a yellow butterfly!",
            "I wrote a secret wish in my diary today!"
        ]
        return samples.randomElement() ?? character.englishCatchphrase
    }
}
