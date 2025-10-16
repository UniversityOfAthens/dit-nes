; Giving aliases to the eight memory-mapped PPU registers
PPUCTRL = $2000
PPUMASK = $2001
PPUSTATUS = $2002
OAMADDR = $2003
OAMDATA = $2004
PPUSCROLL = $2005
PPUADDR = $2006
PPUDATA = $2007

; .nes metadata for use by an *emulator*
; we're following the traditional iNES standard
.segment "HEADER"
.byte "NES", $1A ; magic byte sequence
.byte 2 ; size of PRG ROM in 16 KB units
.byte 1 ; size of CHR ROM in 8 KB units
.byte %00000001
.byte %00000001
.byte 0
.byte %00000000

.segment "RODATA"

.segment "CODE"
; The PPU just entered the vblank phase.
; This is the only time-frame in which we can safely invoke drawing code, ideally avoiding any superfluous logic calculation.
;  perhaps even more ideally, you should buffer some drawing operations into memory beforehand
.proc nmi_handler
    rti
.endproc

; Hardware and software interrupts, just like these of a conventional operating system!
; The console designer can map the related hardware pins to
; whatever they see fit, including a controller for example
.proc irq_handler
    rti
.endproc

.proc reset_handler
    sei ; ignore IRQs
    cld ; the NES CPU is an MOS 6502 clone *without* BCD support

    ldx #$ff
    txs ; initializing the stack
    inx
    ; The PPU hasn't stabilized, how come we be able to write in here? It turns
    ; out that this code can execute on two different worlds of hardware, both
    ; used to ship NES games. Writes on the non-writable variant of consoles
    ; (NES-001) will just result to the following instructions being ignored.
    ; Writes to HVC-001 hardware will disable NMI and rendering, something that
    ; has already been taken care of by the first variant.
    stx PPUCTRL
    stx PPUMASK

    ; Wait for two vblank interrupts so that the PPU is properly stabilized
@vblank_1:
    bit PPUSTATUS
    bpl @vblank_1

@vblank_2:
    bit PPUSTATUS
    bpl @vblank_2

    ; Busy wait on the main "thread" of execution. Code flow from this point
    ; onwards is just interrupt handling and asynchronous PPU rendering
forever:
    jmp forever
.endproc

.segment "VECTORS"
.addr nmi_handler, reset_handler, irq_handler
