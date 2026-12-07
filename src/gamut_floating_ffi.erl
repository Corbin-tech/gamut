%% gamut floating FFI — Erlang (server) side. The server has no pointer,
%% so light dismiss is a no-op.

-module(gamut_floating_ffi).
-export([watch_outside/2, unwatch_outside/1]).

watch_outside(_Id, _Callback) ->
    nil.

unwatch_outside(_Id) ->
    nil.
