import SwiftUI
import Charts

func fmt(_ s: Double) -> String {
    let m = Int(s) / 60
    return m >= 60 ? tr("%ld ч %ld мин", m / 60, m % 60) : tr("%ld мин", m)
}

// MARK: Вкладки

enum PhoneTab: String, CaseIterable, Identifiable {
    case overview = "Обзор", apps = "Приложения", focus = "Фокус", history = "История", settings = "Настройки"
    var id: String { rawValue }
    var title: String { tr(rawValue) }
    var icon: String {
        switch self {
        case .overview: return "chart.pie.fill"
        case .apps: return "square.grid.2x2.fill"
        case .focus: return "lock.shield.fill"
        case .history: return "calendar"
        case .settings: return "gearshape.fill"
        }
    }
    var tint: Color {
        switch self {
        case .overview: return Theme.blue
        case .apps: return Theme.violet
        case .focus: return .orange
        case .history: return .green
        case .settings: return .gray
        }
    }
}

struct PageHeader: View {
    let tab: PhoneTab
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: tab.icon).font(.system(size: 18, weight: .bold)).foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(tab.tint.gradient, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                .shadow(color: tab.tint.opacity(0.45), radius: 10, y: 5)
            Text(tab.title).font(.system(size: 30, weight: .bold, design: .rounded))
            Spacer()
        }
    }
}

/// Плавающая нижняя панель вкладок в стеклянном стиле.
struct FloatingTabBar: View {
    @Binding var tab: PhoneTab
    @Namespace private var ns

    var body: some View {
        HStack(spacing: 2) {
            ForEach(PhoneTab.allCases) { item in
                TabBarItem(item: item, selected: tab == item, ns: ns) {
                    withAnimation(.snappy(duration: 0.3)) { tab = item }
                }
            }
        }
        .padding(.horizontal, 6).padding(.vertical, 8)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .glass(radius: 28)
        .padding(.horizontal, 14).padding(.bottom, 4)
    }
}

private struct TabBarItem: View {
    let item: PhoneTab
    let selected: Bool
    let ns: Namespace.ID
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: item.icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(selected ? Color.white : item.tint)
                    .frame(width: 44, height: 30)
                    .background {
                        if selected {
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .fill(item.tint.gradient)
                                .shadow(color: item.tint.opacity(0.45), radius: 6, y: 3)
                                .matchedGeometryEffect(id: "sel", in: ns)
                        } else {
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .fill(item.tint.opacity(0.12))
                        }
                    }
                Text(item.title)
                    .font(.system(size: 10, weight: selected ? .semibold : .medium, design: .rounded))
                    .foregroundStyle(selected ? Color.primary : Color.secondary)
                    .lineLimit(1).minimumScaleFactor(0.6)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: Карточки

struct Card<C: View>: View {
    let title: String?
    let content: C
    init(_ title: String? = nil, @ViewBuilder content: () -> C) { self.title = title; self.content = content() }
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let title { Text(title).font(.system(size: 16, weight: .semibold, design: .rounded)) }
            content
        }
        .padding(18).frame(maxWidth: .infinity, alignment: .leading)
        .glass()
    }
}

struct StatCard: View {
    var icon = "circle.fill"
    var tint = Color.blue
    let title: String, value: String
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(systemName: icon).font(.system(size: 58, weight: .bold)).foregroundStyle(tint.opacity(0.13))
                .rotationEffect(.degrees(-8)).offset(x: 12, y: -6)
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: icon).font(.system(size: 15, weight: .bold)).foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(tint.gradient, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .shadow(color: tint.opacity(0.45), radius: 8, y: 4)
                VStack(alignment: .leading, spacing: 2) {
                    Text(value).font(.system(size: 26, weight: .bold, design: .rounded)).monospacedDigit()
                        .lineLimit(1).minimumScaleFactor(0.6)
                    Text(title).font(.system(size: 12, weight: .medium)).foregroundStyle(.secondary).lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .glass()
    }
}

