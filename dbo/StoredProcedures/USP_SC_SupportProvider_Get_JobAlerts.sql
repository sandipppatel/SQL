
CREATE PROCEDURE[USP_SC_SupportProvider_Get_JobAlerts]   
-- =============================================  
/*  
Author   :  Shilpa Kulkarni 
Created date : 12 -Aug- 2024
Description  : Get job Alert list  
Parameter  : EXEC [USP_SC_SupportProvider_Get_JobAlerts] 32,12245,134  
*/  
-- =============================================  
 
@UserID INT = 0,  
@FirstElement INT = 0  
AS  
    BEGIN  
        BEGIN TRY  
            SET NOCOUNT ON;  
           IF(@FirstElement > 0 )  
           BEGIN  
                select  
       1 orderclm,  
          ja.SupportProviderJobAlertID,  
                   ja.CompanyID,  
       --ja.CategoryID,  
       --ja.RemoteOptionTypeID,  
       --ja.JobTypeID,  
                   ja.AlertName,  
                   ja.Email,  
                   ja.Keyword as JobTitle,  
                   jf.Frequency,  
       jf.FrequencyDay,  
                   (select top 1 opt.DisplayCaption   
           from SupportProviderJobAlertRemoteOptionTypeTxn ot WITH(NOLOCK)  
        inner join RemoteOptionTypeMaster opt WITH(NOLOCK)  
        on ot.RemoteOptionTypeID =opt.RemoteOptionTypeID)  
        as RemoteOptionType  
                from SupportProviderJobAlert ja with (nolock)  
                inner join SupportProviderJobAlertFrequencyTxn jf with (nolock)  
                    on Ja.SupportProviderJobAlertID =jf.SupportProviderJobAlertID  
       where  ja.UserID = @UserID   
      and Ja.SupportProviderJobAlertID = @FirstElement  
    Union  
      select  
       2 orderclm,  
          ja.SupportProviderJobAlertID,  
                   ja.CompanyID,  
       --ja.CategoryID,  
       --ja.RemoteOptionTypeID,  
       --ja.JobTypeID,  
                   ja.AlertName,  
                   ja.Email,  
                   ja.Keyword as JobTitle,  
                   jf.Frequency,  
       jf.FrequencyDay,  
                   (select top 1 opt.DisplayCaption   
           from SupportProviderJobAlertRemoteOptionTypeTxn ot   
        inner join RemoteOptionTypeMaster opt   
        on ot.RemoteOptionTypeID =opt.RemoteOptionTypeID)  
        as RemoteOptionType  
                from SupportProviderJobAlert ja with (nolock)  
                inner join SupportProviderJobAlertFrequencyTxn jf with (nolock)  
                    on Ja.SupportProviderJobAlertID =jf.SupportProviderJobAlertID  
       where  ja.UserID = @UserID   
      and Ja.SupportProviderJobAlertID != @FirstElement order by orderclm   
     END  
     ELSE  
     BEGIN  
                select  
          ja.SupportProviderJobAlertID,  
                   ja.CompanyID,  
       --ja.CategoryID,  
       --ja.RemoteOptionTypeID,  
       --ja.JobTypeID,  
                   ja.AlertName,  
                   ja.Email,  
                   ja.Keyword as JobTitle,  
                   jf.Frequency,  
       jf.FrequencyDay,  
                   (select top 1 opt.DisplayCaption   
           from SupportProviderJobAlertRemoteOptionTypeTxn ot WITH(NOLOCK)  
        inner join RemoteOptionTypeMaster opt WITH(NOLOCK)  
        on ot.RemoteOptionTypeID =opt.RemoteOptionTypeID)  
        as RemoteOptionType  
                from SupportProviderJobAlert ja with (nolock)  
                inner join SupportProviderJobAlertFrequencyTxn jf with (nolock)  
                    on Ja.SupportProviderJobAlertID =jf.SupportProviderJobAlertID  
       where  ja.UserID = @UserID  
     END  
      END TRY  
        BEGIN CATCH  
            EXEC uspErrorHandling;  
        END CATCH;  
    END;

GO

