

CREATE PROCEDURE [USP_SC_D_JobAlert]   
-- =============================================  
/*  
Author   : Vishakha thorave  
Created date : 27 oct 2022  
Description  : Get Job Alert List  
Parameter  : EXEC [USP_SC_D_JobAlert] 2022  
*/  
-- =============================================  
@JobAlertID Int = 0  
AS  
    BEGIN  
        BEGIN TRY  
          SET NOCOUNT ON;  
  
  
    delete CandidateJobAlertLocationTxn where CandidateJobAlertID = @JobAlertID   
    delete CandidateJobAlertFrequencyTxn where CandidateJobAlertID = @JobAlertID  
    delete CandidateJobAlertCategoryTxn where CandidateJobAlertID = @JobAlertID  
    delete CandidateJobAlertRemoteOptionTypeTxn where CandidateJobAlertID = @JobAlertID  
    delete CandidateJobAlert where CandidateJobAlertID = @JobAlertID   
   
       select 1;  
        END TRY  
        BEGIN CATCH  
            EXEC uspErrorHandling;  
        END CATCH;  
    END;

GO

