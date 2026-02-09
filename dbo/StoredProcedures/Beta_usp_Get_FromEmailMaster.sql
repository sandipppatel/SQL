  
  
CREATE PROCEDURE  [dbo].[Beta_usp_Get_FromEmailMaster]  
 -- =============================================  
 -- Author: Nikita Shah  
 -- Create date : 27-01-2016  
 -- Updated date : updated on 29th April 2025 by DRashti Patel to get @IsPersonalEmail  
 -- Description : FromEmailMaster for individual FromEmailID  
 --Parameters : Exec [Usp_Get_FromEmailMaster] @FromEmailID=1  
 -- =============================================  
 @FromEmailID INT = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  SELECT FM.FromEmailID  
   ,FM.Email  
   ,FM.UserName  
   ,FM.Password  
   ,FM.CompanyServerID  
   ,FM.IsActive  
   ,FM.UserID  
   ,FM.ClientAccountTypeID  
   ,CSM.ServerName  
   ,CSM.Port  
   ,CSM.IsSSLRequired  
   ,FM.CompanyID  
   ,FM.IsPersonalEmail  
  FROM FromEmailMaster FM WITH (NOLOCK)  
   INNER JOIN CompanyServerMaster  CSM WITH (NOLOCK)  
    ON CSM.CompanyServerID=FM.CompanyServerID  
  WHERE FromEmailID = @FromEmailID  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

