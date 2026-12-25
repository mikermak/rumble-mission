@ Rumble voor Metroid: Zero Mission (USA), versie 2
@
@ Alle nieuwe code. bouw.py assembleert dit bestand, plakt het blok .text in de
@ vrije ruimte achteraan de ROM en zet de losse .hook_*-stukjes op hun plek in
@ het spel. Er schuift niets op.

    .syntax unified
    .cpu arm7tdmi

@ ###########################################################################
@
@   INSTELLINGEN: alles wat je wilt bijstellen staat hier bovenaan
@
@ ###########################################################################
@ Tijden zijn in frames (60 per seconde). De motor kent alleen aan en uit, dus
@ sterkte is een patroon:
@     zwaar  = onafgebroken aan
@     middel = 2 uit, 4 aan, 2 uit, 4 aan, ...
@     zwak   = 5 uit, 3 aan, 5 uit, 3 aan, ...
@ Elke trilling begint met een aanloop: de motor staat dan eerst even
@ onafgebroken aan, anders komt hij niet op gang.

    .equ AANLOOP,        4      @ frames aaneen aan het begin van elke trilling
    .equ MIDDEL_UIT,     2
    .equ MIDDEL_AAN,     4
    .equ ZWAK_UIT,       5
    .equ ZWAK_AAN,       3

    .equ TIK_FRAMES,     4      @ gewoon schot (goedgekeurd, zo laten)

    .equ ZWAK,   1
    .equ MIDDEL, 2
    .equ ZWAAR,  3
    .equ SCHUD_STERKTE,  MIDDEL @ zolang het beeld schudt in het spel
    .equ SCHUD_LANG,     240    @ schudt het langer dan dit achter elkaar...
    .equ SCHUD_DAARNA,   ZWAK   @ ...dan zwakt het hiernaartoe af
    .equ SCENE_STERKTE,  MIDDEL @ zolang het beeld schudt in een tussenfilmpje

    .equ MAX_VOL,        90     @ harde grens: nooit langer dan dit onafgebroken aan
    .equ RUST_FRAMES,    90     @ na die grens zo lang hooguit 'middel'

@ Trillingen die bij een geluid horen. Het spel speelt het geluid op precies het
@ goede moment, dus dat is het haakje. De drie getallen zijn eindtijden, geteld
@ vanaf het geluid: zwaar tot frame .., middel tot frame .., zwak tot frame ..
@ "6 18 0" is dus 6 frames zwaar en daarna nog 12 frames middel. Maximaal 255.
@ De tabel moet op nummer gesorteerd blijven (het bouwen stopt anders).

    .macro geluid nummer:req, zwaar:req, middel:req, zwak:req
    .if \nummer <= vorig_nummer
    .error "tabel met geluiden is niet gesorteerd"
    .endif
    .set vorig_nummer, \nummer
    .hword \nummer
    .byte  \zwak, \middel, \zwaar, 0, 0, 0
    .endm
    .set vorig_nummer, 0

    .text 1
    .balign 4
