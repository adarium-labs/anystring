-------------------------------------------------------------------------------
--  Anystrings Tests - Octet_Round_Trip_Probe
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

--  @summary
--  To_UTF_8 (To_String_Type (Raw)) = Raw on raw bytes, as a seam.
--
--  @description
--  The octet round trip is a postcondition of To_String_Type and To_UTF_8 on the
--  standard backend only (string_types.ads, standard_string_operations.ads). The
--  other backends replace ill-formed bytes at the API edge, so the round trip is
--  not an invariant there. The body is chosen by the GPR from STRING_TYPE:
--  probe_standard/ checks the equality, probe_stub/ (every other backend) reports
--  True without checking.
package Octet_Round_Trip_Probe is

   --  True when To_UTF_8 (To_String_Type (Raw)) equals Raw and starts at 1
   --  (standard). Always True on the other backends. Raw may have any lower bound.
   function Round_Trip_Holds (Raw : String) return Boolean;

end Octet_Round_Trip_Probe;
