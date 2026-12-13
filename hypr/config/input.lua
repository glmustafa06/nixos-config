-- Klavye, dokunmatik yüzey, hareketler (Mango'daki değerler)

hl.config({
    input = {
        kb_layout = "tr",
        repeat_rate = 40,
        repeat_delay = 300,
        numlock_by_default = true,
        follow_mouse = 1,
        -- Alan değişince odak imlecin altındaki pencereye kendiliğinden geçmesin (boş alana geçişte
        -- kayma animasyonu takılıp kesiliyordu); fareyi oynatınca odak yine geçer
        mouse_refocus = false,

        touchpad = {
            tap_to_click = true,
            disable_while_typing = true,
            natural_scroll = false,
        },
    },
})

-- Üç parmakla yatay kaydırma: çalışma alanı değiştir
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
