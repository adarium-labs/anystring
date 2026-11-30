-------------------------------------------------------------------------------
--  String_Types - Wide_String Configuration (bodies)
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

--  @summary
--  Bodies of the length-contracted declarations in string_types.ads.
--
--  @description
--  SPARK_Mode is Off: the contracts declared in the specification are
--  trusted, not proved, on this backend. Run-time checks of those contracts
--  are performed by the test suite, which is built with assertions enabled.
--  See src/strings/AGENTS.md ("Proof boundaries").

package body String_Types
  with SPARK_Mode => Off
is

   function "=" (Left, Right : String_Type) return Boolean
   is (Wide_Strings.Equal (Left, Right));

   function Is_Empty (Source : String_Type) return Boolean
   is (Wide_String_Operations.Is_Empty (Source));

   function Full_Lower_Length (Source : String_Type) return Long_Long_Integer
   is (Wide_String_Operations.Full_Lower_Length (Source));

   function Full_Upper_Length (Source : String_Type) return Long_Long_Integer
   is (Wide_String_Operations.Full_Upper_Length (Source));

   function To_Lower (Source : String_Type) return String_Type
   is (Wide_String_Operations.To_Lower (Source));

   function To_Upper (Source : String_Type) return String_Type
   is (Wide_String_Operations.To_Upper (Source));

   function Simple_To_Lower (Source : String_Type) return String_Type
   is (Wide_String_Operations.Simple_To_Lower (Source));

   function "&" (Left : String_Type; Right : String_Type) return String_Type
   is (Wide_String_Operations.Concat_Strings (Left, Right));

   function "&" (Left : String_Type; Right : Character_Type) return String_Type
   is (Wide_String_Operations.Concat_String_Character (Left, Right));

   function "&" (Left : Character_Type; Right : String_Type) return String_Type
   is (Wide_String_Operations.Concat_Character_String (Left, Right));

   function "&" (Left : String_Type; Right : String) return String_Type
   is (Wide_String_Operations.Concat_String_Latin_1 (Left, Right));

   function "&" (Left : String; Right : String_Type) return String_Type
   is (Wide_String_Operations.Concat_Latin_1_String (Left, Right));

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

   function To_String_Type (Source : String) return String_Type
   is (Wide_String_Operations.To_Unbounded_Wide_String (Source));

   function To_Latin_1 (Source : String_Type) return String
   is (Wide_String_Operations.To_String (Source));

   function Slice (Source : String_Type; Low : Positive; High : Natural) return String_Type
   is (Wide_String_Operations.Slice (Source, Low, High));

end String_Types;
