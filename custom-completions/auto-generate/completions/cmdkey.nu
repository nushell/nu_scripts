extern "cmdkey" [
	"/pass:<value>": string@none					# Specify the password
	"/delete:<value>": string@none					# Specify the user or account name
	/delete					# Specify the user or account name
	"/list:<value>": string@none					# Display the list of stored user names and credentials
	"/?"					# Show help
	...args
]
