#!/bin/sh
emulator=fceux

# NOTE: You can use whatever emulator you like best
# The first two stages will remain there regardless.
ca65 source.s -o game.o && ld65 game.o -C nes.cfg -o game.nes \
    && rm game.o && $emulator game.nes
