
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAllUserBySupportProviderID]  
-- =============================================  
-- Author  : Shilpa Kulkarni     
-- Create date : 12 JUN 2024  
-- Description : Get all user for the assignement of candidate to the company's employee  
-- =============================================  
@SupportProviderID INT=0  
AS  
    BEGIN           
  BEGIN TRY  
     SET NOCOUNT ON;  
  
   SELECT UM.DisplayUserName,  UM.UserID  
  FROM Usermaster UM WITH (NOLOCK)  
   INNER JOIN Rolemaster RM WITH (NOLOCK)  
  ON RM.RoleID = UM.RoleID  
  WHERE RM.CompanyUserTypeID = 3 and UM.SupportProviderID = @SupportProviderID  
  SET NOCOUNT OFF;  
 END TRY  
 BEGIN CATCH  
     EXEC uspErrorHandling  
 END CATCH  
END;

GO

