-------------------------------------------------------------------------------
--  String_Types - VSS Configuration
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

--  @summary
--  Re-exports string types and operations from the VSS instantiation.
--
--  @description
--  This is the VSS variant of String_Types. It provides full Unicode
--  support backed by VSS.Strings.Virtual_String. Length and Element
--  operate on Unicode code points (Virtual_Character), matching the
--  uxstring backend's semantics.
--
--  To use this variant, set `STRING_TYPE` environment variable to `vss`.

with Ada.Containers;
with Anystrings_Invalid_Policy;
with Anystrings_UTF_8;
with VSS.Strings;
with String_Empty_Value;
with VSS_Operations;
with VSS_Strings;
with VSS_UTF_8_Bridge;
with VSS_UTF_8_Results;
with VSS_WWS_Bridge;
with VSS_WWS_Decode_Results;

package String_Types
  with SPARK_Mode
is

   subtype String_Type is VSS.Strings.Virtual_String;
   subtype Character_Type is Wide_Wide_Character;

   function Length (Source : String_Type) return Natural
   is (String_Empty_Value.Length (Source))
   with Global => null;

   function Is_Empty (Source : String_Type) return Boolean
   with Global => null, Post => Is_Empty'Result = (Length (Source) = 0);

   function Null_String_Value return String_Type
   is (String_Empty_Value.Null_String_Value)
   with Global => null, Post => Length (Null_String_Value'Result) = 0;

   Empty_String : constant String_Type := Null_String_Value;

   function Get_Length (Source : String_Type) return Natural renames VSS_Strings.Get_Length;

   function Is_Null_Or_Empty (Source : String_Type) return Boolean renames VSS_Strings.Is_Null_Or_Empty;

   function Element (Source : String_Type; Index : Positive) return Character_Type renames VSS_Operations.Element;

   function Get_Element (Source : String_Type; Index : Positive) return Character_Type renames VSS_Strings.Get_Element;

   function First_Index (Source : String_Type) return Positive renames VSS_Strings.First_Index;

   function Last_Index (Source : String_Type) return Natural renames VSS_Strings.Last_Index;

   function Contains (Source : String_Type; Pattern : String_Type) return Boolean renames VSS_Strings.Contains;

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

   function To_UTF_8 (Source : String_Type) return String renames VSS_Operations.To_UTF_8;

   --  @summary Equality of the stored UTF-8 bytes. VSS compares the byte size
   --  and then the bytes (VSS.Implementation.UTF8_Strings.Is_Equal), so this
   --  is lossless and total. The null value and the empty value both give "".
   --  No normalisation is applied. Declared with a contract, not a renaming.
   --  Not a primitive of the runtime type: record composition uses
   --  VSS.Strings."=", which has no contract (docs/proof-boundaries.md,
   --  "Where the contracted = is the one used").
   function "=" (Left, Right : String_Type) return Boolean
   with
     Global => null,
     Post   =>
       "="'Result
       = (Length (Left) = Length (Right)
          and then To_UTF_8 (Left) = To_UTF_8 (Right));

   function "<" (Left, Right : String_Type) return Boolean renames VSS_Strings.Less_Than;

   function "<=" (Left, Right : String_Type) return Boolean renames VSS_Strings.Less_Or_Equal;

   function ">" (Left, Right : String_Type) return Boolean renames VSS_Strings.Greater_Than;

   function ">=" (Left, Right : String_Type) return Boolean renames VSS_Strings.Greater_Or_Equal;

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

   subtype UTF_8_Decode_Result is VSS_UTF_8_Results.UTF_8_Decode_Result;

   function From_UTF_8 (Source : String) return UTF_8_Decode_Result renames VSS_UTF_8_Bridge.From_UTF_8_VSS;

   --  ----- Wide_Wide_String boundary (code-point interchange) -----

   --  @summary Extract the storage as a Wide_Wide_String of code-points.
   --  Total; never raises. VSS stores validated Unicode scalars.
   function To_Wide_Wide_String (Source : String_Type) return Wide_Wide_String
   renames VSS_Operations.To_Wide_Wide_String;

   --  @summary Number of code points To_Wide_Wide_String (Source) yields.
   --  Equal to To_Wide_Wide_String (Source)'Length. Linear, allocation-free.
   function Code_Point_Length (Source : String_Type) return Natural
   renames VSS_Operations.Code_Point_Length;

   --  @summary Build a String_Type from a Wide_Wide_String. Total; never
   --  raises. Surrogate code-points and values greater than U+10FFFF are
   --  substituted with `Invalid_Substitute_Codepoint` before being
   --  embedded in the result.
   function From_Wide_Wide_String (Source : Wide_Wide_String) return String_Type
   renames VSS_Operations.From_Wide_Wide_String;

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

   subtype WWS_Decode_Result is VSS_WWS_Decode_Results.WWS_Decode_Result;

   function Is_Ok (R : WWS_Decode_Result) return Boolean renames VSS_WWS_Decode_Results.Is_Ok;

   function Get_Value (R : WWS_Decode_Result) return String_Type renames VSS_WWS_Decode_Results.Get_Value;

   function Get_Value_Or (R : WWS_Decode_Result; Fallback : String_Type) return String_Type
   renames VSS_WWS_Decode_Results.Get_Value_Or;

   function Get_Error (R : WWS_Decode_Result) return WWS_Failure renames VSS_WWS_Decode_Results.Get_Error;

   function From_Wide_Wide_String_With_Substitute
     (Source : Wide_Wide_String; Substitute : Wide_Wide_Character) return String_Type
   is (VSS_Operations.From_Wide_Wide_String_With_Substitute (Source, Substitute))
   with Pre => Anystrings_Invalid_Policy.Is_Valid_Scalar (Substitute), SPARK_Mode => Off;

   function From_Wide_Wide_String_Skip_Invalid (Source : Wide_Wide_String) return String_Type
   renames VSS_Operations.From_Wide_Wide_String_Skip_Invalid;

   function From_Wide_Wide_String_Checked (Source : Wide_Wide_String) return WWS_Decode_Result
   renames VSS_WWS_Bridge.From_Wide_Wide_String_VSS_Checked;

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

   function Is_Ok (R : UTF_8_Decode_Result) return Boolean renames VSS_UTF_8_Results.Is_Ok;

   function Get_Value (R : UTF_8_Decode_Result) return String_Type renames VSS_UTF_8_Results.Get_Value;

   --  @relation FUNC-UTF8-014, NFR-UTF8-002
   function Get_Value_Or (R : UTF_8_Decode_Result; Fallback : String_Type) return String_Type
   renames VSS_UTF_8_Results.Get_Value_Or;

   function Get_Error (R : UTF_8_Decode_Result) return UTF_8_Decode_Error renames VSS_UTF_8_Results.Get_Error;

   function As_UTF_8 (Source : String_Type) return String renames VSS_Strings.As_UTF_8;

   function Decode_UTF_8 (Source : String) return UTF_8_Decode_Result renames VSS_Strings.Decode_UTF_8;

   function UTF_8_Is_Valid (Source : String) return Boolean renames VSS_Strings.UTF_8_Is_Valid;

   function Hash (Key : String_Type) return Ada.Containers.Hash_Type renames VSS_Operations.Hash;

   function Slice (Source : String_Type; Low : Positive; High : Natural) return String_Type
   with
     Global => null,
     Pre    => Low - 1 <= Length (Source) and then High <= Length (Source),
     Post   => Length (Slice'Result) = (if High < Low then 0 else High - Low + 1);

   function Index (Source : String_Type; Pattern : String_Type) return Natural renames VSS_Operations.Index;

   function Index (Source : String_Type; Pattern : String) return Natural renames VSS_Operations.Index_Latin_1;

   function Index_From (Source : String_Type; Pattern : String_Type; Starting_At : Positive) return Natural
   renames VSS_Operations.Index_From;

   function Index_From (Source : String_Type; Pattern : String; Starting_At : Positive) return Natural
   is (VSS_Operations.Index_From (Source, VSS_Operations.To_Virtual_String (Pattern), Starting_At))
   with SPARK_Mode => Off;

   function Index_Reverse (Source : String_Type; Pattern : String_Type) return Natural
   renames VSS_Operations.Index_Reverse;

   function Replace (Source : String_Type; Pattern : String_Type; By : String_Type) return String_Type
   renames VSS_Strings.Replace;

   function Replace (Source : String_Type; Pattern : String; By : String_Type) return String_Type
   is (VSS_Strings.Replace (Source, VSS_Operations.To_Virtual_String (Pattern), By))
   with SPARK_Mode => Off;

   function Replace (Source : String_Type; Pattern : String_Type; By : String) return String_Type
   is (VSS_Strings.Replace (Source, Pattern, VSS_Operations.To_Virtual_String (By)))
   with SPARK_Mode => Off;

   function Head (Source : String_Type; Count : Natural; Pad : Character_Type) return String_Type
   renames VSS_Strings.Head;

   function Tail (Source : String_Type; Count : Natural; Pad : Character_Type) return String_Type
   renames VSS_Strings.Tail;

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


   function Starts_With (Source : String_Type; Prefix : String_Type) return Boolean renames VSS_Operations.Starts_With;

   function Starts_With (Source : String_Type; Prefix : String) return Boolean
   renames VSS_Operations.Starts_With_Latin_1;

   function Ends_With (Source : String_Type; Suffix : String_Type) return Boolean renames VSS_Operations.Ends_With;

   function Trim (Source : String_Type) return String_Type renames VSS_Operations.Trim;

   function From_Character (C : Character_Type) return String_Type renames VSS_Operations.From_Character;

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

   function Is_Alphanumeric (C : Character_Type) return Boolean renames VSS_Operations.Char_Is_Alphanumeric;

   function Is_Control (C : Character_Type) return Boolean renames VSS_Operations.Char_Is_Control;

   function Is_Digit (C : Character_Type) return Boolean renames VSS_Operations.Char_Is_Digit;

   function Is_Graphic (C : Character_Type) return Boolean renames VSS_Operations.Char_Is_Graphic;

   function Is_Hex_Digit (C : Character_Type) return Boolean renames VSS_Operations.Char_Is_Hex_Digit;

   function Is_Letter (C : Character_Type) return Boolean renames VSS_Operations.Char_Is_Letter;

   function Is_Line_Terminator (C : Character_Type) return Boolean renames VSS_Operations.Char_Is_Line_Terminator;

   function Is_Lower (C : Character_Type) return Boolean renames VSS_Operations.Char_Is_Lower;

   function Is_Upper (C : Character_Type) return Boolean renames VSS_Operations.Char_Is_Upper;

   function Is_Whitespace (C : Character_Type) return Boolean renames VSS_Operations.Char_Is_Whitespace;

   function To_Lower (C : Character_Type) return Character_Type renames VSS_Operations.Char_To_Lower;

   function To_Upper (C : Character_Type) return Character_Type renames VSS_Operations.Char_To_Upper;

   ---------------------------------------------------------------------------

end String_Types;
