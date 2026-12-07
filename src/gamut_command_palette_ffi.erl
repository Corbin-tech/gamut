%% gamut command palette FFI — Erlang (server) side. The server has no
%% keyboard, so the shortcut is a no-op.

-module(gamut_command_palette_ffi).
-export([listen_shortcut/2]).

listen_shortcut(_Key, _Callback) ->
    nil.
