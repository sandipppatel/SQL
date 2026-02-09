  
CREATE PROCEDURE Usp_SC_IResumeParserLog  
-- =============================================  
-- Author:       Suchit Khunt  
-- Create date:  11-04-2025  
-- Description:  Add resume parser log  
-- =============================================  
    @CandidateID INT,  
    @CandidateResumeID INT,  
    @Status NVARCHAR(50),  
 @Description NVARCHAR(MAX),  
    @UserID INT   
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    BEGIN TRY  
        DECLARE @ID INT = 0;  
  
        INSERT INTO [dbo].[ResumeParserLog]  
            ([CandidateID]  
            ,[CandidateResumeID]  
            ,[Status]  
   ,[Description]  
            ,[CreatedDate]  
            ,[CreatedBy] )  
        VALUES  
            (@CandidateID  
            ,@CandidateResumeID  
            ,@Status  
   ,@Description  
            ,GETDATE()  
            ,@UserID );  
  
        SET @ID = IDENT_CURRENT('ResumeParserLog');  
    END TRY  
    BEGIN CATCH  
        EXEC uspErrorHandling;  
    END CATCH;  
  
    SET NOCOUNT OFF;  
END

GO

