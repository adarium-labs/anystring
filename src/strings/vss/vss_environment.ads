-------------------------------------------------------------------------------
--  VSS_Environment - Environment-variable bridge for the vss backend
--
--  Copyright (c) 2025
--  SPDX-License-Identifier: Apache-2.0
-------------------------------------------------------------------------------

--  @summary
--  Stand-alone Ada.Environment_Variables bridge for the vss
--  (VSS.Strings.Virtual_String) backend. Spec SPARK_Mode On; body SPARK_Mode Off.
--
--  @relation FUNC-FACADE-007, NFR-FACADE-002

with VSS.Strings;

package VSS_Environment with SPARK_Mode => Off is

   subtype String_Type is VSS.Strings.Virtual_String;

   type Env_Processor is not null access procedure
     (Name : String_Type; Value : String_Type);

   type Env_Filter is not null access function
     (Name : String_Type; Value : String_Type) return Boolean;

   function Get_Env (Name : String_Type) return String_Type;
   function Get_Env (Name : String_Type; Default : String_Type) return String_Type;
   function Env_Exists (Name : String_Type) return Boolean;
   function Set_Env (Name : String_Type; Value : String_Type) return Boolean;
   function Clear_Env (Name : String_Type) return Boolean;
   function Clear_Env return Boolean;
   --  Anonymous access formals, not Env_Processor / Env_Filter: a caller may
   --  pass an access to a local (nested) procedure, which a named access type
   --  declared at library level would reject as an accessibility error.
   function Iterate_Env
     (Process : not null access procedure (Name : String_Type; Value : String_Type)) return Boolean;
   function Iterate_Env
     (Include : not null access function (Name : String_Type; Value : String_Type) return Boolean;
      Process : not null access procedure (Name : String_Type; Value : String_Type)) return Boolean;

end VSS_Environment;
