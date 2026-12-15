#include <QChar>
#include <QHash>
#include <QString>
#include <QVarLengthArray>
#include <xkbcommon/xkbcommon-keysyms.h>
#include <xkbcommon/xkbcommon.h>

#define s QStringLiteral

// Creating these is expensive so just store one instance for everything
xkb_context* xkb_context_default = xkb_context_new(XKB_CONTEXT_NO_FLAGS);
xkb_keymap* xkb_keymap_default = xkb_keymap_new_from_names2(
    xkb_context_default, nullptr, XKB_KEYMAP_FORMAT_TEXT_V2, XKB_KEYMAP_COMPILE_NO_FLAGS);

xkb_keysym_t keysymFromName(const QString& name) {
    const QByteArray utf8 = name.toUtf8();
    return xkb_keysym_from_name(utf8.constData(), XKB_KEYSYM_NO_FLAGS);
}

// https://github.com/KDE/plasma-desktop/blob/51d14e21afdf5aed87900bfbcf78b80e6a5c3cbe/kcms/keyboard/tastenbrett/key.cpp#L36-L50
static QString xkbKeysymToUtf8(xkb_keysym_t keysym) {
    QVarLengthArray<char, 32> chars(32);
    Q_ASSERT(chars.size() >= 0); // ensure cast to size_t

    // xkb_keysym_to_utf8 return value _includes_ the ending NUL byte.
    const int size = xkb_keysym_to_utf8(keysym, chars.data(), static_cast<size_t>(chars.size()));
    // A non-empty string return would have a size of at least 1 byte + 1 ending NUL byte.
    if (size < 2) {
        return QString();
    }

    // Return as a QString without the ending NUL byte.
    return QString::fromUtf8(chars.constData(), size - 1);
}

QString xkb_getchar(const QString input) {
    if (input.length() == 1) {
        return input;
    }
    xkb_keysym_t keysym = keysymFromName(input);

    // https://github.com/KDE/plasma-desktop/blob/51d14e21afdf5aed87900bfbcf78b80e6a5c3cbe/kcms/keyboard/tastenbrett/key.cpp#L150-L162
    static QHash<unsigned long, char16_t> deadMap{
        { XKB_KEY_dead_grave, 0x0060 },
        { XKB_KEY_dead_acute, 0x00b4 },
        { XKB_KEY_dead_circumflex, 0x02c6 },
        { XKB_KEY_dead_tilde, 0x02dc },
        { XKB_KEY_dead_macron, 0x00af },
        { XKB_KEY_dead_breve, 0x02D8 },
        { XKB_KEY_dead_abovedot, 0x02D9 },
        { XKB_KEY_dead_diaeresis, 0x00A8 },
        { XKB_KEY_dead_abovering, 0x02DA },
        { XKB_KEY_dead_doubleacute, 0x02DD },
        { XKB_KEY_dead_caron, 0x02C7 },
        { XKB_KEY_dead_cedilla, 0x00B8 },
        { XKB_KEY_dead_ogonek, 0x02DB },
        { XKB_KEY_dead_iota, 0x0269 },
        { XKB_KEY_dead_voiced_sound, 0x309B },
        { XKB_KEY_dead_semivoiced_sound, 0x309C },
        { XKB_KEY_dead_belowdot, 0x0323 },
        { XKB_KEY_dead_hook, 0x0309 },
        { XKB_KEY_dead_horn, 0x031b },
        { XKB_KEY_dead_stroke, 0x0335 },
        { XKB_KEY_dead_abovecomma, 0x0312 },
        { XKB_KEY_dead_abovereversedcomma, 0x0314 },
        { XKB_KEY_dead_doublegrave, 0x030f },
        { XKB_KEY_dead_belowring, 0x0325 },
        { XKB_KEY_dead_belowmacron, 0x0331 },
        { XKB_KEY_dead_belowcircumflex, 0x032D },
        { XKB_KEY_dead_belowtilde, 0x0330 },
        { XKB_KEY_dead_belowbreve, 0x032e },
        { XKB_KEY_dead_belowdiaeresis, 0x0324 },
        { XKB_KEY_dead_invertedbreve, 0x0311 },
        { XKB_KEY_dead_belowcomma, 0x0326 },
        { XKB_KEY_dead_currency, 0x00A4 },
        { XKB_KEY_dead_a, 0x0061 },
        { XKB_KEY_dead_A, 0x0041 },
        { XKB_KEY_dead_e, 0x0065 },
        { XKB_KEY_dead_E, 0x0045 },
        { XKB_KEY_dead_i, 0x0069 },
        { XKB_KEY_dead_I, 0x0049 },
        { XKB_KEY_dead_o, 0x006f },
        { XKB_KEY_dead_O, 0x004f },
        { XKB_KEY_dead_u, 0x0075 },
        { XKB_KEY_dead_U, 0x0055 },
        { XKB_KEY_dead_small_schwa, 0x0259 },
        { XKB_KEY_dead_capital_schwa, 0x018F },
    };

    if (deadMap.contains(keysym)) {
        const QChar c(deadMap[keysym]);

        // Make sure non-spacing diacritics are rendered
        if (c.category() == QChar::Mark_NonSpacing || c.category() == QChar::Mark_Enclosing) {
            // FIXME: should really be NBSP, but it doesn't seem to
            // render properly, so use SPACE which is not recommended
            // since Unicode 4.1
            return QStringLiteral(" ") + c;
        } else {
            return c;
        }
    }

    QString str = xkbKeysymToUtf8(keysym);

    // X11 keys can be of the form "Control_L".
    // Split them so they are easier on the eyes.
    // But only do that on strings of 3 chars or more to not lose "_"
    if (str.size() > 2) {
        str.replace(QChar::fromLatin1('_'), QChar::fromLatin1(' '));
    }

    // Hide some prefixes
    for (const auto prefix : { QLatin1String("ISO "), QLatin1String("KP ") }) {
        if (str.startsWith(prefix)) {
            str = str.mid(prefix.length());
            break;
        }
    }

    if (input.startsWith(s("dead_"))) {
        return s("N/A");
    }

    return str;
}

xkb_keycode_t xkb_get_keycode(const QString keyname) {
    return xkb_keymap_key_by_name(xkb_keymap_default, keyname.toLocal8Bit().data());
}

QString xkb_get_keyname(const xkb_keycode_t keycode) {
    return QString::fromLocal8Bit(xkb_keymap_key_get_name(xkb_keymap_default, keycode));
}
