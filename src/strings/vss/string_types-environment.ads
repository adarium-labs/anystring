-------------------------------------------------------------------------------
--  String_Types.Environment - Environment-variable bridge (vss backend)
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

--  @summary
--  Child package of String_Types exposing the environment-variable bridge.
--
--  @description
--  Wrappers over VSS_Environment. The callback types take String_Type
--  arguments (the façade's private type), so Iterate_Env adapts each
--  callback to the Virtual_String-based VSS_Environment.Iterate_Env.
--
--  @relation FUNC-FACADE-002, FUNC-FACADE-003, FUNC-FACADE-007, NFR-FACADE-002

with VSS_Environment;

package String_Types.Environment with SPARK_Mode => Off is

   type Env_Processor is not null access procedure
     (Name : String_Type; Value : String_Type);

   type Env_Filter is not null access function
     (Name : String_Type; Value : String_Type) return Boolean;

   function Get_Env (Name : String_Type) return String_Type;

   function Get_Env (Name : String_Type; Default : String_Type) return String_Type;

   function Env_Exists (Name : String_Type) return Boolean;

   function Set_Env (Name : String_Type; Value : String_Type) return Boolean;

   function Clear_Env (Name : String_Type) return Boolean;

   function Clear_Env return Boolean
     renames VSS_Environment.Clear_Env;

   function Iterate_Env (Process : Env_Processor) return Boolean;

   function Iterate_Env (Include : Env_Filter; Process : Env_Processor) return Boolean;

end String_Types.Environment;
