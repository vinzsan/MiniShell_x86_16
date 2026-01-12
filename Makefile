ASSEMBLER = nasm
ASM_FLAGS = -f bin

all:
	nasm -f bin src/main.s -o main.bin
	nasm -f bin src/sector.s -o sector.bin

clean : 
	rm main.bin sector.bin 

debug:

	dd if=/dev/zero of=os.img bs=512 count=2880
	dd if=main.bin of=os.img bs=512 count=1 conv=notrunc
	dd if=sector.bin of=os.img bs=512 seek=1 conv=notrunc
	
	qemu-system-x86_64 -fda os.img
