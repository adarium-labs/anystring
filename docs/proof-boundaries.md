# Proof boundaries: length and equality contracts on `String_Types`

The `String_Types` facade (`src/strings/<backend>/string_types.ads`) carries
length contracts so that a SPARK client can prove, for example,
`Length (A & B) = Length (A) + Length (B)` and the absence of overflow in `&`.
It also states `"="` as an exact content equality, so that a SPARK client can
prove that `"="` is reflexive, symmetric and transitive (see "Equality" below).
This page records what GNATprove proves, what is trusted, and what is not
claimed.

`tools/prove.sh` runs two GNATprove projects per backend: the library
(`anystrings.gpr`) and a proof-only SPARK client (`proof/prove_client.gpr`).
Both use `--no-subprojects`, so dependency crates are never analysed.

## Contracts

| Declaration | Contract |
|-------------|----------|
| `Length (Source)` | `Global => null` |
| `Null_String_Value` | `Global => null`; `Post => Length (Null_String_Value'Result) = 0` |
| `Empty_String` | On standard and wide_string `Empty_String : constant String_Type := Null_String_Value;`, so `Length (Empty_String) = 0` is provable. On vss `Empty_String : constant String_Type := Null_String_Value;` is a full declaration in the SPARK On private part, so `Length (Empty_String) = 0` and `Is_Empty (Empty_String)` are provable from the Post of `Null_String_Value` (guard: `proof/src/empty_string_client.adb`, vss only). On wide_wide_string and uxstring `Empty_String` is a deferred constant completed in the SPARK_Mode Off private part, so its length is not provable there; the proof uses `Null_String_Value`, which has the same contract. Follow-up, not in this lot: give those two backends the same private-part arrangement |
| `Is_Empty (Source)` | `Post => Is_Empty'Result = (Length (Source) = 0)` |
| `"&"` String & String | `Pre => Length (Right) <= Natural'Last - Length (Left)`; `Post => Length ("&"'Result) = Length (Left) + Length (Right)` |
| `"&"` String & Character, Character & String | `Pre => Length < Natural'Last`; `Post` adds 1 |
| `"&"` String & String (Latin-1), String & String_Type | `Pre` and `Post` in terms of `'Length` of the Latin-1 operand |
| `Concat`, `Append_Character`, `Prepend_Character` | same as the `"&"` overloads they wrap |
| `Append (Source, New_Item)` (new) | `Pre => Length (New_Item) <= Natural'Last - Length (Source)`; `Post => Length (Source) = Length (Source'Old) + Length (New_Item)` |
| `Slice (Source, Low, High)` | `Pre => Low - 1 <= Length (Source) and then High <= Length (Source)`; `Post => Length (Slice'Result) = (if High < Low then 0 else High - Low + 1)` |
| `To_String_Type (Source : String)` | standard, wide_string, wide_wide_string, vss: `Post => Length (To_String_Type'Result) = Source'Length`. uxstring: the same equality, **conditional** on ASCII input (see below) |
| `To_Latin_1 (Source)` | `Post => To_Latin_1'Result'First = 1 and then To_Latin_1'Result'Length = Length (Source)` (wide_string, wide_wide_string, vss only, see below) |
| `"=" (Left, Right)` on wide_string | `Global => null`; `Post => "="'Result = (Length (Left) = Length (Right) and then (for all I in 1 .. Length (Left) => Element (Left, I) = Element (Right, I)))` (exact, both directions) |
| `"=" (Left, Right)` on wide_wide_string, uxstring | `Global => null`; `Post => "="'Result = (Length (Left) = Length (Right) and then To_Wide_Wide_String (Left) = To_Wide_Wide_String (Right))` |
| `"=" (Left, Right)` on vss | `Global => null`; `Post => "="'Result = (Length (Left) = Length (Right) and then To_UTF_8 (Left) = To_UTF_8 (Right))` |
| `"=" (Left, Right)` on standard | unchanged: a renaming of `Standard_Strings.Equal`, whose runtime Post states the equality of the `To_String` values |
| `To_Wide_Wide_String (Source)` on uxstring | `Global => null` (trusted, as `Length`; the body is SPARK Off) |

### Equality

