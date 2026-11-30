type t =
  bool Atomic.t

let create () =
  Atomic.make false

let rec lock t =
  if not @@ Atomic.compare_and_set t false true then
    lock t

let unlock t =
  Atomic.set t false
