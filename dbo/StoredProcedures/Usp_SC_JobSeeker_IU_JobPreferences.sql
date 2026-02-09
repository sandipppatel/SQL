
  
CREATE PROCEDURE [Usp_SC_JobSeeker_IU_JobPreferences]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 09 SEPT 2022  
-- Description : Insert or Update job seeker job preferences  
/* History ----------------  
Name  Date   Description  
Aravindhan  19-Dec-2023  Candidate Salary Details (Table - CandidateSalary) entry is removed  
  
*/  
-- =============================================  
@CandidateID INT=0  
,@JobSearchPriorityID INT=0  
,@TravelID INT=0  
,@Relocation BIT=0  
,@IsRelyOnPublicTransportation BIT=0  
--,@MinSalary DECIMAL(18,2)  
--,@IsNegotiable BIT=0  
--,@PayRateTypeID INT=NULL  
--,@CurrencyID INT=NULL  
,@CompanyID INT=1  
  
,@JobTypeTxn TT_SC_GenericTypeTxn READONLY  
,@CategoryTxn TT_SC_GenericTypeTxn READONLY  
,@WorkTypeTxn TT_SC_GenericTypeTxn READONLY  
,@DesiredJobTitleTxn TT_SC_GenericTypeTxn READONLY  
  
,@ZipcodeTxn TT_SC_GenericTypeTxn READONLY  
,@CityTxn TT_SC_GenericTypeTxn READONLY  
,@StateTxn TT_SC_GenericTypeTxn READONLY  
,@CountryTxn TT_SC_GenericTypeTxn READONLY  
  
