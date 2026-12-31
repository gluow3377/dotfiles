status is-interactive; or return

set -q tide_newyear_enabled; or set -U tide_newyear_enabled true

set -q tide_newyear_color; or set -U tide_newyear_color black
set -q tide_newyear_bg_color; or set -U tide_newyear_bg_color cyan

function _newyear_ensure_tide_item --description 'Добавить или убрать сегмент newyear в промпте Tide'
    set -q tide_left_prompt_items; or return

    if test "$tide_newyear_enabled" = false
        if contains newyear $tide_left_prompt_items
            set -U tide_left_prompt_items (string match --invert -- newyear $tide_left_prompt_items)
            if functions -q _tide_remove_unusable_items
                _tide_remove_unusable_items
            end
        end
        return
    end

    contains newyear $tide_left_prompt_items; and return

    set -l items $tide_left_prompt_items
    set -l idx (contains -i newline $items)
    if test -n "$idx"
        if test $idx -eq 1
            set -U tide_left_prompt_items newyear $items
        else
            set -U tide_left_prompt_items $items[1..(math $idx - 1)] newyear $items[$idx..]
        end
    else
        set -U tide_left_prompt_items $items newyear
    end

    if functions -q _tide_remove_unusable_items
        _tide_remove_unusable_items
    end
end

_newyear_ensure_tide_item

function _newyear_on_prompt --on-event fish_prompt
    _newyear_ensure_tide_item
end
