%% gamut tabs FFI — Erlang (server) side.
%% There is no DOM focus to move on the server: tabs render their selected
%% state only, so focusing the newly selected tab is a no-op here and never
%% runs.

-module(gamut_tabs_ffi).
-export([focus_tab/1]).

focus_tab(_Id) ->
    nil.
