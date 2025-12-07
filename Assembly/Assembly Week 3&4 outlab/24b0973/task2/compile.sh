nasm -f elf64 -g -F dwarf print_cmplx.asm -o print_cmplx.o
objcopy --redefine-sym main=print_main print_cmplx.o
nasm -f elf64 -g -F dwarf polars_to_rect.asm -o polars_to_rect.o
gcc -g polars_to_rect.o print_cmplx.o -o polars_to_rect -no-pie
rm *.o

