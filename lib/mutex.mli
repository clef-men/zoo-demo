type t

[@@@zoo{|
  predicate inv :
    val -> iprop -> iprop
  : persistent

  predicate locked :
    val -> iprop
  : exclusive
|}]

val create :
  unit -> t
[@@zoo.spec{|
  parameters
    ()
  requires
    P
  ensures
    inv result P
|}]

val lock :
  t -> unit
[@@zoo.spec{|
  parameters
    t
  requires
    inv t P
  ensures
    locked t
  , P
|}]

val unlock :
  t -> unit
[@@zoo.spec{|
  parameters
    t
  requires
    inv t P
  , locked t
  , P
|}]