`"="` is the one operation whose result a proof needs to know exactly, since
reflexivity, symmetry and transitivity follow from it. On each backend the
Post states `"="` as an exact equality of a lossless observation of the stored
content, in both directions (the Boolean result equals the observation's
equality, not only an implication). The `Length` conjunct is redundant at run
time (an equal observation already implies equal length), and it is there
because `Length` is not linked to the observation by any contract that a
prover can use. No normalisation is applied on any backend.

- **standard.** `"="` is the `Ada.Strings.Unbounded` equality through the
  renaming in `standard/string_types.ads`. It is not changed by this work, and
  its Post is the GNAT runtime's (`a-strunb.ads`, lines 269-274), stating
  equality of the `To_String` values, and is SPARK On there.
- **wide_string.** The observation is the sequence of UTF-16 code units, read
  through `Element`. The body in `wide_string/string_types.adb` forwards to
  `Wide_Strings.Equal`, which compares the stored `Wide_String`, so a
  lone surrogate and U+FFFD are different code units. The façade cannot store a
  lone surrogate built by `&`: `Wide_String_Operations.From_Character` goes
  through `From_Wide_Wide_String`, which stores U+FFFD
  (`wide_string_operations.adb`, `From_Character`). So on this backend the
  surrogate case is a fact about storage, not a case of `"="`; see "Not claimed".
- **wide_wide_string.** The observation is `To_Wide_Wide_String`, which is
  lossless here because the storage holds scalar values only (text-model
  section 9.6). The body (`wide_wide_string/string_types.adb`, expression body)
  forwards to `Wide_Wide_Strings.Equal` on the unwrapped values.
- **uxstring.** The observation is `To_Wide_Wide_String` (code points, lossless:
  UXString stores scalar values only). The body (`uxstring/string_types.adb`)
  forwards to `UXString_Strings.Equal` (`uxstring/string_types.adb`, line 87). `To_Wide_Wide_String` now carries
  `Global => null`, so the Post can name it; its body is SPARK Off, as for
  `Length`.
- **vss.** The observation is `To_UTF_8` (the stored UTF-8 bytes). The body
  (`vss/string_types.adb`) forwards to `VSS_Strings.Equal`, which is
  `VSS.Implementation.UTF8_Strings.Is_Equal`: it compares the byte size and then
  the bytes (`vss_text`, `source/text/implementation/vss-implementation-utf8_strings.adb`,
  checked in the 26.2.0 source). The null value and the empty value both give
  the empty byte sequence, so they are equal.

### Where the contracted `"="` is the one used

On wide_string `String_Type` is a subtype of the runtime type
(`Unbounded_Wide_String`), so `String_Types."="` is a declaration in
`String_Types`, not a primitive of that type. On wide_wide_string, uxstring and
vss `String_Type` is a private type declared in `String_Types`, so its `"="` is
primitive. On standard `String_Type` is a subtype of `Unbounded_String`, and
`"="` renames its primitive; the runtime Post is the same statement.

| Backend | Direct call `X = Y` (where `String_Types` is visible) | Box default `"="` of a generic formal | Record component composition (predefined `=`) |
|---------|------------------------------------------------------|---------------------------------------|----------------------------------------------|
| standard | the renamed primitive, runtime Post (`a-strunb.ads:269-274`) | that primitive | the same primitive |
| wide_wide_string | contracted | contracted | contracted (primitive of the private type) |
| uxstring | contracted | contracted | contracted (primitive of the private type) |
| wide_string | contracted | the directly visible `"="`: `String_Types."="` when `String_Types` is use-visible (the Aclida case); without that, not verified here | **not contracted**: the predefined `=` uses the primitive `Ada.Strings.Wide_Unbounded."="`, which has no Post here |
| vss | contracted | contracted (the same `String_Types."="`, now a primitive of the private type) | contracted by construction: the predefined `=` of a record uses the primitive of its component type, `String_Types."="`. Not measured in this repository (see below) |

Evidence and limits. The proof client (`proof/src/eq_client.ads`) exercises
only direct calls, with `use String_Types`. The box-default row is from an
Aclida diagnosis run at 9d53ff0 (the default actual was `String_Types."="`),
not reproduced in this repository. The record-composition row on vss is not
measured here: a record check in `proof/src` would also run on wide_string,
where that composition is uncontracted, and the proof client must stay the
same on every backend. The "no Post" rows of wide_string rely on its type
declarations only. The vss container residual (the SPARK formal containers
on `String_Type`, reported from the Aclida run at 9d53ff0) is expected to be
gone after this change. It is not measured in this repository; the Aclida
measurement is the orchestrator's.

