-------------------------------------------------------------------------------
--  String_Types - VSS Configuration (bodies)
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

--  @summary
--  Bodies of String_Types on the vss backend: every operation unwraps its
--  String_Type operands, calls the Virtual_String implementation and wraps
--  the result.
--
--  @description
--  SPARK_Mode is Off: the contracts declared in the specification are
--  trusted, not proved, on this backend. Run-time checks of those contracts
--  are performed by the test suite, which is built with assertions enabled.
--  See src/strings/AGENTS.md ("Proof boundaries").

with VSS_UTF_8_Bridge;
with VSS_WWS_Bridge;
with VSS_Strings;

package body String_Types
  with SPARK_Mode => Off
is

   function Length (Source : String_Type) return Natural
   is (VSS_Operations.Length (Unwrap (Source)));

   function Is_Empty (Source : String_Type) return Boolean
   is (VSS_Operations.Is_Empty (Unwrap (Source)));

   function Null_String_Value return String_Type
   is (Empty_String);

   function Get_Length (Source : String_Type) return Natural
   is (VSS_Strings.Get_Length (Unwrap (Source)));

   function Is_Null_Or_Empty (Source : String_Type) return Boolean
   is (VSS_Strings.Is_Null_Or_Empty (Unwrap (Source)));

   function Element (Source : String_Type; Index : Positive) return Character_Type
   is (VSS_Operations.Element (Unwrap (Source), Index));

   function Get_Element (Source : String_Type; Index : Positive) return Character_Type
   is (VSS_Strings.Get_Element (Unwrap (Source), Index));

   function First_Index (Source : String_Type) return Positive
   is (VSS_Strings.First_Index (Unwrap (Source)));

   function Last_Index (Source : String_Type) return Natural
   is (VSS_Strings.Last_Index (Unwrap (Source)));

   function Contains (Source : String_Type; Pattern : String_Type) return Boolean
   is (VSS_Strings.Contains (Unwrap (Source), Unwrap (Pattern)));

   function "&" (Left : String_Type; Right : String_Type) return String_Type
   is (Wrap (VSS_Operations.Concat_Strings (Unwrap (Left), Unwrap (Right))));

   function "&" (Left : String_Type; Right : Character_Type) return String_Type
   is (Wrap (VSS_Operations.Concat_String_Character (Unwrap (Left), Right)));

   function "&" (Left : Character_Type; Right : String_Type) return String_Type
   is (Wrap (VSS_Operations.Concat_Character_String (Left, Unwrap (Right))));

   function "&" (Left : String_Type; Right : String) return String_Type
   is (Wrap (VSS_Operations.Concat_String_Latin_1 (Unwrap (Left), Right)));

   function "&" (Left : String; Right : String_Type) return String_Type
   is (Wrap (VSS_Operations.Concat_Latin_1_String (Left, Unwrap (Right))));

   function Concat (Left : String_Type; Right : String_Type) return String_Type
   is (Left & Right);

   function Append_Character (Left : String_Type; Right : Character_Type) return String_Type
   is (Left & Right);

   function Prepend_Character (Left : Character_Type; Right : String_Type) return String_Type
   is (Left & Right);

   procedure Append (Source : in out String_Type; New_Item : String_Type) is
   begin
      Source := Source & New_Item;
   end Append;

   function To_UTF_8 (Source : String_Type) return String
   is (VSS_Operations.To_UTF_8 (Unwrap (Source)));

   --  Equality of the stored UTF-8 bytes (VSS.Strings.Equal). Null and empty
   --  both hold the empty Virtual_String, so they compare equal.
   overriding
   function "=" (Left, Right : String_Type) return Boolean
   is (VSS_Strings.Equal (Unwrap (Left), Unwrap (Right)));

   function "<" (Left, Right : String_Type) return Boolean
   is (VSS_Strings.Less_Than (Unwrap (Left), Unwrap (Right)));

   function "<=" (Left, Right : String_Type) return Boolean
   is (VSS_Strings.Less_Or_Equal (Unwrap (Left), Unwrap (Right)));

   function ">" (Left, Right : String_Type) return Boolean
   is (VSS_Strings.Greater_Than (Unwrap (Left), Unwrap (Right)));

   function ">=" (Left, Right : String_Type) return Boolean
   is (VSS_Strings.Greater_Or_Equal (Unwrap (Left), Unwrap (Right)));

   function To_String_Type (Source : String) return String_Type
   is (Wrap (VSS_Operations.To_Virtual_String (Source)));

   function To_Latin_1 (Source : String_Type) return String
   is (VSS_Operations.To_String (Unwrap (Source)));

   function From_UTF_8 (Source : String) return UTF_8_Decode_Result
   is ((Inner => VSS_UTF_8_Bridge.From_UTF_8_VSS (Source)));

   function To_Wide_Wide_String (Source : String_Type) return Wide_Wide_String
   is (VSS_Operations.To_Wide_Wide_String (Unwrap (Source)));

   function Code_Point_Length (Source : String_Type) return Natural
   is (VSS_Operations.Code_Point_Length (Unwrap (Source)));

   function From_Wide_Wide_String (Source : Wide_Wide_String) return String_Type
   is (Wrap (VSS_Operations.From_Wide_Wide_String (Source)));

   function From_Wide_Wide_String_With_Substitute
     (Source : Wide_Wide_String; Substitute : Wide_Wide_Character) return String_Type
   is (Wrap (VSS_Operations.From_Wide_Wide_String_With_Substitute (Source, Substitute)));

   function From_Wide_Wide_String_Skip_Invalid (Source : Wide_Wide_String) return String_Type
   is (Wrap (VSS_Operations.From_Wide_Wide_String_Skip_Invalid (Source)));

   function From_Wide_Wide_String_Checked (Source : Wide_Wide_String) return WWS_Decode_Result
   is ((Inner => VSS_WWS_Bridge.From_Wide_Wide_String_VSS_Checked (Source)));

   function Is_Ok (R : WWS_Decode_Result) return Boolean
   is (VSS_WWS_Decode_Results.Is_Ok (R.Inner));

   function Get_Value (R : WWS_Decode_Result) return String_Type
   is (Wrap (VSS_WWS_Decode_Results.Get_Value (R.Inner)));

   function Get_Value_Or (R : WWS_Decode_Result; Fallback : String_Type) return String_Type
   is (Wrap (VSS_WWS_Decode_Results.Get_Value_Or (R.Inner, Unwrap (Fallback))));

   function Get_Error (R : WWS_Decode_Result) return WWS_Failure
   is (VSS_WWS_Decode_Results.Get_Error (R.Inner));

   function Is_Ok (R : UTF_8_Decode_Result) return Boolean
   is (VSS_UTF_8_Results.Is_Ok (R.Inner));

   function Get_Value (R : UTF_8_Decode_Result) return String_Type
   is (Wrap (VSS_UTF_8_Results.Get_Value (R.Inner)));

   function Get_Value_Or (R : UTF_8_Decode_Result; Fallback : String_Type) return String_Type
   is (Wrap (VSS_UTF_8_Results.Get_Value_Or (R.Inner, Unwrap (Fallback))));

   function Get_Error (R : UTF_8_Decode_Result) return UTF_8_Decode_Error
   is (VSS_UTF_8_Results.Get_Error (R.Inner));

   function As_UTF_8 (Source : String_Type) return String
   is (VSS_Strings.As_UTF_8 (Unwrap (Source)));

   function Decode_UTF_8 (Source : String) return UTF_8_Decode_Result
   is ((Inner => VSS_Strings.Decode_UTF_8 (Source)));

   function UTF_8_Is_Valid (Source : String) return Boolean
   is (VSS_Strings.UTF_8_Is_Valid (Source));

   function Hash (Key : String_Type) return Ada.Containers.Hash_Type
   is (VSS_Operations.Hash (Unwrap (Key)));

   function Slice (Source : String_Type; Low : Positive; High : Natural) return String_Type
   is (Wrap (VSS_Operations.Slice (Unwrap (Source), Low, High)));

   function Index (Source : String_Type; Pattern : String_Type) return Natural
   is (VSS_Operations.Index (Unwrap (Source), Unwrap (Pattern)));

   function Index (Source : String_Type; Pattern : String) return Natural
   is (VSS_Operations.Index_Latin_1 (Unwrap (Source), Pattern));

   function Index_From (Source : String_Type; Pattern : String_Type; Starting_At : Positive) return Natural
   is (VSS_Operations.Index_From (Unwrap (Source), Unwrap (Pattern), Starting_At));

   function Index_From (Source : String_Type; Pattern : String; Starting_At : Positive) return Natural
   is (VSS_Operations.Index_From
         (Unwrap (Source), VSS_Operations.To_Virtual_String (Pattern), Starting_At));

   function Index_Reverse (Source : String_Type; Pattern : String_Type) return Natural
   is (VSS_Operations.Index_Reverse (Unwrap (Source), Unwrap (Pattern)));

   function Replace (Source : String_Type; Pattern : String_Type; By : String_Type) return String_Type
   is (Wrap (VSS_Strings.Replace (Unwrap (Source), Unwrap (Pattern), Unwrap (By))));

   function Replace (Source : String_Type; Pattern : String; By : String_Type) return String_Type
   is (Wrap
         (VSS_Strings.Replace
            (Unwrap (Source), VSS_Operations.To_Virtual_String (Pattern), Unwrap (By))));

   function Replace (Source : String_Type; Pattern : String_Type; By : String) return String_Type
   is (Wrap
         (VSS_Strings.Replace
            (Unwrap (Source), Unwrap (Pattern), VSS_Operations.To_Virtual_String (By))));

   function Head (Source : String_Type; Count : Natural; Pad : Character_Type) return String_Type
   is (Wrap (VSS_Strings.Head (Unwrap (Source), Count, Pad)));

   function Tail (Source : String_Type; Count : Natural; Pad : Character_Type) return String_Type
   is (Wrap (VSS_Strings.Tail (Unwrap (Source), Count, Pad)));

   function Full_Lower_Length (Source : String_Type) return Long_Long_Integer
   is (VSS_Operations.Full_Lower_Length (Unwrap (Source)));

   function Full_Upper_Length (Source : String_Type) return Long_Long_Integer
   is (VSS_Operations.Full_Upper_Length (Unwrap (Source)));

   function To_Lower (Source : String_Type) return String_Type
   is (Wrap (VSS_Operations.To_Lower (Unwrap (Source))));

   function To_Upper (Source : String_Type) return String_Type
   is (Wrap (VSS_Operations.To_Upper (Unwrap (Source))));

   function Simple_To_Lower (Source : String_Type) return String_Type
   is (Wrap (VSS_Operations.Simple_To_Lower (Unwrap (Source))));

   function Starts_With (Source : String_Type; Prefix : String_Type) return Boolean
   is (VSS_Operations.Starts_With (Unwrap (Source), Unwrap (Prefix)));

   function Starts_With (Source : String_Type; Prefix : String) return Boolean
   is (VSS_Operations.Starts_With_Latin_1 (Unwrap (Source), Prefix));

   function Ends_With (Source : String_Type; Suffix : String_Type) return Boolean
   is (VSS_Operations.Ends_With (Unwrap (Source), Unwrap (Suffix)));

   function Trim (Source : String_Type) return String_Type
   is (Wrap (VSS_Operations.Trim (Unwrap (Source))));

   function From_Character (C : Character_Type) return String_Type
   is (Wrap (VSS_Operations.From_Character (C)));

   function Is_Alphanumeric (C : Character_Type) return Boolean
   is (VSS_Operations.Char_Is_Alphanumeric (C));

   function Is_Control (C : Character_Type) return Boolean
   is (VSS_Operations.Char_Is_Control (C));

   function Is_Digit (C : Character_Type) return Boolean
   is (VSS_Operations.Char_Is_Digit (C));

   function Is_Graphic (C : Character_Type) return Boolean
   is (VSS_Operations.Char_Is_Graphic (C));

   function Is_Hex_Digit (C : Character_Type) return Boolean
   is (VSS_Operations.Char_Is_Hex_Digit (C));

   function Is_Letter (C : Character_Type) return Boolean
   is (VSS_Operations.Char_Is_Letter (C));

   function Is_Line_Terminator (C : Character_Type) return Boolean
   is (VSS_Operations.Char_Is_Line_Terminator (C));

   function Is_Lower (C : Character_Type) return Boolean
   is (VSS_Operations.Char_Is_Lower (C));

   function Is_Upper (C : Character_Type) return Boolean
   is (VSS_Operations.Char_Is_Upper (C));

   function Is_Whitespace (C : Character_Type) return Boolean
   is (VSS_Operations.Char_Is_Whitespace (C));

   function To_Lower (C : Character_Type) return Character_Type
   is (VSS_Operations.Char_To_Lower (C));

   function To_Upper (C : Character_Type) return Character_Type
   is (VSS_Operations.Char_To_Upper (C));

end String_Types;