struct GoalRing: View {
    let progress: Double, label: String, sub: String
    var size: CGFloat = 150
    var line: CGFloat = 14
    var onDark = false
    var body: some View {
        ZStack {
            Circle().stroke(onDark ? Color.white.opacity(0.22) : Color.primary.opacity(0.09), lineWidth: line)
            Circle().trim(from: 0, to: min(max(progress, 0.001), 1))
                .stroke(onDark ? AnyShapeStyle(Color.white)
                               : AnyShapeStyle(LinearGradient(colors: [Theme.mint, Theme.blue, Theme.violet], startPoint: .top, endPoint: .bottom)),
                        style: StrokeStyle(lineWidth: line, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: (onDark ? Color.white : Theme.blue).opacity(0.45), radius: line / 2)
            if !label.isEmpty || !sub.isEmpty {
                VStack(spacing: 2) {
                    Text(label).font(.system(size: size * 0.2, weight: .bold, design: .rounded))
                        .foregroundStyle(onDark ? Color.white : Color.primary)
                    if !sub.isEmpty { Text(sub).font(.caption).foregroundStyle(.secondary) }
                }
            }
        }
        .padding(line / 2)
        .frame(width: size, height: size)
        .animation(.smooth, value: progress)
    }
}

struct Hero: View {
    @EnvironmentObject var t: PhoneStore

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 0..<5: return tr("Доброй ночи")
        case 5..<12: return tr("Доброе утро")
        case 12..<18: return tr("Добрый день")
        default: return tr("Добрый вечер")
        }
    }

    var body: some View {
        let prod = t.productiveToday
        let goal = Double(t.goalMinutes * 60)
        let p = min(prod / max(goal, 1), 1)
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting).font(.system(size: 21, weight: .bold, design: .rounded)).foregroundStyle(.white)
                    .lineLimit(1).minimumScaleFactor(0.7)
                Text(Date.now, format: .dateTime.weekday(.wide).day().month(.wide))
                    .font(.system(size: 12)).foregroundStyle(.white.opacity(0.7)).lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 6)
                Text(fmt(t.total)).font(.system(size: 38, weight: .bold, design: .rounded)).foregroundStyle(.white)
                    .lineLimit(1).minimumScaleFactor(0.5)
                Text(ptr("За iPhone")).font(.system(size: 14, weight: .medium)).foregroundStyle(.white.opacity(0.8))
                Spacer(minLength: 10)
                focusControl
            }
            Spacer(minLength: 0)
            VStack(spacing: 8) {
                Text(tr("Цель на день")).font(.system(size: 12, weight: .semibold)).foregroundStyle(.white.opacity(0.8))
                GoalRing(progress: p, label: "\(Int(p * 100))%", sub: "", size: 112, line: 12, onDark: true)
                Text(prod >= goal ? tr("Цель выполнена") : tr("Осталось %@", fmt(goal - prod)))
                    .font(.system(size: 11, weight: .medium)).foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center).lineLimit(2).frame(width: 112)
            }
        }
        .padding(20).frame(height: 232)
        .background {
            ZStack {
                Rectangle().fill(Theme.brand)
                Circle().fill(Color.white.opacity(0.10)).frame(width: 240).offset(x: 130, y: -100)
                Circle().fill(Color.white.opacity(0.07)).frame(width: 170).offset(x: -100, y: 120)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(Color.white.opacity(0.25)))
        .shadow(color: Theme.violet.opacity(0.40), radius: 26, y: 14)
    }

    @ViewBuilder private var focusControl: some View {
        if let end = t.focusEnd {
            HStack(spacing: 8) {
                Image(systemName: "lock.fill")
                Text(end, style: .timer).monospacedDigit()
                Button(tr("Стоп")) { t.stopFocus() }
                    .buttonStyle(PillButtonStyle(tint: AnyShapeStyle(Color.white), foreground: Theme.violet))
            }
            .font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundStyle(.white)
        } else {
            Button(tr("Фокус 25 мин")) { t.startFocus(25) }
                .buttonStyle(PillButtonStyle(tint: AnyShapeStyle(Color.white), foreground: Theme.violet))
        }
    }
}

struct CategoryDonut: View {
    let data: [CatSlice]
    var body: some View {
        if data.isEmpty {
            Text(tr("Пока нет данных")).foregroundStyle(.secondary)
        } else {
            HStack(spacing: 16) {
                Chart(data) {
                    SectorMark(angle: .value("Time", $0.secs), innerRadius: .ratio(0.62), angularInset: 2)
                        .foregroundStyle($0.cat.color.gradient).cornerRadius(5)
                }
                .frame(width: 116, height: 116)
                VStack(alignment: .leading, spacing: 7) {
                    ForEach(Array(data.prefix(5))) { d in
                        HStack(spacing: 8) {
                            Circle().fill(d.cat.color.gradient).frame(width: 9, height: 9)
                            Text(d.cat.title).lineLimit(1)
                            Spacer(minLength: 4)
                            Text(fmt(d.secs)).foregroundStyle(.secondary).monospacedDigit().lineLimit(1)
                        }
                        .font(.footnote)
                    }
                }
            }
        }
    }
}

