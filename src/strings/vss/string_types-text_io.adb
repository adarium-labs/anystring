-------------------------------------------------------------------------------
--  String_Types.Text_IO - Text_IO bridge (vss backend, bodies)
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

package body String_Types.Text_IO with SPARK_Mode => Off is

   procedure Put (Item : String_Type) is
   begin
      VSS_Text_IO.Put (Unwrap (Item));
   end Put;

   procedure Put (File : File_Type; Item : String_Type) is
   begin
      VSS_Text_IO.Put (File, Unwrap (Item));
   end Put;

   procedure Put_Line (Item : String_Type) is
   begin
      VSS_Text_IO.Put_Line (Unwrap (Item));
   end Put_Line;

   procedure Put_Line (File : File_Type; Item : String_Type) is
   begin
      VSS_Text_IO.Put_Line (File, Unwrap (Item));
   end Put_Line;

   function Get_Line return String_Type
   is (Wrap (VSS_Text_IO.Get_Line));

   function Get_Line (File : File_Type) return String_Type
   is (Wrap (VSS_Text_IO.Get_Line (File)));

   procedure Get_Line (Item : out String_Type) is
      Line : VSS_Text_IO.String_Type;
   begin
      VSS_Text_IO.Get_Line (Line);
      Item := Wrap (Line);
   end Get_Line;

   procedure Get_Line (File : File_Type; Item : out String_Type) is
      Line : VSS_Text_IO.String_Type;
   begin
      VSS_Text_IO.Get_Line (File, Line);
      Item := Wrap (Line);
   end Get_Line;

end String_Types.Text_IO;
