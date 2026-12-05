-------------------------------------------------------------------------------
--  Anystrings Tests - Octet_Round_Trip_Probe (standard body)
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

with String_Types;

package body Octet_Round_Trip_Probe is

   function Round_Trip_Holds (Raw : String) return Boolean is
      Stored : constant String_Types.String_Type := String_Types.To_String_Type (Raw);
   begin
      return String_Types.To_UTF_8 (Stored) = Raw;
   end Round_Trip_Holds;

end Octet_Round_Trip_Probe;
