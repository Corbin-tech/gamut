%% gamut dialog FFI — Erlang (server) side.
%% There is no focus or scroll to manage on the server: dialogs render
%% closed until the client takes over, so the trap and the scroll lock are
%% no-ops here and never run.

-module(gamut_dialog_ffi).
-export([trap_focus/1, release_focus/1, lock_scroll/0, unlock_scroll/0]).

trap_focus(_Selector) ->
    nil.

release_focus(_Selector) ->
    nil.

lock_scroll() ->
    nil.

unlock_scroll() ->
    nil.
