
CREATE PROCEDURE[usp_SC_GetAll_Users_BySupportProvider]  
-- =============================================  
-- Author  : Jaimin Patel  
-- Create date : 18-Dec-2024  
-- Description : Get All Users List BY  SupportProvider   
  
-- EXEC usp_SC_GetAll_Users_BySupportProvider 1,0  --Provision
-- =============================================  
   
 @CompanyID int=1 
 ,@ProviderID INT=0  
  
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;
  
  SELECT UM.UserID,UM.DisplayUserName AS UserName ,COUNT(0) over() AS TotalCount  
  FROM UserMaster UM WITH(NOLOCK)  
  INNER JOIN SupportProviderUserTxn SPUT WITH(NOLOCK) ON SPUT.UserID = UM.UserID
  WHERE UM.CompanyID=@CompanyID AND UM.IsActive = 1 
  AND ((@ProviderID <> 0 AND @ProviderID is not null) AND SPUT.SupportProviderID = @ProviderID  
                           OR (@ProviderID = 0 OR @ProviderID IS NULL AND  1 = 1))
  AND IsActive=1  
  ORDER BY DisplayUserName ASC
  OPTION (RECOMPILE);  
     
 END TRY         
  BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
  END CATCH;  
END

GO

