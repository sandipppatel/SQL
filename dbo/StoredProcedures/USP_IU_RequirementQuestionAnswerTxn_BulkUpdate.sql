



CREATE PROCEDURE [USP_IU_RequirementQuestionAnswerTxn_BulkUpdate]    
/*  
-- =============================================    
--  Author     : Brajesh Kumar    
-- Create date : 21-01-2025    
-- Description : Insert/update MetaData RequirementQuestionAnswerTxn  
--==============================================   
*/  
    @AnswerData dbo.RequirementQuestionAnswerType READONLY,  -- Bulk data    
    @SelectionID INT,  -- Selection ID    
    @UserID INT  -- Used for CreatedBy and ModifiedBy    
AS    
BEGIN    
    SET NOCOUNT ON;    
  
    -- Table variable to store affected IDs (both Inserted & Updated)  
    DECLARE @OutputTable TABLE (RequirementQuestionAnswerTxnID INT);  
  
    BEGIN TRY    
        -- Perform the MERGE operation with OUTPUT to capture both inserted and updated IDs  
        MERGE INTO AIDataLake.Dbo.RequirementQuestionAnswerTxn AS target    
        USING @AnswerData AS source    
        ON target.RequirementQuestionAnswerTxnID = source.RequirementQuestionAnswerTxnID    
          
        -- When record exists, update it  
        WHEN MATCHED THEN    
            UPDATE SET     
                target.RequirementQuestionsMetaDataID = source.RequirementQuestionsMetaDataID,    
                target.Answer = source.Answer,    
                target.SelectionID = @SelectionID,    
                target.ModifiedBy = @UserID,    
                target.ModifiedDate = GETDATE()    
  
        -- When record does NOT exist, insert a new row    
        WHEN NOT MATCHED BY TARGET THEN    
            INSERT (RequirementQuestionsMetaDataID, Answer, SelectionID, CreatedBy, CreatedDate)    
            VALUES (source.RequirementQuestionsMetaDataID, source.Answer, @SelectionID, @UserID, GETDATE())    
  
        -- Capture affected IDs for both updates and inserts  
        OUTPUT inserted.RequirementQuestionAnswerTxnID INTO @OutputTable;   
  
        -- Return the affected IDs (both inserted and updated)  
        SELECT * FROM @OutputTable;  
  
    END TRY    
    BEGIN CATCH    
        EXEC dbo.uspErrorHandling;    
    END CATCH    
END

GO

