# Completions for IRedis (`iredis`), modeled in Nushell's completion language.
# Upstream source: laixintao/iredis @ aa6e0ef (`iredis/entry.py`, `config.py`, `utils.py`, `commands.py`).
# Load with `use iredis-completions.nu *`.

# --- Dynamic & constant sources -------------------------------------------------------------------

# Parse `[alias_dsn]` entries from `/etc/iredisrc`, `--iredisrc` / `$env.IREDIS_CONFIG` / `~/.iredisrc`, and `./.iredisrc`.
def iredis-parse-dsn-file [cfg_path: string]: nothing -> list<record<value: string, description: string>> {
    let expanded = ($cfg_path | path expand)
    if not ($expanded | path exists) { return [] }
    let raw = (try { open --raw $expanded } catch { return [] })
    mut in_alias = false
    mut rows = []
    for line in ($raw | lines) {
        let trimmed = ($line | str trim)
        if ($trimmed == "") or ($trimmed | str starts-with "#") or ($trimmed | str starts-with ";") {
            continue
        }
        if ($trimmed | str starts-with "[") and ($trimmed | str ends-with "]") {
            let sec = ($trimmed | str substring 1..<-1 | str trim)
            $in_alias = ($sec == "alias_dsn")
        } else if $in_alias and ($trimmed | str contains "=") {
            let parts = ($trimmed | split row -n 2 "=")
            let name = ($parts.0 | str trim | str trim -c '"' | str trim -c "'")
            let uri = ($parts.1 | str trim | str trim -c '"' | str trim -c "'")
            let safe_uri = ($uri | str replace --regex '://([^:@/]*):([^@/]*)@' '://$1:***@')
            if $name != "" {
                $rows = ($rows | append {value: $name, description: $"DSN -> ($safe_uri)"})
            }
        }
    }
    $rows
}

# Named DSN aliases configured under `[alias_dsn]` in `iredisrc` files.
def iredis-dsns [--iredisrc: path]: nothing -> table<value: string, description: string> {
    let user_rc = if ($iredisrc | is-not-empty) {
        ($iredisrc | into string | str trim -c '"' | str trim -c "'")
    } else if ("IREDIS_CONFIG" in $env) and (($env.IREDIS_CONFIG | str trim) != "") {
        $env.IREDIS_CONFIG
    } else {
        "~/.iredisrc"
    }
    let merged = (
        ["/etc/iredisrc", $user_rc, ".iredisrc"]
        | each {|f| iredis-parse-dsn-file $f }
        | flatten
    )
    if ($merged | is-empty) {
        []
    } else {
        $merged | reverse | uniq-by value | sort-by value
    }
}

const IREDIS_LOCAL_HOSTS = {
    localhost: "Local loopback hostname"
    "127.0.0.1": "IPv4 loopback address"
    "::1": "IPv6 loopback address"
}

const IREDIS_TCP_SCHEMES = {
    "redis://": "Unencrypted Redis TCP connection URL"
    "rediss://": "TLS-encrypted Redis connection URL"
}

const IREDIS_VERIFY_SSL = {
    none: "Do not verify server TLS certificate"
    optional: "Verify server cert only if presented"
    required: "Require valid CA-signed server certificate"
}

const IREDIS_ENCODINGS = {
    "utf-8": "UTF-8 Unicode text decoding"
    ascii: "7-bit US-ASCII decoding"
    "latin-1": "ISO-8859-1 single-byte decoding"
    gbk: "Simplified Chinese GBK decoding"
    gb18030: "Chinese National Standard GB18030 decoding"
    big5: "Traditional Chinese Big5 decoding"
    shift_jis: "Japanese Shift_JIS decoding"
    "utf-16": "UTF-16 Unicode decoding"
    raw_unicode_escape: "Python raw Unicode escape decoding"
}

