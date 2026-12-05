%% gamut motion FFI — Erlang (server) side.
%% There is no frame loop on the server: animations never start, and the
%% reduced-motion preference cannot be known at render time.

-module(gamut_motion_ffi).
-export([request_frame/1, prefers_reduced_motion/0]).

request_frame(_Callback) ->
    nil.

prefers_reduced_motion() ->
    false.
