-------------------------------------------------------------------------------
--  String_Types - Wide_Wide_String Configuration
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

with Ada.Containers;
with Wide_Wide_String_Operations;
with Wide_Wide_UTF_8_Results;
with Wide_Wide_WWS_Decode_Results;
with Anystrings_UTF_8;
with Anystrings_Conv;
with Anystrings_Invalid_Policy;
private with Ada.Strings.Wide_Wide_Unbounded;

--  @summary
--  The wide_wide_string variant of String_Types.
--
--  @description
--  String_Type is PRIVATE on this backend. Its full view (in the private part)
--  holds an Unbounded_Wide_Wide_String, and the only bridge between the two,
--  Wrap and Unwrap, is private too: it is visible to this package and its
--  children, never to a client. So no client can reach that view: the only way to build or change a value is an
--  operation of this package, and every such operation stores scalar values
--  only (docs/text-model.md, section 9.6). The decode results are private for
--  the same reason, since they hold a String_Type.
--
--  The public surface is the same as on the other backends. Only the full
--  views of the private types differ.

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

   function Get_Length (Source : String_Type) return Natural;

   function Is_Null_Or_Empty (Source : String_Type) return Boolean;

   function Element (Source : String_Type; Index : Positive) return Character_Type;

   function Get_Element (Source : String_Type; Index : Positive) return Character_Type;

   function First_Index (Source : String_Type) return Positive;

   function Last_Index (Source : String_Type) return Natural;

   function Contains (Source : String_Type; Pattern : String_Type) return Boolean;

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

   --  @summary Extract the storage as a Wide_Wide_String. Identity-shaped
   --  conversion (the storage is already code-point-indexed). Declared before
   --  "=", whose contract is stated in terms of it.
   function To_Wide_Wide_String (Source : String_Type) return Wide_Wide_String;

   --  @summary Equality of the stored code points. Lossless and total: two
   --  values are equal exactly when their code-point sequences are equal.
   --  No normalisation is applied.
   function "=" (Left, Right : String_Type) return Boolean
   with
     Global => null,
     Post   =>
       "="'Result
       = (Length (Left) = Length (Right)
          and then To_Wide_Wide_String (Left) = To_Wide_Wide_String (Right));

   function "<" (Left, Right : String_Type) return Boolean;

   function "<=" (Left, Right : String_Type) return Boolean;

   function ">" (Left, Right : String_Type) return Boolean;

   function ">=" (Left, Right : String_Type) return Boolean;

   function To_String_Type (Source : String) return String_Type
   with Global => null, Post => Length (To_String_Type'Result) = Source'Length;

   function To_Latin_1 (Source : String_Type) return String
   with Global => null, Post => To_Latin_1'Result'First = 1 and then To_Latin_1'Result'Length = Length (Source);

   --  ----- Lossy-detection Latin-1 conversion (FUNC-CONV-008..010) -----

   --  @relation FUNC-CONV-008, FUNC-CONV-009, FUNC-CONV-010, NFR-CONV-005
   subtype Latin_1_Conv_Status is Anystrings_Conv.Latin_1_Conv_Status;
   subtype Latin_1_Conv_Result is Anystrings_Conv.Latin_1_Conv_Result;

   Ok    : constant Latin_1_Conv_Status := Anystrings_Conv.Ok;
   Lossy : constant Latin_1_Conv_Status := Anystrings_Conv.Lossy;

   function "=" (Left, Right : Latin_1_Conv_Status) return Boolean renames Anystrings_Conv."=";

   function Is_Ok (R : Latin_1_Conv_Result) return Boolean renames Anystrings_Conv.Is_Ok;
   function Get_Value (R : Latin_1_Conv_Result) return String renames Anystrings_Conv.Get_Value;
   function Get_Replaced_Count (R : Latin_1_Conv_Result) return Natural renames Anystrings_Conv.Get_Replaced_Count;

   function To_Latin_1_If_Possible (Source : String_Type) return Latin_1_Conv_Result;

   --  ----- UTF-8 boundary (FUNC-UTF8-001..013, NFR-UTF8-006) -----

   --  @relation FUNC-UTF8-001, FUNC-UTF8-002, FUNC-UTF8-003, FUNC-UTF8-008, NFR-UTF8-006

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

   function To_UTF_8 (Source : String_Type) return String;

   function From_UTF_8 (Source : String) return UTF_8_Decode_Result;

   --  ----- Wide_Wide_String boundary (code-point interchange) -----

   --  @summary Number of code points To_Wide_Wide_String (Source) yields.
   --  Equal to To_Wide_Wide_String (Source)'Length. Linear, allocation-free.
   function Code_Point_Length (Source : String_Type) return Natural;

   --  @summary Build a String_Type from a Wide_Wide_String. Total; never
   --  raises. Surrogate code-points and values greater than U+10FFFF are
   --  substituted with `Invalid_Substitute_Codepoint` before being
   --  embedded in the result.
   function From_Wide_Wide_String (Source : Wide_Wide_String) return String_Type;

   --  @summary The Unicode code-point this backend emits for invalid input
   --  code-points (surrogates or values > U+10FFFF). The wide_wide_string
   --  backend uses U+FFFD REPLACEMENT CHARACTER.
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

   function Is_Ok (R : WWS_Decode_Result) return Boolean;

   function Get_Value (R : WWS_Decode_Result) return String_Type
   with Pre => Is_Ok (R);

   function Get_Value_Or (R : WWS_Decode_Result; Fallback : String_Type) return String_Type;

   function Get_Error (R : WWS_Decode_Result) return WWS_Failure
   with Pre => not Is_Ok (R);

   function From_Wide_Wide_String_With_Substitute
     (Source : Wide_Wide_String; Substitute : Wide_Wide_Character) return String_Type
   with Pre => Anystrings_Invalid_Policy.Is_Valid_Scalar (Substitute);

   function From_Wide_Wide_String_Skip_Invalid (Source : Wide_Wide_String) return String_Type;

   function From_Wide_Wide_String_Checked (Source : Wide_Wide_String) return WWS_Decode_Result;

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
     Pre =>
       Policy /= Report_As_Error
       and then (if Policy = Substitute_With then Anystrings_Invalid_Policy.Is_Valid_Scalar (Substitute));

   function Is_Ok (R : UTF_8_Decode_Result) return Boolean;

   function Get_Value (R : UTF_8_Decode_Result) return String_Type
   with Pre => Is_Ok (R);

   --  @relation FUNC-UTF8-014, NFR-UTF8-002
   function Get_Value_Or (R : UTF_8_Decode_Result; Fallback : String_Type) return String_Type;

   function Get_Error (R : UTF_8_Decode_Result) return UTF_8_Decode_Error
   with Pre => not Is_Ok (R);

   function As_UTF_8 (Source : String_Type) return String;

   function Decode_UTF_8 (Source : String) return UTF_8_Decode_Result;

   function UTF_8_Is_Valid (Source : String) return Boolean;

   function Hash (Key : String_Type) return Ada.Containers.Hash_Type;

   function Slice (Source : String_Type; Low : Positive; High : Natural) return String_Type
   with
     Global => null,
     Pre    => Low - 1 <= Length (Source) and then High <= Length (Source),
     Post   => Length (Slice'Result) = (if High < Low then 0 else High - Low + 1);

   function Index (Source : String_Type; Pattern : String_Type) return Natural;

   function Index (Source : String_Type; Pattern : String) return Natural;

   function Index_From (Source : String_Type; Pattern : String_Type; Starting_At : Positive) return Natural;

   function Index_From (Source : String_Type; Pattern : String; Starting_At : Positive) return Natural;

   function Index_Reverse (Source : String_Type; Pattern : String_Type) return Natural;

   function Replace (Source : String_Type; Pattern : String_Type; By : String_Type) return String_Type;

   function Replace (Source : String_Type; Pattern : String; By : String_Type) return String_Type;

   function Replace (Source : String_Type; Pattern : String_Type; By : String) return String_Type;

   function Head (Source : String_Type; Count : Natural; Pad : Character_Type) return String_Type;

   function Tail (Source : String_Type; Count : Natural; Pad : Character_Type) return String_Type;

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

   function Starts_With (Source : String_Type; Prefix : String_Type) return Boolean;

   function Starts_With (Source : String_Type; Prefix : String) return Boolean;

   function Ends_With (Source : String_Type; Suffix : String_Type) return Boolean;

   function Trim (Source : String_Type) return String_Type;

   function From_Character (C : Character_Type) return String_Type;

   function Is_Equals_Sign (C : Character_Type) return Boolean
   is (C = '=');

   function Is_Dash (C : Character_Type) return Boolean
   is (C = '-');

   ---------------------------------------------------------------------------
   --  Character Classification & Case Mapping
   ---------------------------------------------------------------------------
   --  Backed by Ada.Wide_Wide_Characters.Handling. Unicode-aware:
   --  Is_Whitespace includes ASCII + Unicode Space_Separator;
   --  Is_Line_Terminator covers LF, CR, NEL (U+0085), LS (U+2028),
   --  PS (U+2029). Surrogates and Pos > U+10FFFF fall back to safe
   --  defaults (classifiers return False, case mappers return the input).

   function Is_Alphanumeric (C : Character_Type) return Boolean
   renames Wide_Wide_String_Operations.Char_Is_Alphanumeric;

   function Is_Control (C : Character_Type) return Boolean renames Wide_Wide_String_Operations.Char_Is_Control;

   function Is_Digit (C : Character_Type) return Boolean renames Wide_Wide_String_Operations.Char_Is_Digit;

   function Is_Graphic (C : Character_Type) return Boolean renames Wide_Wide_String_Operations.Char_Is_Graphic;

   function Is_Hex_Digit (C : Character_Type) return Boolean renames Wide_Wide_String_Operations.Char_Is_Hex_Digit;

   function Is_Letter (C : Character_Type) return Boolean renames Wide_Wide_String_Operations.Char_Is_Letter;

   function Is_Line_Terminator (C : Character_Type) return Boolean
   renames Wide_Wide_String_Operations.Char_Is_Line_Terminator;

   function Is_Lower (C : Character_Type) return Boolean renames Wide_Wide_String_Operations.Char_Is_Lower;

   function Is_Upper (C : Character_Type) return Boolean renames Wide_Wide_String_Operations.Char_Is_Upper;

   function Is_Whitespace (C : Character_Type) return Boolean renames Wide_Wide_String_Operations.Char_Is_Whitespace;

   function To_Lower (C : Character_Type) return Character_Type renames Wide_Wide_String_Operations.Char_To_Lower;

   function To_Upper (C : Character_Type) return Character_Type renames Wide_Wide_String_Operations.Char_To_Upper;

   ---------------------------------------------------------------------------

private
   pragma SPARK_Mode (Off);

   --  The full view of String_Type, and the only bridge to the unbounded
   --  representation. Wrap and Unwrap are private: a client cannot name them,
   --  so it cannot store a non-scalar value (docs/text-model.md, section 9.6).
   --  The children of String_Types see this part and use the bridge.

   type String_Type is record
      Value : Ada.Strings.Wide_Wide_Unbounded.Unbounded_Wide_Wide_String;
   end record;

   function Wrap (Source : Ada.Strings.Wide_Wide_Unbounded.Unbounded_Wide_Wide_String) return String_Type
   is ((Value => Source));

   function Unwrap (Source : String_Type) return Ada.Strings.Wide_Wide_Unbounded.Unbounded_Wide_Wide_String
   is (Source.Value);

   Empty_String : constant String_Type :=
     (Value => Ada.Strings.Wide_Wide_Unbounded.Null_Unbounded_Wide_Wide_String);

   type UTF_8_Decode_Result is record
      Inner : Wide_Wide_UTF_8_Results.UTF_8_Decode_Result;
   end record;

   type WWS_Decode_Result is record
      Inner : Wide_Wide_WWS_Decode_Results.WWS_Decode_Result;
   end record;

end String_Types;