const IREDIS_COMMANDS = {options: {case_sensitive: false}, completions: {
    ACL: "A container for Access List Control commands"
    APPEND: "Appends a string to the value of a key"
    ARCOUNT: "Returns the number of non-empty elements in an array"
    ARDEL: "Deletes elements at the specified indices in an array"
    ARDELRANGE: "Deletes elements in one or more ranges"
    ARGET: "Gets the value at an index in an array"
    ARGETRANGE: "Gets values in a range of indices"
    ARGREP: "Searches array elements in a range using textual"
    ARINFO: "Returns metadata about an array"
    ARINSERT: "Inserts one or more values at consecutive indices"
    ARLASTITEMS: "Returns the most recently inserted elements"
    ARLEN: "Returns the length of an array (max index + 1)"
    ARMGET: "Gets values at multiple indices in an array"
    ARMSET: "Sets multiple index-value pairs in an array"
    ARNEXT: "Returns the next index ARINSERT would use"
    AROP: "Performs aggregate operations on array elements in a range"
    ARRING: "Inserts values into a ring buffer of specified size"
    ARSCAN: "Iterates existing elements in a range, returning"
    ARSEEK: "Sets the ARINSERT / ARRING cursor to a specific index"
    ARSET: "Sets one or more contiguous values starting at an index"
    ASKING: "Signals that a cluster client is following an -ASK"
    AUTH: "Authenticates the connection"
    BACKUP: "A container for backup management commands"
    BGREWRITEAOF: "Asynchronously rewrites the append-only file to disk"
    BGSAVE: "Asynchronously saves the database(s) to disk"
    BITCONVERT: "Converts a string bitmap to the native bitmap"
    BITCOUNT: "Counts the number of set bits (population counting)"
    BITFIELD: "Performs arbitrary bitfield integer operations on strings"
    BITFIELD_RO: "Performs arbitrary read-only bitfield integer operations"
    BITOP: "Performs bitwise operations on multiple strings"
    BITPOS: "Finds the first set (1) or clear (0) bit in a string"
    BITRANGEINTARRAY: "Returns the offsets of the set or clear bits in a range"
    BITROAROP: "Performs a bitwise operation and stores a native bitmap"
    BLESS: "A container for key-blessing commands"
    BLMOVE: "Pops an element from a list, pushes it to another list"
    BLMOVEM: "Moves up to (or exactly) a number of elements from one"
    BLMPOP: "Pops the first element from one of multiple lists"
    BLPOP: "Removes and returns the first element in a list"
    BRPOP: "Removes and returns the last element in a list"
    BRPOPLPUSH: "Pops an element from a list, pushes it to another list"
    BZMOVE: "Moves highest- or lowest-scoring members from one sorted"
    BZMPOP: "Removes and returns a member by score from one or more"
    BZPOPMAX: "Removes and returns the member with the highest score"
    BZPOPMIN: "Removes and returns the member with the lowest score"
    CLEAR: "Clear the terminal screen"
    CLIENT: "A container for client connection commands"
    CLUSTER: "A container for Redis Cluster commands"
    COMMAND: "Returns detailed information about all commands"
    CONFIG: "A container for server configuration commands"
    COPY: "Copies the value of a key to a new key"
    DBSIZE: "Returns the number of keys in the database"
    DEBUG: "A container for debugging commands"
    DECR: "Decrements the integer value of a key by one"
    DECRBY: "Decrements a number from the integer value of a key"
    DEL: "Deletes one or more keys"
    DELEX: "Conditionally removes the specified key based on value"
    DIGEST: "Returns the XXH3 hash of a string value"
    DISCARD: "Discards a transaction"
    DUMP: "Returns a serialized representation of the value stored"
    ECHO: "Returns the given string"
    EVAL: "Executes a server-side Lua script"
    EVALSHA: "Executes a server-side Lua script by SHA1 digest"
    EVALSHA_RO: "Executes a read-only server-side Lua script by SHA1 digest"
    EVAL_RO: "Executes a read-only server-side Lua script"
    EXEC: "Executes all commands in a transaction"
    EXISTS: "Determines whether one or more keys exist"
    EXIT: "Exit the IRedis interactive shell"
    EXPIRE: "Sets the expiration time of a key in seconds"
    EXPIREAT: "Sets the expiration time of a key to a Unix timestamp"
    EXPIRETIME: "Returns the expiration time of a key as a Unix timestamp"
    FAILOVER: "Starts a coordinated failover from a server to one"
    FCALL: "Invokes a function"
    FCALL_RO: "Invokes a read-only function"
    FLUSHALL: "Removes all keys from all databases"
    FLUSHDB: "Remove all keys from the current database"
    FUNCTION: "A container for function commands"
    GEOADD: "Adds one or more members to a geospatial index"
    GEODIST: "Returns the distance between two members of a geospatial"
    GEOHASH: "Returns members from a geospatial index as geohash strings"
    GEOPOS: "Returns the longitude and latitude of members"
    GEORADIUS: "Queries a geospatial index for members within a distance"
    GEORADIUSBYMEMBER: "Queries a geospatial index for members within a distance"
    GEORADIUSBYMEMBER_RO: "Returns members from a geospatial index that are within"
    GEORADIUS_RO: "Returns members from a geospatial index that are within"
    GEOSEARCH: "Queries a geospatial index for members inside an area"
    GEOSEARCHSTORE: "Queries a geospatial index for members inside an area"
    GET: "Returns the string value of a key"
    GETBIT: "Returns a bit value by offset"
    GETDEL: "Returns the string value of a key after deleting the key"
    GETEX: "Returns the string value of a key after setting"
    GETRANGE: "Returns a substring of the string stored at a key"
    GETSET: "Returns the previous string value of a key after setting"
    HDEL: "Deletes one or more fields and their values from a hash"
    HELLO: "Handshakes with the Redis server"
    HELP: "Show interactive documentation for a Redis command"
    HEXISTS: "Determines whether a field exists in a hash"
    HEXPIRE: "Set expiry for hash field using relative time to expire"
    HEXPIREAT: "Set expiry for hash field using an absolute Unix"
    HEXPIRETIME: "Returns the expiration time of a hash field as a Unix"
    HGET: "Returns the value of a field in a hash"
    HGETALL: "Returns all fields and values in a hash"
    HGETDEL: "Returns the value of a field and deletes it from the hash"
    HGETEX: "Get the value of one or more fields of a given hash key"
    HIMPORT: "A container for session-based hash import commands"
    HINCRBY: "Increments the integer value of a field in a hash"
    HINCRBYFLOAT: "Increments the floating point value of a field by a number"
    HKEYS: "Returns all fields in a hash"
    HLEN: "Returns the number of fields in a hash"
    HMGET: "Returns the values of all fields in a hash"
    HMSET: "Sets the values of multiple fields"
    HOTKEYS: "A container for hotkeys tracking commands"
    HPERSIST: "Removes the expiration time for each specified field"
    HPEXPIRE: "Set expiry for hash field using relative time to expire"
    HPEXPIREAT: "Set expiry for hash field using an absolute Unix"
    HPEXPIRETIME: "Returns the expiration time of a hash field as a Unix"
    HPTTL: "Returns the TTL in milliseconds of a hash field"
    HRANDFIELD: "Returns one or more random fields from a hash"
    HSCAN: "Iterates over fields and values of a hash"
    HSET: "Creates or modifies the value of a field in a hash"
    HSETEX: "Set the value of one or more fields of a given hash key"
    HSETNX: "Sets the value of a field in a hash only when the field"
    HSTRLEN: "Returns the length of the value of a field"
    HTTL: "Returns the TTL in seconds of a hash field"
    HVALS: "Returns all values in a hash"
    INCR: "Increments the integer value of a key by one"
    INCRBY: "Increments the integer value of a key by a number"
    INCRBYFLOAT: "Increment the floating point value of a key by a number"
    INCREX: "Increments the numeric value of a key by a number"
    INFO: "Returns information and statistics about the server"
    KEYS: "Returns all key names that match a pattern"
    LASTSAVE: "Returns the Unix timestamp of the last successful save"
    LATENCY: "A container for latency diagnostics commands"
    LCS: "Finds the longest common substring"
    LINDEX: "Returns an element from a list by its index"
    LINSERT: "Inserts an element before or after another element"
    LLEN: "Returns the length of a list"
    LMOVE: "Returns an element after popping it from one list"
    LMOVEM: "Moves up to (or exactly) a number of elements from one"
    LMPOP: "Returns multiple elements from a list after removing them"
    LOLWUT: "Displays computer art and the Redis version"
    LPOP: "Returns the first elements in a list after removing it"
    LPOS: "Returns the index of matching elements in a list"
    LPUSH: "Prepends one or more elements to a list"
    LPUSHX: "Prepends one or more elements to a list only"
    LRANGE: "Returns a range of elements from a list"
    LREM: "Removes elements from a list"
    LSET: "Sets the value of an element in a list by its index"
    LTRIM: "Removes elements from both ends a list"
    MEMORY: "A container for memory diagnostics commands"
    MGET: "Atomically returns the string values of one or more keys"
    MIGRATE: "Atomically transfers a key from one Redis instance"
    MODULE: "A container for module commands"
    MONITOR: "Listens for all requests received by the server"
    MOVE: "Moves a key to another database"
    MSET: "Atomically creates or modifies the string values of one"
    MSETEX: "Atomically sets multiple string keys with a shared"
    MSETNX: "Atomically modifies the string values of one or more keys"
    MULTI: "Starts a transaction"
    OBJECT: "A container for object introspection commands"
    PEEK: "Inspect a key's type, encoding, TTL, and value"
    PERSIST: "Removes the expiration time of a key"
    PEXPIRE: "Sets the expiration time of a key in milliseconds"
    PEXPIREAT: "Sets the expiration time of a key to a Unix milliseconds"
    PEXPIRETIME: "Returns the expiration time of a key as a Unix"
    PFADD: "Adds elements to a HyperLogLog key"
    PFCOUNT: "Returns the approximated cardinality of the set(s)"
    PFDEBUG: "Internal commands for debugging HyperLogLog values"
    PFMERGE: "Merges one or more HyperLogLog values into a single key"
    PFSELFTEST: "An internal command for testing HyperLogLog values"
    PING: "Returns the server's liveliness response"
    PSETEX: "Sets both string value and expiration time"
    PSUBSCRIBE: "Listens for messages published to channels that match one"
    PSYNC: "An internal command used in replication"
    PTTL: "Returns the expiration time in milliseconds of a key"
    PUBLISH: "Posts a message to a channel"
    PUBSUB: "A container for Pub/Sub commands"
    PUNSUBSCRIBE: "Stops listening to messages published to channels"
    QUIT: "Closes the connection"
    RANDOMKEY: "Returns a random key name from the database"
    READONLY: "Enables read-only queries for a connection to a Redis"
    READWRITE: "Enables read-write queries for a connection to a Redis"
    RENAME: "Renames a key and overwrites the destination"
    RENAMENX: "Renames a key only when the target key name doesn't exist"
    REPLCONF: "An internal command for configuring the replication stream"
    REPLICAOF: "Configures a server as replica of another, or promotes it"
    RESET: "Resets the connection"
    RESTORE: "Creates a key from the serialized representation"
    RESTORE-ASKING: "An internal command for migrating keys in a cluster"
    ROLE: "Returns the replication role"
    RPOP: "Returns and removes the last elements of a list"
    RPOPLPUSH: "Returns the last element of a list after removing"
    RPUSH: "Appends one or more elements to a list"
    RPUSHX: "Appends an element to a list only when the list exists"
    SADD: "Adds one or more members to a set"
    SADDEX: "Add one or more members to a given set key"
    SAVE: "Synchronously saves the database(s) to disk"
    SCAN: "Iterates over the key names in the database"
    SCARD: "Returns the number of members in a set"
    SCRIPT: "A container for Lua scripts management commands"
    SDIFF: "Returns the difference of multiple sets"
    SDIFFCARD: "Returns the number of members of the difference between"
    SDIFFSTORE: "Stores the difference of multiple sets in a key"
    SELECT: "Changes the selected database"
    SENTINEL: "A container for Redis Sentinel commands"
    SET: "Sets the string value of a key, ignoring its type"
    SETBIT: "Sets or clears the bit at offset of the string value"
    SETEX: "Sets the string value and expiration time of a key"
    SETNX: "Set the string value of a key only when the key doesn't"
    SETRANGE: "Overwrites a part of a string value with another"
    SEXPIRE: "Set expiry for set member using relative time to expire"
    SEXPIREAT: "Set expiry for set member using an absolute Unix"
    SEXPIRETIME: "Returns the expiration time of a set member as a Unix"
    SHUTDOWN: "Synchronously saves the database(s) to disk and shuts"
    SINTER: "Returns the intersect of multiple sets"
    SINTERCARD: "Returns the number of members of the intersect"
    SINTERSTORE: "Stores the intersect of multiple sets in a key"
    SISMEMBER: "Determines whether a member belongs to a set"
    SLAVEOF: "Sets a Redis server as a replica of another, or promotes"
    SLOWLOG: "A container for slow log commands"
    SMEMBERS: "Returns all members of a set"
    SMISMEMBER: "Determines whether multiple members belong to a set"
    SMOVE: "Moves a member from one set to another"
    SORT: "Sorts the elements in a list, a set, or a sorted set"
    SORT_RO: "Returns the sorted elements of a list, a set, or a sorted"
    SPERSIST: "Removes the expiration time for each specified member"
    SPEXPIRE: "Set expiry for set member using relative time to expire"
    SPEXPIREAT: "Set expiry for set member using an absolute Unix"
    SPEXPIRETIME: "Returns the expiration time of a set member as a Unix"
    SPOP: "Returns one or more random members from a set after"
    SPTTL: "Returns the TTL in milliseconds of a set member"
    SPUBLISH: "Post a message to a shard channel"
    SRANDMEMBER: "Get one or multiple random members from a set"
    SREM: "Removes one or more members from a set"
    SSCAN: "Iterates over members of a set"
    SSUBSCRIBE: "Listens for messages published to shard channels"
    STRLEN: "Returns the length of a string value"
    STTL: "Returns the TTL in seconds of a set member"
    SUBSCRIBE: "Listens for messages published to channels"
    SUBSTR: "Returns a substring from a string value"
    SUNION: "Returns the union of multiple sets"
    SUNIONCARD: "Returns the number of members of the union of multiple"
    SUNIONSTORE: "Stores the union of multiple sets in a key"
    SUNSUBSCRIBE: "Stops listening to messages posted to shard channels"
    SWAPDB: "Swaps two Redis databases"
    SYNC: "An internal command used in replication"
    TIME: "Returns the server time"
    TOUCH: "Returns the number of existing keys out of those"
    TRIMSLOTS: "Trim the keys that belong to specified slots"
    TTL: "Returns the expiration time in seconds of a key"
    TYPE: "Determines the type of value stored at a key"
    UNLINK: "Asynchronously deletes one or more keys"
    UNSUBSCRIBE: "Stops listening to messages posted to channels"
    UNWATCH: "Forgets about watched keys of a transaction"
    VADD: "Add a vector element to a vector set"
    VCARD: "Return the number of elements in a vector set"
    VDIM: "Return the vector dimension of a vector set"
    VEMB: "Return the approximate vector of an element"
    VGETATTR: "Get JSON attributes associated with a vector element"
    VINFO: "Return metadata and HNSW graph info for a vector set"
    VISMEMBER: "Check whether an element exists in a vector set"
    VLINKS: "Return HNSW neighbor links of a vector element"
    VRANDMEMBER: "Return one or more random elements from a vector set"
    VRANGE: "Return elements in lexicographical range from vector set"
    VREM: "Remove an element from a vector set"
    VSETATTR: "Associate JSON attributes with a vector element"
    VSIM: "Return elements most similar to a vector or element"
    WAIT: "Blocks until the asynchronous replication of all"
    WAITAOF: "Blocks until all of the preceding write commands sent"
    WATCH: "Monitors changes to keys to determine the execution"
    XACK: "Returns the number of messages that were successfully"
    XACKDEL: "Acknowledges and deletes one or multiple messages"
    XADD: "Appends a new message to a stream"
    XAUTOCLAIM: "Changes, or acquires, ownership of messages in a consumer"
    XCFGSET: "Sets the IDMP configuration parameters for a stream"
    XCLAIM: "Changes, or acquires, ownership of a message"
    XDEL: "Returns the number of messages after removing them"
    XDELEX: "Deletes one or multiple entries from the stream"
    XGROUP: "A container for consumer groups commands"
    XIDMPRECORD: "An internal command for setting IDMP metadata"
    XINFO: "A container for stream introspection commands"
    XLEN: "Return the number of messages in a stream"
    XNACK: "Releases claimed messages back to the group's PEL"
    XPENDING: "Returns the information and entries from a stream"
    XRANGE: "Returns the messages from a stream within a range of IDs"
    XREAD: "Returns messages from multiple streams with IDs greater"
    XREADGROUP: "Returns new or historical messages from a stream"
    XREVRANGE: "Returns the messages from a stream within a range of IDs"
    XSETID: "An internal command for replicating stream values"
    XTRIM: "Deletes messages from the beginning of a stream"
    ZADD: "Adds one or more members to a sorted set, or updates"
    ZCARD: "Returns the number of members in a sorted set"
    ZCOUNT: "Returns the count of members in a sorted set that have"
    ZDIFF: "Returns the difference between multiple sorted sets"
    ZDIFFSTORE: "Stores the difference of multiple sorted sets in a key"
    ZINCRBY: "Increments the score of a member in a sorted set"
    ZINTER: "Returns the intersect of multiple sorted sets"
    ZINTERCARD: "Returns the number of members of the intersect"
    ZINTERSTORE: "Stores the intersect of multiple sorted sets in a key"
    ZLEXCOUNT: "Returns the number of members in a sorted set within"
    ZMOVE: "Moves highest- or lowest-scoring members, or a score"
    ZMOVEMEMBER: "Moves specified members from one sorted set to another"
    ZMPOP: "Returns the highest- or lowest-scoring members from one"
    ZMSCORE: "Returns the score of one or more members in a sorted set"
    ZPOPMAX: "Returns the highest-scoring members from a sorted set"
    ZPOPMIN: "Returns the lowest-scoring members from a sorted set"
    ZRANDMEMBER: "Returns one or more random members from a sorted set"
    ZRANGE: "Returns members in a sorted set within a range of indexes"
    ZRANGEBYLEX: "Returns members in a sorted set within a lexicographical"
    ZRANGEBYSCORE: "Returns members in a sorted set within a range of scores"
    ZRANGESTORE: "Stores a range of members from sorted set in a key"
    ZRANK: "Returns the index of a member in a sorted set ordered"
    ZREM: "Removes one or more members from a sorted set"
    ZREMRANGEBYLEX: "Removes members in a sorted set within a lexicographical"
    ZREMRANGEBYRANK: "Removes members in a sorted set within a range of indexes"
    ZREMRANGEBYSCORE: "Removes members in a sorted set within a range of scores"
    ZREVRANGE: "Returns members in a sorted set within a range of indexes"
    ZREVRANGEBYLEX: "Returns members in a sorted set within a lexicographical"
    ZREVRANGEBYSCORE: "Returns members in a sorted set within a range of scores"
    ZREVRANK: "Returns the index of a member in a sorted set ordered"
    ZSCAN: "Iterates over members and scores of a sorted set"
    ZSCORE: "Returns the score of a member in a sorted set"
    ZUNION: "Returns the union of multiple sorted sets"
    ZUNIONSTORE: "Stores the union of multiple sorted sets in a key"
}}

