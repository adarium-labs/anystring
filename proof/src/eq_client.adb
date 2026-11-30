-------------------------------------------------------------------------------
--  Proof client - equivalence laws of String_Types."=" (SPARK), bodies
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

package body Eq_Client
  with SPARK_Mode
is

   --  The lemmas hold by the contract of "=" alone: each Post is an
   --  instance of that contract, so the empty body is what GNATprove checks.

   procedure Eq_Reflexive_Lemma (X : String_Type) is
   begin
      null;
   end Eq_Reflexive_Lemma;

   procedure Eq_Symmetric_Lemma (X, Y : String_Type) is
   begin
      null;
   end Eq_Symmetric_Lemma;

   procedure Eq_Transitive_Lemma (X, Y, Z : String_Type) is
   begin
      null;
   end Eq_Transitive_Lemma;

   procedure Reflexive (X : String_Type) is
   begin
      pragma Assert (X = X);
   end Reflexive;

   procedure Symmetric (X, Y : String_Type) is
   begin
      pragma Assert ((X = Y) = (Y = X));
   end Symmetric;

   procedure Transitive (X, Y, Z : String_Type) is
   begin
      pragma Assert (if X = Y and then Y = Z then X = Z);
   end Transitive;

   procedure Equal_Implies_Same_Length (X, Y : String_Type) is
   begin
      pragma Assert (if X = Y then Length (X) = Length (Y));
   end Equal_Implies_Same_Length;

end Eq_Client;
