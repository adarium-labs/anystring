-------------------------------------------------------------------------------
--  Anystrings Tests - Private String_Type Wrapper Test Suite Spec
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

--  @summary
--  AUnit test suite: the private String_Type of the wrapper backends
--  (vss, wide_wide_string, uxstring) behaves like the public type on every
--  backend, with exact results.
--
--  @description
--  Covers a default-initialised String_Type (equal to Empty_String and
--  empty), null versus empty equality, a copy and an assignment round trip
--  through the private wrapper, and the wrapping of the UTF-8 decode result.
--  The suite is backend-neutral: it only uses the String_Types API, so the
--  same expectations hold on all five backends.

with AUnit.Test_Cases;

package Private_String_Test is

   type Test_Case is new AUnit.Test_Cases.Test_Case with null record;

   overriding
   function Name (T : Test_Case) return AUnit.Message_String;

   overriding
   procedure Register_Tests (T : in out Test_Case);

private

   procedure Test_Default_Equals_Empty (T : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Null_And_Empty_Compare_Equal (T : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Copy_And_Assign_Round_Trip (T : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Decode_Result_Wrapping (T : in out AUnit.Test_Cases.Test_Case'Class);

end Private_String_Test;
