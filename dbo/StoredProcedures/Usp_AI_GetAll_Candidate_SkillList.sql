CREATE PROCEDURE [Usp_AI_GetAll_Candidate_SkillList]   
/*  
Author  : Sunil Jadhav  
Created ON. : 21/05/2024  
Description : Candidate Skill List from AIdatalake MetaData Module   
Parameter : exec [dbo].[Usp_AI_GetAll_Candidate_SkillList] @COuntryID=1,@StateID = 0, @CityID = 0,@SearchString='Java'  
  EXEC [dbo].[Usp_AI_GetAll_Candidate_SkillList] @SearchString='Python'
  EXEC [dbo].[Usp_AI_GetAll_Candidate_SkillList] @SearchString='sql'
 ----------------------------Update History ------------------------------ 
 Sr No					 Name					Description
 1						Kunal				Added Code AND SkillName LIKE '%'+@SearchString+'%'	
DECLARE   
*/ 
--DECLARE 
@CountryID INT = 0,  
@StateID INT = 0,  
@CityID INT = 0,  
@SearchString varchar(150) =NULL  
WITH RECOMPILE
AS  
BEGIN  
  BEGIN TRY  
     SET NOCOUNT ON  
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
 IF @SearchString IS NULL OR @SearchString = ''  
 BEGIN  
  SET @SearchString = '""'  
 END  

  IF Object_ID('TEMPDB..#CandLists') IS NOT NULL      
        BEGIN      
            DROP TABLE #CandLists;      
        END     

 SELECT DISTINCT CIM.CandidateID, RTRIM( LTRIM(UPPER(CSM.SkillName))) SkillName 
	INTO #CandLists
     FROM AIDATALAkE.DBO.CandidateSkillsMetaData CSM WITH (NOLOCK)   
     INNER JOIN AIDATALAkE.DBO.CandidateInformationMetaData CIM WITH (NOLOCK) ON CSM.CandidateInformationMetaDataID = CIM.CandidateInformationMetaDataID   
      AND CIM.SourceID=2  
     INNER JOIN DBO.candidateContactTxn CCT WITH (NOLOCK) ON CCT.candidateID = CIM.CandidateID   
     INNER JOIN DBO.VW_AddressDetail VAD ON VAD.AddressID = CCT.AddressID  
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
			AND ( (@SearchString = '""' and 1=1) OR ( @SearchString <> '""' 
			and Contains(SkillName, @SearchString)    ---COmmented Temp
			--AND SkillName LIKE '%'+@SearchString+'%'
				))  
			--AND  RTRIM( LTRIM(UPPER(CSM.SkillName))) in ('Ms SQL server', 'java'  )



  ;WITH SPP AS (
  
  Select SkillName , Count(1) cnt from #CandLists Group by SkillName

 --  SELECT  RTRIM( LTRIM(UPPER(CSM.SkillName))) SkillName, Count(1) cnt  
 --    FROM AIDATALAkE.DBO.CandidateSkillsMetaData CSM WITH (NOLOCK)   
 --    INNER JOIN AIDATALAkE.DBO.CandidateInformationMetaData CIM WITH (NOLOCK) ON CSM.CandidateInformationMetaDataID = CIM.CandidateInformationMetaDataID   
 --     AND CIM.SourceID=2  
 --    INNER JOIN candidateContactTxn CCT WITH (NOLOCK) ON CCT.candidateID = CIM.CandidateID   
 --    INNER JOIN VW_AddressDetail VAD ON VAD.AddressID = CCT.AddressID  
 --    WHERE CIM.SourceID is not null 
	--	AND CIM.CandidateID is not null AND VAD.Latitude is not null ---SkillName = 'MS SQL Server'  
 --       AND ((@CountryID = 0 and 1 = 1)  OR (@CountryID > 0 and VAD.CountryID = @CountryID))  
	--	AND ((@StateID = 0 and 1 = 1)  OR (@StateID > 0 and VAD.StateID = @StateID))  
	--	AND ((@CityID = 0 and 1 = 1) OR (@CityID > 0 and VAD.CityID = @CityID))  
	--	AND NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CIM.CandidateID)  
	--	AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK)   
 --      WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CIM.CandidateID)  
	--		AND EXISTS(Select 1 from CandidateMaster CM WITH(NOLOCK) Where CM.CandidateID  = CIM.CandidateID  
	--		AND cm.ProfileUpdatedOn >= dateadd(year, -2, getdate()))  
	--		AND ( (@SearchString = '""' and 1=1) OR ( @SearchString <> '""' and Contains(SkillName, @SearchString)  
	--			))  
	--GROUP BY RTRIM( LTRIM(UPPER(CSM.SkillName))),     
    )  
    Select top 50 CONCAT(SkillName,'[', Convert(varchar(10), cnt),']' ) SkillName from spp  
     
  Order by Cnt desc  
	 
 
  SET NOCOUNT OFF  
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

