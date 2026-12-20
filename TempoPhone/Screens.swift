import SwiftUI
import Charts

// MARK: Обзор

struct OverviewView: View {
    @EnvironmentObject var t: PhoneStore
    private let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        let total = t.total
        VStack(spacing: 16) {
            Hero()
            LazyVGrid(columns: cols, spacing: 12) {
                StatCard(icon: "clock.fill", tint: Theme.blue, title: ptr("За iPhone"), value: fmt(total))
                StatCard(icon: "bolt.fill", tint: .green, title: tr("Продуктивно"),
                         value: total > 0 ? "\(Int(t.productiveToday / total * 100))%" : "—")
                StatCard(icon: "flame.fill", tint: .orange, title: tr("Серия дней"), value: "\(t.streak())")
                StatCard(icon: "iphone.gen3", tint: Theme.violet, title: ptr("Разблокировок"), value: "\(t.pickups)")
            }
            Card(tr("Категории")) { CategoryDonut(data: t.categories(1)) }
            Card(tr("Топ приложений")) {
                let top = Array(t.apps(1).prefix(5))
                ForEach(top) { AppRow(s: $0, share: $0.secs / max(top.first?.secs ?? 1, 1), showPicker: false) }
            }
            Card(tr("Активность по часам")) {
                Chart(t.hourPoints()) {
                    BarMark(x: .value("Hour", $0.hour), y: .value("Minutes", $0.minutes))
                        .foregroundStyle(by: .value("Type", $0.kind.title))
                        .cornerRadius(3)
                }
                .chartForegroundStyleScale(domain: Productivity.allCases.map(\.title), range: Productivity.allCases.map(\.color))
                .chartXAxis { AxisMarks(values: [0, 6, 12, 18, 23]) }
                .frame(height: 180)
            }
        }
    }
}

// MARK: Приложения

struct AppsView: View {
    @EnvironmentObject var t: PhoneStore
    @State private var days = 1
    @State private var query = ""

    var body: some View {
        let list = t.apps(days).filter { query.isEmpty || $0.app.name.localizedCaseInsensitiveContains(query) }
        VStack(spacing: 16) {
            Picker("", selection: $days) {
                Text(tr("Сегодня")).tag(1)
                Text(tr("7 дней")).tag(7)
                Text(tr("30 дней")).tag(30)
            }
            .pickerStyle(.segmented).labelsHidden()

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField(tr("Поиск"), text: $query)
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                if !query.isEmpty {
                    Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) }
                        .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14).padding(.vertical, 11)
            .glass(radius: 14)

            Card(tr("Время по категориям")) {
                let cats = t.categories(days)
                if cats.isEmpty {
                    Text(tr("Пока нет данных")).foregroundStyle(.secondary)
                } else {
                    Chart(cats) {
                        BarMark(x: .value("Hours", $0.secs / 3600), y: .value("Category", $0.cat.title))
                            .foregroundStyle($0.cat.color.gradient).cornerRadius(6)
                    }
                    .frame(height: CGFloat(cats.count) * 34 + 20)
                }
            }

            Card(tr("Все приложения · категорию можно поменять")) {
                if list.isEmpty { Text(tr("Ничего не найдено")).foregroundStyle(.secondary) }
                ForEach(list) { AppRow(s: $0, share: $0.secs / max(list.first?.secs ?? 1, 1)) }
            }
        }
    }
}

// MARK: Фокус

