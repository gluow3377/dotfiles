function _newyear_countdown --description 'Текст обратного отсчёта до Нового года'
    set -l today (date +%Y-%m-%d)
    set -l year (date +%Y)

    if test "$today" = "$year-01-01"
        echo "С Новым годом! ❄"
        return
    end

    set -l target (math $year + 1)-01-01
    set -l days (math "(" (date -u -d "$target" +%s) - (date -u -d "$today" +%s) ")" / 86400)

    set -l word дней
    set -l mod100 (math $days % 100)
    if test $mod100 -ge 11 -a $mod100 -le 14
        set word дней
    else
        switch (math $mod100 % 10)
            case 1
                set word день
            case 2 3 4
                set word дня
            case '*'
                set word дней
        end
    end

    echo "❄ До нового года $days $word"
end