geluidtabel:
    @       nummer zwaar middel zwak
    @ --- Samus ---
    geluid  0x07c,    8,     0,    0    @ geraakt
    geluid  0x083,   20,    70,  140    @ dood
    geluid  0x08b,    0,    12,    0    @ speedbooster slaat aan
    geluid  0x08e,    0,    30,    0    @ shinespark: opladen en weg
    geluid  0x08f,    0,    30,    0    @ hetzelfde als balletje
    geluid  0x090,   14,    30,    0    @ shinespark: botsing
    @ --- wapens ---
    geluid  0x0f8,    7,     0,    0    @ raket afvuren
    geluid  0x0fa,    6,    12,    0    @ raket inslag
    geluid  0x0fb,   12,    18,    0    @ superraket afvuren
    geluid  0x0fd,   18,    36,    0    @ superraket inslag
    geluid  0x0ff,    8,     0,    0    @ bom ontploft
    geluid  0x101,   80,   130,  165    @ Power Bomb ontploft
    @ --- vijanden en bazen ---
    geluid  0x12f,    6,    18,    0    @ grote dubbele ontploffing (o.a. Deorem, piraten)
    geluid  0x130,    8,    16,    0    @ vijand kapotgesprongen met de Screw Attack
    geluid  0x190,    0,     0,   32    @ steentjes voor het gevecht met Deorem (elke 32 frames)
    geluid  0x19b,    0,    50,  110    @ Deorem sterft
    geluid  0x1d1,   20,    80,    0    @ Kraid zakt door de vloer
    geluid  0x1ee,    8,    40,  170    @ Ridley sterft
    geluid  0x1ef,   20,    90,  150    @ Ridley ontploft
    @ --- pakken ---
    geluid  0x222,    0,    30,   90    @ Varia Suit
    geluid  0x223,    0,    30,   90    @ Gravity Suit
    @ --- intro, schip, tussenfilmpjes ---
    geluid  0x227,    0,    28,    0    @ intro: schip vliegt op je af
    geluid  0x228,    0,     0,   75    @ intro: in de cockpit
    geluid  0x229,    0,     0,   75    @ intro: schip daalt naar Zebes
    geluid  0x232,    0,     0,  250    @ schip landt (begin van het spel)
    geluid  0x234,    8,    50,  150    @ schip stijgt op van Zebes
    @ --- ontsnapping van Zebes (filmpje) ---
    geluid  0x23c,   15,    40,    0    @ beslissend schot op het schip
    geluid  0x23d,    0,     0,  110    @ schip in vrije val
    geluid  0x23e,   10,    40,   60    @ eerste kamer ontploft
    geluid  0x23f,    8,    28,    0    @ flits
    geluid  0x240,   10,    28,    0    @ volgende kamer ontploft
    geluid  0x241,    8,    28,    0    @ flits
    geluid  0x243,    8,    28,    0    @ flits
    geluid  0x244,   20,    90,  220    @ Zebes ontploft, schip ontkomt
    geluid  0x249,    0,     0,  100    @ schip stort neer
    geluid  0x24a,   40,    90,  150    @ inslag
    @ --- Ridley en Chozodia ---
    geluid  0x24c,    0,    50,    0    @ Ridley brult (filmpje)
    geluid  0x250,    0,     0,   40    @ blauw schip start
    geluid  0x252,    8,    60,  150    @ blauw schip geeft gas
    geluid  0x256,    0,    30,  120    @ filmpje: blauw schip vertrekt
    geluid  0x257,    0,     0,  160    @ filmpje: moederschip gloeit op
    geluid  0x28b,    0,    64,    0    @ filmpje: vlak voor de klap
    geluid  0x28c,   60,   140,  230    @ filmpje: moederschip ontploft
    geluid  0x290,    0,     0,  200    @ filmpje: moederschip daalt
    geluid  0x291,   10,    30,    0    @ filmpje: moederschip staat
    geluid  0x2b0,   20,    70,    0    @ Mecha Ridley ontploft
    geluid  0x2b8,    8,    24,    0    @ glas van Mother Brain breekt
    geluid  0x2bf,    0,    60,  120    @ Mother Brain sterft
    geluid  0x2c0,   40,    90,  140    @ Mother Brain ontploft
geluidtabel_eind:
    .equ AANTAL_GELUIDEN, (geluidtabel_eind - geluidtabel) / 8

    @ per sterkte: frames uit, lengte van het hele patroon (uit + aan)
patronen:
    .byte   0, 0
    .byte   ZWAK_UIT,   ZWAK_UIT + ZWAK_AAN
    .byte   MIDDEL_UIT, MIDDEL_UIT + MIDDEL_AAN
    .balign 4

@ ###########################################################################
@
@   Hieronder hoef je voor bijstellen niets te veranderen
@
@ ###########################################################################