struct FocusView: View {
    @EnvironmentObject var t: PhoneStore
    private let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        VStack(spacing: 16) {
            sessionCard
            rulesCard
            blockedCard
            suggestionsCard
        }
    }

    private var sessionCard: some View {
        Card(tr("Фокус-сессия")) {
            if let end = t.focusEnd {
                HStack(spacing: 16) {
                    Image(systemName: "lock.fill").font(.system(size: 22, weight: .bold)).foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.orange.gradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: .orange.opacity(0.5), radius: 10, y: 5)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tr("Фокус включён")).font(.headline)
                        Text(end, style: .timer).font(.system(size: 38, weight: .bold, design: .rounded)).monospacedDigit()
                    }
                    Spacer(minLength: 0)
                }
                Button(tr("Завершить")) { t.stopFocus() }
                    .buttonStyle(.bordered).controlSize(.large).frame(maxWidth: .infinity)
            } else {
                Text(tr("Выбери время: пока идёт сессия, Tempo не даёт открыть приложения из списка ниже."))
                    .font(.callout).foregroundStyle(.secondary)
                LazyVGrid(columns: cols, spacing: 12) {
                    ForEach([25, 50, 90, 120], id: \.self) { m in
                        DurationTile(minutes: m) { t.startFocus(m) }
                    }
                }
            }
            Text(tr("Остановлено попыток сегодня: %ld", t.blockedToday)).font(.caption).foregroundStyle(.secondary)
        }
    }

    private var rulesCard: some View {
        Card(tr("Правила")) {
            Toggle(tr("Блокировать всегда, а не только во время фокус-сессии"), isOn: $t.blockAlways)
                .tint(Theme.violet)
            Toggle(tr("Блокировать и всё, что Tempo считает отвлекающим"), isOn: $t.blockDistracting)
                .tint(Theme.violet)
        }
    }

    private var blockedCard: some View {
        Card(tr("Список блокировки")) {
            if t.blocked.isEmpty {
                Text(tr("Пока пусто. Добавь приложения, которые мешают.")).foregroundStyle(.secondary)
            }
            ForEach(t.blocked, id: \.self) { id in
                if let app = t.app(id) {
                    HStack(spacing: 12) {
                        AppTile(app: app, size: 32)
                        Text(app.name).lineLimit(1)
                        Spacer()
                        Button { withAnimation(.smooth) { t.removeBlocked(id) } } label: {
                            Image(systemName: "minus.circle.fill").font(.title3).foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            Menu {
                ForEach(PhoneStore.catalog.filter { !t.blocked.contains($0.id) }) { app in
                    Button(app.name) { withAnimation(.smooth) { t.addBlocked(app.id) } }
                }
            } label: {
                Label(tr("Добавить приложение"), systemImage: "plus.circle.fill")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.violet)
            }
        }
    }

    @ViewBuilder private var suggestionsCard: some View {
        let list = t.suggestions()
        if !list.isEmpty {
            Card(tr("Что отвлекало больше всего за 7 дней")) {
                ForEach(list) { s in
                    HStack(spacing: 12) {
                        AppTile(app: s.app, size: 32)
                        Text(s.app.name).lineLimit(1)
                        Spacer()
                        Text(fmt(s.secs)).font(.callout).foregroundStyle(.secondary).monospacedDigit().lineLimit(1)
                        Button(tr("Заблокировать")) { withAnimation(.smooth) { t.addBlocked(s.id) } }
                            .buttonStyle(.bordered).controlSize(.small)
                    }
                }
            }
        }
    }
}

private struct DurationTile: View {
    let minutes: Int
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: "bolt.fill").font(.system(size: 14, weight: .bold)).foregroundStyle(Theme.violet)
                Text(tr("%ld мин", minutes)).font(.system(size: 17, weight: .bold, design: .rounded))
            }
            .frame(maxWidth: .infinity).padding(.vertical, 18)
            .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Color.primary.opacity(0.06)))
        }
        .buttonStyle(PressableStyle())
    }
}

// MARK: История

struct HistoryView: View {
    @EnvironmentObject var t: PhoneStore
    @State private var days = 7
    private let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        let pts = t.series(days)
        let prod = pts.filter { $0.kind == .productive }
        let allHours = pts.map(\.hours).reduce(0, +)
        let prodHours = prod.map(\.hours).reduce(0, +)
        let best = prod.max { $0.hours < $1.hours }
        let bestText: String = {
            guard let b = best, b.hours > 0 else { return "—" }
            return b.day.formatted(.dateTime.day().month(.abbreviated).locale(Locale(identifier: Lang.current)))
        }()
        VStack(spacing: 16) {
            Picker("", selection: $days) {
                Text(tr("7 дней")).tag(7)
                Text(tr("30 дней")).tag(30)
            }
            .pickerStyle(.segmented).labelsHidden()

            LazyVGrid(columns: cols, spacing: 12) {
                StatCard(icon: "clock.fill", tint: Theme.blue, title: tr("В среднем в день"),
                         value: fmt(allHours / Double(days) * 3600))
                StatCard(icon: "bolt.fill", tint: .green, title: tr("Продуктивно в день"),
                         value: fmt(prodHours / Double(days) * 3600))
                StatCard(icon: "star.fill", tint: .yellow, title: tr("Лучший день"), value: bestText)
                StatCard(icon: "sum", tint: Theme.pink, title: ptr("Всего за период"), value: fmt(allHours * 3600))
            }

            Card(ptr("Время за iPhone по дням")) {
                Chart(pts) {
                    BarMark(x: .value("Day", $0.day, unit: .day), y: .value("Hours", $0.hours))
                        .foregroundStyle(by: .value("Type", $0.kind.title))
                        .cornerRadius(3)
                }
                .chartForegroundStyleScale(domain: Productivity.allCases.map(\.title), range: Productivity.allCases.map(\.color))
                .frame(height: 260)
            }
        }
    }
}

