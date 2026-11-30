-------------------------------------------------------------------------------
--  Anystrings Tests - Equality Equivalence Test Suite Spec
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

--  @summary
--  AUnit test suite: String_Types."=" is an exact content equality on every
--  backend.
--
--  @description
--  Each case checks two things: the result of "=" itself, and that an
--  independent observer (the code units or code points of the value, read
--  with Element) gives the same answer. The observer is not the implementation
--  of "=", so the two must agree. Cases cover equal text built by different
--  paths, unequal text of equal and of different lengths, the empty values,
--  composed against decomposed text (no normalisation), and, on the wide_string
--  backend only, that a lone surrogate built by "&" is stored as U+FFFD. The
--  suite is built with assertions enabled (-gnata), so the postcondition of
--  "=" is checked at run time too.

with AUnit.Test_Cases;

package EQ_Equivalence_Test is

   type Test_Case is new AUnit.Test_Cases.Test_Case with null record;

   overriding
   function Name (T : Test_Case) return AUnit.Message_String;

   overriding
   procedure Register_Tests (T : in out Test_Case);

private

   procedure Test_Equal_Text_Built_Differently (T : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Unequal_Text (T : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Empty_Values (T : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_No_Normalisation (T : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Lone_Surrogate_Versus_Replacement (T : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Equality_Laws (T : in out AUnit.Test_Cases.Test_Case'Class);

end EQ_Equivalence_Test;
