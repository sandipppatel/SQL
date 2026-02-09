CREATE PROCEDURE [Beta_Usp_AI_GetAll_CandidateByLocation_Maps]     
/*    
Author  : Brijesh Kumar    
Created ON. : 23/05/2024    
Description : Candidate count by location    
Parameter : exec [beta_Usp_AI_GetAll_CandidateByLocation_Maps]  @CountryID = 1, @StateID = 30   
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
 
  IF Object_ID('TEMPDB..#CandLists') IS NOT NULL        
        BEGIN        
            DROP TABLE #CandLists;        
        END       
    
 SELECT DISTINCT CCT.CandidateID    
   ,Portal=3 
   ,VAD.Latitude    
   ,VAD.Longitude     
    INTO #CandLists
	FROM AIDATALAkE.DBO.CandidateSkillsMetaData CSM WITH (NOLOCK)    
  INNER JOIN AIDATALAkE.DBO.CandidateInformationMetaData CIM WITH (NOLOCK) ON CSM.CandidateInformationMetaDataID = CIM.CandidateInformationMetaDataID     
   AND CIM.SourceID=1    
  INNER JOIN candidateContactTxn CCT WITH (NOLOCK) ON CCT.candidateID = CIM.CandidateID     
  INNER JOIN VW_AddressDetail VAD WITH(NOLOCK) ON VAD.AddressID = CCT.AddressID    
        WHERE CCT.AddressID IS NOT NULL and VAD.Latitude is not null     
  AND ((@CountryID = 0 and 1 = 1)  OR (@CountryID > 0 and VAD.CountryID = @CountryID))    
  AND ((@StateID = 0 and 1 = 1)  OR (@StateID > 0 and VAD.StateID = @StateID))    
  AND ((@CityID = 0 and 1 = 1) OR (@CityID > 0 and VAD.CityID = @CityID))    
  AND NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CIM.CandidateID)    
  AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CIM.CandidateID)    
  AND EXISTS(Select 1 from CandidateMaster CM WITH(NOLOCK) Where CM.CandidateID  = CIM.CandidateID    
  AND cm.ProfileUpdatedOn >= dateadd(year, -1, getdate()))    
  AND ((@Skill IS NULL and 1 = 1) OR (@Skill is not null   
     AND TRIM(CSM.SkillName) = TRIM(@Skill)))
  

  Select Top 200 T.CandidateID, t.Portal, t.Latitude, t.Longitude from #CandLists T
	INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = T.CandidateID
	Order by CM.ProfileUpdatedOn DESC

   END TRY    
  BEGIN CATCH    
    EXEC uspErrorHandling    
  END CATCH;    
END

GO

