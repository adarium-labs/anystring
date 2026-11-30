-------------------------------------------------------------------------------
--  Anystrings Tests - Equality Equivalence Test Suite Body
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

with AUnit.Assertions; use AUnit.Assertions;
with AUnit.Test_Cases; use AUnit.Test_Cases;
with String_Types;     use String_Types;

package body EQ_Equivalence_Test is

   --  Independent observer: the code units (wide_string) or code points (the
   --  other backends) of S, read through Element. It does not use "=".
   function Units (S : String_Type) return Wide_Wide_String is
      N : constant Natural := Length (S);
      R : Wide_Wide_String (1 .. N);
   begin
      for I in 1 .. N loop
         R (I) := Wide_Wide_Character'Val (Character_Type'Pos (Element (S, I)));
      end loop;
      return R;
   end Units;

   --  Decode a UTF-8 literal into the backend's String_Type. The input is
   --  valid, so the decode must succeed; this is asserted, not assumed.
   function Decode (Utf8 : String) return String_Type is
      R : constant UTF_8_Decode_Result := From_UTF_8 (Utf8);
   begin
      Assert (Is_Ok (R), "valid UTF-8 input must decode");
      return Get_Value (R);
   end Decode;

   --  Checks the result of "=" and that the observer agrees, both ways round.
   procedure Check (Label : String; Left, Right : String_Type; Expected : Boolean) is
   begin
      Assert ((Left = Right) = Expected, Label & ": '=' must be " & Boolean'Image (Expected));
      Assert ((Right = Left) = Expected, Label & ": '=' must be symmetric");
      Assert ((Units (Left) = Units (Right)) = Expected, Label & ": observer must agree with '='");
   end Check;

   overriding
   function Name (T : Test_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Equality Equivalence Tests");
   end Name;

   overriding
   procedure Register_Tests (T : in out Test_Case) is
   begin
      Add_Routine
        (T,
         (Routine      => Test_Equal_Text_Built_Differently'Access,
          Routine_Name => AUnit.Format ("= holds for equal text built by different paths")));
      Add_Routine
        (T,
         (Routine      => Test_Unequal_Text'Access,
          Routine_Name => AUnit.Format ("= fails for same-length and different-length text")));
      Add_Routine
        (T,
         (Routine      => Test_Empty_Values'Access,
          Routine_Name => AUnit.Format ("= on empty, Empty_String and Null_String_Value")));
      Add_Routine
        (T,
         (Routine      => Test_No_Normalisation'Access,
          Routine_Name => AUnit.Format ("= does not normalise: composed and decomposed e-acute differ")));
      Add_Routine
        (T,
         (Routine      => Test_Lone_Surrogate_Versus_Replacement'Access,
          Routine_Name => AUnit.Format ("= on a lone surrogate built by & equals U+FFFD (wide_string)")));
      Add_Routine
        (T,
         (Routine      => Test_Equality_Laws'Access,
          Routine_Name => AUnit.Format ("= is reflexive, symmetric and transitive on samples")));
   end Register_Tests;

   procedure Test_Equal_Text_Built_Differently (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      Literal  : constant String_Type := To_String_Type ("hello");
      Concat   : constant String_Type := To_String_Type ("he") & To_String_Type ("llo");
      Appended : String_Type := To_String_Type ("he");
      Utf      : constant String_Type := Decode ("caf" & Character'Val (16#C3#) & Character'Val (16#A9#));
      Utf_Again : constant String_Type := Decode ("caf" & Character'Val (16#C3#) & Character'Val (16#A9#));
   begin
      Append (Appended, To_String_Type ("llo"));
      Check ("concatenation versus literal", Literal, Concat, True);
      Check ("Append versus literal", Literal, Appended, True);
      Check ("two decodes of the same UTF-8", Utf, Utf_Again, True);
   end Test_Equal_Text_Built_Differently;

   procedure Test_Unequal_Text (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
   begin
      Check ("same length, last unit differs", To_String_Type ("abc"), To_String_Type ("abd"), False);
      Check ("same length, first unit differs", To_String_Type ("xbc"), To_String_Type ("abc"), False);
      Check ("prefix is shorter", To_String_Type ("ab"), To_String_Type ("abc"), False);
      Check ("longer against shorter", To_String_Type ("abcd"), To_String_Type ("abc"), False);
      Check ("case differs, same length", To_String_Type ("abc"), To_String_Type ("ABC"), False);
   end Test_Unequal_Text;

   procedure Test_Empty_Values (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      Empty_Literal : constant String_Type := To_String_Type ("");
   begin
      Check ("Empty_String against empty literal", Empty_String, Empty_Literal, True);
      Check ("Null_String_Value against Empty_String", Null_String_Value, Empty_String, True);
      Check ("Null_String_Value against empty literal", Null_String_Value, Empty_Literal, True);
      Check ("empty against non-empty", Empty_String, To_String_Type ("a"), False);
      Check ("non-empty against empty", To_String_Type ("a"), Null_String_Value, False);
   end Test_Empty_Values;

   procedure Test_No_Normalisation (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      --  U+00E9 (LATIN SMALL LETTER E WITH ACUTE) as one code point, and the
      --  decomposed form: "e" followed by U+0301 (COMBINING ACUTE ACCENT).
      Composed   : constant String_Type := Decode (Character'Val (16#C3#) & Character'Val (16#A9#));
      Decomposed : constant String_Type :=
        Decode ("e" & Character'Val (16#CC#) & Character'Val (16#81#));
   begin
      Check ("composed against decomposed e-acute", Composed, Decomposed, False);
      Check ("composed against itself", Composed, Composed, True);
      Check ("decomposed against itself", Decomposed, Decomposed, True);
   end Test_No_Normalisation;

   procedure Test_Lone_Surrogate_Versus_Replacement (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      --  Character_Type is Wide_Character only on wide_string (size 16). The
      --  other backends have a 32-bit or 8-bit Character_Type, and the case
      --  does not apply there, so the body runs on wide_string only.
      --  On wide_string, "&" of a lone surrogate goes through
      --  From_Wide_Wide_String, which stores U+FFFD (wide_string_operations.adb).
      --  So no lone surrogate is storable through the facade, and the value
      --  built from it must equal the U+FFFD value, not differ from it.
      Surrogate_Cp   : Natural := 16#D800#;
      Replacement_Cp : Natural := 16#FFFD#;
   begin
      if Character_Type'Size = 16 then
         declare
            Lone        : constant String_Type := Empty_String & Character_Type'Val (Surrogate_Cp);
            Replacement : constant String_Type := Empty_String & Character_Type'Val (Replacement_Cp);
         begin
            Assert (Element (Lone, 1) = Character_Type'Val (Replacement_Cp),
                    "a lone surrogate must be stored as U+FFFD");
            Check ("lone surrogate built by & against U+FFFD", Lone, Replacement, True);
         end;
      end if;
   end Test_Lone_Surrogate_Versus_Replacement;

   procedure Test_Equality_Laws (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      A : constant String_Type := To_String_Type ("abc");
      B : constant String_Type := To_String_Type ("a") & To_String_Type ("bc");
      C : constant String_Type := To_String_Type ("abc");
      D : constant String_Type := To_String_Type ("abd");
   begin
      Assert (A = A, "reflexive");
      Assert ((A = B) = (B = A), "symmetric");
      Assert (not ((A = B) and then (B = D)) or else A = D, "transitive: A=B and B=D implies A=D");
      Assert (A = B and then B = C and then A = C, "transitive on equal values");
      Assert ((A = D) = (D = A), "symmetric on unequal values");
   end Test_Equality_Laws;

end EQ_Equivalence_Test;