@ ---------------------------------------------------------------------------
@ Vaste adressen in het spel (USA, SHA-1 5de8536a...)
@ ---------------------------------------------------------------------------
    .equ IntrMain,              0x08000104  @ ARM
    .equ agbmain_lus,           0x08000678  @ begin van de hoofdlus
    .equ agbmain_eind_switch,   0x0800065a  @ hier komen alle takken samen
    .equ InitializeGame,        0x080006a0
    .equ SoftReset_rest,        0x0800080c  @ SoftReset na de vervangen 8 bytes
    .equ CallbackCallVblank,    0x08000a98
    .equ ProjectileInit_rest,   0x0804edec  @ ProjectileInit na de vervangen 8 bytes

    .equ gMainGameMode,         0x03000c70  @ s16
    .equ gSubGameMode1,         0x03000c72  @ s16
    .equ GM_INGAME,             4           @ demo's hebben een eigen modus (11)
    .equ SUB_GAME_MODE_PLAYING, 2
    .equ PROJ_TYPE_SUPER_MISSILE, 13        @ 0..13 = armkanon, 14/15 = bommen

    .equ SUB_GAME_MODE_FADE_IN, 1
    .equ SUB_GAME_MODE_DYING,   5
    .equ GM_CUTSCENE,           10
    .equ CUTSCENE_BEZIG,        3           @ 1 en 2 zijn het wegvagen vooraf
    @ intro (1), ontsnapping uit Chozodia (7) en van Zebes (9)
    .equ FILM_MODI,             (1 << 1) | (1 << 7) | (1 << 9)
    .equ gSubGameModeStage,     0x03000005
    .equ gDisableScrolling,     0x0300003d
    .equ gColorFading_stage,    0x03005521
    .equ gScreenShakeY_timer,   0x03000110  @ gScreenShakeX.timer staat 4 verder
    .equ gCutsceneData,         0x030016c4
    .equ CD_DISPCNT,            0x1c        @ welke achtergronden nu zichtbaar zijn
    .equ CD_SCHUD_HOR,          0x98        @ welke achtergronden schudden
    .equ CD_SCHUD_VER,          0xa0
    .equ QueueSound_rest,       0x08003fb4  @ QueueSound na de vervangen 8 bytes

    @ Eigen geheugen: vrije bytes in IWRAM. Het spel wist dit gebied bij het starten.
    .equ rumble_ram,            0x03005e00
    .equ SPOOR_ZWAK,            0           @ nog zoveel frames zwak ...
    .equ SPOOR_MIDDEL,          1
    .equ SPOOR_ZWAAR,           2
    .equ MODUS,                 3           @ spelmodus van het vorige frame
    .equ NU_AANLOOP,            4           @ frames aanloop te gaan
    .equ BEZIG,                 5           @ 1 = er loopt een trilling
    .equ FASE,                  6           @ plek in het patroon
    .equ VOL,                   7           @ zoveel frames onafgebroken aan
    .equ RUST,                  8           @ zoveel frames nog hooguit middel
    .equ SCHUDT,                9           @ zoveel frames schudt het beeld al
    .equ RAM_LENGTE,            12

    .equ GPIO_DATA,             0x080000c4  @ +0 data, +2 richting, +4 control
    .equ RUMBLE_BIT,            8

@ ===========================================================================
@ Haakplekken in het spel
@ ===========================================================================

    @ 0x08000000: ingang van de ROM
    .section .hook_ingang, "ax"
    .arm
    b       ingang_laag

    @ 0x080000C0-0x080000F3: was opstartcode, dwars door de GPIO-poort heen.
    @ Nu nullen, net als bij Drill Dozer. De adressen in 0xF4-0x103 blijven
    @ staan: de EZ-Flash-kernel past het woord op 0xFC aan in de addon-modus.
    .section .hook_header, "ax"
    .arm
    .space  0x20, 0
ingang_laag:                                @ 0x080000E0
    ldr     pc, =opstart
    .ltorg
    .thumb
    @ Verplaatst stukje agbmain (gSubGameMode1 = 0), zie .hook_agbmain
    .thumb_func
agbmain_staart:                             @ 0x080000E8
    ldr     r1, =gSubGameMode1
    movs    r0, #0
    strh    r0, [r1]
    b       agbmain_eind_switch
    .ltorg

    @ 0x080004B4 in agbmain: spring om 0x080004B8 heen. Bij spelcode V49E schrijft
    @ de EZ-Flash-kernel (addon-modus) over 0x240 en 0x4B8 heen, omdat daar in
    @ Drill Dozer iets anders staat. Beide plekken worden nu niet meer uitgevoerd.
    .section .hook_agbmain, "ax"
    .thumb
    b       agbmain_staart

    @ 0x08000804: begin van SoftReset
    .section .hook_softreset, "ax"
    .thumb
    ldr     r3, =rumble_softreset
    bx      r3
    .ltorg

    @ 0x08003FAC: begin van QueueSound, daar komen alle geluiden langs
    .section .hook_geluid, "ax"
    .thumb
    ldr     r3, =rumble_geluid
    bx      r3
    .ltorg

    @ 0x0804EDE4: begin van ProjectileInit
    .section .hook_projectile, "ax"
    .thumb
    ldr     r3, =rumble_projectile
    bx      r3
    .ltorg

    @ 0x0808CAA8: V-blank-vakje in sIntrTable
    .section .hook_vblank, "a"
    .word   rumble_vblank

