import Foundation

/// Строки, которых нет в таблицах Mac-версии. Ключ — русский текст, значение — английский
/// (он показывается для всех языков, кроме русского).
let phoneStrings: [String: String] = [
    "За iPhone": "On iPhone",
    "Разблокировок": "Pickups",
    "Всего за период": "Total",
    "Время за iPhone по дням": "iPhone time by day",
    "Демо-режим": "Demo mode",
    "Цифры и приложения на экранах сгенерированы, чтобы проверить оформление. iOS не позволяет обычному приложению считать время в других приложениях.":
        "Numbers and apps on these screens are generated to preview the design. iOS doesn't let a regular app measure time spent in other apps.",
    "Тема, язык и цель сохраняются на этом устройстве": "Theme, language and goal are saved on this device",
    "Мин": "min",
]

/// Как tr(), но сначала смотрит в строки iPhone-версии.
func ptr(_ key: String, _ args: CVarArg...) -> String {
    var s = key
    if Lang.current != "ru" {
        s = phoneStrings[key] ?? translations[Lang.current]?[key] ?? translations["en"]?[key] ?? key
    }
    return args.isEmpty ? s : String(format: s, arguments: args)
}