Evidence and limits. The proof client (`proof/src/eq_client.ads`) exercises
only direct calls, with `use String_Types`. The box-default row is from an
Aclida diagnosis run at 9d53ff0 (the default actual was `String_Types."="`),
not reproduced in this repository. The vss runtime path was read for this
table: `String_Types."="` (`string_types.adb`) forwards to `VSS_Strings.Equal`,
then `VSS_Operations."="`, then `VSS.Strings."="` (`vss-strings.adb:155`), which
compares the byte size and then the bytes (`VSS.Implementation.UTF8_Strings.Is_Equal`,
`vss-implementation-utf8_strings.adb:388`). The wide_string bodies were not read for
this table; its "no Post" rows rely on the type declarations (`string_types.ads`) only.

On every backend the bodies are SPARK Off: the Post is trusted, not proved. It
is checked at run time by `tests/src/eq_equivalence_test.adb`, built with
`-gnata`, which checks the result of `"="` and an independent observer on
each case (equal text built by different paths, unequal text of equal and
different length, empty values, composed against decomposed e-acute, and the
surrogate case on wide_string).

The client that uses the Post is `proof/src/eq_client.ads`: reflexivity,
symmetry and transitivity as ghost lemmas, the claim procedures
(`Reflexive`, `Symmetric`, `Transitive`, `Equal_Implies_Same_Length`), all
proved on every backend from the Post alone.

### Asymmetry: `To_String_Type` on uxstring

`UXStrings.From_UTF_8` decodes UTF-8. A Latin-1 byte above 0x7F is not one
code point, so the unconditional equality is false on uxstring. The uxstring
declaration therefore carries

```ada
Post =>
  (if (for all C of Source => Character'Pos (C) < 128)
   then Length (To_String_Type'Result) = Source'Length);
```

Standard, wide_string, wide_wide_string and vss keep the unconditional
equality: their ingress maps each Latin-1 byte to one unit.

## Proof status

Both projects were proved with `--mode=all --level=2 --checks-as-errors=on`.

| Backend | Library: checks / unproved | Client: checks / unproved | Notes |
|---------|----------------------------|---------------------------|-------|
| `standard` | 80 / 0 | 109 / 0 | Bodies SPARK On, proved from `Ada.Strings.Unbounded` contracts |
| `wide_string` | 20 / 0 | 49 / 0 | Off bodies: spec-level checks only |
| `wide_wide_string` | 20 / 0 | 49 / 0 | Off bodies: spec-level checks only; `String_Type` is private, its full view and the bridge `Wrap` / `Unwrap` in the private part of `String_Types` (text-model section 9.6); `string_types-width.ads` is SPARK Off |
| `vss` | 521 / 0 | 567 / 0 | Off bodies and OS-boundary units, see below. `String_Type` is private (see "vss: private String_Type"). Counts are the GNATprove "Total" rows of the run at this change, not the earlier figures |
| `uxstring` | 18 / 0 | 43 / 0 | `String_Type` is private, its full view and the bridge in the private part of `String_Types`, see "uxstring: private String_Type" |

The check counts of the `wide_wide_string` and `uxstring` rows are from the earlier run. They were not recounted after the bridge change. The unproved count was re-verified on both backends and both projects (0).

After the equality change (`"="` contracts and `proof/src/eq_client.ads`), every backend was proved again with `tools/prove.sh`: 0 unproved in the library and in the client on standard, wide_string, wide_wide_string, uxstring and vss. The check counts above were not recounted for this change.

## uxstring: private String_Type

`UXStrings.UXString` cannot be mentioned by any SPARK-On unit. GNATprove
(`--mode=all`, the 15.1 default) aborts with

```
uxstrings1.ads:44:58: error: function associated to aspect Iterable with dependency on globals is not allowed in SPARK
   44 |     Iterable          => (First => First, Next => Next, Has_Element => Has_Element, Element => Element),
  delayed type aspect on "UXString" is required to be in SPARK
```

Cause. `UXStrings.UXString` is declared in a package that has no SPARK
annotations (`uxstrings1.ads`). The functions named in its `Iterable` aspect
(`First`, `Next`, `Has_Element`, `Element`) therefore get a conservative
"reads globals" contract, and SPARK requires the delayed `Iterable` aspect of a
type visible in SPARK to be globals-free. Even
`subtype S is UXStrings.UXString;` in a SPARK-On unit triggers it;
`--mode=check` does not report it. The crate must not be modified here.

