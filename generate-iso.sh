#!/usr/bin/env sh

mkdir -p isodir/boot/grub

cp kernel.bin isodir/boot/kernel.bin

echo 'set timeout=10
set default=0
menuentry "MinOS" {
	multiboot2 /boot/kernel.bin
}' > isodir/boot/grub/grub.cfg

i686-elf-grub-mkrescue -o MinOS.iso isodir

rm -rf isodir