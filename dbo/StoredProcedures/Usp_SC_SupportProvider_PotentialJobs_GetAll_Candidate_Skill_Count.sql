
CREATE PROCEDURE[Usp_SC_SupportProvider_PotentialJobs_GetAll_Candidate_Skill_Count] 
-- ============================================= 
-- Author:		Shilpa K 
-- Create date: 04 AUG 2024 
-- EXEC Usp_SC_SupportProvider_PotentialJobs_GetAll_Candidate_Skill_Count 32,1,12245,null,null,null,null 
-- ============================================= 
@SupportProviderID AS INT = 0 
,@CountryID INT = 0 
,@Keywords NVARCHAR(500) = '""' 
,@CityIDs VARCHAR(2000) = NULL 
,@StateIDs VARCHAR(2000) = NULL 
,@ZipCodeIds AS NVARCHAR(2000) = NULL 
 
AS 
BEGIN 
	BEGIN TRY 
	  SET NOCOUNT ON; 
 
	   DECLARE @Cnt int=0 
		 
		 
		CREATE TABLE #BasicSearch(CandidateID INT);   
		CREATE TABLE #BasicKeywords (CandidateID INT);   
		CREATE TABLE #BasicCountry (CandidateID INT);   
		CREATE TABLE #AssociateClient (ClientID INT); 
 
		DECLARE @IsVMP BIT 
		SELECT @IsVMP=ISNULL(IsVMP,0) FROM SupportProviderMaster WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID 
 
		IF(@IsVMP=1) 
			BEGIN 
				INSERT INTO #AssociateClient(ClientID) 
				SELECT CRT.ClientID 
				FROM ClientReferralTxn CRT WITH (NOLOCK)  
				INNER JOIN ClientMaster C WITH (NOLOCK) 
					ON C.ClientID = CRT.ClientID   
				INNER JOIN SupportProviderMaster CM WITH (NOLOCK)  
					ON CM.SupportProviderID = CRT.ReferredByCompanyID   
				INNER JOIN ClientReferralStatusTxn CRST WITH (NOLOCK)  
					ON CRST.ClientReferralTxnId = CRT.ClientReferralTxnId         
				WHERE  CM.SupportProviderID = @SupportProviderID 
					AND CM.IsActive=1 --client Status Active 
					AND CRT.IsActive=1 -- associate employer status active 
					AND CRST.AssociatedEmployerStatusMasterID=1 -- associate is approved  
			END 
		ELSE 
			BEGIN 
				INSERT INTO #AssociateClient(ClientID) 
				SELECT ClientID FROM ClientMaster CM WITH(NOLOCK)  WHERE CM.IsActive=1 
			END 
 
 
		INSERT INTO #BasicSearch(CandidateID) 
		SELECT DISTINCT CCM.CandidateID		 
		FROM  SupportProviderCandidateConnection CCM  WITH (NOLOCK) 
		INNER JOIN (select CandidateID FROM ResumeMatch RM WITH (NOLOCK)  
		WHERE RequirementID IN( 
		SELECT RST.RequirementID FROM RequirementStatusTxn RST WITH (NOLOCK)  
					INNER JOIN RequirementMaster RM WITH(NOLOCK) 
						ON RST.RequirementID=RM.RequirementID 
					INNER JOIN #AssociateClient AC  
						ON AC.ClientID=RM.ClientID 
					INNER JOIN RequirementUserTxn RUT WITH(NOLOCK) 
						ON RUT.RequirementID=RM.RequirementID 
				WHERE StatusID IN (1,7) -- Open Status/Pipeline 
					AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today 
					AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead 
				) 
		Group By CandidateID) RM 
			ON RM.CandidateID = CCM.CandidateID 
		INNER JOIN Candidatemaster CM WITH (NOLOCK) 
			ON CM.CandidateID = CCM.CandidateID 
		WHERE CCM.SupportProviderID = @SupportProviderID  
		 
		 
			 
						 
			IF @CountryID IS NOT NULL AND @CountryID > 0 
				BEGIN	 
					IF @StateIDs IS NULL AND @CityIDs IS NULL AND @ZipCodeIds IS NULL   
						BEGIN        
							INSERT INTO #BasicCountry(CandidateID)   
							SELECT distinct CCM.CandidateID		 
							FROM  SupportProviderCandidateConnection CCM  WITH (NOLOCK) 
							inner join #BasicSearch bs on bs.CandidateID=CCM.CandidateID 
							INNER JOIN ResumeMatch RM WITH (NOLOCK) 
								ON RM.CandidateID = CCM.CandidateID 
							INNER JOIN Candidatemaster CM WITH (NOLOCK) 
								ON CM.CandidateID = CCM.CandidateID 
							INNER JOIN CandidateContactTxn RL WITH (NOLOCK)   
								ON RM.CandidateID = RL.CandidateID   
							INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)   
								ON RL.AddressID=RLOC.AddressID   
							WHERE RLOC.CountryID=@CountryID   
						END  
					ELSE   
						BEGIN   
							INSERT INTO #BasicCountry(CandidateID)   
							SELECT distinct CCM.CandidateID		 
							FROM  SupportProviderCandidateConnection CCM  WITH (NOLOCK) 
							inner join #BasicSearch bs on bs.CandidateID=CCM.CandidateID 
							INNER JOIN ResumeMatch RM WITH (NOLOCK) 
								ON RM.CandidateID = CCM.CandidateID 
							INNER JOIN Candidatemaster CM WITH (NOLOCK) 
								ON CM.CandidateID = CCM.CandidateID 
							INNER JOIN CandidateContactTxn RL WITH (NOLOCK)   
								ON RM.CandidateID = RL.CandidateID  
							INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)   
								ON RL.AddressID=RLOC.AddressID   
							INNER JOIN (   
							 SELECT ZIPCodeID   
								FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)   
								WHERE ZCM.CountryID=@CountryID AND ZCM.StateID	IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ','))   
							 UNION    
								SELECT ZIPCodeID   
								FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)   
								WHERE ZCM.CountryID=@CountryID AND ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ','))   
							 UNION    
								SELECT ZIPCodeID   
								FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)   
								 WHERE ZCM.CountryID=@CountryID AND ZCM.ZIPCodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))   
								)x on x.ZIPCodeID=RLOC.ZIPCodeID  
					 
						 END  						    
				END 
			ELSE IF @StateIDs IS NOT NULL OR @CityIDs IS NOT NULL OR @ZipCodeIds IS NOT NULL   
				BEGIN 
					INSERT INTO #BasicCountry(CandidateID)   
					SELECT distinct CCM.CandidateID		 
					FROM  SupportProviderCandidateConnection CCM  WITH (NOLOCK)					 
					INNER JOIN ResumeMatch RM WITH (NOLOCK) 
						ON RM.CandidateID = CCM.CandidateID 
					INNER JOIN #BasicSearch tmp    
						ON tmp.CandidateID=RM.CandidateID   
					INNER JOIN Candidatemaster CM WITH (NOLOCK) 
						ON CM.CandidateID = CCM.CandidateID 
					INNER JOIN CandidateContactTxn RL WITH (NOLOCK)   
						ON RM.CandidateID = RL.CandidateID   
					INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)   
						ON RL.AddressID=RLOC.AddressID   
					INNER JOIN (   
					 SELECT ZIPCodeID   
						FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)   
						WHERE ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ','))   
					 UNION    
						SELECT ZIPCodeID   
						FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)   
						WHERE ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ','))   
					 UNION    
						SELECT ZIPCodeID   
						FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)   
						 WHERE ZCM.CountryID=@CountryID 
						 AND ZCM.ZIPCodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))   
						)x on x.ZIPCodeID=RLOC.ZIPCodeID  
					 
				END 
			ELSE 
				BEGIN   
					INSERT INTO #BasicCountry(CandidateID)   
					SELECT CandidateID FROM #BasicSearch 
				END  
			 
			IF @Keywords IS NOT NULL AND @Keywords <> '""'   
				BEGIN  			 
					SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords);   
					INSERT INTO #BasicKeywords(CandidateID) 
					SELECT DISTINCT  
						RM.CandidateID   
					FROM CandidateMaster RM WITH (NOLOCK)   
					INNER JOIN #BasicSearch tmp    
						ON tmp.CandidateID=RM.CandidateID  
					INNER JOIN vw_SC_CandidateBasicDetail CBD WITH(NOLOCK) 
						ON CBD.CandidateID = RM.CandidateID 
					AND EXISTS  
						(SELECT value FROM STRING_SPLIT(@Keywords, ',') 											 
						WHERE dbo.UDF_SC_TrimX(value)<>'' AND (cbd.candidatename like '%'+ value+'%')  ) 
					UNION   
					SELECT DISTINCT   
						RM.CandidateID   
					FROM DisplayCandidateResume RM WITH (NOLOCK)   
					INNER JOIN #BasicSearch tmp    
						ON tmp.CandidateID=RM.CandidateID   
					WHERE CONTAINS(RM.HTMLResumeContent, @Keywords)   
				END   
			ELSE   
				BEGIN   
					INSERT INTO #BasicKeywords(CandidateID)   
					SELECT CandidateID FROM #BasicSearch   
				END 
 
			 
			 
		SELECT  top 500 
    SM.SkillName AS Label, 0 AS Id,    
    count(s.CandidateID) AS [Count]     
   FROM  #BasicSearch s 
	INNER JOIN	 #BasicCountry c 
	ON c.CandidateID = s.CandidateID   
	INNER JOIN	 #BasicKeywords bk 
		ON bk.CandidateID = s.CandidateID   
  INNER JOIN CandidateResume CR WITH (NOLOCK)    
   ON cr.CandidateID = s.CandidateID   
  INNER JOIN ResumeSkills RS WITH (NOLOCK)    
   ON CR.ResumeID = RS.ResumeID   
     
  INNER join (SELECT  MIN(SkillDetailID) SkillDetailID,MIN(SkillsID) SkillsID,MIN(SkillID) SkillID    
   FROM SkillDetail  GROUP BY skillsID,skillID) res   
   ON res.SkillsID = RS.SkillsID   
  INNER join SkillMaster SM WITH (NOLOCK)    
   ON res.SkillID = SM.SkillID   
  WHERE   SM.SkillID IS NOT NULL   
  GROUP BY SM.SkillName, SM.SkillID  ORDER BY  count(s.CandidateID) DESC 
		DROP TABLE #BasicSearch 
		DROP TABLE #BasicCountry 
		DROP TABLE #BasicKeywords 
		DROP TABLE #AssociateClient 
	  SET NOCOUNT OFF; 
	END TRY 
	BEGIN CATCH 
		EXEC uspErrorHandling; 
    END CATCH; 
END

GO