What fixes it, and why it is not hiding anything. On uxstring `String_Type` is a
private type declared in `String_Types`; its full view (a record holding a
`UXStrings.UXString`) is in the `SPARK_Mode => Off` private part of `String_Types`. SPARK clients see an
abstract private type plus the declared contracts, and never see
`UXStrings.UXString`. This is the same trust model as the other backends'
Off bodies: the contracts are declared in SPARK, the implementation is outside
SPARK, and the tests (built with `-gnata`) check the contracts at run time.

Why the type is declared in `String_Types`. `String_Types.Empty_String` must be a
constant. A constant of a private type cannot be initialised in the visible
part of the package that declares the type. A deferred constant hides its
value from SPARK, so the length proof uses `Null_String_Value`. As a function (the first version of this change) it broke
consumers at run time: a record component such as
`Msg : Failure_Text := Empty_String`, with `Failure_Text` a subtype with a
`Dynamic_Predicate`, copied the function result into the component without
`Adjust` and then finalized the temporary, so the `UXString` buffer was freed
twice (`malloc(): unaligned fastbin chunk detected`, found with an
AddressSanitizer build of aclida). The cure is a constant. `String_Types` now
holds the private type, `Wrap` and `Unwrap` in its private part, and
`Empty_String` is a deferred constant completed there, as on wide_wide_string.
`UXString_Wrapper` and its `Convert` child are gone: `Convert` was public, so a
client could turn any `UXStrings.UXString` into a `String_Type`. A private child
unit would have hidden it, but GNAT only lets descendants of the parent with
a private unit, and the children of `String_Types` are not descendants of
`UXString_Wrapper`.
The regression test is `tests/src/empty_string_default_test.adb`.

Units that mention `UXStrings.UXString` and are therefore `SPARK_Mode => Off`
(a leading `pragma SPARK_Mode (Off);` on the instance units, an aspect on the
others):
- `string_types.ads` (private part only),
  `uxstring_operations.ads`, `uxstring_strings.ads` (the `Anystrings`
  instance), `uxstring_utf_8_results.ads`, `uxstring_wws_decode_results.ads`
  (result instances), `uxstring_utf_8_bridge.ads`, `uxstring_wws_bridge.ads`
- the OS-boundary units `uxstring_environment.ads`, `uxstring_text_io.ads`,
  `uxstring_command_line.ads`, `uxstring_directories.ads`, `uxstring_width.ads`

Checked by removal, one at a time: the pragma on `uxstring_operations.ads`, on each of the three instance units, and on the two bridges (both together) was needed (the bridges are gone; `String_Types` now has the SPARK Off private part instead, and it proves with 0 unproved); without it gnatprove aborts with the message above. The OS-boundary units were not minimised individually.

### Public API difference on the uxstring backend

`String_Type` is no longer `subtype String_Type is UXStrings.UXString`.
Consumers of `String_Types` that stay on its surface are unaffected. These
stop compiling and must go through `String_Types`:

| Before (uxstring only) | Now |
|------------------------|-----|
| passing a `String_Type` to a `UXStrings` subprogram | `To_UTF_8` / `To_Wide_Wide_String` and rebuild, or use the `String_Types` operation |
| `for C of S loop` over a `String_Type` | `for I in 1 .. Length (S) loop ... Element (S, I)` |
| `S (I)` (Constant_Indexing) | `Element (S, I)` |
| a string literal `"abc"` as a `String_Type` | `To_String_Type ("abc")` |
| `UTF_8_Decode_Result` / `WWS_Decode_Result` as plain records | private; use `Is_Ok`, `Get_Value`, `Get_Value_Or`, `Get_Error` |
| `Env_Processor` / `Env_Filter` callbacks taking a `UXString` | same names, callbacks take `String_Types.String_Type` |
| `String_Types.Width.Grapheme.Slice`, `Width_Slice_Result.Result` of type `UXString` | same fields, now `String_Type` |

`String_Types.Command_Line`, `.Directories`, `.Environment`, `.Text_IO` and
`.Width` are now thin wrappers (real declarations plus bodies) instead of
renames, for the same reason. Their specs are `SPARK_Mode => Off`.

