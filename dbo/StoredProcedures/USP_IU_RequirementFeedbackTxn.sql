
CREATE PROCEDURE [USP_IU_RequirementFeedbackTxn]  
-- =============================================  
--  Author     : Sunil Jadhav 
-- Create date : 06-03-2025  
-- Description : Insert/update MetaData Requirement Feedback Txn   
--============================================== 
    @FeedbackTypeID INT,  
    @RequirementID INT,  
    @Rating INT = 0,  
    @Description VARCHAR(400) = NULL,  
    @UserID INT  
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  

EXEC AIDataLake.[dbo].[USP_IU_RequirementFeedbackTxn] 
    @FeedbackTypeID  = @FeedbackTypeID,  
    @RequirementID   = @RequirementID,  
    @Rating          = @Rating,  
    @Description     = @Description,  
    @UserID          = @UserID

        SET NOCOUNT OFF;  
    END TRY  
    BEGIN CATCH  
        -- Handle errors using the existing error-handling procedure  
        EXEC dbo.uspErrorHandling;  
    END CATCH;  
END

GO

