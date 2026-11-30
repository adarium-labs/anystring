-------------------------------------------------------------------------------
--  String_Types - VSS Configuration
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

--  @summary
--  The vss variant of String_Types, over VSS.Strings.Virtual_String.
--
--  @description
--  String_Type is PRIVATE on this backend, as on wide_wide_string and
--  uxstring. Its full view (in the private part) holds a Virtual_String, and
--  the only bridge between the two, Wrap and Unwrap, is private too: it is
--  visible to this package and its children, never to a client. So the
--  operation set is the one façade-owned operation set of this package: a
--  client can build or change a value only through it.
--
--  Length and Element operate on Unicode code points (Virtual_Character),
--  matching the uxstring backend's semantics.
--
--  The public surface is the same as on the other backends. Only the full
--  views of the private types differ.
--
--  A SPARK-On declaration whose body is SPARK_Mode Off carries Global => null
--  (trusted, like Length). Without it GNATprove reported "output global
--  ... memory accessed through objects of access type" on these declarations.
--  Declarations marked SPARK_Mode => Off are not checked and carry no Global.
--
--  To use this variant, set `STRING_TYPE` environment variable to `vss`.

with Ada.Containers;
with Anystrings_Invalid_Policy;
with Anystrings_UTF_8;
with VSS.Strings;
with VSS_Operations;
with VSS_UTF_8_Results;
with VSS_WWS_Decode_Results;

package String_Types
  with SPARK_Mode