const IREDIS_SUBCOMMANDS = [[redis_cmd subcmd description];
    [ACL CAT "Lists the ACL categories, or the commands inside"]
    [acl cat "Lists the ACL categories, or the commands inside"]
    [ACL DELUSER "Deletes ACL users, and terminates their connections"]
    [acl deluser "Deletes ACL users, and terminates their connections"]
    [ACL DRYRUN "Simulates the execution of a command by a user"]
    [acl dryrun "Simulates the execution of a command by a user"]
    [ACL GENPASS "Generates a pseudorandom, secure password"]
    [acl genpass "Generates a pseudorandom, secure password"]
    [ACL GETUSER "Lists the ACL rules of a user"]
    [acl getuser "Lists the ACL rules of a user"]
    [ACL HELP "Returns helpful text about the different subcommands"]
    [acl help "Returns helpful text about the different subcommands"]
    [ACL LIST "Dumps the effective rules in ACL file format"]
    [acl list "Dumps the effective rules in ACL file format"]
    [ACL LOAD "Reloads the rules from the configured ACL file"]
    [acl load "Reloads the rules from the configured ACL file"]
    [ACL LOG "Lists recent security events generated due to ACL rules"]
    [acl log "Lists recent security events generated due to ACL rules"]
    [ACL SAVE "Saves the effective ACL rules in the configured ACL file"]
    [acl save "Saves the effective ACL rules in the configured ACL file"]
    [ACL SETUSER "Creates and modifies an ACL user and its rules"]
    [acl setuser "Creates and modifies an ACL user and its rules"]
    [ACL USERS "Lists all ACL users"]
    [acl users "Lists all ACL users"]
    [ACL WHOAMI "Returns the authenticated username of the current"]
    [acl whoami "Returns the authenticated username of the current"]
    [BACKUP ABORT "Cancel a backup that has not been sealed yet"]
    [backup abort "Cancel a backup that has not been sealed yet"]
    [BACKUP CLEANUP "Remove a sealed backup's files and return to idle"]
    [backup cleanup "Remove a sealed backup's files and return to idle"]
    [BACKUP HELP "Return helpful text about BACKUP command parameters"]
    [backup help "Return helpful text about BACKUP command parameters"]
    [BACKUP LIST "List the immutable backup file paths pinned so far"]
    [backup list "List the immutable backup file paths pinned so far"]
    [BACKUP SEAL "Freeze the current backup (BASE + INCR + manifest)"]
    [backup seal "Freeze the current backup (BASE + INCR + manifest)"]
    [BACKUP START "Start a new backup into the configured 'backupdirname'"]
    [backup start "Start a new backup into the configured 'backupdirname'"]
    [BACKUP STATUS "Report the current backup state"]
    [backup status "Report the current backup state"]
    [BLESS CLEAR "Removes protection flags from a key"]
    [bless clear "Removes protection flags from a key"]
    [BLESS GET "Returns the active protection flags of a key"]
    [bless get "Returns the active protection flags of a key"]
    [BLESS SCAN "Incrementally iterates the blessed keys of the current"]
    [bless scan "Incrementally iterates the blessed keys of the current"]
    [BLESS SET "Adds protection flags to a key against memory pressure"]
    [bless set "Adds protection flags to a key against memory pressure"]
    [CLIENT CACHING "Instructs the server whether to track the keys"]
    [client caching "Instructs the server whether to track the keys"]
    [CLIENT GETNAME "Returns the name of the connection"]
    [client getname "Returns the name of the connection"]
    [CLIENT GETREDIR "Returns the client ID to which the connection's tracking"]
    [client getredir "Returns the client ID to which the connection's tracking"]
    [CLIENT HELP "Returns helpful text about the different subcommands"]
    [client help "Returns helpful text about the different subcommands"]
    [CLIENT ID "Returns the unique client ID of the connection"]
    [client id "Returns the unique client ID of the connection"]
    [CLIENT INFO "Returns information about the connection"]
    [client info "Returns information about the connection"]
    [CLIENT KILL "Terminates open connections"]
    [client kill "Terminates open connections"]
    [CLIENT LIST "Lists open connections"]
    [client list "Lists open connections"]
    [CLIENT NO-EVICT "Sets the client eviction mode of the connection"]
    [client no-evict "Sets the client eviction mode of the connection"]
    [CLIENT NO-TOUCH "Controls whether commands sent by the client affect"]
    [client no-touch "Controls whether commands sent by the client affect"]
    [CLIENT PAUSE "Suspends commands processing"]
    [client pause "Suspends commands processing"]
    [CLIENT REPLY "Instructs the server whether to reply to commands"]
    [client reply "Instructs the server whether to reply to commands"]
    [CLIENT SETINFO "Sets information specific to the client or connection"]
    [client setinfo "Sets information specific to the client or connection"]
    [CLIENT SETNAME "Sets the connection name"]
    [client setname "Sets the connection name"]
    [CLIENT TRACKING "Controls server-assisted client-side caching"]
    [client tracking "Controls server-assisted client-side caching"]
    [CLIENT TRACKINGINFO "Returns information about server-assisted client-side"]
    [client trackinginfo "Returns information about server-assisted client-side"]
    [CLIENT UNBLOCK "Unblocks a client blocked by a blocking command"]
    [client unblock "Unblocks a client blocked by a blocking command"]
    [CLIENT UNPAUSE "Resumes processing commands from paused clients"]
    [client unpause "Resumes processing commands from paused clients"]
    [CLUSTER ADDSLOTS "Assigns new hash slots to a node"]
    [cluster addslots "Assigns new hash slots to a node"]
    [CLUSTER ADDSLOTSRANGE "Assigns new hash slot ranges to a node"]
    [cluster addslotsrange "Assigns new hash slot ranges to a node"]
    [CLUSTER BUMPEPOCH "Advances the cluster config epoch"]
    [cluster bumpepoch "Advances the cluster config epoch"]
    [CLUSTER COUNT-FAILURE-REPORTS "Returns the number of active failure reports active"]
    [cluster count-failure-reports "Returns the number of active failure reports active"]
    [CLUSTER COUNTKEYSINSLOT "Returns the number of keys in a hash slot"]
    [cluster countkeysinslot "Returns the number of keys in a hash slot"]
    [CLUSTER DELSLOTS "Sets hash slots as unbound for a node"]
    [cluster delslots "Sets hash slots as unbound for a node"]
    [CLUSTER DELSLOTSRANGE "Sets hash slot ranges as unbound for a node"]
    [cluster delslotsrange "Sets hash slot ranges as unbound for a node"]
    [CLUSTER FAILOVER "Forces a replica to perform a manual failover"]
    [cluster failover "Forces a replica to perform a manual failover"]
    [CLUSTER FLUSHSLOTS "Deletes all slots information from a node"]
    [cluster flushslots "Deletes all slots information from a node"]
    [CLUSTER FORGET "Removes a node from the nodes table"]
    [cluster forget "Removes a node from the nodes table"]
    [CLUSTER GETKEYSINSLOT "Returns the key names in a hash slot"]
    [cluster getkeysinslot "Returns the key names in a hash slot"]
    [CLUSTER HELP "Returns helpful text about the different subcommands"]
    [cluster help "Returns helpful text about the different subcommands"]
    [CLUSTER INFO "Returns information about the state of a node"]
    [cluster info "Returns information about the state of a node"]
    [CLUSTER KEYSLOT "Returns the hash slot for a key"]
    [cluster keyslot "Returns the hash slot for a key"]
    [CLUSTER LINKS "Returns a list of all TCP links to and from peer nodes"]
    [cluster links "Returns a list of all TCP links to and from peer nodes"]
    [CLUSTER MEET "Forces a node to handshake with another node"]
    [cluster meet "Forces a node to handshake with another node"]
    [CLUSTER MIGRATION "Start, monitor and cancel slot migration"]
    [cluster migration "Start, monitor and cancel slot migration"]
    [CLUSTER MYID "Returns the ID of a node"]
    [cluster myid "Returns the ID of a node"]
    [CLUSTER MYSHARDID "Returns the shard ID of a node"]
    [cluster myshardid "Returns the shard ID of a node"]
    [CLUSTER NODES "Returns the cluster configuration for a node"]
    [cluster nodes "Returns the cluster configuration for a node"]
    [CLUSTER REPLICAS "Lists the replica nodes of a master node"]
    [cluster replicas "Lists the replica nodes of a master node"]
    [CLUSTER REPLICATE "Configure a node as replica of a master node"]
    [cluster replicate "Configure a node as replica of a master node"]
    [CLUSTER RESET "Resets a node"]
    [cluster reset "Resets a node"]
    [CLUSTER SAVECONFIG "Forces a node to save the cluster configuration to disk"]
    [cluster saveconfig "Forces a node to save the cluster configuration to disk"]
    [CLUSTER SET-CONFIG-EPOCH "Sets the configuration epoch for a new node"]
    [cluster set-config-epoch "Sets the configuration epoch for a new node"]
    [CLUSTER SETSLOT "Binds a hash slot to a node"]
    [cluster setslot "Binds a hash slot to a node"]
    [CLUSTER SHARDS "Returns the mapping of cluster slots to shards"]
    [cluster shards "Returns the mapping of cluster slots to shards"]
    [CLUSTER SLAVES "Lists the replica nodes of a master node"]
    [cluster slaves "Lists the replica nodes of a master node"]
    [CLUSTER SLOT-STATS "Return an array of slot usage statistics for slots"]
    [cluster slot-stats "Return an array of slot usage statistics for slots"]
    [CLUSTER SLOTS "Returns the mapping of cluster slots to nodes"]
    [cluster slots "Returns the mapping of cluster slots to nodes"]
    [CLUSTER SYNCSLOTS "Internal command for atomic slot migration protocol"]
    [cluster syncslots "Internal command for atomic slot migration protocol"]
    [COMMAND COUNT "Returns a count of commands"]
    [command count "Returns a count of commands"]
    [COMMAND DOCS "Returns documentary information about one, multiple"]
    [command docs "Returns documentary information about one, multiple"]
    [COMMAND GETKEYS "Extracts the key names from an arbitrary command"]
    [command getkeys "Extracts the key names from an arbitrary command"]
    [COMMAND GETKEYSANDFLAGS "Extracts the key names and access flags for an arbitrary"]
    [command getkeysandflags "Extracts the key names and access flags for an arbitrary"]
    [COMMAND HELP "Returns helpful text about the different subcommands"]
    [command help "Returns helpful text about the different subcommands"]
    [COMMAND INFO "Returns information about one, multiple or all commands"]
    [command info "Returns information about one, multiple or all commands"]
    [COMMAND LIST "Returns a list of command names"]
    [command list "Returns a list of command names"]
    [CONFIG GET "Returns the effective values of configuration parameters"]
    [config get "Returns the effective values of configuration parameters"]
    [CONFIG HELP "Returns helpful text about the different subcommands"]
    [config help "Returns helpful text about the different subcommands"]
    [CONFIG RESETSTAT "Resets the server's statistics"]
    [config resetstat "Resets the server's statistics"]
    [CONFIG REWRITE "Persists the effective configuration to file"]
    [config rewrite "Persists the effective configuration to file"]
    [CONFIG SET "Sets configuration parameters in-flight"]
    [config set "Sets configuration parameters in-flight"]
    [FUNCTION DELETE "Deletes a library and its functions"]
    [function delete "Deletes a library and its functions"]
    [FUNCTION DUMP "Dumps all libraries into a serialized binary payload"]
    [function dump "Dumps all libraries into a serialized binary payload"]
    [FUNCTION FLUSH "Deletes all libraries and functions"]
    [function flush "Deletes all libraries and functions"]
    [FUNCTION HELP "Returns helpful text about the different subcommands"]
    [function help "Returns helpful text about the different subcommands"]
    [FUNCTION KILL "Terminates a function during execution"]
    [function kill "Terminates a function during execution"]
    [FUNCTION LIST "Returns information about all libraries"]
    [function list "Returns information about all libraries"]
    [FUNCTION LOAD "Creates a library"]
    [function load "Creates a library"]
    [FUNCTION RESTORE "Restores all libraries from a payload"]
    [function restore "Restores all libraries from a payload"]
    [FUNCTION STATS "Returns information about a function during execution"]
    [function stats "Returns information about a function during execution"]
    [HIMPORT DISCARD "Removes a single session-local fieldset by name"]
    [himport discard "Removes a single session-local fieldset by name"]
    [HIMPORT DISCARDALL "Removes all session-local fieldsets for the connection"]
    [himport discardall "Removes all session-local fieldsets for the connection"]
    [HIMPORT PREPARE "Defines a session-local fieldset that maps a name"]
    [himport prepare "Defines a session-local fieldset that maps a name"]
    [HIMPORT SET "Creates a fieldset-based hash from values supplied"]
    [himport set "Creates a fieldset-based hash from values supplied"]
    [HOTKEYS GET "Returns lists of top K hotkeys depending on metrics"]
    [hotkeys get "Returns lists of top K hotkeys depending on metrics"]
    [HOTKEYS HELP "Return helpful text about HOTKEYS command parameters"]
    [hotkeys help "Return helpful text about HOTKEYS command parameters"]
    [HOTKEYS RESET "Release the resources used for hotkey tracking"]
    [hotkeys reset "Release the resources used for hotkey tracking"]
    [HOTKEYS START "Starts hotkeys tracking"]
    [hotkeys start "Starts hotkeys tracking"]
    [HOTKEYS STOP "Stops hotkeys tracking"]
    [hotkeys stop "Stops hotkeys tracking"]
    [LATENCY DOCTOR "Returns a human-readable latency analysis report"]
    [latency doctor "Returns a human-readable latency analysis report"]
    [LATENCY GRAPH "Returns a latency graph for an event"]
    [latency graph "Returns a latency graph for an event"]
    [LATENCY HELP "Returns helpful text about the different subcommands"]
    [latency help "Returns helpful text about the different subcommands"]
    [LATENCY HISTOGRAM "Returns the cumulative distribution of latencies"]
    [latency histogram "Returns the cumulative distribution of latencies"]
    [LATENCY HISTORY "Returns timestamp-latency samples for an event"]
    [latency history "Returns timestamp-latency samples for an event"]
    [LATENCY LATEST "Returns the latest latency samples for all events"]
    [latency latest "Returns the latest latency samples for all events"]
    [LATENCY RESET "Resets the latency data for one or more events"]
    [latency reset "Resets the latency data for one or more events"]
    [MEMORY DOCTOR "Outputs a memory problems report"]
    [memory doctor "Outputs a memory problems report"]
    [MEMORY HELP "Returns helpful text about the different subcommands"]
    [memory help "Returns helpful text about the different subcommands"]
    [MEMORY MALLOC-STATS "Returns the allocator statistics"]
    [memory malloc-stats "Returns the allocator statistics"]
    [MEMORY PURGE "Asks the allocator to release memory"]
    [memory purge "Asks the allocator to release memory"]
    [MEMORY STATS "Returns details about memory usage"]
    [memory stats "Returns details about memory usage"]
    [MEMORY USAGE "Estimates the memory usage of a key"]
    [memory usage "Estimates the memory usage of a key"]
    [MODULE HELP "Returns helpful text about the different subcommands"]
    [module help "Returns helpful text about the different subcommands"]
    [MODULE LIST "Returns all loaded modules"]
    [module list "Returns all loaded modules"]
    [MODULE LOAD "Loads a module"]
    [module load "Loads a module"]
    [MODULE LOADEX "Loads a module using extended parameters"]
    [module loadex "Loads a module using extended parameters"]
    [MODULE UNLOAD "Unloads a module"]
    [module unload "Unloads a module"]
    [OBJECT ENCODING "Returns the internal encoding of a Redis object"]
    [object encoding "Returns the internal encoding of a Redis object"]
    [OBJECT FREQ "Returns the logarithmic access frequency counter"]
    [object freq "Returns the logarithmic access frequency counter"]
    [OBJECT HELP "Returns helpful text about the different subcommands"]
    [object help "Returns helpful text about the different subcommands"]
    [OBJECT IDLETIME "Returns the time since the last access to a Redis object"]
    [object idletime "Returns the time since the last access to a Redis object"]
    [OBJECT REFCOUNT "Returns the reference count of a value of a key"]
    [object refcount "Returns the reference count of a value of a key"]
    [PUBSUB CHANNELS "Returns the active channels"]
    [pubsub channels "Returns the active channels"]
    [PUBSUB HELP "Returns helpful text about the different subcommands"]
    [pubsub help "Returns helpful text about the different subcommands"]
    [PUBSUB NUMPAT "Returns a count of unique pattern subscriptions"]
    [pubsub numpat "Returns a count of unique pattern subscriptions"]
    [PUBSUB NUMSUB "Returns a count of subscribers to channels"]
    [pubsub numsub "Returns a count of subscribers to channels"]
    [PUBSUB SHARDCHANNELS "Returns the active shard channels"]
    [pubsub shardchannels "Returns the active shard channels"]
    [PUBSUB SHARDNUMSUB "Returns the count of subscribers of shard channels"]
    [pubsub shardnumsub "Returns the count of subscribers of shard channels"]
    [SCRIPT DEBUG "Sets the debug mode of server-side Lua scripts"]
    [script debug "Sets the debug mode of server-side Lua scripts"]
    [SCRIPT EXISTS "Determines whether server-side Lua scripts exist"]
    [script exists "Determines whether server-side Lua scripts exist"]
    [SCRIPT FLUSH "Removes all server-side Lua scripts from the script cache"]
    [script flush "Removes all server-side Lua scripts from the script cache"]
    [SCRIPT HELP "Returns helpful text about the different subcommands"]
    [script help "Returns helpful text about the different subcommands"]
    [SCRIPT KILL "Terminates a server-side Lua script during execution"]
    [script kill "Terminates a server-side Lua script during execution"]
    [SCRIPT LOAD "Loads a server-side Lua script to the script cache"]
    [script load "Loads a server-side Lua script to the script cache"]
    [SENTINEL CKQUORUM "Checks for a Redis Sentinel quorum"]
    [sentinel ckquorum "Checks for a Redis Sentinel quorum"]
    [SENTINEL CONFIG "Configures Redis Sentinel"]
    [sentinel config "Configures Redis Sentinel"]
    [SENTINEL DEBUG "Lists or updates the current configurable parameters"]
    [sentinel debug "Lists or updates the current configurable parameters"]
    [SENTINEL FAILOVER "Forces a Redis Sentinel failover"]
    [sentinel failover "Forces a Redis Sentinel failover"]
    [SENTINEL FLUSHCONFIG "Rewrites the Redis Sentinel configuration file"]
    [sentinel flushconfig "Rewrites the Redis Sentinel configuration file"]
    [SENTINEL GET-MASTER-ADDR-BY-NAME "Returns the port and address of a master Redis instance"]
    [sentinel get-master-addr-by-name "Returns the port and address of a master Redis instance"]
    [SENTINEL HELP "Returns helpful text about the different subcommands"]
    [sentinel help "Returns helpful text about the different subcommands"]
    [SENTINEL INFO-CACHE "Returns the cached `INFO` replies from the deployment's"]
    [sentinel info-cache "Returns the cached `INFO` replies from the deployment's"]
    [SENTINEL IS-MASTER-DOWN-BY-ADDR "Determines whether a master Redis instance is down"]
    [sentinel is-master-down-by-addr "Determines whether a master Redis instance is down"]
    [SENTINEL MASTER "Returns the state of a master Redis instance"]
    [sentinel master "Returns the state of a master Redis instance"]
    [SENTINEL MASTERS "Returns a list of monitored Redis masters"]
    [sentinel masters "Returns a list of monitored Redis masters"]
    [SENTINEL MONITOR "Starts monitoring"]
    [sentinel monitor "Starts monitoring"]
    [SENTINEL MYID "Returns the Redis Sentinel instance ID"]
    [sentinel myid "Returns the Redis Sentinel instance ID"]
    [SENTINEL PENDING-SCRIPTS "Returns information about pending scripts for Redis"]
    [sentinel pending-scripts "Returns information about pending scripts for Redis"]
    [SENTINEL REMOVE "Stops monitoring"]
    [sentinel remove "Stops monitoring"]
    [SENTINEL REPLICAS "Returns a list of the monitored Redis replicas"]
    [sentinel replicas "Returns a list of the monitored Redis replicas"]
    [SENTINEL RESET "Resets Redis masters by name matching a pattern"]
    [sentinel reset "Resets Redis masters by name matching a pattern"]
    [SENTINEL SENTINELS "Returns a list of Sentinel instances"]
    [sentinel sentinels "Returns a list of Sentinel instances"]
    [SENTINEL SET "Changes the configuration of a monitored Redis master"]
    [sentinel set "Changes the configuration of a monitored Redis master"]
    [SENTINEL SIMULATE-FAILURE "Simulates failover scenarios"]
    [sentinel simulate-failure "Simulates failover scenarios"]
    [SENTINEL SLAVES "Returns a list of the monitored replicas"]
    [sentinel slaves "Returns a list of the monitored replicas"]
    [SLOWLOG GET "Returns the slow log's entries"]
    [slowlog get "Returns the slow log's entries"]
    [SLOWLOG HELP "Show helpful text about the different subcommands"]
    [slowlog help "Show helpful text about the different subcommands"]
    [SLOWLOG LEN "Returns the number of entries in the slow log"]
    [slowlog len "Returns the number of entries in the slow log"]
    [SLOWLOG RESET "Clears all entries from the slow log"]
    [slowlog reset "Clears all entries from the slow log"]
    [XGROUP CREATE "Creates a consumer group"]
    [xgroup create "Creates a consumer group"]
    [XGROUP CREATECONSUMER "Creates a consumer in a consumer group"]
    [xgroup createconsumer "Creates a consumer in a consumer group"]
    [XGROUP DELCONSUMER "Deletes a consumer from a consumer group"]
    [xgroup delconsumer "Deletes a consumer from a consumer group"]
    [XGROUP DESTROY "Destroys a consumer group"]
    [xgroup destroy "Destroys a consumer group"]
    [XGROUP HELP "Returns helpful text about the different subcommands"]
    [xgroup help "Returns helpful text about the different subcommands"]
    [XGROUP SETID "Sets the last-delivered ID of a consumer group"]
    [xgroup setid "Sets the last-delivered ID of a consumer group"]
    [XINFO CONSUMERS "Returns a list of the consumers in a consumer group"]
    [xinfo consumers "Returns a list of the consumers in a consumer group"]
    [XINFO GROUPS "Returns a list of the consumer groups of a stream"]
    [xinfo groups "Returns a list of the consumer groups of a stream"]
    [XINFO HELP "Returns helpful text about the different subcommands"]
    [xinfo help "Returns helpful text about the different subcommands"]
    [XINFO STREAM "Returns information about a stream"]
    [xinfo stream "Returns information about a stream"]
]

