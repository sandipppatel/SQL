
CREATE PROCEDURE[Usp_SC_supportProvider_DeactivateMembers]  
-- =============================================  
-- Author  : Vishakha Thorave  
-- Create date : 08-04-2024  
-- Description : Deactivate Support Provider Members  
-- Parameters : Exec Usp_SC_supportProvider_DeactivateMembers 42,32  
-- =============================================  
@MemberIds varchar(255) = 0 
 AS  
 BEGIN  
  BEGIN TRY  
  SET NOCOUNT ON;  
		  Update UserMaster Set IsActive = 0   
		  Where UserId in (SELECT value FROM STRING_SPLIT(@MemberIds,','))
     SELECT @@ROWCOUNT;  
  END TRY  
  BEGIN CATCH  
   EXEC dbo.Usperrorhandling;          
  END CATCH;  
 END;

GO

