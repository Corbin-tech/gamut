%% gamut theme FFI — Erlang (server) side. The server renders theme
%% attributes statically; runtime theme switching and the remembered
%% choice are client concerns.

-module(gamut_theme_ffi).
-export([set_theme/1, set_brand/1, saved_theme/0, saved_brand/0]).

set_theme(_Value) ->
    nil.

set_brand(_Value) ->
    nil.

saved_theme() ->
    <<"">>.

saved_brand() ->
    <<"">>.
