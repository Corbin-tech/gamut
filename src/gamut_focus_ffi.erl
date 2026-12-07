%% gamut focus FFI — Erlang (server) side.
%% There is no DOM focus to move on the server, so this is a no-op.

-module(gamut_focus_ffi).
-export([focus_by_id/1, reveal_by_id/1]).

focus_by_id(_Id) ->
    nil.

reveal_by_id(_Id) ->
    nil.