AS  
BEGIN  
 SET NOCOUNT ON;      
    BEGIN TRY    
  DECLARE @ID INT=0  
  IF(@CompanyID=0 OR @CompanyID IS NULL)  
   BEGIN  
    SET @CompanyID=1  
   END  
  IF(@CandidateID>0)  
   BEGIN  
    UPDATE CandidateMaster SET Relocation=@Relocation WHERE CandidateID=@CandidateID  
    --Job Search priority  
    IF(@JobSearchPriorityID>0)  
     BEGIN  
      IF NOT EXISTS(Select 1 FROM CandidateJobSearchPriority WITH(NOLOCK) WHERE CandidateID=@CandidateID)  
       BEGIN  
        INSERT INTO CandidateJobSearchPriority(JobSearchPriorityID,CandidateID,CompanyID)  
        VALUES(@JobSearchPriorityID,@CandidateID,@CompanyID)  
       END  
      ELSE  
       BEGIN  
        UPDATE CandidateJobSearchPriority  
         SET JobSearchPriorityID=@JobSearchPriorityID  
        WHERE CandidateID=@CandidateID  
       END  
     END  
    ELSE  
     BEGIN  
      DELETE FROM CandidateJobSearchPriority WHERE CandidateID=@CandidateID  
     END  
  
    --CandidateSalary  
    /*  
    IF @CurrencyID=0  
     BEGIN  
      SET @CurrencyID=NULL  
     END  
    IF @PayRateTypeID =0  
     BEGIN  
      SET @PayRateTypeID=NULL  
     END  
    IF NOT EXISTS(SELECT 1 FROM CandidateSalary WITH(NOLOCK) WHERE CandidateID=@CandidateID)  
     BEGIN  
      INSERT INTO CandidateSalary(MinSalary,IsNegotiable,PayRateTypeID,CandidateID,CompanyID,CurrencyID)  
      VALUES(@MinSalary,@IsNegotiable,@PayRateTypeID,@CandidateID,@CompanyID,@CurrencyID)  
     END  
    ELSE  
     BEGIN  
      UPDATE CandidateSalary  
       SET MinSalary=@MinSalary  
       ,IsNegotiable=@IsNegotiable  
       ,PayRateTypeID=@PayRateTypeID  
       ,CandidateID=@CandidateID  
       ,CurrencyID=@CurrencyID  
       WHERE CandidateID=@CandidateID  
     END  
     */  
    --CandidateTravel  
    IF(@TravelID=0)  
     BEGIN  
      SET @TravelID=NULL  
     END  
    IF NOT EXISTS(SELECT 1 FROM CandidateTravel WITH(NOLOCK) WHERE CandidateID=@CandidateID)  
     BEGIN  
      INSERT INTO CandidateTravel(TravelID,CandidateID,CompanyID,IsRelyOnPublicTransportation)  
      VALUES(@TravelID,@CandidateID,@CompanyID,@IsRelyOnPublicTransportation)  
     END  
    ELSE  
     BEGIN  
      UPDATE CandidateTravel  
       SET TravelID=@TravelID  
       ,IsRelyOnPublicTransportation=@IsRelyOnPublicTransportation         
       WHERE CandidateID=@CandidateID  
     END  
  
   --Job Types Txn  
   DELETE FROM CandidateJobtypeTxn WHERE CandidateID=@CandidateID  
   AND JobTypeID NOT IN(SELECT ID  FROM @JobTypeTxn)  
  
   INSERT INTO CandidateJobtypeTxn(CandidateID,JobTypeID,CompanyID)  
   SELECT @CandidateID,ID,@CompanyID FROM @JobTypeTxn  
   WHERE ID NOT IN(SELECT JobTypeID FROM CandidateJobtypeTxn WHERE CandidateID=@CandidateID)  
  
   --CandidateCategoryTxn  
   DELETE FROM CandidateCategoryTxn WHERE CandidateID=@CandidateID  
   AND CandidateCategoryMasterID NOT IN(SELECT ID  FROM @CategoryTxn)  
  
   INSERT INTO CandidateCategoryTxn(CandidateID,CandidateCategoryMasterID)  
   SELECT @CandidateID,ID FROM @CategoryTxn  
   WHERE ID NOT IN(SELECT CandidateCategoryMasterID FROM CandidateCategoryTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID)  
  
   --CandidateWorkTypeTxn  
   DELETE FROM CandidateWorkTypeTxn WHERE CandidateID=@CandidateID  
   AND RemoteOptionTypeID NOT IN(SELECT ID  FROM @WorkTypeTxn)  
  
   INSERT INTO CandidateWorkTypeTxn(CandidateID,RemoteOptionTypeID)  
   SELECT @CandidateID,ID FROM @WorkTypeTxn  
   WHERE ID NOT IN(SELECT RemoteOptionTypeID FROM CandidateWorkTypeTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID)  
  
   --Desired Job Title  
   DELETE FROM CandidateDesiredJobTitleTxn WHERE CandidateID=@CandidateID  
   AND JobTitleID NOT IN(SELECT ID FROM @DesiredJobTitleTxn)  
  
   INSERT INTO CandidateDesiredJobTitleTxn(CandidateID,JobTitleID)  
   SELECT @CandidateID,ID FROM @DesiredJobTitleTxn  
   WHERE ID NOT IN(SELECT JobTitleID FROM CandidateDesiredJobTitleTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID)  
     
   --Zipcode  
   DELETE FROM CandidateRelocation WHERE CandidateID=@CandidateID AND ZIPCodeID IS NOT NULL  
   AND ZIPCodeID NOT IN(SELECT ID FROM @ZipcodeTxn)  
  
   INSERT INTO CandidateRelocation(CandidateID,ZIPCodeID,CompanyID)  
   SELECT @CandidateID,ID,@CompanyID FROM @ZipcodeTxn  
   WHERE ID NOT IN(SELECT ZIPCodeID FROM CandidateRelocation WITH(NOLOCK) WHERE CandidateID=@CandidateID AND ZIPCodeID IS NOT NULL)  
  
     
   --City Txn  
   DELETE FROM CandidateRelocation WHERE CandidateID=@CandidateID AND CityID IS NOT NULL  
   AND CityID NOT IN(SELECT ID FROM @CityTxn)  
  
   INSERT INTO CandidateRelocation(CandidateID,CityID,CompanyID)  
   SELECT @CandidateID,ID,@CompanyID FROM @CityTxn  
   WHERE ID NOT IN(SELECT CityID FROM CandidateRelocation WITH(NOLOCK) WHERE CandidateID=@CandidateID AND CityID IS NOT NULL)  
  
   --State  
   DELETE FROM CandidateRelocation WHERE CandidateID=@CandidateID AND StateID IS NOT NULL  
   AND StateID NOT IN(SELECT ID FROM @StateTxn)  
  
   INSERT INTO CandidateRelocation(CandidateID,StateID,CompanyID)  
   SELECT @CandidateID,ID,@CompanyID FROM @StateTxn  
   WHERE ID NOT IN(SELECT StateID FROM CandidateRelocation WITH(NOLOCK) WHERE CandidateID=@CandidateID AND StateID IS NOT NULL)  
  
   --Country  
   DELETE FROM CandidateRelocation WHERE CandidateID=@CandidateID AND CountryID IS NOT NULL  
   AND CountryID NOT IN(SELECT ID FROM @CountryTxn)  
  
   INSERT INTO CandidateRelocation(CandidateID,CountryID,CompanyID)  
   SELECT @CandidateID,ID,@CompanyID FROM @CountryTxn  
   WHERE ID NOT IN(SELECT CountryID FROM CandidateRelocation WITH(NOLOCK) WHERE CandidateID=@CandidateID AND CountryID IS NOT NULL)  
  
  
  END  
  SELECT @CandidateID;  
    END TRY  
    BEGIN CATCH  
  EXEC uspErrorHandling;  
    END CATCH;  
    SET NOCOUNT OFF;  
END;

GO