The same change was made on vss (section "vss: private String_Type" below).
standard and wide_string are unchanged. The interface-identity rule between
`string_types.ads` files therefore holds for the operation set and signatures
in terms of `String_Type`, but not for the representation of `String_Type`
(a private type on uxstring, wide_wide_string and vss, a concrete type on
standard and wide_string).

## vss: private String_Type

`String_Type` on vss is a private record whose full view holds a
`VSS.Strings.Virtual_String`, as on uxstring. The private part of `String_Types`
is SPARK On (no `SPARK_Mode (Off)` there). `Wrap` and `Unwrap` are SPARK On
expression functions, proved. `Empty_String` is a full constant declaration
initialised from `Null_String_Value`, so GNATprove sees the Post that gives
`Length (Empty_String) = 0`.

Why `Length` and `Null_String_Value` are completed in the private part. The
declaration of `Empty_String` calls `Null_String_Value` while the specification
is elaborated. That call runs the Post of `Null_String_Value`, which calls
`Length`. A body in the package body would not be elaborated yet, and SPARK RM
7.7(3) rejects the call (`call must appear within early call region`, found in the
scratch build of the variant). So both are expression functions in the private
part, with `SPARK_Mode => Off`: their contracts stay trusted, as on the other
backends' bodies. No name is added to the public interface.

Earlier, `Empty_String` was completed in a `SPARK_Mode (Off)` part, and the
fact was lost at 4f2db49 (proof of `Length (Empty_String) = 0` medium, unproved).
Every former rename of `string_types.ads` is a declaration with the same
profile; the contracts that the renamed generic entities carried are restated
(`Get_Length`, `Is_Null_Or_Empty`, `Get_Element`, `First_Index`,
`UTF_8_Is_Valid`, the decode accessors `Get_Value`, `Get_Error`,
`Get_Value_Or`, and the width `Pre` conditions of `String_Types.Width`).

A SPARK-On declaration whose body is SPARK Off carries `Global => null`, as
`Length` does. Without it GNATprove reported "output global ... memory
accessed through objects of access type" on these declarations (14 of them
on the first attempt). Declarations marked `SPARK_Mode => Off` are not checked
and carry no `Global`.

`String_Types.Width.Grapheme` and `Width_Slice_Result` are now declared in the
child with `String_Type` fields (as on wide_wide_string), and
`Env_Processor` / `Env_Filter` take `String_Type` arguments. The
`Default_Ellipsis` constant is a `String_Type`. `Grapheme_Cursor` and
`Grapheme_View` are private, as before.

`Grapheme.Slice` and `Width_Slice_Result.Result` are `String_Type`. The
representation of `Grapheme_View` and `Grapheme_Cursor` is private to the
child, so it cannot be built by a client.

## Case mapping: arithmetic proved, glue trusted

`To_Lower` / `To_Upper` size their result in a first pass and write it in a
second (see `src/strings/AGENTS.md`). The length contract of the facade is
trusted (the facade bodies are Off), but every index, length and overflow check
behind it is proved, on every backend, by two `SPARK_Mode => On` units that
`anystrings.gpr` analyses with the rest of the library:

| Unit | What it holds | Checks proved (standard run) |
|------|---------------|------------------------------|
| `anystrings_simple_case` | `Final_Sigma`, `Map_At`, the sizes of a mapped run in code points / UTF-16 units / UTF-8 bytes, the builders `Full_Map`, `Full_Map_UTF_16`, `Put_Mapped_UTF_8` | 26 subprograms, 0 unproved |
| `anystrings_utf_8_case` | the `standard` walker: `Decode`, `Run_Last`, pieces, `Case_Length` (pass 1), `Case_Map` (pass 2), `Simple_Lower` | 12 subprograms, 0 unproved |

How the second pass is shown to stay inside the first pass's buffer. A ghost
function (`Prefix_Size` in the first unit, `Rest_Size` in the second) is the size
of the part of the mapping already written (resp. still to write). Every loop
keeps its running count equal to it, the buffer length is the whole size, and
the postcondition of the ghost function bounds each step by what is left. The
same invariant bounds every sum by `12 * N` in `Long_Long_Integer`, so no sum
overflows whatever `N <= Natural'Last` is. An index is only formed after the
test that it exists (`K < Run'Last` before `K + 1`; `Step <= S'Last - I + 1`
before `I + (Step - 1)`), so a source of `Natural'Last` elements is handled
like any other. The ghost code and the postconditions of these two units are not
executed (`Assertion_Policy (Ghost => Ignore, Post => Ignore)` in the unit): run
at `-gnata` they would make each loop quadratic or recursive. Their `Pre` is
still checked at run time.

