%% gamut toast FFI — Erlang (server) side. Server-rendered toasts do not
%% time out, so the timer is a no-op.

-module(gamut_toast_ffi).
-export([set_timeout/2]).

set_timeout(_Ms, _Callback) ->
    nil.
