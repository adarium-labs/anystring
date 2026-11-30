-------------------------------------------------------------------------------
--  Proof client - equivalence laws of String_Types."=" (SPARK)
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

--  @summary
--  Proof-only SPARK client of the postcondition of String_Types."=".
--
--  @description
--  Every backend states "=" as an exact equality of a lossless observation of
--  the content (docs/proof-boundaries.md). This unit uses only that contract
--  to prove that "=" is reflexive, symmetric and transitive, and that equal
--  values have equal lengths. The ghost lemmas below state the three laws in
--  the form SPARK.Containers.Formal.Unbounded_Vectors asks for; they are proved
--  from the contract of "=", not assumed. The container instance itself is not
--  part of this unit (see the report: sparklib is not a dependency).

with String_Types;  use String_Types;

package Eq_Client
  with SPARK_Mode
is

   --  Ghost lemmas in the form SPARK.Containers.Formal.Unbounded_Vectors asks for.
   procedure Eq_Reflexive_Lemma (X : String_Type)
   with Ghost, Global => null, Post => X = X;

   procedure Eq_Symmetric_Lemma (X, Y : String_Type)
   with Ghost, Global => null, Post => (X = Y) = (Y = X);

   procedure Eq_Transitive_Lemma (X, Y, Z : String_Type)
   with Ghost, Global => null, Post => (if X = Y and then Y = Z then X = Z);

   procedure Reflexive (X : String_Type)
   with Global => null;

   procedure Symmetric (X, Y : String_Type)
   with Global => null;

   procedure Transitive (X, Y, Z : String_Type)
   with Global => null;

   procedure Equal_Implies_Same_Length (X, Y : String_Type)
   with Global => null;

end Eq_Client;