# --- Structured word & sequence types -------------------------------------------------------------

type iredis-host = [string@$IREDIS_LOCAL_HOSTS | string@hosts | string]
type iredis-user = [string@users | string]
type iredis-dsn = [string@iredis-dsns.value | string]
type iredis-encoding = [string@$IREDIS_ENCODINGS | string]

type iredis-uri-param = [
    "ssl_cert_reqs=" cert_reqs: string@$IREDIS_VERIFY_SSL
    | "db=" db: int
]

# `redis://[[username]:[password]]@host[:port][/db][?ssl_cert_reqs=...]`
type iredis-tcp-uri = [
    scheme: string@$IREDIS_TCP_SCHEMES
    ((user: iredis-user)? (":" pass: string)? "@")?
    host: iredis-host
    (":" port: int)?
    ("/" db: int)?
    ("?" iredis-uri-param ("&" iredis-uri-param)*)?
]

# `unix://[[username]:[password]]@/path/to/socket.sock[?db=0]`
type iredis-unix-uri = [
    "unix://"
    ((user: iredis-user)? (":" pass: string)? "@")?
    sock_path: path
    ("?db=" db: int)?
]

type iredis-uri = [iredis-tcp-uri | iredis-unix-uri]

# `remoteHost:remotePort:localHost:localPort` for SSH tunnel cluster NAT mapping
type iredis-natmap-entry = [
    remote_host: iredis-host ":" remote_port: int ":" local_host: iredis-host ":" local_port: int
]

