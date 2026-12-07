%% gamut resizable FFI — Erlang (server) side. The server has no pointer,
%% so dragging is a no-op.

-module(gamut_resizable_ffi).
-export([follow_pointer/3]).

follow_pointer(_Id, _Vertical, _Callback) ->
    nil.
