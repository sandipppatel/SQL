
CREATE PROCEDURE [USP_SC_Get_JobAlertById]   
-- =============================================  
/*  
Author   : Vishakha thorave  
Created date : 2th oct 2022  
Description  : Get job Alert list  
Parameter  : EXEC [USP_SC_Get_JobAlertById] 1250958,2012  
  
*/  
-- =============================================  
@CandidateID INT = 0,  
@JobAlertID INT = 0  
AS  
    BEGIN  
        BEGIN TRY  
            SET NOCOUNT ON;  
   
    BEGIN  
  
    DECLARE @Remote INT,@RemoteTotal INT=0  
    SELECT @Remote=COUNT(0)  
      FROM CandidateJobAlertRemoteOptionTypeTxn rTxn WITH(NOLOCK)   
      INNER JOIN  RemoteOptionTypeMaster opt with (nolock)  
         on rTxn.RemoteOptionTypeID =opt.RemoteOptionTypeID  
      WHERE CandidateJobAlertID = @JobAlertID  
    SELECT @RemoteTotal=count(0) from RemoteOptionTypeMaster WITH(NOLOCK) --WHERE IsActive=1  
            
  
                select top 1  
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
                   (select top 1 Radius from CandidateJobAlertLocationTxn   
                      where CandidateID = @CandidateID And   
                   CandidateJobAlertID = @JobAlertID) Radius  
				   ,RemoteOptionType=CASE WHEN @Remote=@RemoteTotal  
          then    
           'All'  
         ELSE  
          STUFF((SELECT CONCAT(', ',DisplayCaption)  
          FROM CandidateJobAlertRemoteOptionTypeTxn rTxn WITH(NOLOCK)   
          INNER JOIN  RemoteOptionTypeMaster opt with (nolock)  
             on rTxn.RemoteOptionTypeID =opt.RemoteOptionTypeID  
          WHERE CandidateJobAlertID=ja.CandidateJobAlertID  
                                              FOR XML PATH('')  
                                          ), 1, 1, '')  
         end         
                from CandidateJobAlert ja with (nolock)  
                inner join CandidateJobAlertFrequencyTxn jf with (nolock)  
                    on Ja.CandidateJobAlertID =jf.CandidateJobAlertID  
       where CandidateID = @CandidateID And   
           ja.CandidateJobAlertID = @JobAlertID  
  
   SELECT  
    CR.StateID  
       ,CR.CityID  
       ,JA.CandidateID  
       ,Convert(INT,CR.ZIPCode) as ZIPCodeID  
       ,CR.CountryID  
       ,ZIPCode=CMZ.CityName+' '+SMZ.StateShortName+' '+ZM.ZIPCode  
    ,CityName=CITYM.CityName+' '+SMC.StateShortName  
    ,StateName=SM.StateName+' '+SM.StateShortName  
    ,SM.StateShortName  
    ,CM.CountryName  
    ,CM.CountryShortName  
  FROM CandidateJobAlertLocationTxn CR WITH(NOLOCK)   
  inner join CandidateJobAlert JA WITH(NOLOCK)  
            ON JA.CandidateJobAlertID = CR.CandidateJobAlertID  
   LEFT JOIN ZIPCodeMaster ZM WITH(NOLOCK)   
   ON ZM.ZIPCodeID = CR.ZIPCode   
   LEFT JOIN CityMaster CMZ WITH(NOLOCK)   
   ON CMZ.CityID=ZM.CityID  
  LEFT JOIN StateMaster SMZ WITH(NOLOCK)   
   ON SMZ.StateID=CMZ.StateID  
   LEFT JOIN CityMaster CITYM WITH(NOLOCK)   
   ON CITYM.CityID = CR.CityID   
  LEFT JOIN StateMaster SMC WITH(NOLOCK)   
   ON SMC.StateID=CITYM.StateID  
   LEFT JOIN StateMaster SM WITH(NOLOCK)   
   ON SM.StateID = CR.StateID   
   LEFT JOIN CountryMaster CM WITH(NOLOCK)   
   ON CM.CountryID = CR.CountryID  
            WHERE JA.CandidateID=@CandidateID    
     and JA.CandidateJobAlertID =@JobAlertID       
  
     --  SELECT   
     --      CR.StateID  
     --     ,CR.CityID  
     --     ,JA.CandidateID  
     --     ,CR.ZIPCode  
     --     ,CR.CountryID  
     --     ,ZM.ZIPCode  
     --     ,CITYM.CityName  
     --     ,SM.StateName  
     --     ,SM.StateShortName  
     --     ,CM.CountryName  
     --     ,CM.CountryShortName  
     --      FROM CandidateJobAlertLocationTxn CR WITH(NOLOCK)   
     --      inner join CandidateJobAlert JA WITH(NOLOCK)  
     --         ON JA.CandidateJobAlertID = CR.CandidateJobAlertID   
     --      LEFT JOIN ZIPCodeMaster ZM WITH(NOLOCK)   
     --      ON ZM.ZIPCodeID = CR.ZIPCode   
     --      LEFT JOIN CityMaster CITYM WITH(NOLOCK)   
     --      ON CITYM.CityID = CR.CityID   
     --      LEFT JOIN StateMaster SM WITH(NOLOCK)   
     --      ON SM.StateID = CR.StateID   
     --      LEFT JOIN CountryMaster CM WITH(NOLOCK)   
     --      ON CM.CountryID = CR.CountryID  
     --      WHERE JA.CandidateID=@CandidateID    
     --and JA.CandidateJobAlertID =@JobAlertID               
     
   SELECT cTxn.CandidateJobAlertCategoryTxnID  
   ,cTxn.CategoryID  
   ,cTxn.CandidateJobAlertID  
  FROM CandidateJobAlertCategoryTxn cTxn WITH(NOLOCK) WHERE CandidateJobAlertID=@JobAlertID  
  
  SELECT rTxn.CandidateJobAlertRemoteOptionTypeTxnID  
   ,rTxn.RemoteOptionTypeID  
   ,rTxn.CandidateJobAlertID  
  FROM CandidateJobAlertRemoteOptionTypeTxn rTxn WITH(NOLOCK) WHERE CandidateJobAlertID=@JobAlertID  
     
    END  
  
      END TRY  
        BEGIN CATCH  
            EXEC uspErrorHandling;  
        END CATCH;  
    END;

GO

