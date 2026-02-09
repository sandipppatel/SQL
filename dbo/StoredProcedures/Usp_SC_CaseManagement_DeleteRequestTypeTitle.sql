CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_DeleteRequestTypeTitle]    
-- ================================================================================================                          
-- Author  :                          
-- Created on :                           
-- Description : Delete Request Type Title                   
-- Parameters :     
 /*    
  EXEC [Usp_SC_CaseManagement_DeleteRequestTypeTitle]     
  @CompanyID=2,    
  @ID=20    
 */                  
                        
-- Update History :-                        
 -- Updated By: Hrishikesh Nangare                        
 -- Updated On: 03/07/2025                         
 -- Description: Added condition for check record present in the CaseManagementRequestDetail table.         
-- =================================================================================================     
@ClientID INT = 0,     
@ID INT = 0  ,
@IsRangamUser BIT=0  
AS    
BEGIN  
	BEGIN TRAN    
	BEGIN TRY    
		SET NOCOUNT ON;   
		
		IF EXISTS (
			SELECT 1
			FROM CaseManagementRequestTypeControl rtc
			INNER JOIN CaseManagementRequestDetail rd 
			ON rd.[Key] = rtc.RequestTypeControlID
			WHERE rtc.RequestTypeTitleID = @ID
			  AND (
					(@IsRangamUser = 0 AND rtc.ClientID = @ClientID) OR (@IsRangamUser = 1 AND 1 = 1)
				  )
			)
		BEGIN
			ROLLBACK TRAN;
			SELECT 0; 
			RETURN;
		END
		
		DELETE FROM CaseManagementRequestTypeControl
		WHERE RequestTypeTitleID = @ID
		AND (
			(@IsRangamUser = 0 AND ClientID = @ClientID) OR (@IsRangamUser = 1 AND 1 = 1)
        );
		
		DELETE FROM CaseManagementRequestTypeTitle     
		WHERE RequestTypeTitleID = @ID    
		  AND (
				(@IsRangamUser = 0 AND ClientID = @ClientID) OR (@IsRangamUser = 1 AND 1 = 1)
			  );

		COMMIT TRAN;

		SELECT @ID;  
    
	END TRY    
    BEGIN CATCH     
		ROLLBACK TRAN    
		EXEC uspErrorHandling    
	END CATCH    
END

GO

