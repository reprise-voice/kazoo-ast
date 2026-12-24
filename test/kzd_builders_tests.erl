%%%-----------------------------------------------------------------------------
%%% @doc
%%% This Source Code Form is subject to the terms of the Mozilla Public
%%% License, v. 2.0. If a copy of the MPL was not distributed with this
%%% file, You can obtain one at https://mozilla.org/MPL/2.0/.
%%%
%%% @end
%%%-----------------------------------------------------------------------------
-module(kzd_builders_tests).

-include_lib("eunit/include/eunit.hrl").

default_value_test_() ->
    [{"no default", ?_assertEqual("'undefined'", default("get_list_value", 'undefined'))}
    ,{"empty list", ?_assertEqual("[]", default("get_list_value", []))}
    ,{"list of strings"
     ,?_assertEqual("[<<\"waiting\">>, <<\"longest_wait\">>]"
                   ,default("get_list_value", [<<"waiting">>, <<"longest_wait">>])
                   )
     }
    ,{"list of numbers and booleans"
     ,?_assertEqual("[49, 50, 'true']", default("get_list_value", [49, 50, 'true']))
     }
    ,{"empty object", ?_assertEqual("kz_json:new()", default("get_json_value", kz_json:new()))}
    ,{"string of a composite type", ?_assertEqual("<<\"any\">>", default("get_value", <<"any">>))}
    ,{"integer", ?_assertEqual("5", default("get_integer_value", 5))}
    ,{"boolean", ?_assertEqual("'false'", default("get_boolean_value", 'false'))}
    ].

%% what is written has to read back as the default itself
default_value_reads_back_test_() ->
    [?_assertEqual(Default, eval(default("get_list_value", Default)))
     || Default <- [[<<"1">>, <<"*">>, <<"#">>]
                   ,[<<"a \"quoted\" \\ string\n">>, <<>>, <<"caf\303\251">>, <<255, 0>>]
                   ,[1, 2.5, 'false', [<<"nested">>]]
                   ]
    ].

unsupported_default_test_() ->
    Object = kz_json:from_list([{<<"key">>, <<"value">>}]),
    [?_assertError({'unsupported_default', Object}, default("get_json_value", Object))
    ,?_assertError({'unsupported_default', Object}, default("get_list_value", [Object]))
    ].

default(JSONGetterFun, Default) ->
    Schema = kz_json:from_list([{<<"default">>, Default}]),
    unicode:characters_to_list(iolist_to_binary(kzd_builders:default_value(Schema, JSONGetterFun))).

eval(Source) ->
    {'ok', Tokens, _} = erl_scan:string(Source ++ "."),
    {'ok', Exprs} = erl_parse:parse_exprs(Tokens),
    {'value', Value, _} = erl_eval:exprs(Exprs, []),
    Value.