// MARK: Приложения

struct AppTile: View {
    let app: DemoApp
    var size: CGFloat = 36
    var body: some View {
        Image(systemName: app.symbol)
            .font(.system(size: size * 0.45, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(app.tint.gradient, in: RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
            .shadow(color: app.tint.opacity(0.35), radius: 4, y: 2)
    }
}

struct AppRow: View {
    @EnvironmentObject var t: PhoneStore
    let s: AppStat
    var share: Double? = nil
    var showPicker = true

    var body: some View {
        let cat = t.category(s.app)
        HStack(spacing: 12) {
            AppTile(app: s.app)
            VStack(alignment: .leading, spacing: 5) {
                Text(s.app.name).lineLimit(1)
                if let share {
                    Capsule().fill(Color.primary.opacity(0.07)).frame(height: 5)
                        .overlay(alignment: .leading) {
                            GeometryReader { g in
                                Capsule().fill(cat.color.gradient).frame(width: max(g.size.width * share, 5))
                            }
                        }
                }
            }
            Spacer(minLength: 8)
            Text(fmt(s.secs)).font(.callout).foregroundStyle(.secondary).monospacedDigit().lineLimit(1)
            if showPicker {
                Menu {
                    Picker("", selection: Binding(get: { t.category(s.app) }, set: { t.setCategory(s.app, $0) })) {
                        ForEach(Category.allCases) { c in
                            Label(c.title, systemImage: c.symbol).tag(c)
                        }
                    }
                } label: {
                    Image(systemName: cat.symbol).font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(cat.color)
                        .frame(width: 32, height: 32)
                        .background(cat.color.opacity(0.15), in: Circle())
                }
            }
        }
    }
}

// MARK: Настройки

/// Строка настроек: цветной значок, название с пояснением и элемент управления справа.
struct SettingRow<Trailing: View>: View {
    let icon: String, tint: Color, title: String, subtitle: String?
    let trailing: Trailing
    init(icon: String, tint: Color, title: String, subtitle: String? = nil, @ViewBuilder trailing: () -> Trailing) {
        self.icon = icon; self.tint = tint; self.title = title; self.subtitle = subtitle; self.trailing = trailing()
    }
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(tint.gradient, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                if let subtitle {
                    Text(subtitle).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            trailing
        }
    }
}

/// Крупная плитка выбора (тема оформления).
struct ChoiceTile: View {
    let value: String, title: String, symbol: String
    @Binding var selection: String
    var body: some View {
        let on = selection == value
        Button { withAnimation(.smooth) { selection = value } } label: {
            VStack(spacing: 8) {
                Image(systemName: symbol).font(.title2)
                Text(title).font(.footnote.weight(on ? .semibold : .regular)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(on ? Theme.violet : Color.primary)
            .frame(maxWidth: .infinity).padding(.vertical, 16)
            .background(on ? Theme.violet.opacity(0.14) : Color.primary.opacity(0.04),
                        in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(on ? AnyShapeStyle(Theme.brand) : AnyShapeStyle(Color.primary.opacity(0.06)), lineWidth: on ? 2 : 1))
        }
        .buttonStyle(PressableStyle())
    }
}

/// Плитка выбора языка.
struct LangTile: View {
    let title: String, badge: String
    var symbol: String?
    let selected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Group {
                    if let symbol { Image(systemName: symbol).font(.system(size: 14, weight: .bold)) }
                    else { Text(badge).font(.system(size: 13, weight: .bold, design: .rounded)) }
                }
                .foregroundStyle(selected ? Color.white : Color.primary)
                .frame(width: 32, height: 32)
                .background(selected ? AnyShapeStyle(Theme.brand) : AnyShapeStyle(Color.primary.opacity(0.08)),
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                Text(title).font(.system(size: 14, weight: selected ? .semibold : .regular))
                    .lineLimit(1).minimumScaleFactor(0.75)
                Spacer(minLength: 0)
                if selected { Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.violet) }
            }
            .padding(7)
            .background(selected ? Theme.violet.opacity(0.12) : Color.primary.opacity(0.04),
                        in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(selected ? AnyShapeStyle(Theme.brand) : AnyShapeStyle(Color.primary.opacity(0.06)), lineWidth: selected ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
    }
}
