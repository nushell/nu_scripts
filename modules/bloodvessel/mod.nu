export def "bloodvessel digest" [file: string] { ^bloodvessel digest $file }
export def "bloodvessel verify" [file: string, digest: string, size: int] { ^bloodvessel verify $file $digest $size }
export def "bloodvessel put" [file: string, store: string] { ^bloodvessel put $file $store }
export def "bloodvessel store-verify" [digest: string, store: string] { ^bloodvessel store-verify $digest $store }
export def "bloodvessel doctor" [] { ^bloodvessel doctor }
