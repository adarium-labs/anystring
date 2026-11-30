-------------------------------------------------------------------------------
--  String_Types.Command_Line - Command-line bridge (vss backend, bodies)
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

package body String_Types.Command_Line with SPARK_Mode => Off is

   function Argument (Number : Positive) return String_Type
   is (Wrap (VSS_Command_Line.Argument (Number)));

   function Command_Name return String_Type
   is (Wrap (VSS_Command_Line.Command_Name));

end String_Types.Command_Line;