// MARK: Настройки

struct SettingsView: View {
    @EnvironmentObject var t: PhoneStore
    @AppStorage("theme") private var theme = "system"
    @AppStorage("lang") private var langSetting = "ru"
    private let langCols = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        VStack(spacing: 16) {
            Card(tr("Оформление")) {
                HStack(spacing: 10) {
                    ChoiceTile(value: "system", title: tr("Системная"), symbol: "circle.lefthalf.filled", selection: $theme)
                    ChoiceTile(value: "light", title: tr("Светлая"), symbol: "sun.max.fill", selection: $theme)
                    ChoiceTile(value: "dark", title: tr("Тёмная"), symbol: "moon.fill", selection: $theme)
                }
            }

            Card(tr("Язык")) {
                Text(tr("Применяется сразу, без перезапуска")).font(.caption).foregroundStyle(.secondary)
                LazyVGrid(columns: langCols, spacing: 10) {
                    ForEach(Lang.all) { l in
                        LangTile(title: l.native, badge: l.badge, symbol: nil, selected: langSetting == l.code) {
                            langSetting = l.code
                        }
                    }
                    LangTile(title: tr("Как в системе"), badge: "", symbol: "globe", selected: langSetting == "system") {
                        langSetting = "system"
                    }
                }
            }

            Card(tr("Цели и учёт")) {
                SettingRow(icon: "target", tint: .green, title: tr("Цель продуктивности"),
                           subtitle: tr("Сколько продуктивного времени в день считать успехом")) { EmptyView() }
                HStack {
                    Text(fmt(Double(t.goalMinutes * 60))).font(.system(size: 20, weight: .bold, design: .rounded)).monospacedDigit()
                    Spacer()
                    Stepper("", value: $t.goalMinutes, in: 30...720, step: 30).labelsHidden()
                }
            }

            Card(ptr("Демо-режим")) {
                SettingRow(icon: "info.circle.fill", tint: .blue, title: ptr("Демо-режим"),
                           subtitle: ptr("Цифры и приложения на экранах сгенерированы, чтобы проверить оформление. iOS не позволяет обычному приложению считать время в других приложениях.")) { EmptyView() }
            }

            Text(ptr("Тема, язык и цель сохраняются на этом устройстве"))
                .font(.caption).foregroundStyle(.tertiary).multilineTextAlignment(.center).frame(maxWidth: .infinity)
        }
    }
}

// MARK: Корень

struct RootView: View {
    @EnvironmentObject var t: PhoneStore
    @State private var tab: PhoneTab = .overview
    @AppStorage("lang") private var langSetting = "ru"

    @ViewBuilder private var page: some View {
        switch tab {
        case .overview: OverviewView()
        case .apps: AppsView()
        case .focus: FocusView()
        case .history: HistoryView()
        case .settings: SettingsView()
        }
    }

    private func applyLang() -> String {
        Lang.apply(langSetting)
        return Lang.current
    }

    var body: some View {
        let lang = applyLang()
        ZStack {
            AuroraBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    if tab != .overview { PageHeader(tab: tab) }
                    page
                }
                .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 16)
            }
            .id("\(tab.rawValue)-\(lang)")
            .transition(.opacity)
        }
        .animation(.easeOut(duration: 0.25), value: tab)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FloatingTabBar(tab: $tab).id(lang)
        }
        .environment(\.layoutDirection, Lang.isRTL ? .rightToLeft : .leftToRight)
        .environment(\.locale, Locale(identifier: lang))
    }
}
