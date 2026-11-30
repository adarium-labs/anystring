-------------------------------------------------------------------------------
--  String_Types.Directories - Ada.Directories bridge (vss backend)
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

--  @summary
--  Child package of String_Types exposing the Ada.Directories bridge.
--
--  @description
--  Wrappers over VSS_Directories. String_Type is private in String_Types,
--  so every subprogram that takes a path is a wrapper whose body unwraps it.
--  The File_Kind subtype and its constants are unchanged renamings.
--
--  @relation FUNC-FACADE-002, FUNC-FACADE-003, FUNC-FACADE-008, NFR-FACADE-002

with VSS_Directories;

package String_Types.Directories with SPARK_Mode => Off is

   subtype File_Kind is VSS_Directories.File_Kind;

   Directory     : constant File_Kind := VSS_Directories.Directory;
   Ordinary_File : constant File_Kind := VSS_Directories.Ordinary_File;
   Special_File  : constant File_Kind := VSS_Directories.Special_File;

   function "=" (Left, Right : File_Kind) return Boolean
     renames VSS_Directories."=";

   function Exists (Path : String_Type) return Boolean;

   function Kind (Path : String_Type) return File_Kind;

   function Create_Directory (Path : String_Type) return Boolean;

   function Delete_File (Path : String_Type) return Boolean;

   function Rename (Old_Path, New_Path : String_Type) return Boolean;

end String_Types.Directories;
