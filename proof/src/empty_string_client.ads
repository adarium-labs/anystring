-------------------------------------------------------------------------------
--  Proof client - Empty_String is empty, provable on vss (SPARK)
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

--  @summary
--  Regression guard for the provable length of Empty_String.
--
--  @description
--  Compiled only for STRING_TYPE=vss (proof/prove_client.gpr excludes it on
--  the other backends). The two checks are separate procedures, so a check
--  that fails in one does not feed its assumption to the other: GNATprove
--  takes a failed pragma Assert as true afterwards.

with String_Types; use String_Types;

package Empty_String_Client
  with SPARK_Mode
is

   procedure Empty_Length_Is_Zero;

   procedure Empty_Is_Empty;

end Empty_String_Client;
