CHAR_BUFFER: db 128 dup(0)
LENGTH_COUNTER: dw 0

CURSOR_ROW: db 0
CURSOR_COL: db 0

ITOA_STATIC_BUFFER: dw 6 dup(0)

L1: db "[INFO] : Welcome di sector 2",0x00
L5: db "[INFO] : SEGMENT = 0x0000 off = 0x9000",0x0D,0x0A,0
L6: db "[INFO] : MEMORY SEGMENT = 0xFFFE (Warning overlaps)",0x0D,0x0A,0


; -- List command --
L2: db "shell > ",0x00
COMND_1: db "shutdown",0x00
COMND_2: db "help",0x00
COMND_3: db "whoami",0x00
COMND_4: db "clear",0x00
COMND_5: db "ls",0x00
COMND_6: db "load-next-sector",0x00
COMND_7: db "acpi-shutdown",0x00
COMND_8: db "reboot",0x00
COMND_9: db "reset-stack",0x00

SHUT_MSG: db "[INFO] : Anda akan shutdown 5 detik...",0x00
NEXT_SECTOR_MSG: db "[PROCCESS] : Sector 3 akan dimuat...",0x0D,0x0A,0x00

APM_ERR_1: db "[INFO] : APM tidak tersedia",0x00
APM_ERR_2: db "[ERROR] : APM gagal connect",0x00
APM_ERR_3: db "[FATAL] : APM tidak tersedia sama sekali",0x00

REBOOT: db "[INFO] : System will reboot",0x00
ERR_LOAD_N_SEG: db "[FATAL] : Error failed to load next sector",0x0D,0x0A,0x00

HELPER: db "Simple Shell in x86_16,real mode",0x0D,0x0A,0
L3: db "x86_16 proc,sector2 mode",0x00

L4: db 0x20,"/usr /root /bin /etc /bin /vmx86_neckhurts",0x0D,0x0A,0x00
enter_char: db 0x0A,0x0D,0x00

NEXT_SECTOR_LOADU_MEMORY equ 2
NEXT_SECTOR_CYLINDER_COUNT equ 0

NEXT_SECTOR_NUMBER equ 3
NEXT_SECTOR_SEGMENTATION equ 0x0000
NEXT_SECTOR_OFFSET equ 0xC000