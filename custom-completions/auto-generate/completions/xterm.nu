# Print version number to the standard output
extern "xterm" [
	+ah					# Never highlight the text cursor
	+ai					# Enable active icon support
	+aw					# Disallow auto wraparound
	+bc					# Turn off cursor blinking
	+bdc					# Enable the display of bold characters
	+cb					# Set the vt100 resource cutToBeginningOfLine to true
	+cjk_width					# Set the cjkWidth resource to false
	+cm					# Enable recognition of ANSI color-change escape sequences
	+cn					# Cut newlines in line-mode selections
	+cu					# Dont workaround the bug in more(1)
	+dc					# Disable dynamic color changing
	+fbb					# Dont ensure compatibility between normal and bold fonts bounding boxes
	+fbx					# Normal and bold fonts have VT100 line-drawing characters
	+hf					# Dont generate HP Function Key escape codes for function keys
	+hold					# Close xterms window after the shell exits
	+ie					# Dont use pseudo-terminals sense of the stty erase value
	+im					# Dont force insert mode
	+j					# Dont use jump scrolling
	+k8					# Dont treat C1 control characters as printable
	+l					# Turn off logging
	+lc					# Turn off support for encodings according the locale setting
	+ls					# The shell in xterms window will not be login shell
	+mb					# Dont ring bell if the user types near the end of line
	+mesg					# Allow write access to the terminal
	+mk_width					# Dont use builtin version for the wide-character calculation
	+nul					# Enable underlining
	+pc					# Disable PC style bold colors
	+pob					# Dont raise window on Control-G
	+rvc					# Enable characters with reverse attribute as color
	+rw					# Disable reverse-wraparound
	+s					# Turn off asynchronous scrolling
	+samename					# Send title/icon change requests always
	+sb					# Dont display scrollbar
	+sf					# Dont generate Sun Function Key escape codes for function keys
	+si					# Move the screen to the bottom on input
	+sk					# Dont move the screen to the bottom on key press while scrolling
	+sm					# Dont setup session manager callbacks
	+sp					# Dont assume Sun/PC keyboard
	+t					# VT102 mode
	+tb					# Dont display toolbar or menubar
	+u8					# Dont use UTF-8
	+ulc					# Display characters with underline attribute as color
	+ut					# Write to the system utmp log file
	+vb					# Dont use visual bell insead of audio bell
	+wc					# Dont use wide characters
	+wf					# Dont wait the first time for the window to be mapped
	...args
]
