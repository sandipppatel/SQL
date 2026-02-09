

  
CREATE PROCEDURE[Usp_SC_Linked_Server_Remove_Candidate_Txn_Data]  
-- =============================================  
-- Author:        Suchit Khunt  
-- Create date:   26-09-2024  
-- Description:   Remove linked server candidate transaction data  
-- EXEC Usp_SC_Linked_Server_Remove_Candidate_Txn_Data 1313836  
-- =============================================  
@CandidateId INT  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    BEGIN TRY  
        -- Ensure the CandidateId is valid  
        IF(@CandidateId IS NOT NULL AND @CandidateId > 0)  
        BEGIN  
            -- Start a transaction  
            BEGIN TRANSACTION;   
  
            -- Delete operations for various candidate-related tables  
            DELETE FROM [dbo].[CandidateMiscellaneousLinksTxn] WHERE CandidateID = @CandidateId;  
            DELETE FROM [dbo].[CandidateEducationTxn] WHERE CandidateID = @CandidateId;  
            DELETE FROM [dbo].[CandidateJobtypeTxn] WHERE CandidateID = @CandidateId;  
            DELETE FROM [dbo].[CandidateCategoryTxn] WHERE CandidateID = @CandidateId;  
            DELETE FROM [dbo].[CandidateWorkTypeTxn] WHERE CandidateID = @CandidateId;  
            DELETE FROM [dbo].[CandidateDesiredJobTitleTxn] WHERE CandidateID = @CandidateId;  
            DELETE FROM [dbo].[CandidateRelocation] WHERE CandidateID = @CandidateId;  
  
            -- Delete from CandidateAwardsAndCertificatesDocument based on a join with CandidateAwardsAndCertificatesTxn  
            DELETE d   
            FROM [dbo].[CandidateAwardsAndCertificatesDocument] d   
            INNER JOIN [dbo].[CandidateAwardsAndCertificatesTxn] t   
            ON d.CandidateAwardsAndCertificatesTxnID = t.CandidateAwardsAndCertificatesTxnID  
            WHERE t.CandidateID = @CandidateId;   
  
            -- Delete from CandidateAwardsAndCertificatesTxn  
            DELETE FROM [dbo].[CandidateAwardsAndCertificatesTxn] WHERE CandidateID = @CandidateId;    
              
            -- Commit the transaction if all is successful  
            COMMIT TRANSACTION;  
        END;  
  
        -- Return the CandidateId as a confirmation  
        SELECT @CandidateId;  
    END TRY  
    BEGIN CATCH  
        -- Rollback the transaction in case of an error  
        IF @@TRANCOUNT > 0  
            ROLLBACK TRANSACTION;  
  
        -- Execute error handling procedure  
        EXEC uspErrorHandling;  
    END CATCH;  
  
    SET NOCOUNT OFF;  
END;

GO

