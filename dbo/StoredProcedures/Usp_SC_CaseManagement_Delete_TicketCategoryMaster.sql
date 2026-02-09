    
    
CREATE PROCEDURE [Usp_SC_CaseManagement_Delete_TicketCategoryMaster]        
-- =============================================        
-- Author:  Suchit Khunt        
-- Create date: 09-06-2024        
-- Description: Get ticket category        
-- EXEC Usp_SC_CaseManagement_Delete_TicketCategoryMaster @TicketCategoryMasterID = 1        
-- =============================================        
@TicketCategoryMasterID AS INT = NULL,  
@ClientID INT=0
,@IsRangamUser BIT=0
AS        
BEGIN        
SET NOCOUNT ON;        
 BEGIN TRY        
  BEGIN TRANSACTION;        
   DELETE FROM         
    CaseManagementTicketCategoryMaster          
   WHERE CaseManagementTicketCategoryMasterID = @TicketCategoryMasterID AND
   ((@IsRangamUser=0 AND ClientID=@ClientID)
	OR(@IsRangamUser=1 AND 1=1));          
  COMMIT TRANSACTION;        
        
  SELECT @TicketCategoryMasterID;        
 END TRY        
 BEGIN CATCH        
     IF @@TRANCOUNT > 0        
         ROLLBACK TRANSACTION;        
     EXEC uspErrorHandling;        
 END CATCH;        
SET NOCOUNT OFF;        
END

GO

