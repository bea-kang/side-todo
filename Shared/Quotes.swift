import Foundation

struct DailyQuote: Hashable {
    let ko: String
    let en: String
}

enum Quotes {
    /// Same line all day, a different one each day. Works offline.
    static func forDay(_ key: String) -> DailyQuote {
        let days = Int(DayKey.date(from: key).timeIntervalSinceReferenceDate / 86_400)
        let index = ((days % all.count) + all.count) % all.count
        return all[index]
    }

    static let all: [DailyQuote] = [
        .init(ko: "오늘 한 걸음이면 충분해요.", en: "One step today is enough."),
        .init(ko: "완벽보다 시작이 먼저예요.", en: "Starting comes before perfect."),
        .init(ko: "천천히 가도 멈추지만 않으면 돼요.", en: "Slow is fine, as long as you keep going."),
        .init(ko: "어제보다 조금 나아졌다면 잘하고 있는 거예요.", en: "A little better than yesterday is doing well."),
        .init(ko: "작은 일을 끝내면 큰 일을 시작할 힘이 생겨요.", en: "Finishing small things gives you strength for big ones."),
        .init(ko: "오늘의 나에게 너무 엄격하지 않기로 해요.", en: "Go easy on yourself today."),
        .init(ko: "할 수 있는 만큼만, 대신 꾸준히.", en: "Only as much as you can, but every day."),
        .init(ko: "지금 이 순간에 집중하면 길이 보여요.", en: "Focus on this moment and the path shows up."),
        .init(ko: "쉬어가는 것도 계획의 일부예요.", en: "Rest is part of the plan too."),
        .init(ko: "오늘 지운 한 줄이 내일의 여유가 돼요.", en: "Every line you cross off today is room for tomorrow."),
        .init(ko: "생각보다 당신은 더 많은 걸 해내고 있어요.", en: "You are getting more done than you think."),
        .init(ko: "시작이 어렵다면 딱 5분만 해봐요.", en: "If starting is hard, try just five minutes."),
        .init(ko: "좋은 하루는 작은 선택들로 만들어져요.", en: "Good days are built from small choices."),
        .init(ko: "남이 아니라 어제의 나와 비교해요.", en: "Compare yourself to yesterday, not to others."),
        .init(ko: "오늘 못 한 일은 내일의 내가 도와줄 거예요.", en: "What you can't finish today, tomorrow's you will help with."),
        .init(ko: "꾸준함은 생각보다 힘이 세요.", en: "Consistency is stronger than it looks."),
        .init(ko: "한 번에 하나씩, 그게 제일 빨라요.", en: "One thing at a time is the fastest way."),
        .init(ko: "여기까지 온 나를 칭찬해요.", en: "Give yourself credit for getting this far."),
        .init(ko: "마음이 무거운 날엔 할 일을 가볍게 적어요.", en: "On heavy days, keep the list light."),
        .init(ko: "계획은 바뀌어도 괜찮아요. 방향만 기억해요.", en: "Plans can change. Just keep the direction."),
        .init(ko: "오늘의 작은 성공을 놓치지 마세요.", en: "Don't overlook today's small wins."),
        .init(ko: "잘하려는 마음보다 해보려는 마음이 먼저예요.", en: "Wanting to try comes before wanting to be good."),
        .init(ko: "지금 하는 일이 내일의 나를 만들어요.", en: "What you do now shapes tomorrow's you."),
        .init(ko: "숨 한 번 고르고 다시 시작해요.", en: "Take a breath and start again."),
        .init(ko: "느려도 괜찮아요. 내 속도로 가면 돼요.", en: "Slow is okay. Go at your own pace."),
        .init(ko: "끝낸 일 하나가 걱정 열 개보다 나아요.", en: "One finished task beats ten worries."),
        .init(ko: "할 일 목록은 짐이 아니라 지도예요.", en: "A todo list is a map, not a burden."),
        .init(ko: "집중은 하나를 고르는 데서 시작해요.", en: "Focus starts with choosing one thing."),
        .init(ko: "오늘 하루도 충분히 의미 있어요.", en: "Today matters, just as it is."),
        .init(ko: "작게 쪼개면 못 할 일이 없어요.", en: "Break it down small enough and anything is doable."),
        .init(ko: "실수는 다음 줄을 더 잘 쓰게 해줘요.", en: "Mistakes help you write the next line better."),
        .init(ko: "오늘 가장 중요한 일은 나를 돌보는 거예요.", en: "The most important task today is taking care of yourself."),
        .init(ko: "적어두는 순간 절반은 시작한 거예요.", en: "Writing it down is already half the start."),
        .init(ko: "오늘의 노력은 사라지지 않아요.", en: "Today's effort doesn't disappear."),
        .init(ko: "조금 늦어도 끝까지 가면 돼요.", en: "A little late is fine, as long as you finish."),
        .init(ko: "어려운 일은 아침에, 쉬운 일은 지칠 때.", en: "Hard things in the morning, easy things when you're tired."),
        .init(ko: "오늘은 오늘의 몫만 하면 돼요.", en: "Today only needs today's share."),
        .init(ko: "다 못 해도 괜찮아요. 시작한 게 중요해요.", en: "It's okay not to finish it all. Starting is what counts."),
        .init(ko: "가볍게 시작하면 멀리 갈 수 있어요.", en: "Start light and you can go far."),
        .init(ko: "당신의 하루를 응원해요.", en: "Rooting for your day.")
    ]
}
