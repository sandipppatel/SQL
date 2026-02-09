
CREATE PROCEDURE [USP_SC_Get_JobAlerts]   
-- =============================================  
/*  
Author   : Vishakha thorave  
Created date : 2th oct 2022  
Description  : Get job Alert list  
Parameter  : EXEC [USP_SC_Get_JobAlerts]  12279,101  
*/  
-- =============================================  
@CandidateID INT = 0,  
@alertId INT = 0  
AS  
    BEGIN  
        BEGIN TRY  
            SET NOCOUNT ON;  
            IF (@alertId > 0)  
      BEGIN  
           SELECT  
       1 ordercolumn,  
          ja.CandidateJobAlertID,  
                   ja.CandidateID,  
       ja.CategoryID,  
       ja.RemoteOptionTypeID,  
       ja.JobTypeID,  
                   ja.AlertName,  
                   ja.Email,  
                   ja.Keyword as JobTitle,  
                   jf.Frequency,  
       jf.FrequencyDay,  
       opt.DisplayCaption as RemoteOptionType  
                FROM CandidateJobAlert ja with (nolock)  
                INNER JOIN CandidateJobAlertFrequencyTxn jf with (nolock)  
                    on Ja.CandidateJobAlertID =jf.CandidateJobAlertID  
     LEFT JOIN  RemoteOptionTypeMaster opt with (nolock)  
                    on Ja.RemoteOptionTypeID =opt.RemoteOptionTypeID  
       WHERE CandidateID = @CandidateID and ja.CandidateJobAlertID = @alertId  
     UNION  
                SELECT  
       2 ordercolumn,  
          ja.CandidateJobAlertID,  
                   ja.CandidateID,  
       ja.CategoryID,  
       ja.RemoteOptionTypeID,  
       ja.JobTypeID,  
                   ja.AlertName,  
                   ja.Email,  
                   ja.Keyword as JobTitle,  
                   jf.Frequency,  
       jf.FrequencyDay,  
       opt.DisplayCaption as RemoteOptionType  
                FROM CandidateJobAlert ja with (nolock)  
                INNER JOIN CandidateJobAlertFrequencyTxn jf with (nolock)  
                    on Ja.CandidateJobAlertID =jf.CandidateJobAlertID  
     LEFT JOIN  RemoteOptionTypeMaster opt with (nolock)  
                    on Ja.RemoteOptionTypeID =opt.RemoteOptionTypeID  
       where CandidateID = @CandidateID and ja.CandidateJobAlertID != @alertId  
    Order by ordercolumn  
     select @@ROWCOUNT   
         End  
      ELSE  
       BEGIN  
           select  
          ja.CandidateJobAlertID,  
                   ja.CandidateID,  
       ja.CategoryID,  
       ja.RemoteOptionTypeID,  
       ja.JobTypeID,  
                   ja.AlertName,  
                   ja.Email,  
                   ja.Keyword as JobTitle,  
                   jf.Frequency,  
       jf.FrequencyDay,  
       opt.DisplayCaption as RemoteOptionType  
                FROM CandidateJobAlert ja with (nolock)  
                INNER JOIN CandidateJobAlertFrequencyTxn jf with (nolock)  
                    on Ja.CandidateJobAlertID =jf.CandidateJobAlertID  
     LEFT JOIN  RemoteOptionTypeMaster opt with (nolock)  
                    on Ja.RemoteOptionTypeID =opt.RemoteOptionTypeID  
       WHERE CandidateID = @CandidateID   
                 select @@ROWCOUNT   
         End  
      END TRY  
        BEGIN CATCH  
            EXEC uspErrorHandling;  
        END CATCH;  
    END;

GO

