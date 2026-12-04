extern "forfiles" [
	/P					# Specify the path from which to start the search
	/M					# Search files according to the specified search mask
	/S					# Instruct the forfiles command to search in subdirectories recursively
	/C					# Run the specified command on each file
	"/?"					# Show help
	...args
]
