CREATE PROCEDURE [dbo].[Usp_SC_GetAll_TalentShowCaseReasonMaster]    
-- ===============================================================    
-- Author	   : Vishakha Thorave   
-- Create date : 3 July 2025    
-- Description : Get All records for Talent Showcase Master  
-- Parameters  : Exec [Usp_SC_GetAll_TalentShowCaseReasonMaster]     
-- ================================================================       
AS    
     BEGIN    
         SET NOCOUNT ON;    
         BEGIN TRY    
			Select 
				TalentShowCaseReasonMasterID,
				ReasonTypeID,
				Reason	 
			from 
				TalentShowCaseReasonMaster  
         END TRY    
         BEGIN CATCH    
             EXEC dbo.uspErrorHandling;    
         END CATCH;    
         SET NOCOUNT OFF;    
     END;

GO

