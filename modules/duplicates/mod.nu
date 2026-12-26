# duplicates returns the rows that correspond to duplicates of the given column.
export def duplicates  [
    column: string # Column to look duplicates at
    --count(-c) # set it to display the number of times the value is repeated.
] {
    # Group on the original values, including exact file sizes.
    group-by --to-table { get $column }
    | get items
    | where {|rows| ($rows | length) > 1 }
    | each --flatten {|rows|
        if $count {
            $rows | upsert count ($rows | length)
        } else {
            $rows
        }
    }
}

# duplicates files recursively finds duplicate files in the current working folder.
# It uses a heuristic based on duplicate files having the same size.
export def "duplicates files" [] {
    do -i {ls **/*} | where type == file | duplicates size
}


