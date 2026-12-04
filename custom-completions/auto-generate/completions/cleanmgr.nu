extern "cleanmgr" [
	/d					# Specify the drive
	/sagerun					# Run the specified tasks that are assigned to the n value
	/tuneup					# Run /sageset and /sagerun for the same n
	/lowdisk					# Run with the default settings
	/verylowdisk					# Run with the default settings, no user prompts
	"/?"					# Show help
	...args
]