Not proved, by design of the units around them:
- `Anystrings_UTF_8_Replace.Decode_Replacing` and `From_UTF_16` (`SPARK_Mode`
  Off bodies) state in their `Post` that every code point is at most U+10FFFF.
  The builders take that as a precondition (`Is_Valid`); the postcondition is
  trusted for the body, and the precondition is checked at run time in the tests.
- The glue bodies (`To_Lower`, `To_Upper`, `Full_*_Length`, `Simple_To_Lower` of
  each backend) convert between the backend type and `String` or
  `Wide_Wide_String`, and call the proved functions. They contain no arithmetic.
  The `Natural (Full_Lower_Length (Source))` conversion in the facade `Post` is
  part of a subprogram skipped as `body is SPARK_Mode => Off`.

## Off units (trusted, checked at run time)

The following are `SPARK_Mode => Off`. Their contracts are declared in SPARK
specifications and are trusted, not proved. The test suite
(`tests/src/length_contracts_test.adb`) is built with `-gnata`, so the Pre/Post
of these bodies are evaluated at run time.

Length-contract bodies:
- `wide_string/string_types.adb`
- `wide_wide_string/string_types.adb`
- `uxstring/string_types.adb` (every operation of the facade: unwrap, call the
  `UXStrings`-typed implementation, wrap)
- `vss/string_types.adb`

Equality bodies (the `"="` bodies, see "Equality"): `wide_string/string_types.adb`
(new forwarding body), `vss/string_types.adb` (new forwarding body), and the
existing expression bodies of `wide_wide_string` and `uxstring`. The tests that
check them run under `-gnata` (`tests/src/eq_equivalence_test.adb`).

OS-boundary units (not part of the length surface; SPARK Off so their
access-type globals do not enter the analysis; vss only):
- `vss/vss_text_io.ads`, `vss/vss_environment.ads`, `vss/vss_command_line.ads`
- `vss/string_types-text_io.ads`, `vss/string_types-environment.ads`,
  `vss/string_types-command_line.ads`, `vss/string_types-directories.ads`

Declarations marked `SPARK_Mode => Off` on the specification (vss only):
`From_Wide_Wide_String_With_Substitute`, `From_Wide_Wide_String_Policy`,
`Index_From (Pattern : String)`, `Replace` (two `String` overloads). They
use VSS types with access-type globals. No client may rely on them in SPARK.

## Not claimed

- **`To_String_Type` equality on non-ASCII input for uxstring.** See the
  asymmetry above: the Post is conditional on ASCII.
- **`To_Latin_1` length on standard and uxstring.** Standard `To_Latin_1`
  decodes UTF-8 and writes `?` for code points above U+00FF. uxstring
  `To_String` falls back to UTF-8 when Latin-1 conversion fails. Neither
  preserves the length, so neither backend gets the `Post`.
- **Length units.** `Length` counts bytes on `standard`, Wide_Character
  slots on `wide_string`, Wide_Wide_Character slots on `wide_wide_string`,
  code points on `uxstring` and `vss`. The contracts make no character-count
  promise.
- **Generic `Anystrings`.** The generic signature (`src/anystrings.ads`) is
  unchanged. Its formals carry no contracts.
- **A lone surrogate as a distinct value on wide_string.** The façade stores a
  lone surrogate as U+FFFD (`wide_string_operations.adb`, `From_Character`), so
  no public value holds one. `"="` compares the stored code units exactly, but
  the case "lone surrogate against U+FFFD is unequal" cannot be built through
  `String_Types`. The test checks the storage fact instead.
- **The formal container instance with the default `"="`.**
  `SPARK.Containers.Formal.Unbounded_Vectors (Positive, String_Type)` is not
  instantiated by `proof/src/eq_client.ads`. The SPARK containers come from
  `sparklib`, which is not a dependency of this crate, and `spark.ads` is not on
  the client's project path. The three ghost lemmas the generic takes are proved
  as above, so the instance needs only the container dependency.
