# Use IPv4 query transport only
extern "dig" [
	+vc					# TCP mode
	+novc					# TCP mode
	+tcp					# TCP mode, alternate syntax
	+notcp					# TCP mode, alternate syntax
	+search					# Set whether to use searchlist
	+nosearch					# Set whether to use searchlist
	+showsearch					# Search with intermediate results
	+noshowsearch					# Search with intermediate results
	+defname					# Deprecated, treated as a synonym for +[no]search
	+nodefname					# Deprecated, treated as a synonym for +[no]search
	+recurse					# Recursive mode
	+norecurse					# Recursive mode
	+ignore					# Dont revert to TCP for TC responses.
	+noignore					# Dont revert to TCP for TC responses.
	+fail					# Dont try next server on SERVFAIL
	+nofail					# Dont try next server on SERVFAIL
	+besteffort					# Try to parse even illegal messages
	+nobesteffort					# Try to parse even illegal messages
	+aaonly					# Set AA flag in query (+[no]aaflag)
	+noaaonly					# Set AA flag in query (+[no]aaflag)
	+adflag					# Set AD flag in query
	+noadflag					# Set AD flag in query
	+cdflag					# Set CD flag in query
	+nocdflag					# Set CD flag in query
	+cl					# Control display of class in records
	+nocl					# Control display of class in records
	+cmd					# Control display of command line
	+nocmd					# Control display of command line
	+comments					# Control display of comment lines
	+nocomments					# Control display of comment lines
	+question					# Control display of question
	+noquestion					# Control display of question
	+answer					# Control display of answer
	+noanswer					# Control display of answer
	+authority					# Control display of authority
	+noauthority					# Control display of authority
	+additional					# Control display of additional
	+noadditional					# Control display of additional
	+stats					# Control display of statistics
	+nostats					# Control display of statistics
	+short					# Disable everything except short form of answer
	+noshort					# Disable everything except short form of answer
	+ttlid					# Control display of ttls in records
	+nottlid					# Control display of ttls in records
	+all					# Set or clear all display flags
	+noall					# Set or clear all display flags
	+qr					# Print question before sending
	+noqr					# Print question before sending
	+nssearch					# Search all authoritative nameservers
	+nonssearch					# Search all authoritative nameservers
	+identify					# ID responders in short answers
	+noidentify					# ID responders in short answers
	+trace					# Trace delegation down from root
	+notrace					# Trace delegation down from root
	+dnssec					# Request DNSSEC records
	+nodnssec					# Request DNSSEC records
	+nsid					# Request Name Server ID
	+nonsid					# Request Name Server ID
	+multiline					# Print records in an expanded format
	+nomultiline					# Print records in an expanded format
	+onesoa					# AXFR prints only one soa record
	+noonesoa					# AXFR prints only one soa record
	...args
]
