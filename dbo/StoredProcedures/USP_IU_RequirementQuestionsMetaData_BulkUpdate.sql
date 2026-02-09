
CREATE PROCEDURE [dbo].[USP_IU_RequirementQuestionsMetaData_BulkUpdate] 
-- =============================================  
--  Author     : Sunil Jadhav  
-- Create date : 05-03-2025  
-- Description : Insert/update MetaData Requirement Questions of AidataLake 
--============================================== 
--DECLARE
@ApprovalData dbo.RequirementQuestionApprovalType READONLY,  -- Table type for bulk data  
@SourceID INT = 0
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

		 UPDATE [AIDataLake].[dbo].RequirementQuestionsMetaData  
        SET IsApproved = approval.IsApproved  
        FROM @ApprovalData approval  
        WHERE RequirementQuestionsMetaData.RequirementQuestionsMetaDataID = approval.RequirementQuestionsMetaDataID;	   

        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH;
END

GO

