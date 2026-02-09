CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_DeleteRequestType]    
-- ================================================================================================                          
-- Author  :                          
-- Created on :                           
-- Description : Delete Request Type                   
-- Parameters :     
 /*    
  EXEC [Usp_SC_CaseManagement_DeleteRequestType]     
  @ClientID=4,    
  @ID=1245,
  @IsRangamUser=1
 */                  
                        
-- Update History :-                        
 -- Updated By: Hrishikesh Nangare                        
 -- Updated On: 03/07/2025                    
 -- Description: Added condition for check record present in the CaseManagementMasterListRequestTypeTxn table.       
-- =================================================================================================     
@ClientID INT = 0,    
@ID INT = 0   ,
@IsRangamUser BIT=0   
AS    
BEGIN   
    
	BEGIN TRAN    
	BEGIN TRY    
     
		-- SET NOCOUNT ON added to prevent extra result sets from    
		-- interfering with SELECT statements.    
		SET NOCOUNT ON;    
		
		IF EXISTS(
			SELECT 1 
			FROM CaseManagementMasterListRequestTypeTxn
			WHERE RequestTypeID = @ID
		)
		BEGIN
			DELETE FROM CaseManagementMasterListRequestTypeTxn     
			WHERE RequestTypeID = @ID
		END

		DELETE FROM CaseManagementRequestType     
		WHERE RequestTypeID = @ID    
		AND ((@IsRangamUser=0 AND ClientID=@ClientID)
			OR(@IsRangamUser=1 AND 1=1))
     
		COMMIT TRAN    
      
		SELECT @ID;    
	END TRY    
    BEGIN CATCH      
		ROLLBACK TRAN    
		EXEC uspErrorHandling    
	END CATCH    
END

GO

