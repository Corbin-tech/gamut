%% gamut typeahead FFI — Erlang (server) side.
%% Key events only happen in the browser; on the server each key stands
%% alone.

-module(gamut_typeahead_ffi).
-export([push/1]).

push(Key) ->
    Key.
