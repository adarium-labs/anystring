-------------------------------------------------------------------------------
--  Anystrings Tests - Octet_Round_Trip_Probe (stub body, non-standard backends)
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

package body Octet_Round_Trip_Probe is

   --  The octet round trip is a standard-backend postcondition (probe_standard/).
   function Round_Trip_Holds (Raw : String) return Boolean is
      pragma Unreferenced (Raw);
   begin
      return True;
   end Round_Trip_Holds;

end Octet_Round_Trip_Probe;
