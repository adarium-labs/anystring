-------------------------------------------------------------------------------
--  Anystrings Tests - Private String_Type Wrapper Test Suite Body
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

with AUnit.Assertions; use AUnit.Assertions;
with AUnit.Test_Cases; use AUnit.Test_Cases;
with String_Types;     use String_Types;

package body Private_String_Test is

   overriding
   function Name (T : Test_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Private String_Type Wrapper Tests");
   end Name;

   overriding
   procedure Register_Tests (T : in out Test_Case) is
   begin
      Add_Routine
        (T,
         (Routine      => Test_Default_Equals_Empty'Access,
          Routine_Name => AUnit.Format ("a default-initialised String_Type equals Empty_String and is empty")));
      Add_Routine
        (T,
         (Routine      => Test_Null_And_Empty_Compare_Equal'Access,
          Routine_Name => AUnit.Format ("the null value and the empty literal compare equal")));
      Add_Routine
        (T,
         (Routine      => Test_Copy_And_Assign_Round_Trip'Access,
          Routine_Name => AUnit.Format ("copy and assignment keep the value through the wrapper")));
      Add_Routine
        (T,
         (Routine      => Test_Decode_Result_Wrapping'Access,
          Routine_Name => AUnit.Format ("UTF-8 decode results return their wrapped value exactly")));
   end Register_Tests;

   procedure Test_Default_Equals_Empty (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      Default : String_Type;
   begin
      Assert (Length (Default) = 0, "a default-initialised String_Type has length 0");
      Assert (Is_Empty (Default), "a default-initialised String_Type is empty");
      Assert (Default = Empty_String, "a default-initialised String_Type equals Empty_String");
      Assert (Empty_String = Null_String_Value, "Empty_String equals Null_String_Value");
   end Test_Default_Equals_Empty;

   procedure Test_Null_And_Empty_Compare_Equal (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      Literal_Empty : constant String_Type := To_String_Type ("");
      Other         : constant String_Type := To_String_Type ("a");
   begin
      Assert (Literal_Empty = Empty_String, "the empty literal equals Empty_String");
      Assert (Null_String_Value = Literal_Empty, "the null value equals the empty literal");
      Assert (Other /= Empty_String, "a one-character value differs from Empty_String");
      Assert (Length (Other) = 1, "the one-character value has length 1");
   end Test_Null_And_Empty_Compare_Equal;

   procedure Test_Copy_And_Assign_Round_Trip (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      Source : constant String_Type := To_String_Type ("abc");
      Copy   : String_Type := Source;
      Target : String_Type;
   begin
      Assert (Copy = Source, "a copy equals its source");
      Append (Copy, To_String_Type ("def"));
      Assert (To_Latin_1 (Copy) = "abcdef", "appending to the copy gives abcdef");
      Assert (To_Latin_1 (Source) = "abc", "the source is unchanged by changes to the copy");
      Target := Copy;
      Assert (Target = Copy, "an assignment copies the value");
      Assert (To_String_Type (To_Latin_1 (Target)) = Target, "the Latin-1 round trip gives back the value");
      Assert (Target /= Source, "the assigned value differs from the source");
   end Test_Copy_And_Assign_Round_Trip;

   procedure Test_Decode_Result_Wrapping (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      Valid   : constant UTF_8_Decode_Result := From_UTF_8 ("xyz");
      Invalid : constant UTF_8_Decode_Result :=
        From_UTF_8 (String'(1 => Character'Val (16#FF#)));
   begin
      Assert (Is_Ok (Valid), "the valid UTF-8 input decodes");
      Assert (Get_Value (Valid) = To_String_Type ("xyz"), "the decoded value is xyz");
      Assert (Get_Value_Or (Valid, Empty_String) = To_String_Type ("xyz"),
              "Get_Value_Or of a success returns the decoded value");
      Assert (not Is_Ok (Invalid), "the byte 16#FF# is not valid UTF-8");
      Assert (Get_Error (Invalid) = Invalid_Lead_Byte, "the error of 16#FF# is Invalid_Lead_Byte");
      Assert (Get_Value_Or (Invalid, Empty_String) = Empty_String,
              "Get_Value_Or of a failure returns the fallback");
   end Test_Decode_Result_Wrapping;

end Private_String_Test;
