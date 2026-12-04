# Run repl
extern "ros" [
	+R					# skip /etc/rosrc, ~/.roswell/init.lisp
	+Q					# do not use quicklisp
	...args
]
