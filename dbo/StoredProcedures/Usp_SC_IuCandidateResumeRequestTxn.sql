  
CREATE PROCEDURE [dbo].[Usp_SC_IuCandidateResumeRequestTxn]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 2025-08-05  
-- Description: Add Candidate Resume Txn Data  
-- EXEC Usp_SC_IuCandidateResumeRequestTxn  15, 1  
-- =============================================  
 @CandidateID AS INT,  
 @UserId AS INT  
AS  
BEGIN  
SET NOCOUNT ON;    
 BEGIN TRY  
 DECLARE @CandidateResumeRequestTxn AS INT = 0;  
  
   INSERT INTO [dbo].[CandidateResumeRequestTxn] (  
        [CandidateID],  
        [AskResumeDate],  
        [IsActive],  
        [CreatedDate],  
        [CreatedBy],  
        [LinkID]  
    )  
    VALUES (  
        @CandidateID,  
         GETDATE(),  
        1,  
        GETDATE(),      -- Automatically sets CreatedDate to current date/time  
        @UserId,  
        NEWID()  
    );  
  
 SET @CandidateResumeRequestTxn = IDENT_CURRENT('CandidateResumeRequestTxn');  
  
  
 SELECT @CandidateResumeRequestTxn;  
 END TRY  
 BEGIN CATCH   
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

