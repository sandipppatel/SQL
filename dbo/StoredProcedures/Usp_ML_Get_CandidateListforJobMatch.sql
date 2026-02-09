CREATE PROCEDURE [Usp_ML_Get_CandidateListforJobMatch]  
-- =============================================  
-- Author: Sandip Patel  
-- Create date: 07/05/2020  
-- Description: Get latest Candidate List for alter notification mail of job matched.  
-- EXEC Usp_ML_Get_CandidateListforJobMatch  
-- =============================================  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
               
  
  
     IF EXISTS(Select 1 from [dbo].[JobAlertMaster] JAM WITH(NOLOCK)  
    --INNER JOIN [dbo].[JobAlertLocationTxn] JALM WITH(NOLOCK) ON JAM.JobAlertMasterID = JALM.JobAlertMasterID  
        Where  [IsAlertActive] = 1    
     --AND NOT EXISTS(Select 1 from [dbo].[JobAlertTxn] JAT WITH(NOLOCK) Where JAT.JobAlertMasterID = JAM.JobAlertMasterID)  
     )  
        BEGIN  
  
    Select  JAM.[JobAlertMasterID],Email, Keywords --, CM.CityName, ZM.ZIPCode   
        from [dbo].[JobAlertMaster] JAM WITH(NOLOCK)  
        --INNER JOIN [dbo].[JobAlertLocationTxn] JALM WITH(NOLOCK) ON JAM.JobAlertMasterID = JALM.JobAlertMasterID  
        --LEFT JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = JALM.CityID  
        --LEFT JOIN ZIPCodeMaster ZM WITH(NOLOCK) ON ZM.ZIPCodeID = JALM.ZIPCodeID  
        Where [IsAlertActive] = 1 --AND NOT EXISTS(Select 1 from [dbo].[JobAlertTxn] JAT WITH(NOLOCK) Where JAT.JobAlertMasterID = JAM.JobAlertMasterID)  
        END  
        ELSE  
        BEGIN  
        SELECT null [JobAlertMasterID], null Email, null Keywords --, NULL CityName, null ZIPCode  
        END  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

