# Some notes on the Winwing / Winctrl MCDU / PFP3/PFP4/PFP7 FMC units



### Guts



#### Screen

Part number is labelled as CNKT0570-24244A3, haven't spotted any public datasheets / product listings so quite possibly a custom ordered thing, they're a 640x480 IPS, however the plastic around the screens masks them down to approximately 584x472 (roughly 5:4 ratio) viewable for the PFP3/PFP4/PFP7 losing some off the sides and a tiny bit off the top, and for the MCDU this is masked further down to about 584x442 (roughly 4:3), see cdu-template.png and mcdu-template.png respectively for a rough reference of the viewable area and approximate location of the line select keys.



I had initially assumed this size/aspect difference was because the MCDU came first so they wanted something cheap and quick off the shelf thus using the entirety of a common 4:3 panel and then when the PFP\* line came later they had the time/budget to get a taller custom panel made, but no, the whole screen size that would be needed to do an A320 a little more realistically was behind the mask all along, it just had too much plastic bezel covering up the top/bottom needing a somewhat squished presentation.



Back to the panel itself, the interface is a very common 50 pin 24 bit TTL parallel interface, closest very common near-equivalent is an Innolux AT056TN53 v3, and thus if you want to use an HDMI(/VGA/composite/whatever) driver board to run it it likely would work, however note the winwing board doesn't provide the extra Vcom and positive/negative line driver voltages so other variant panels that do still need those won't work dropped into the Winwing board. 



#### Controller

The built in controller is an STM32F429IGT6 with 32MB external SDRAM (W9825G6KH) and 16MB QSPI flash, big enough that it presumably carries the main firmware, pretty beefy for just drawing 1 bit text, someone cleverer than me possibly could reverse engineer/replace its software to get a reasonable video over USB solution running directly (and they probably coulda made this board a bit cheaper with more modern parts too, ESP32+PSRAM chip is 10+ bucks cheaper maybe?)



These unpopulated debug connectors along the right edge are looking juicy, would suspect P7 is a JTAG and/or SWD, P8 and P6 general UARTs, P5 mystery. 



Unpopulated component down at the bottom left looks like a suspiciously close match to a Microchip USB3300, the PHY chip that would add full 480MBit/s USB 2.0 support to the STM32, speculating they may have intended to use that as a fancier actual video over USB interface before they decided dropping down to just rendering a fixed grid of 1 bit text was good enough. Appears to be wired through to the otherwise mostly unused "power only" USB C port coming in too.



#### Keyboard



Physically, it's a rubber membrane pushing tactile buttons, mouthfeel isn't the greatest as the relatively soft rubber + relatively tight clicky buttons (somewhat prototypical force but i'd kinda prefer softer) = quite a bit of wobble to touch, try pressing a key right at the edges and it'll tilt sinking all the way in without clicking, the PFP\* line have somewhat improved this by raising the plastic around the rubber further giving it a bit more support, but it's still not great, unless you're really dedicated to the Airbus layout I'd give this another point in favour of getting one of the PFP\*s instead of the MCDU, you do lose two buttons and thus can't fill a modern A320 MCDU, but you're only one short, and the real world CRT A320 MCDUs didn't have the PREV PAGE buttons either, so no great loss. 



The interface between the keyboard PCB and the motherboard is all very simple, plain 74HC family shift registers in and out + ULN2003 to get a bit higher current drive to run LEDs, so if someone wants to reverse engineer it to run your own controller, it's gonna be pretty easy, and looks like it sure would be suitable for a generic Mobiflight firmware running on whatever board you like. 



The controller's software doesn't care that it's missing a screen though, so for now I'm just going to keep using it over USB + the Pi for display separately.