is

   type String_Type is private;
   subtype Character_Type is Wide_Wide_Character;

   function Length (Source : String_Type) return Natural
   with Global => null;

   function Is_Empty (Source : String_Type) return Boolean
   with Global => null, Post => Is_Empty'Result = (Length (Source) = 0);

   function Null_String_Value return String_Type
   with Global => null, Post => Length (Null_String_Value'Result) = 0;

   --  Completed in the private part (a deferred constant).
   Empty_String : constant String_Type;

   function Get_Length (Source : String_Type) return Natural
   with Global => null, Post => Get_Length'Result = Length (Source);

   function Is_Null_Or_Empty (Source : String_Type) return Boolean
   with Global => null, Post => Is_Null_Or_Empty'Result = Is_Empty (Source);

   function Element (Source : String_Type; Index : Positive) return Character_Type
   with Global => null;

   function Get_Element (Source : String_Type; Index : Positive) return Character_Type
   with Global => null, Pre => Index <= Length (Source) and then not Is_Empty (Source);

   function First_Index (Source : String_Type) return Positive
   with Global => null, Pre => not Is_Empty (Source);

   function Last_Index (Source : String_Type) return Natural
   with Global => null;

   function Contains (Source : String_Type; Pattern : String_Type) return Boolean
   with Global => null;

   function "&" (Left : String_Type; Right : String_Type) return String_Type
   with
     Global => null,
     Pre    => Length (Right) <= Natural'Last - Length (Left),
     Post   => Length ("&"'Result) = Length (Left) + Length (Right);

   function "&" (Left : String_Type; Right : Character_Type) return String_Type
   with Global => null, Pre => Length (Left) < Natural'Last, Post => Length ("&"'Result) = Length (Left) + 1;

   function "&" (Left : Character_Type; Right : String_Type) return String_Type
   with Global => null, Pre => Length (Right) < Natural'Last, Post => Length ("&"'Result) = 1 + Length (Right);

   function "&" (Left : String_Type; Right : String) return String_Type
   with
     Global => null,
     Pre    => Right'Length <= Natural'Last - Length (Left),
     Post   => Length ("&"'Result) = Length (Left) + Right'Length;

   function "&" (Left : String; Right : String_Type) return String_Type
   with
     Global => null,
     Pre    => Left'Length <= Natural'Last - Length (Right),
     Post   => Length ("&"'Result) = Left'Length + Length (Right);

   function Concat (Left : String_Type; Right : String_Type) return String_Type
   with
     Global => null,
     Pre    => Length (Right) <= Natural'Last - Length (Left),
     Post   => Length (Concat'Result) = Length (Left) + Length (Right);

   function Append_Character (Left : String_Type; Right : Character_Type) return String_Type
   with
     Global => null,
     Pre    => Length (Left) < Natural'Last,
     Post   => Length (Append_Character'Result) = Length (Left) + 1;

   function Prepend_Character (Left : Character_Type; Right : String_Type) return String_Type
   with
     Global => null,
     Pre    => Length (Right) < Natural'Last,
     Post   => Length (Prepend_Character'Result) = 1 + Length (Right);

   procedure Append (Source : in out String_Type; New_Item : String_Type)
   with
     Global => null,
     Pre    => Length (New_Item) <= Natural'Last - Length (Source),
     Post   => Length (Source) = Length (Source'Old) + Length (New_Item);

   function To_UTF_8 (Source : String_Type) return String
   with Global => null;

   --  @summary Equality of the stored UTF-8 bytes. VSS compares the byte size
   --  and then the bytes (VSS.Implementation.UTF8_Strings.Is_Equal), so this
   --  is lossless and total. The null value and the empty value both give "".
   --  No normalisation is applied. Declared with a contract, not a renaming.
   --  Not a primitive of the runtime type: record composition uses
   --  VSS.Strings."=", which has no contract (docs/proof-boundaries.md,
   --  "Where the contracted = is the one used").
   overriding
   function "=" (Left, Right : String_Type) return Boolean
   with
     Global => null,
     Post   =>
       "="'Result
       = (Length (Left) = Length (Right)
          and then To_UTF_8 (Left) = To_UTF_8 (Right));

   function "<" (Left, Right : String_Type) return Boolean
   with Global => null;

   function "<=" (Left, Right : String_Type) return Boolean
   with Global => null;

   function ">" (Left, Right : String_Type) return Boolean
   with Global => null;

   function ">=" (Left, Right : String_Type) return Boolean
   with Global => null;

   function To_String_Type (Source : String) return String_Type
   with Global => null, Post => Length (To_String_Type'Result) = Source'Length;

   function To_Latin_1 (Source : String_Type) return String
   with Global => null, Post => To_Latin_1'Result'First = 1 and then To_Latin_1'Result'Length = Length (Source);

   --  ----- UTF-8 boundary (FUNC-UTF8-001..013, NFR-UTF8-006) -----

   --  @relation FUNC-UTF8-001, FUNC-UTF8-002, FUNC-UTF8-003, FUNC-UTF8-008,
   --            FUNC-UTF8-013, NFR-UTF8-006

   subtype UTF_8_Decode_Error is Anystrings_UTF_8.UTF_8_Decode_Error;

   --  Re-export enum literals so that "use String_Types" makes them
   --  directly visible to callers (a subtype alone does not do this in Ada).
   Invalid_Lead_Byte       : constant UTF_8_Decode_Error := Anystrings_UTF_8.Invalid_Lead_Byte;
   Truncated_Sequence      : constant UTF_8_Decode_Error := Anystrings_UTF_8.Truncated_Sequence;
   Invalid_Continuation    : constant UTF_8_Decode_Error := Anystrings_UTF_8.Invalid_Continuation;
   Overlong_Encoding       : constant UTF_8_Decode_Error := Anystrings_UTF_8.Overlong_Encoding;
   Surrogate_Code_Point    : constant UTF_8_Decode_Error := Anystrings_UTF_8.Surrogate_Code_Point;
   Code_Point_Out_Of_Range : constant UTF_8_Decode_Error := Anystrings_UTF_8.Code_Point_Out_Of_Range;

   function "=" (Left, Right : UTF_8_Decode_Error) return Boolean renames Anystrings_UTF_8."=";

   --  Private on this backend (it holds a String_Type), see the full view below.
   type UTF_8_Decode_Result is private;

   function From_UTF_8 (Source : String) return UTF_8_Decode_Result
   with Global => null;

   --  ----- Wide_Wide_String boundary (code-point interchange) -----

   --  @summary Extract the storage as a Wide_Wide_String of code-points.
   --  Total; never raises. VSS stores validated Unicode scalars.
   function To_Wide_Wide_String (Source : String_Type) return Wide_Wide_String
   with Global => null;

   --  @summary Number of code points To_Wide_Wide_String (Source) yields.
   --  Equal to To_Wide_Wide_String (Source)'Length. Linear, allocation-free.
   function Code_Point_Length (Source : String_Type) return Natural
   with Global => null;

   --  @summary Build a String_Type from a Wide_Wide_String. Total; never
   --  raises. Surrogate code-points and values greater than U+10FFFF are
   --  substituted with `Invalid_Substitute_Codepoint` before being
   --  embedded in the result.
   function From_Wide_Wide_String (Source : Wide_Wide_String) return String_Type
   with Global => null;

   --  @summary The Unicode code-point this backend emits for invalid input
   --  code-points (surrogates or values > U+10FFFF). The vss backend uses
   --  U+FFFD REPLACEMENT CHARACTER.
   Invalid_Substitute_Codepoint : constant Wide_Wide_Character := Wide_Wide_Character'Val (16#FFFD#);

   --  ----- Wide_Wide_String boundary - per-call invalid-code-point policy -----
   --  (Fix 2 Tier 2)

   subtype Invalid_Codepoint_Policy is Anystrings_Invalid_Policy.Invalid_Codepoint_Policy;

   Backend_Default : constant Invalid_Codepoint_Policy := Anystrings_Invalid_Policy.Backend_Default;
   Substitute_With : constant Invalid_Codepoint_Policy := Anystrings_Invalid_Policy.Substitute_With;
   Skip            : constant Invalid_Codepoint_Policy := Anystrings_Invalid_Policy.Skip;
   Report_As_Error : constant Invalid_Codepoint_Policy := Anystrings_Invalid_Policy.Report_As_Error;

   function "=" (Left, Right : Invalid_Codepoint_Policy) return Boolean renames Anystrings_Invalid_Policy."=";

   subtype WWS_Error_Kind is Anystrings_Invalid_Policy.WWS_Error_Kind;

   Surrogate_Codepoint    : constant WWS_Error_Kind := Anystrings_Invalid_Policy.Surrogate_Codepoint;
   Out_Of_Range_Codepoint : constant WWS_Error_Kind := Anystrings_Invalid_Policy.Out_Of_Range_Codepoint;

   function "=" (Left, Right : WWS_Error_Kind) return Boolean renames Anystrings_Invalid_Policy."=";

   subtype WWS_Failure is Anystrings_Invalid_Policy.WWS_Failure;

   --  Private on this backend (it holds a String_Type), like UTF_8_Decode_Result.
   type WWS_Decode_Result is private;

   function Is_Ok (R : WWS_Decode_Result) return Boolean
   with Global => null;

   function Get_Value (R : WWS_Decode_Result) return String_Type
   with Global => null, Pre => Is_Ok (R);

   function Get_Value_Or (R : WWS_Decode_Result; Fallback : String_Type) return String_Type
   with
     Global => null,
     Post =>
       (if Is_Ok (R) then Get_Value_Or'Result = Get_Value (R)
        else Get_Value_Or'Result = Fallback);

   function Get_Error (R : WWS_Decode_Result) return WWS_Failure
   with Global => null, Pre => not Is_Ok (R);

   function From_Wide_Wide_String_With_Substitute
     (Source : Wide_Wide_String; Substitute : Wide_Wide_Character) return String_Type
   with Pre => Anystrings_Invalid_Policy.Is_Valid_Scalar (Substitute), SPARK_Mode => Off;

   function From_Wide_Wide_String_Skip_Invalid (Source : Wide_Wide_String) return String_Type
   with Global => null;

   function From_Wide_Wide_String_Checked (Source : Wide_Wide_String) return WWS_Decode_Result
   with Global => null;

   function From_Wide_Wide_String_Policy
     (Source     : Wide_Wide_String;
      Policy     : Invalid_Codepoint_Policy;
      Substitute : Wide_Wide_Character := Wide_Wide_Character'Val (16#FFFD#)) return String_Type
   is (if Policy = Backend_Default
       then From_Wide_Wide_String (Source)
       elsif Policy = Substitute_With
       then From_Wide_Wide_String_With_Substitute (Source, Substitute)
       else From_Wide_Wide_String_Skip_Invalid (Source))
   with
     Pre        =>
       Policy /= Report_As_Error
       and then (if Policy = Substitute_With then Anystrings_Invalid_Policy.Is_Valid_Scalar (Substitute)),
     SPARK_Mode => Off;

   function Is_Ok (R : UTF_8_Decode_Result) return Boolean
   with Global => null;

   function Get_Value (R : UTF_8_Decode_Result) return String_Type
   with Global => null, Pre => Is_Ok (R);

   --  @relation FUNC-UTF8-014, NFR-UTF8-002
   function Get_Value_Or (R : UTF_8_Decode_Result; Fallback : String_Type) return String_Type
   with
     Global => null,
     Post =>
       (if Is_Ok (R) then Get_Value_Or'Result = Get_Value (R)
        else Get_Value_Or'Result = Fallback);

   function Get_Error (R : UTF_8_Decode_Result) return UTF_8_Decode_Error
   with Global => null, Pre => not Is_Ok (R);

   function As_UTF_8 (Source : String_Type) return String
   with Global => null;

   function Decode_UTF_8 (Source : String) return UTF_8_Decode_Result
   with Global => null;

   function UTF_8_Is_Valid (Source : String) return Boolean
   with Global => null, Post => UTF_8_Is_Valid'Result = Is_Ok (From_UTF_8 (Source));

   function Hash (Key : String_Type) return Ada.Containers.Hash_Type
   with Global => null;

   function Slice (Source : String_Type; Low : Positive; High : Natural) return String_Type
   with
     Global => null,
     Pre    => Low - 1 <= Length (Source) and then High <= Length (Source),
     Post   => Length (Slice'Result) = (if High < Low then 0 else High - Low + 1);

   function Index (Source : String_Type; Pattern : String_Type) return Natural
   with Global => null;

   function Index (Source : String_Type; Pattern : String) return Natural
   with Global => null;

   function Index_From (Source : String_Type; Pattern : String_Type; Starting_At : Positive) return Natural
   with Global => null;

   function Index_From (Source : String_Type; Pattern : String; Starting_At : Positive) return Natural
   with SPARK_Mode => Off;

   function Index_Reverse (Source : String_Type; Pattern : String_Type) return Natural
   with Global => null;

   function Replace (Source : String_Type; Pattern : String_Type; By : String_Type) return String_Type
   with Global => null;

   function Replace (Source : String_Type; Pattern : String; By : String_Type) return String_Type
   with SPARK_Mode => Off;

   function Replace (Source : String_Type; Pattern : String_Type; By : String) return String_Type
   with SPARK_Mode => Off;

   function Head (Source : String_Type; Count : Natural; Pad : Character_Type) return String_Type
   with Global => null;

   function Tail (Source : String_Type; Count : Natural; Pad : Character_Type) return String_Type
   with Global => null;

   --  @summary Length, in the backend's Length unit, of To_Lower (Source) and
   --  To_Upper (Source), computed without building the result (pass 1 of the
   --  two-pass mapping). The unit is UTF-8 bytes on standard, UTF-16 units on
   --  wide_string, and code points on wide_wide_string, uxstring and vss.
   function Full_Lower_Length (Source : String_Type) return Long_Long_Integer
   with Global => null;

   function Full_Upper_Length (Source : String_Type) return Long_Long_Integer
   with Global => null;

   --  @summary Full Unicode case mapping: UnicodeData simple mappings, the
   --  unconditional SpecialCasing entries and the Final_Sigma rule (Unicode 3.13),
   --  from the generated UCD 15.1.0 tables. The same code points on every backend.
   --  @description The result has exactly Full_Lower_Length (Source) (resp.
   --  Full_Upper_Length (Source)) units of Length. The precondition keeps that
   --  length within Natural'Last; it is not clamped.
   function To_Lower (Source : String_Type) return String_Type
   with
     Global => null,
     Pre  => Full_Lower_Length (Source) <= Long_Long_Integer (Natural'Last),
     Post => Length (To_Lower'Result) = Natural (Full_Lower_Length (Source));

   function To_Upper (Source : String_Type) return String_Type
   with
     Global => null,
     Pre  => Full_Upper_Length (Source) <= Long_Long_Integer (Natural'Last),
     Post => Length (To_Upper'Result) = Natural (Full_Upper_Length (Source));

   --  @summary Simple lower-case mapping: one code point in, one code point
   --  out (Unicode simple mapping, not the full mapping of To_Lower).
   --  Trusted, not proved (SPARK_Mode Off body), see src/strings/AGENTS.md.
   function Simple_To_Lower (Source : String_Type) return String_Type
   with Global => null, Post => Length (Simple_To_Lower'Result) = Length (Source);

   function Starts_With (Source : String_Type; Prefix : String_Type) return Boolean
   with Global => null;

   function Starts_With (Source : String_Type; Prefix : String) return Boolean
   with Global => null;

   function Ends_With (Source : String_Type; Suffix : String_Type) return Boolean
   with Global => null;

   function Trim (Source : String_Type) return String_Type
   with Global => null;

   function From_Character (C : Character_Type) return String_Type
   with Global => null;

   function Is_Equals_Sign (C : Character_Type) return Boolean
   is (Wide_Wide_Character'Pos (C) = Character'Pos ('='));

   function Is_Dash (C : Character_Type) return Boolean
   is (Wide_Wide_Character'Pos (C) = Character'Pos ('-'));

   ---------------------------------------------------------------------------
   --  Character Classification & Case Mapping
   ---------------------------------------------------------------------------
   --  Unicode-aware via Ada.Wide_Wide_Characters.Handling (guarded against
   --  surrogates and code points > U+10FFFF). Is_Whitespace includes
   --  ASCII + Unicode Space_Separator. Is_Line_Terminator covers LF, CR,
   --  NEL (U+0085), LS (U+2028), PS (U+2029).

   function Is_Alphanumeric (C : Character_Type) return Boolean
   with Global => null;

   function Is_Control (C : Character_Type) return Boolean
   with Global => null;

   function Is_Digit (C : Character_Type) return Boolean
   with Global => null;

   function Is_Graphic (C : Character_Type) return Boolean
   with Global => null;

   function Is_Hex_Digit (C : Character_Type) return Boolean
   with Global => null;

   function Is_Letter (C : Character_Type) return Boolean
   with Global => null;

   function Is_Line_Terminator (C : Character_Type) return Boolean
   with Global => null;

   function Is_Lower (C : Character_Type) return Boolean
   with Global => null;

   function Is_Upper (C : Character_Type) return Boolean
   with Global => null;

   function Is_Whitespace (C : Character_Type) return Boolean
   with Global => null;

   function To_Lower (C : Character_Type) return Character_Type
   with Global => null;

   function To_Upper (C : Character_Type) return Character_Type
   with Global => null;

   ---------------------------------------------------------------------------

private
   --  The full view of String_Type, and the only bridge to the Virtual_String
   --  representation. Wrap and Unwrap are private: a client cannot name them.
   --  The children of String_Types see this part and use the bridge.
   --
   --  This part is SPARK On (no SPARK_Mode Off here): Empty_String is a
   --  full constant declaration that GNATprove must see with its initial
   --  value, so that Length (Empty_String) = 0 is provable from the Post of
   --  Null_String_Value. Bodies that SPARK cannot analyse are marked with
   --  SPARK_Mode => Off on the declaration itself.
   type String_Type is record
      Value : VSS.Strings.Virtual_String;
   end record;

   function Wrap (Source : VSS.Strings.Virtual_String) return String_Type
   is ((Value => Source));

   function Unwrap (Source : String_Type) return VSS.Strings.Virtual_String
   is (Source.Value);

   --  Length and Null_String_Value are completed here, not in the package
   --  body, for elaboration: the declaration of Empty_String below calls
   --  Null_String_Value while this specification is elaborated. That call
   --  runs Null_String_Value's Post, which calls Length. A body in the .adb
   --  would not be elaborated yet (access before elaboration, SPARK RM
   --  7.7(3): the call must lie within the early call region of the body).
   --  Both bodies are expression functions with SPARK_Mode => Off, so their
   --  declared contracts are trusted, as before (docs/proof-boundaries.md).
   function Length (Source : String_Type) return Natural
   is (VSS_Operations.Length (Unwrap (Source)))
   with SPARK_Mode => Off;

   function Null_String_Value return String_Type
   is ((Value => VSS_Operations.Null_Virtual_String))
   with SPARK_Mode => Off;

   --  Full declaration: GNATprove sees the call and the Post of
   --  Null_String_Value, so Length (Empty_String) = 0 is provable.
   Empty_String : constant String_Type := Null_String_Value;

   type UTF_8_Decode_Result is record
      Inner : VSS_UTF_8_Results.UTF_8_Decode_Result;
   end record;

   type WWS_Decode_Result is record
      Inner : VSS_WWS_Decode_Results.WWS_Decode_Result;
   end record;

end String_Types;
