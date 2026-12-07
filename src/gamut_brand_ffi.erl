%% gamut brand FFI — command-line arguments (Erlang tier).
-module(gamut_brand_ffi).
-export([arguments/0]).

arguments() ->
    [unicode:characters_to_binary(A) || A <- init:get_plain_arguments()].
