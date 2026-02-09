
    
CREATE PROCEDURE [Usp_SC_CaseManagement_CP_DD_TicketType]    
-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 27-06-2024    
-- Description: Dropdown list for ticket type    
-- EXEC Usp_SC_CaseManagement_CP_DD_TicketType 9    
-- =============================================    
@EntityID AS INT = 0    
AS    
BEGIN    
SET NOCOUNT ON;    
 BEGIN TRY    
   SELECT     
   Name as text,    
   CAST(RequestTypeID AS NVARCHAR(10)) as value     
   FROM CaseManagementRequestType WITH(NOLOCK)    
  WHERE EntityID = @EntityID AND IsActive = 1;    
 END TRY    
 BEGIN CATCH    
     IF @@TRANCOUNT > 0    
         ROLLBACK TRANSACTION;    
     EXEC uspErrorHandling;    
 END CATCH;    
SET NOCOUNT OFF;    
END

GO

