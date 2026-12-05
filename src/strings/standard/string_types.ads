-------------------------------------------------------------------------------
--  String_Types - Standard String Configuration
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

--  @summary
--  Re-exports string types and operations from Standard_Strings.
--
--  @description
--  This is the Standard (Unbounded_String) variant of String_Types.
--  It uses Ada.Strings.Unbounded.Unbounded_String as the underlying type.

with Ada.Containers;
with Ada.Strings.Unbounded;
with Standard_Strings;
with Standard_String_Operations;
with Standard_UTF_8_Results;
with Standard_UTF_8_Bridge;
with Standard_WWS_Decode_Results;
with Standard_WWS_Bridge;
with Anystrings_UTF_8;
with Anystrings_Conv;
with Anystrings_Invalid_Policy;

package String_Types
  with SPARK_Mode
is

   subtype String_Type is Standard_String_Operations.Unbounded_String;
   subtype Character_Type is Character;

   function Length (Source : String_Type) return Natural
   is (Ada.Strings.Unbounded.Length (Source))
   with Global => null;

   function Is_Empty (Source : String_Type) return Boolean
   is (Length (Source) = 0)
   with Global => null, Post => Is_Empty'Result = (Length (Source) = 0);

   function Null_String_Value return String_Type
   is (Ada.Strings.Unbounded.To_Unbounded_String (""))
   with Global => null, Post => Length (Null_String_Value'Result) = 0;

   Empty_String : constant String_Type := Null_String_Value;

   function Get_Length (Source : String_Type) return Natural renames Standard_Strings.Get_Length;

   function Is_Null_Or_Empty (Source : String_Type) return Boolean renames Standard_Strings.Is_Null_Or_Empty;

   function Element (Source : String_Type; Index : Positive) return Character_Type
   renames Standard_String_Operations.Element;

   function Get_Element (Source : String_Type; Index : Positive) return Character_Type
   renames Standard_Strings.Get_Element;

   function First_Index (Source : String_Type) return Positive renames Standard_Strings.First_Index;

   function Last_Index (Source : String_Type) return Natural renames Standard_Strings.Last_Index;

   function Contains (Source : String_Type; Pattern : String_Type) return Boolean renames Standard_Strings.Contains;

   function "&" (Left : String_Type; Right : String_Type) return String_Type
   is (Ada.Strings.Unbounded."&" (Left, Right))
   with
     Global => null,
     Pre    => Length (Right) <= Natural'Last - Length (Left),
     Post   => Length ("&"'Result) = Length (Left) + Length (Right);

   function "&" (Left : String_Type; Right : Character_Type) return String_Type
   is (Ada.Strings.Unbounded."&" (Left, Right))
   with Global => null, Pre => Length (Left) < Natural'Last, Post => Length ("&"'Result) = Length (Left) + 1;

   function "&" (Left : Character_Type; Right : String_Type) return String_Type
   is (Ada.Strings.Unbounded."&" (Left, Right))
   with Global => null, Pre => Length (Right) < Natural'Last, Post => Length ("&"'Result) = 1 + Length (Right);

   function "&" (Left : String_Type; Right : String) return String_Type
   is (Ada.Strings.Unbounded."&" (Left, Right))
   with
     Global => null,
     Pre    => Right'Length <= Natural'Last - Length (Left),
     Post   => Length ("&"'Result) = Length (Left) + Right'Length;

   function "&" (Left : String; Right : String_Type) return String_Type
   is (Ada.Strings.Unbounded."&" (Left, Right))
   with
     Global => null,
     Pre    => Left'Length <= Natural'Last - Length (Right),
     Post   => Length ("&"'Result) = Left'Length + Length (Right);

   function Concat (Left : String_Type; Right : String_Type) return String_Type
   is (Left & Right)
   with
     Global => null,
     Pre    => Length (Right) <= Natural'Last - Length (Left),
     Post   => Length (Concat'Result) = Length (Left) + Length (Right);

   function Append_Character (Left : String_Type; Right : Character_Type) return String_Type
   is (Left & Right)
   with
     Global => null,
     Pre    => Length (Left) < Natural'Last,
     Post   => Length (Append_Character'Result) = Length (Left) + 1;

   function Prepend_Character (Left : Character_Type; Right : String_Type) return String_Type
   is (Left & Right)
   with
     Global => null,
     Pre    => Length (Right) < Natural'Last,
     Post   => Length (Prepend_Character'Result) = 1 + Length (Right);

   procedure Append (Source : in out String_Type; New_Item : String_Type)
   with
     Global => null,
     Pre    => Length (New_Item) <= Natural'Last - Length (Source),
     Post   => Length (Source) = Length (Source'Old) + Length (New_Item);

   function "=" (Left, Right : String_Type) return Boolean renames Standard_Strings.Equal;

   function "<" (Left, Right : String_Type) return Boolean renames Standard_Strings.Less_Than;

   function "<=" (Left, Right : String_Type) return Boolean renames Standard_Strings.Less_Or_Equal;

   function ">" (Left, Right : String_Type) return Boolean renames Standard_Strings.Greater_Than;

   function ">=" (Left, Right : String_Type) return Boolean renames Standard_Strings.Greater_Or_Equal;

   function To_String_Type (Source : String) return String_Type
   is (Ada.Strings.Unbounded.To_Unbounded_String (Source))
   with
     Global => null,
     Post   =>
       Length (To_String_Type'Result) = Source'Length
       and then Standard_String_Operations.To_UTF_8 (To_String_Type'Result) = Source;

   function To_Latin_1 (Source : String_Type) return String renames Standard_String_Operations.To_Latin_1;

   --  ----- Lossy-detection Latin-1 conversion (FUNC-CONV-008..010) -----

   --  @relation FUNC-CONV-008, FUNC-CONV-009, FUNC-CONV-010, NFR-CONV-005
   subtype Latin_1_Conv_Status is Anystrings_Conv.Latin_1_Conv_Status;
   subtype Latin_1_Conv_Result is Anystrings_Conv.Latin_1_Conv_Result;

   --  Re-export enumeration literals so they are directly visible to
   --  callers via "use String_Types" (a subtype alone does not do this).
   Ok    : constant Latin_1_Conv_Status := Anystrings_Conv.Ok;
   Lossy : constant Latin_1_Conv_Status := Anystrings_Conv.Lossy;

   function "=" (Left, Right : Latin_1_Conv_Status) return Boolean renames Anystrings_Conv."=";

   function Is_Ok (R : Latin_1_Conv_Result) return Boolean renames Anystrings_Conv.Is_Ok;
   function Get_Value (R : Latin_1_Conv_Result) return String renames Anystrings_Conv.Get_Value;
   function Get_Replaced_Count (R : Latin_1_Conv_Result) return Natural renames Anystrings_Conv.Get_Replaced_Count;

   function To_Latin_1_If_Possible (Source : String_Type) return Latin_1_Conv_Result
   renames Standard_String_Operations.To_Latin_1_If_Possible;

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

   subtype UTF_8_Decode_Result is Standard_UTF_8_Results.UTF_8_Decode_Result;

   function To_UTF_8 (Source : String_Type) return String renames Standard_String_Operations.To_UTF_8;

   function From_UTF_8 (Source : String) return UTF_8_Decode_Result renames Standard_UTF_8_Bridge.From_UTF_8_Standard;

   --  ----- Wide_Wide_String boundary (code-point interchange) -----

   --  @summary Decode the storage as a Wide_Wide_String of code-points.
   --  Total; never raises. Malformed UTF-8 sequences yield U+FFFD.
   function To_Wide_Wide_String (Source : String_Type) return Wide_Wide_String
   renames Standard_String_Operations.To_Wide_Wide_String;

   --  @summary Number of code points To_Wide_Wide_String (Source) yields.
   --  Equal to To_Wide_Wide_String (Source)'Length. Linear, allocation-free.
   function Code_Point_Length (Source : String_Type) return Natural
   renames Standard_String_Operations.Code_Point_Length;

   --  @summary Build a String_Type from a Wide_Wide_String. Total; never
   --  raises. Surrogate code-points and values greater than U+10FFFF are
   --  substituted with `Invalid_Substitute_Codepoint` before being embedded
   --  in the result.
   function From_Wide_Wide_String (Source : Wide_Wide_String) return String_Type
   renames Standard_String_Operations.From_Wide_Wide_String;

   --  @summary The Unicode code-point this backend emits when
   --  `From_Wide_Wide_String` encounters an invalid code-point (surrogate or
   --  > U+10FFFF). The same U+FFFD as every other backend.
   --  @description
   --  The standard backend stores UTF-8 bytes, so U+FFFD is stored as its
   --  three-byte encoding EF BF BD. One code point in gives three bytes out:
   --  the substitute is not length-preserving in bytes.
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

   subtype WWS_Decode_Result is Standard_WWS_Decode_Results.WWS_Decode_Result;

   function Is_Ok (R : WWS_Decode_Result) return Boolean renames Standard_WWS_Decode_Results.Is_Ok;

   function Get_Value (R : WWS_Decode_Result) return String_Type renames Standard_WWS_Decode_Results.Get_Value;

   function Get_Value_Or (R : WWS_Decode_Result; Fallback : String_Type) return String_Type
   renames Standard_WWS_Decode_Results.Get_Value_Or;

   function Get_Error (R : WWS_Decode_Result) return WWS_Failure renames Standard_WWS_Decode_Results.Get_Error;

   --  Substitute must be a valid Unicode scalar. Enforced at the public
   --  boundary by expression-function wrappers.
   function From_Wide_Wide_String_With_Substitute
     (Source : Wide_Wide_String; Substitute : Wide_Wide_Character) return String_Type
   is (Standard_String_Operations.From_Wide_Wide_String_With_Substitute (Source, Substitute))
   with Pre => Anystrings_Invalid_Policy.Is_Valid_Scalar (Substitute);

   function From_Wide_Wide_String_Skip_Invalid (Source : Wide_Wide_String) return String_Type
   renames Standard_String_Operations.From_Wide_Wide_String_Skip_Invalid;

   function From_Wide_Wide_String_Checked (Source : Wide_Wide_String) return WWS_Decode_Result
   renames Standard_WWS_Bridge.From_Wide_Wide_String_Standard_Checked;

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

   function Is_Ok (R : UTF_8_Decode_Result) return Boolean renames Standard_UTF_8_Results.Is_Ok;

   function Get_Value (R : UTF_8_Decode_Result) return String_Type renames Standard_UTF_8_Results.Get_Value;

   --  @relation FUNC-UTF8-014, NFR-UTF8-002
   function Get_Value_Or (R : UTF_8_Decode_Result; Fallback : String_Type) return String_Type
   renames Standard_UTF_8_Results.Get_Value_Or;

   function Get_Error (R : UTF_8_Decode_Result) return UTF_8_Decode_Error renames Standard_UTF_8_Results.Get_Error;

   function As_UTF_8 (Source : String_Type) return String renames Standard_Strings.As_UTF_8;

   function Decode_UTF_8 (Source : String) return UTF_8_Decode_Result renames Standard_Strings.Decode_UTF_8;

   function UTF_8_Is_Valid (Source : String) return Boolean renames Standard_Strings.UTF_8_Is_Valid;

   function Hash (Key : String_Type) return Ada.Containers.Hash_Type renames Standard_String_Operations.Hash;

   function Slice (Source : String_Type; Low : Positive; High : Natural) return String_Type
   is (Ada.Strings.Unbounded.Unbounded_Slice (Source, Low, High))
   with
     Global => null,
     Pre    => Low - 1 <= Length (Source) and then High <= Length (Source),
     Post   => Length (Slice'Result) = (if High < Low then 0 else High - Low + 1);

   function Index (Source : String_Type; Pattern : String_Type) return Natural renames Standard_String_Operations.Index;

   function Index (Source : String_Type; Pattern : String) return Natural
   renames Standard_String_Operations.Index_Latin_1;

   function Index_From (Source : String_Type; Pattern : String_Type; Starting_At : Positive) return Natural
   renames Standard_String_Operations.Index_From;

   function Index_From (Source : String_Type; Pattern : String; Starting_At : Positive) return Natural
   is (Standard_String_Operations.Index_From
         (Source, Standard_String_Operations.To_Unbounded_String (Pattern), Starting_At));

   function Index_Reverse (Source : String_Type; Pattern : String_Type) return Natural
   renames Standard_String_Operations.Index_Reverse;

   function Replace (Source : String_Type; Pattern : String_Type; By : String_Type) return String_Type
   renames Standard_Strings.Replace;

   function Replace (Source : String_Type; Pattern : String; By : String_Type) return String_Type
   is (Standard_Strings.Replace (Source, Standard_String_Operations.To_Unbounded_String (Pattern), By));

   function Replace (Source : String_Type; Pattern : String_Type; By : String) return String_Type
   is (Standard_Strings.Replace (Source, Pattern, Standard_String_Operations.To_Unbounded_String (By)));

   function Head (Source : String_Type; Count : Natural; Pad : Character_Type) return String_Type
   renames Standard_Strings.Head;

   function Tail (Source : String_Type; Count : Natural; Pad : Character_Type) return String_Type
   renames Standard_Strings.Tail;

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
   --  @description
   --  Length is the byte length on this backend, so the postcondition says the
   --  result has the same number of bytes as Source. A code point whose simple
   --  lower-case form has a different UTF-8 length is kept unchanged. Its
   --  length class differs (1 byte below U+0080, 2 below U+0800, 3 below
   --  U+10000, 4 above): 25 code points in Unicode 15.1, e.g. U+0130 (-> i,
   --  2 to 1 byte), U+1E9E (-> U+00DF, 3 to 2), U+212A KELVIN SIGN (-> k,
   --  3 to 1). The full list is in src/strings/AGENTS.md. Other backends map
   --  these code points. Trusted, not proved (SPARK_Mode Off body).
   function Simple_To_Lower (Source : String_Type) return String_Type
   with Global => null, Post => Length (Simple_To_Lower'Result) = Length (Source);


   function Starts_With (Source : String_Type; Prefix : String_Type) return Boolean
   renames Standard_String_Operations.Starts_With;

   function Starts_With (Source : String_Type; Prefix : String) return Boolean
   renames Standard_String_Operations.Starts_With_Latin_1;

   function Ends_With (Source : String_Type; Suffix : String_Type) return Boolean
   renames Standard_String_Operations.Ends_With;

   function Trim (Source : String_Type) return String_Type renames Standard_String_Operations.Trim;

   function From_Character (C : Character_Type) return String_Type renames Standard_String_Operations.From_Character;

   function Is_Equals_Sign (C : Character_Type) return Boolean
   is (C = '=');

   function Is_Dash (C : Character_Type) return Boolean
   is (C = '-');

   ---------------------------------------------------------------------------
   --  Character Classification & Case Mapping
   ---------------------------------------------------------------------------
   --  The standard backend's Character_Type is Latin-1; predicates classify
   --  Latin-1 code points only. Is_Whitespace = ASCII SP/HT/LF/VT/FF/CR.
   --  Is_Line_Terminator = LF/CR (LS/PS/NEL are not representable here).

   function Is_Alphanumeric (C : Character_Type) return Boolean renames Standard_String_Operations.Char_Is_Alphanumeric;

   function Is_Control (C : Character_Type) return Boolean renames Standard_String_Operations.Char_Is_Control;

   function Is_Digit (C : Character_Type) return Boolean renames Standard_String_Operations.Char_Is_Digit;

   function Is_Graphic (C : Character_Type) return Boolean renames Standard_String_Operations.Char_Is_Graphic;

   function Is_Hex_Digit (C : Character_Type) return Boolean renames Standard_String_Operations.Char_Is_Hex_Digit;

   function Is_Letter (C : Character_Type) return Boolean renames Standard_String_Operations.Char_Is_Letter;

   function Is_Line_Terminator (C : Character_Type) return Boolean
   renames Standard_String_Operations.Char_Is_Line_Terminator;

   function Is_Lower (C : Character_Type) return Boolean renames Standard_String_Operations.Char_Is_Lower;

   function Is_Upper (C : Character_Type) return Boolean renames Standard_String_Operations.Char_Is_Upper;

   function Is_Whitespace (C : Character_Type) return Boolean renames Standard_String_Operations.Char_Is_Whitespace;

   --  @summary ASCII only: A-Z and a-z change, a byte >= 16#80# (one byte of
   --  UTF-8) is returned unchanged. Is_Lower / Is_Upper are ASCII only too. The string-level To_Lower / To_Upper map
   --  the full Unicode mapping.
   function To_Lower (C : Character_Type) return Character_Type renames Standard_String_Operations.Char_To_Lower;

   function To_Upper (C : Character_Type) return Character_Type renames Standard_String_Operations.Char_To_Upper;

   ---------------------------------------------------------------------------

end String_Types;
