

  CREATE PROCEDURE[USP_SC_IUD_JobAlert]   
-- =============================================  
/*  
Author   : Vishakha thorave  
Created date : 27 oct 2022  
Description  : Get Job Alert List  
Parameter  : EXEC [USP_SC_Get_JobAlertList] 12  
  
Modified to include multiselct on RemoteType,category   
  on 18-Apr-2023  
  by Aravindhan. R  
*/  
   
-- =============================================  
@JobAlertID Int = 0,  
@CandidateID INT = 0,  
@AlertName Varchar(100) =null,  
@Email Varchar(100) =null,  
@Keyword Varchar(100) =null,  
@RemoteOptionTypeTxns TT_SC_GenericTypeTxn READONLY,  
@CategoryTxns TT_SC_GenericTypeTxn READONLY,  
@JobTypeID  INT = 0,  
@StateLocation Varchar(1000) =null,  
@CityLocation Varchar(1000) =null,  
@ZIPCodeLocation Varchar(100) =null,  
@CountryLocation Varchar(1000) =null,  
@Radius INT = 0,  
@Frequency Varchar(100) =null,  
@FrequencyDay Varchar(100) =null  
AS  
    BEGIN  
        BEGIN TRY  
          SET NOCOUNT ON;  
      IF(@JobTypeID = 0)  
   BEGIN  
    Set @JobTypeID = null  
   END  
  
    delete CandidateJobAlertLocationTxn where CandidateJobAlertID = @JobAlertID  
  
          IF(@JobAlertID = 0)  
             BEGIN  
      Insert into CandidateJobAlert  
        (  
         CandidateID,  
         AlertName,  
         Email,  
         Keyword,  
         JobTypeID)                       
        values  
      (  
         @CandidateID,  
         @AlertName,  
         @Email,  
         @Keyword,  
         @JobTypeID  
         )                           
      SET @JobAlertID=(SELECT IDENT_CURRENT('CandidateJobAlert'))  
      Insert into CandidateJobAlertFrequencyTxn  
      (  
        CandidateJobAlertID,  
        Frequency,  
        FrequencyDay)  
      values  
      (  
         @JobAlertID,  
         @Frequency,  
         @FrequencyDay  
      )  
                   END  
       Else    
     BEGIN  
      Update CandidateJobAlert Set  
       AlertName = @AlertName,  
       Email= @Email,  
       Keyword = @Keyword,  
       JobTypeID = @JobTypeID                      
      where   
       CandidateJobAlertID = @JobAlertID  
  
      Update CandidateJobAlertFrequencyTxn Set  
       Frequency =@Frequency,  
       FrequencyDay = @FrequencyDay  
      where   
       CandidateJobAlertID = @JobAlertID  
     END  
       IF(@JobAlertID > 0)  
     BEGIN  
     
      INSERT INTO CandidateJobAlertLocationTxn(CandidateJobAlertID,Radius,StateId)  
      SELECT @JobAlertID, @Radius, [Value] FROM String_Split(@StateLocation, ',');  
           
      INSERT INTO CandidateJobAlertLocationTxn(CandidateJobAlertID,Radius,CityID)  
      SELECT @JobAlertID, @Radius, [Value] FROM String_Split(@CityLocation, ',');  
     
      INSERT INTO CandidateJobAlertLocationTxn(CandidateJobAlertID,Radius,CountryID)  
      SELECT @JobAlertID, @Radius, [Value] FROM String_Split(@CountryLocation, ',');  
     
      INSERT INTO CandidateJobAlertLocationTxn(CandidateJobAlertID,Radius,ZIPCode)  
      SELECT @JobAlertID, @Radius,[Value] FROM String_Split(@ZIPCodeLocation,',');  
     END  
    IF(@JobAlertID > 0)  
     BEGIN  
      DELETE FROM CandidateJobAlertRemoteOptionTypeTxn WHERE CandidateJobAlertID=@JobAlertID  
      AND RemoteOptionTypeID NOT IN(SELECT ID  FROM @RemoteOptionTypeTxns)  
  
      INSERT INTO CandidateJobAlertRemoteOptionTypeTxn(CandidateJobAlertID,RemoteOptionTypeID)  
      SELECT @JobAlertID,ID FROM @RemoteOptionTypeTxns  
      WHERE ID NOT IN(SELECT RemoteOptionTypeID FROM CandidateJobAlertRemoteOptionTypeTxn WHERE CandidateJobAlertID=@JobAlertID)  
  
      DELETE FROM CandidateJobAlertCategoryTxn WHERE CandidateJobAlertID=@JobAlertID  
      AND CategoryID NOT IN(SELECT ID  FROM @CategoryTxns)  
  
      INSERT INTO CandidateJobAlertCategoryTxn(CandidateJobAlertID,CategoryID)  
      SELECT @JobAlertID,ID FROM @CategoryTxns  
      WHERE ID NOT IN(SELECT CategoryID FROM CandidateJobAlertCategoryTxn WHERE CandidateJobAlertID=@JobAlertID)  
        
     
    END    
  
       select @JobAlertID;  
        END TRY  
        BEGIN CATCH  
            EXEC uspErrorHandling;  
        END CATCH;  
    END;

GO

