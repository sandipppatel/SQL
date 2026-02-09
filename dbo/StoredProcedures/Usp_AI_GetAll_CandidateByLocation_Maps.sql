CREATE PROCEDURE [Usp_AI_GetAll_CandidateByLocation_Maps]   
/*  
Author  : Brajesh Kumar  
Created ON. : 23/05/2024  
Description : Candidate count by location  
Parameter : exec [Usp_AI_GetAll_CandidateByLocation_Maps]  
*/  
@SourceID int =1,  
@CountryID INT = 0,  
@StateID INT = 0,  
@CityID INT = 0,
@SkillName Varchar(150) = ''
as  
BEGIN  
  BEGIN TRY  
  
   IF @CountryID IS NULL  
 BEGIN  
  SET @CountryID = 0  
 END  
 IF @StateID IS NULL  
 BEGIN  
  SET @StateID = 0  
 END  
 IF @CityID IS NULL  
 BEGIN  
  SET @CityID = 0  
 END  
  DECLARE @Skill Varchar(150) = NULL    
 Select Top 1 @Skill  =   [DATA]   FROM dbo.Split(@SkillName,'[')    

  
 SELECT  DISTINCT CCT.CandidateID  
   ,Portal=1 --1 for sourcevets and 2 comming from TSC database and 3 For SourcePros  
   ,VAD.Latitude  
   ,VAD.Longitude   
        FROM AIDATALAkE.DBO.CandidateSkillsMetaData CSM WITH (NOLOCK)  
  INNER JOIN AIDATALAkE.DBO.CandidateInformationMetaData CIM WITH (NOLOCK) ON CSM.CandidateInformationMetaDataID = CIM.CandidateInformationMetaDataID   
   AND CIM.SourceID=2  
  INNER JOIN candidateContactTxn CCT WITH (NOLOCK) ON CCT.candidateID = CIM.CandidateID   
  INNER JOIN VW_AddressDetail VAD WITH(NOLOCK) ON VAD.AddressID = CCT.AddressID  
        WHERE CCT.AddressID IS NOT NULL and VAD.Latitude is not null   
  AND ((@CountryID = 0 and 1 = 1)  OR (@CountryID > 0 and VAD.CountryID = @CountryID))  
  AND ((@StateID = 0 and 1 = 1)  OR (@StateID > 0 and VAD.StateID = @StateID))  
  AND ((@CityID = 0 and 1 = 1) OR (@CityID > 0 and VAD.CityID = @CityID))  
  AND NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CIM.CandidateID)  
  AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CIM.CandidateID)  
  AND EXISTS(Select 1 from CandidateMaster CM WITH(NOLOCK) Where CM.CandidateID  = CIM.CandidateID  
  AND cm.ProfileUpdatedOn >= dateadd(year, -2, getdate()))  
  AND ((@Skill IS NULL and 1 = 1) OR (@Skill is not null 
			  AND TRIM(CSM.SkillName) = TRIM(@Skill)))  --Commented Temporary 

   END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

