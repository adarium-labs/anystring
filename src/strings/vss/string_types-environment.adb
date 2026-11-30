-------------------------------------------------------------------------------
--  String_Types.Environment - Environment-variable bridge (vss backend, bodies)
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

package body String_Types.Environment with SPARK_Mode => Off is

   function Get_Env (Name : String_Type) return String_Type
   is (Wrap (VSS_Environment.Get_Env (Unwrap (Name))));

   function Get_Env (Name : String_Type; Default : String_Type) return String_Type
   is (Wrap (VSS_Environment.Get_Env (Unwrap (Name), Unwrap (Default))));

   function Env_Exists (Name : String_Type) return Boolean
   is (VSS_Environment.Env_Exists (Unwrap (Name)));

   function Set_Env (Name : String_Type; Value : String_Type) return Boolean
   is (VSS_Environment.Set_Env (Unwrap (Name), Unwrap (Value)));

   function Clear_Env (Name : String_Type) return Boolean
   is (VSS_Environment.Clear_Env (Unwrap (Name)));

   function Iterate_Env (Process : Env_Processor) return Boolean is
      procedure Process_Adapter (Name, Value : VSS_Environment.String_Type) is
      begin
         Process.all (Wrap (Name), Wrap (Value));
      end Process_Adapter;
   begin
      return VSS_Environment.Iterate_Env (Process_Adapter'Access);
   end Iterate_Env;

   function Iterate_Env (Include : Env_Filter; Process : Env_Processor) return Boolean is
      function Include_Adapter
        (Name, Value : VSS_Environment.String_Type) return Boolean
      is (Include.all (Wrap (Name), Wrap (Value)));

      procedure Process_Adapter (Name, Value : VSS_Environment.String_Type) is
      begin
         Process.all (Wrap (Name), Wrap (Value));
      end Process_Adapter;
   begin
      return VSS_Environment.Iterate_Env (Include_Adapter'Access, Process_Adapter'Access);
   end Iterate_Env;

end String_Types.Environment;
