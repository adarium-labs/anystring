-------------------------------------------------------------------------------
--  Proof client - Empty_String is empty, provable on vss (SPARK), bodies
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

package body Empty_String_Client
  with SPARK_Mode
is

   procedure Empty_Length_Is_Zero is
   begin
      pragma Assert (Length (Empty_String) = 0);
   end Empty_Length_Is_Zero;

   procedure Empty_Is_Empty is
   begin
      pragma Assert (Is_Empty (Empty_String));
   end Empty_Is_Empty;

end Empty_String_Client;