@ ===========================================================================
@ Nieuwe code in de vrije ruimte
@ ===========================================================================
    .text 0

    @ Opstarten. Zelfde stappen als de oude _start, plus motor uit.
    @ InitializeGame wordt hier aangeroepen, zodat 0x240 overgeslagen wordt.
    .arm
    .type   opstart, %function
opstart:
    mov     r0, #0x12                       @ IRQ-modus
    msr     cpsr_fc, r0
    ldr     sp, =0x03007fa0
    mov     r0, #0x1f                       @ systeemmodus
    msr     cpsr_fc, r0
    ldr     sp, =0x03007e60

    ldr     r1, =0x080000fc                 @ lees het woord op 0xFC, want de
    ldr     r1, [r1]                        @ kernel kan het aangepast hebben
    ldr     r0, =IntrMain
    str     r0, [r1]

    mov     r0, #0
    ldr     r3, =motor_schrijf
    mov     lr, pc
    bx      r3

    adr     r0, opstart_opnieuw             @ hier keert agbmain naar terug
    stmfd   sp!, {r0}
    ldr     r3, =InitializeGame + 1
    mov     lr, pc
    bx      r3
    ldr     r3, =agbmain_lus + 1
    bx      r3
opstart_opnieuw:
    b       opstart
    .ltorg

    .thumb

    @ Motor aan (r0 = 8) of uit (r0 = 0). Verandert alleen r1.
    .thumb_func
