-------------------------------------------------------------------------------
--  VSS_Environment - Environment-variable bridge for the vss backend
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

with Ada.Environment_Variables;
with VSS.Strings;
with VSS.Strings.Conversions;
with Anystrings_UTF_8_Replace;
with VSS_Operations;

package body VSS_Environment with SPARK_Mode => Off is

   Null_String : constant String_Type := VSS.Strings.Empty_Virtual_String;

   function To_UTF_8_String (Source : String_Type) return String is
   begin
      return VSS.Strings.Conversions.To_UTF_8_String (Source);
   end To_UTF_8_String;

   function From_UTF_8_String (Source : String) return String_Type is
   begin
      --  Ingress: ill-formed UTF-8 becomes U+FFFD (algorithm R). Total, so the
      --  variable is always present with its value, never emptied.
      return VSS_Operations.From_Wide_Wide_String
        (Anystrings_UTF_8_Replace.Decode_Replacing (Source));
   end From_UTF_8_String;

   function Get_Env (Name : String_Type) return String_Type is
      Encoded_Name : constant String := To_UTF_8_String (Name);
   begin
      if Ada.Environment_Variables.Exists (Encoded_Name) then
         return From_UTF_8_String (Ada.Environment_Variables.Value (Encoded_Name));
      else
         return Null_String;
      end if;
   exception
      when others =>
         return Null_String;
   end Get_Env;

   function Get_Env (Name : String_Type; Default : String_Type) return String_Type is
      Encoded_Name : constant String := To_UTF_8_String (Name);
   begin
      if Ada.Environment_Variables.Exists (Encoded_Name) then
         return From_UTF_8_String (Ada.Environment_Variables.Value (Encoded_Name));
      else
         return Default;
      end if;
   exception
      when others =>
         return Default;
   end Get_Env;

   function Env_Exists (Name : String_Type) return Boolean is
   begin
      return Ada.Environment_Variables.Exists (To_UTF_8_String (Name));
   exception
      when others =>
         return False;
   end Env_Exists;

   function Set_Env (Name : String_Type; Value : String_Type) return Boolean is
   begin
      Ada.Environment_Variables.Set (To_UTF_8_String (Name), To_UTF_8_String (Value));
      return True;
   exception
      when others =>
         return False;
   end Set_Env;

   function Clear_Env (Name : String_Type) return Boolean is
   begin
      Ada.Environment_Variables.Clear (To_UTF_8_String (Name));
      return True;
   exception
      when others =>
         return False;
   end Clear_Env;

   function Clear_Env return Boolean is
   begin
      Ada.Environment_Variables.Clear;
      return True;
   exception
      when others =>
         return False;
   end Clear_Env;

   function Iterate_Env
     (Process : not null access procedure (Name : String_Type; Value : String_Type)) return Boolean
   is
      Ok : Boolean := True;

      procedure Process_Item (Name, Value : String) is
      begin
         begin
            Process.all (From_UTF_8_String (Name), From_UTF_8_String (Value));
         exception
            when others => Ok := False;
         end;
      end Process_Item;
   begin
      Ada.Environment_Variables.Iterate (Process_Item'Access);
      return Ok;
   exception
      when others =>
         return False;
   end Iterate_Env;

   function Iterate_Env
     (Include : not null access function (Name : String_Type; Value : String_Type) return Boolean;
      Process : not null access procedure (Name : String_Type; Value : String_Type)) return Boolean
   is
      Ok : Boolean := True;

      procedure Process_Item (Name, Value : String) is
      begin
         declare
            N : constant String_Type := From_UTF_8_String (Name);
            V : constant String_Type := From_UTF_8_String (Value);
         begin
            if Include.all (N, V) then
               Process.all (N, V);
            end if;
         exception
            when others => Ok := False;
         end;
      end Process_Item;
   begin
      Ada.Environment_Variables.Iterate (Process_Item'Access);
      return Ok;
   exception
      when others =>
         return False;
   end Iterate_Env;

end VSS_Environment;