# --- Extern declaration ---------------------------------------------------------------------------

# Interactive Redis client with auto-completion and syntax highlighting
export extern iredis [
    -h: iredis-host                                    # Server hostname (default: 127.0.0.1)
    -p: int                                            # Server TCP port (default: 6379)
    --socket(-s): path                                 # Unix domain socket (overrides host and port)
    -n: int                                            # Database number (overrides DSN/URL db)
    --username(-u): iredis-user                        # ACL username for Redis 6+ authentication
    --password(-a): string                             # Password for server authentication
    --url: iredis-uri                                  # Connection URL (redis://, rediss://, unix://)
    --dsn(-d): iredis-dsn                              # DSN alias from [alias_dsn] in iredisrc
    --[no-]newbie                                      # Show command syntax hints and help toolbar
    --iredisrc: path                                   # Path to iredisrc config (default: ~/.iredisrc)
    --decode: iredis-encoding                          # Decode byte replies with codec (e.g. utf-8)
    --client_name: string                              # Assign a name to the current connection
    --[no-]raw                                         # Force raw or formatted reply output
    --[no-]rainbow                                     # Enable or disable colorful rainbow prompt
    --[no-]shell                                       # Allow or block ! shell commands in REPL
    --[no-]pager                                       # Pipe tall output through terminal pager
    --[no-]greetings                                   # Show or hide startup greeting banner
    --verify-ssl: string@$IREDIS_VERIFY_SSL            # TLS certificate verification strategy
    --prompt: string                                   # Custom prompt template ({host}, {db}, ...)
    --natmap: list<iredis-natmap-entry>                # Cluster SSH NAT map (rHost:rPort:lHost:lPort)
    --version                                          # Show iredis version and exit
    --help                                             # Show help message and exit
    redis_cmd?: oneof<string@$IREDIS_COMMANDS, string> # Redis or IRedis command to run directly
    subcmd_or_key?: oneof<string@$IREDIS_SUBCOMMANDS.subcmd, string> # Subcommand name or first command argument
    ...redis_args: string                              # Remaining Redis command arguments
]