motor_schrijf:
    push    {r2, lr}
    ldr     r1, =GPIO_DATA
    movs    r2, #1
    strh    r2, [r1, #4]                    @ control: lezen en schrijven
    strh    r0, [r1, #0]                    @ eerst de waarde, dan pas uitgang
    movs    r2, #RUMBLE_BIT
    strh    r2, [r1, #2]                    @ richting: bit 3 is uitgang
    strh    r0, [r1, #0]
    pop     {r2}
    pop     {r1}
    bx      r1

    @ ProjectileInit(type, y, x): roep het origineel aan. Is het projectiel echt
    @ ontstaan en komt het uit het armkanon, geef dan een tik.
    .thumb_func
rumble_projectile:
    push    {r4, lr}
    lsls    r4, r0, #24                     @ type is een u8
    lsrs    r4, r4, #24
    bl      projectile_origineel
    cmp     r0, #0
    beq     1f
    cmp     r4, #PROJ_TYPE_SUPER_MISSILE
    bhi     1f
    ldr     r1, =rumble_ram
    ldrb    r2, [r1, #SPOOR_ZWAAR]
    cmp     r2, #TIK_FRAMES
    bhs     1f
    movs    r2, #TIK_FRAMES
    strb    r2, [r1, #SPOOR_ZWAAR]
1:  pop     {r4}
    pop     {r1}
    bx      r1

    .thumb_func
projectile_origineel:
    push    {r4, r5, r6, r7, lr}            @ de 4 vervangen instructies
    mov     r7, r9
    mov     r6, r8
    push    {r6, r7}
    ldr     r3, =ProjectileInit_rest + 1
    bx      r3

    @ QueueSound(geluid, timer): zoek het geluid op in de tabel en zet de sporen.
    @ Een spoor wordt alleen langer, nooit korter: een zwakke trilling kan een
    @ sterke dus niet afkappen.
    .thumb_func
rumble_geluid:
    push    {r0, r1, r4, r5, r6, lr}
    lsls    r0, r0, #16
    lsrs    r0, r0, #16
    ldr     r4, =geluidtabel
    movs    r5, #0                          @ r5 <= gezochte rij < r6
    movs    r6, #AANTAL_GELUIDEN
1:  cmp     r5, r6
    bhs     5f                              @ staat er niet in
    adds    r2, r5, r6
    lsrs    r2, r2, #1
    lsls    r3, r2, #3
    adds    r3, r3, r4                      @ r3 = middelste rij
    ldrh    r1, [r3]
    cmp     r1, r0
    beq     3f
    bhi     2f
    adds    r5, r2, #1
    b       1b
2:  movs    r6, r2
    b       1b
3:  ldr     r4, =rumble_ram
    movs    r5, #3
4:  ldrb    r0, [r3, #2]
    ldrb    r1, [r4]
    cmp     r0, r1
    bls     6f
    strb    r0, [r4]
6:  adds    r3, r3, #1
    adds    r4, r4, #1
    subs    r5, r5, #1
    bne     4b
5:  pop     {r0, r1, r4, r5, r6}
    pop     {r3}
    mov     lr, r3
    push    {r4, r5, r6, lr}                @ de 4 vervangen instructies
    lsls    r0, r0, #16
    lsls    r1, r1, #16
    lsrs    r4, r1, #16
    ldr     r3, =QueueSound_rest + 1
    bx      r3

    @ V-blank: loopt elke frame, ook als het spel zelf vertraagt. Dit is de enige
    @ plek die de motor aanzet.
    .thumb_func
rumble_vblank:
    push    {r4, r5, r6, lr}
    ldr     r3, =CallbackCallVblank + 1
    bl      spring_r3

    ldr     r4, =rumble_ram
    movs    r5, #0                          @ r5 = gevraagde sterkte (0-3)
    movs    r6, #1                          @ r6 = 0: tellers lopen, motor blijft uit

    @ --- mag er getrild worden? ---
    ldr     r1, =gMainGameMode
    ldrb    r0, [r1, #0]
    ldrb    r2, [r1, #gSubGameMode1 - gMainGameMode]
    ldrb    r3, [r4, #MODUS]
    strb    r0, [r4, #MODUS]
    cmp     r3, r0
    bne     alles_stil                      @ andere spelmodus: schone lei
    cmp     r0, #GM_INGAME
    beq     in_spel
    cmp     r0, #GM_CUTSCENE
    beq     in_scene
    movs    r3, #1
    lsls    r3, r3, r0
    ldr     r0, =FILM_MODI
    tst     r3, r0
    bne     sporen
alles_stil:
    movs    r0, #0                          @ pauze, kaart, menu, deur, demo, titel
    str     r0, [r4, #8]
    str     r0, [r4, #4]
    strb    r0, [r4, #SPOOR_ZWAK]
    strb    r0, [r4, #SPOOR_MIDDEL]
    strb    r0, [r4, #SPOOR_ZWAAR]
    b       schrijf

in_scene:
    ldr     r1, =gSubGameModeStage
    ldrb    r0, [r1]
    cmp     r0, #CUTSCENE_BEZIG
    bne     alles_stil
    ldr     r1, =gCutsceneData
    ldrh    r2, [r1, #CD_DISPCNT]
    adds    r1, r1, #CD_SCHUD_HOR
    ldrh    r0, [r1]
    ldrh    r3, [r1, #CD_SCHUD_VER - CD_SCHUD_HOR]
    orrs    r0, r3
    ands    r0, r2                          @ schudt er iets dat ook te zien is?
    beq     sporen
    movs    r5, #SCENE_STERKTE
    b       sporen

in_spel:
    cmp     r2, #SUB_GAME_MODE_DYING
    beq     sporen
    cmp     r2, #SUB_GAME_MODE_PLAYING
    beq     1f
    cmp     r2, #SUB_GAME_MODE_FADE_IN
    bhi     alles_stil
    movs    r6, #0                          @ kamer komt in beeld: nog even stil
    b       sporen
1:  ldr     r3, =gDisableScrolling          @ hierbij staan de schudtimers van het
    ldrb    r0, [r3]                        @ spel stil, dus dan niet meetrillen
    ldr     r3, =gColorFading_stage
    ldrb    r1, [r3]
    orrs    r0, r1
    bne     2f
    ldr     r3, =gScreenShakeY_timer
    ldrb    r0, [r3, #0]
    ldrb    r1, [r3, #4]
    orrs    r0, r1
    beq     2f
    movs    r5, #SCHUD_STERKTE
    ldrb    r0, [r4, #SCHUDT]
    adds    r0, r0, #1
    cmp     r0, #SCHUD_LANG
    bls     3f
    movs    r5, #SCHUD_DAARNA
    b       sporen
2:  movs    r0, #0
3:  strb    r0, [r4, #SCHUDT]

    @ --- sporen aftellen; de sterkste die nog loopt wint ---
sporen:
    movs    r1, #ZWAK
1:  adds    r3, r4, r1
    subs    r3, r3, #1
    ldrb    r0, [r3]
    cmp     r0, #0
    beq     2f
    subs    r0, r0, #1
    strb    r0, [r3]
    cmp     r5, r1
    bhs     2f
    movs    r5, r1
2:  adds    r1, r1, #1
    cmp     r1, #ZWAAR
    bls     1b

    @ --- aanloop ---
    ldrb    r0, [r4, #NU_AANLOOP]
    cmp     r6, #0
    beq     rust
    cmp     r5, #0
    bne     1f
    cmp     r0, #0
    bne     2f                              @ korter dan de aanloop: maak hem af
rust:
    movs    r0, #0
    strb    r0, [r4, #NU_AANLOOP]
    strb    r0, [r4, #BEZIG]
    strb    r0, [r4, #RUST]
    strb    r0, [r4, #FASE]
    b       uit
1:  ldrb    r1, [r4, #BEZIG]
    cmp     r1, #0
    bne     3f
    movs    r1, #1
    strb    r1, [r4, #BEZIG]
    movs    r0, #AANLOOP
3:  cmp     r0, #0
    beq     begrenzer
2:  subs    r0, r0, #1
    strb    r0, [r4, #NU_AANLOOP]
    movs    r5, #ZWAAR

    @ --- grens op onafgebroken vol vermogen ---
begrenzer:
    ldrb    r0, [r4, #RUST]
    cmp     r0, #0
    beq     1f
    subs    r0, r0, #1
    strb    r0, [r4, #RUST]
    cmp     r5, #ZWAAR
    bne     patroon
    movs    r5, #MIDDEL
    b       patroon
1:  cmp     r5, #ZWAAR
    bne     patroon
    movs    r1, #0
    strb    r1, [r4, #FASE]                 @ na 'zwaar' begint een patroon vooraan
    ldrb    r0, [r4, #VOL]
    cmp     r0, #MAX_VOL
    blo     aan
    movs    r0, #RUST_FRAMES
    strb    r0, [r4, #RUST]
    movs    r5, #MIDDEL

patroon:
    ldr     r3, =patronen
    lsls    r1, r5, #1
    adds    r3, r3, r1
    ldrb    r2, [r3, #1]                    @ hele lengte
    ldrb    r1, [r3, #0]                    @ daarvan uit
    ldrb    r0, [r4, #FASE]
    adds    r0, r0, #1
    cmp     r0, r2
    bls     1f
    movs    r0, #1
1:  strb    r0, [r4, #FASE]
    cmp     r0, r1
    bls     uit
aan:
    ldrb    r0, [r4, #VOL]
    adds    r0, r0, #1
    strb    r0, [r4, #VOL]
    movs    r0, #RUMBLE_BIT
    b       schrijf
uit:
    movs    r0, #0
    strb    r0, [r4, #VOL]
schrijf:
    bl      motor_schrijf
    pop     {r4, r5, r6}
    pop     {r0}
    bx      r0

    @ SoftReset (A+B+Start+Select) zet de interrupts een tijd uit. De motor kan net
    @ aanstaan, dus hier moet hij meteen uit.
    .thumb_func
rumble_softreset:
    push    {r4, r5, r6, lr}                @ de 4 vervangen instructies
    mov     r6, r9
    mov     r5, r8
    push    {r5, r6}
    movs    r0, #0
    ldr     r1, =rumble_ram
    str     r0, [r1, #0]
    str     r0, [r1, #4]
    str     r0, [r1, #8]
    bl      motor_schrijf
    ldr     r3, =SoftReset_rest + 1
spring_r3:
    bx      r3
    .ltorg
