CREATE PROCEDURE [Beta_Usp_AI_GetAll_Candidate_Maps]       
/*      
Author  : Brijesh kumar      
Created ON. : 03-Sep-2024      
Description : Candidate       
Parameter : EXEC beta_Usp_AI_GetAll_Candidate_Maps      
     @SkillID=0      
    ,@SkillName= 'CUSTOMER SERVICE[52]',  @CountryID  = 1 , @StateID = 30
    ,@HighLatitute=40.6346      
    ,@HighLongitute=-74.6664      
    ,@LowLatitute=40.5362      
    ,@LowLongitute=-74.7468   
   
----------------------------Update History ------------------------------   
 Sr No      Name     Description  
*/      
    
@SkillID INT=0      
,@SkillName varchar(150)=''      
,@CountryID INT=0      
,@StateID INT=0      
,@CityID INT=0      
,@HighLatitute float=90      
,@HighLongitute float=180      
,@LowLatitute float=-90      
,@LowLongitute float= -180       
      
AS      
      
BEGIN      
  BEGIN TRY      
    SET NOCOUNT ON      
          
 IF @SkillID IS NULL      
  BEGIN      
   SET @SkillID=0      
  END      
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
 IF @HighLatitute=0 OR @HighLatitute IS NULL      
  BEGIN      
   SET @HighLatitute=90      
  END      
 IF @LowLatitute=0 or @LowLatitute is null      
  BEGIN      
   SET @LowLatitute=-90      
  END      
 IF @HighLongitute=0 or @HighLongitute is null      
  BEGIN      
   SET @HighLongitute=180      
  END      
 IF @LowLongitute=0 or @LowLongitute is null      
  BEGIN      
   SET @LowLatitute=-180      
  END       
 DECLARE @Skill Varchar(150) = NULL      
 Select Top 1 @Skill  =   [DATA]   FROM dbo.Split(@SkillName,'[')      
      
  
  IF Object_ID('TEMPDB..#CandLists') IS NOT NULL        
        BEGIN        
            DROP TABLE #CandLists;        
        END       
  
 SELECT DISTINCT CIM.CandidateID, RTRIM( LTRIM(UPPER(CSM.SkillName))) SkillName   
 INTO #CandLists  
     FROM AIDATALAkE.DBO.CandidateSkillsMetaData CSM WITH (NOLOCK)     
     INNER JOIN AIDATALAkE.DBO.CandidateInformationMetaData CIM WITH (NOLOCK) ON CSM.CandidateInformationMetaDataID = CIM.CandidateInformationMetaDataID     
      AND CIM.SourceID=1    
     INNER JOIN candidateContactTxn CCT WITH (NOLOCK) ON CCT.candidateID = CIM.CandidateID     
     INNER JOIN VW_AddressDetail VAD ON VAD.AddressID = CCT.AddressID    
     WHERE CIM.SourceID is not null   
  AND CIM.CandidateID is not null AND VAD.Latitude is not null ---SkillName = 'MS SQL Server'    
        AND ((@CountryID = 0 and 1 = 1)  OR (@CountryID > 0 and VAD.CountryID = @CountryID))    
  AND ((@StateID = 0 and 1 = 1)  OR (@StateID > 0 and VAD.StateID = @StateID))    
  AND ((@CityID = 0 and 1 = 1) OR (@CityID > 0 and VAD.CityID = @CityID))    
  AND NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CIM.CandidateID)    
  AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK)     
       WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CIM.CandidateID)    
   AND EXISTS(Select 1 from CandidateMaster CM WITH(NOLOCK) Where CM.CandidateID  = CIM.CandidateID    
   AND cm.ProfileUpdatedOn >= dateadd(year, -2, getdate()))    
   AND ((@Skill IS NULL and 1 = 1) OR (@Skill is not null   
     AND TRIM(CSM.SkillName) = TRIM(@Skill)))  --Commented Temporary   
   --AND CSM.SkillName LIKE '%'+@Skill+'%'))  
      
  
 SElect Top 500  CCT.CandidateID      
    ,Portal=3 --1 for sourcevets and 2 comming from TSC database and 3 For SourcePros      
    ,VAD.Latitude      
    ,VAD.Longitude    
  from #CandLists C  
   INNER JOIN candidateContactTxn CCT WITH (NOLOCK) ON CCT.candidateID = C.CandidateID       
   INNER JOIN VW_AddressDetail VAD WITH (NOLOCK) ON VAD.AddressID = CCT.AddressID   
   INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.candidateID = C.CandidateID   
   WHERE Latitude <> 0.0
   ORDER BY CM.ProfileUpdatedOn desc
  
  END TRY      
  BEGIN CATCH      
    EXEC uspErrorHandling      
  END CATCH;      
END

GO

