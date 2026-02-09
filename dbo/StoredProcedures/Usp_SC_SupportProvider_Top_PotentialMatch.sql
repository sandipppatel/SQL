

CREATE PROCEDURE[Usp_SC_SupportProvider_Top_PotentialMatch]  
-- ============================================= 
/* 
Author		 :	Shilpa Kulkarni  
Created date :	13 AUG 2024 
Description  :	Get potential match candidate 
Parameter	 :	EXEC [Usp_SC_SupportProvider_Top_PotentialMatch] 32,'.net' 
*/ 
-- ============================================= 
@SupportProviderID INT = 0, 
@Keywords NVARCHAR(500) = '""', 
@CityIDs VARCHAR(200) = NULL, 
@StateIDs VARCHAR(200) = NULL, 
@CountryID INT = 1, 
@ZipCodeIds AS NVARCHAR(500) = NULL 
AS 
    BEGIN 
        BEGIN TRY 
		SET NOCOUNT ON; 
				 
		--SET  @SupportProviderID =1 
 
		DECLARE @FirstRec INT 
		   ,@SCNT INT = 1 
		 
		CREATE TABLE #BasicSearchRequirement (RequirementID INT);		 
		CREATE TABLE #TempRequirementIDs (RequirementID INT); 
 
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
				WHERE CM.SupportProviderID = @SupportProviderID 
					AND CM.IsActive=1 --client Status Active 
					AND CRT.IsActive=1 -- associate employer status active 
					AND CRST.AssociatedEmployerStatusMasterID=1 -- associate is approved  
			END 
		ELSE 
			BEGIN 
				INSERT INTO #AssociateClient(ClientID) 
				SELECT ClientID FROM ClientMaster CM WITH(NOLOCK)  WHERE CM.IsActive=1 
			END 
 
 
		INSERT INTO #BasicSearchRequirement 
		SELECT DISTINCT RM.RequirementID 
		FROM RequirementMaster RM WITH (NOLOCK) 
		INNER JOIN #AssociateClient AC  
			ON AC.ClientID=RM.ClientID 
		INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) 
			ON RST.RequirementID = RM.RequirementID 
		INNER JOIN RequirementUserTxn RUT WITH(NOLOCK) 
			ON RUT.RequirementID=RM.RequirementID 
		WHERE StatusID IN (1,7) -- Open Status/Pipeline 
			AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today 
			AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead 
 
 
		IF @Keywords IS NOT NULL AND @Keywords <> '""' 
			BEGIN				 
				SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords); 
			END; 
		 
		--========================================================== 
		--By Location 
		--========================================================== 
		IF (@CountryID IS NOT NULL AND @CountryID > 0) 
			BEGIN 
				print 'country' 
				IF @StateIDs IS NULL AND @CityIDs IS NULL AND @ZipCodeIds IS NULL 
					BEGIN			 
							print 'state or city or xipcode'		 
						INSERT INTO #BasicSearchRequirement 
						SELECT RM.RequirementID 
						FROM RequirementMaster RM WITH (NOLOCK) 
						INNER JOIN #BasicSearchRequirement tmp  
							ON tmp.RequirementID=RM.RequirementID 
						INNER JOIN RequirementLocation RL WITH (NOLOCK) 
							ON RM.RequirementID = RL.RequirementID 
						INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK) 
							ON RL.AddressID=RLOC.AddressID 
						WHERE RLOC.CountryID=@CountryID 
					END 
				ELSE 
					BEGIN 
						print 'not any of this state or city or xipcode'		 
						INSERT INTO #BasicSearchRequirement 
						SELECT RM.RequirementID 
						FROM RequirementMaster RM WITH (NOLOCK) 
						INNER JOIN #BasicSearchRequirement tmp  
							ON tmp.RequirementID=RM.RequirementID 
						INNER JOIN RequirementLocation RL WITH (NOLOCK) 
							ON RM.RequirementID = RL.RequirementID 
						INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK) 
							ON RL.AddressID=RLOC.AddressID 
						INNER JOIN ( 
							SELECT ZIPCodeID 
							FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK) 
								WHERE ZCM.CountryID=@CountryID AND ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ',')) 
							UNION  
							SELECT ZIPCodeID 
							FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK) 
								WHERE ZCM.CountryID=@CountryID AND ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ',')) 
							UNION  
							SELECT ZIPCodeID 
							FROM ZIPCodeMaster ZCM WITH(NOLOCK) 
							WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ',')) 
						)x on x.ZIPCodeID=RLOC.ZIPCodeID				 
				 
					END 
				SET @SCNT = @SCNT + 1; 
			END 
		ELSE 
			BEGIN 
					DECLARE @FilterLocation INT=0 
					IF @StateIDs IS NOT NULL OR  @CityIDs IS NOT NULL OR @ZipCodeIds IS NOT NULL 
						BEGIN 
							SET @FilterLocation=1 
						END 
					 
					IF(@FilterLocation=1) 
						BEGIN 
							print 'not any of this state or city or xipcode'		 
							INSERT INTO #BasicSearchRequirement 
							SELECT RM.RequirementID 
							FROM RequirementMaster RM WITH (NOLOCK) 
							INNER JOIN #BasicSearchRequirement tmp  
								ON tmp.RequirementID=RM.RequirementID 
							INNER JOIN RequirementLocation RL WITH (NOLOCK) 
								ON RM.RequirementID = RL.RequirementID 
							INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK) 
								ON RL.AddressID=RLOC.AddressID 
							INNER JOIN ( 
								SELECT ZIPCodeID 
								FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK) 
									WHERE ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ',')) 
								UNION  
								SELECT ZIPCodeID 
								FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK) 
									WHERE  ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ',')) 
								UNION  
								SELECT ZIPCodeID 
								FROM ZIPCodeMaster ZCM WITH(NOLOCK) 
								WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ',')) 
							)x on x.ZIPCodeID=RLOC.ZIPCodeID	 
							SET @SCNT = @SCNT + 1; 
						END 
			END 
		 
		IF @Keywords IS NOT NULL AND @Keywords <> '""' 
			BEGIN 
				print 'keywords'		 
				 
				INSERT INTO #BasicSearchRequirement 
				SELECT DISTINCT RM.RequirementID 
				FROM RequirementMaster RM WITH (NOLOCK) 
				INNER JOIN #BasicSearchRequirement tmp  
					ON tmp.RequirementID=RM.RequirementID 
				INNER JOIN JobTitleMASter JT WITH (NOLOCK) 
					ON RM.JobTitleID = JT.JobTitleID 
				WHERE CONTAINS(JT.JobTitleText, @Keywords) 
				UNION 
				SELECT DISTINCT 
					RM.RequirementID 
				FROM RequirementMaster RM WITH (NOLOCK) 
				INNER JOIN #BasicSearchRequirement tmp  
					ON tmp.RequirementID=RM.RequirementID 
				WHERE CONTAINS(RM.RequirementJobDescription, @Keywords) 
 
				SET @SCNT = @SCNT + 1 
				 
			END 
 
		;WITH CTE AS (SELECT ROW_NUMBER() OVER (PARTITION BY RequirementID ORDER BY RequirementID) RN,RequirementID 
			FROM #BasicSearchRequirement 
		)		 
		INSERT INTO #TempRequirementIDs 
		SELECT CTE.RequirementID  
		FROM CTE 
		INNER JOIN RequirementMaster RM 
			ON CTE.RequirementID = RM.RequirementID 
		WHERE RN = @SCNT 
		ORDER BY RM.CreatedDate DESC,RM.RequirementID DESC 
 
			print str(@SCNT) 
 
				SELECT distinct  TOP 5 RSM.CandidateID 
					,RM.RequirementID 
					,RM.RequirementCode				 
					,AD.BaseAddress 
					,JTM.JobTitleText			 
					,CandidateName=ISNULL(CM.FirstName,'') + ' '+ISNULL(CM.LastName,'') 
					,Jobs.MatchesCount 
				FROM #TempRequirementIDs tempRM 
				INNER JOIN ResumeMatch RSM WITH (NOLOCK)	 
					ON RSM.RequirementID=tempRM.RequirementID	 
				INNER JOIN CandidateMaster CM  WITH (NOLOCK)  
					ON RSM.CandidateID = CM.CandidateID					 
				INNER JOIN(select RSM.CandidateID,MAX(RSM.RequirementID)AS RequirementID,Count(0) as MatchesCount FROM ResumeMatch RSM WITH (NOLOCK) 
					INNER JOIN CandidateMaster CM  WITH (NOLOCK)  
						ON RSM.CandidateID = CM.CandidateID		  
					INNER JOIN RequirementMaster RM WITH (NOLOCK)  
						ON RM.RequirementID=RSM.RequirementID 
					INNER JOIN SupportProviderCandidateConnection CCM WITH(NOLOCK) 
						ON CCM.CandidateID=CM.CandidateID 
					WHERE CCM.SupportProviderID=@SupportProviderID AND CCM.IsActive=1 --default coonected with support provider					 
					GROUP BY RSM.CandidateID 
					) Jobs ON Jobs.CandidateID=CM.CandidateID													 
		 
				INNER JOIN RequirementMaster RM WITH (NOLOCK)  
					ON RM.RequirementID=Jobs.RequirementID 
				LEFT JOIN RequirementLocation RL WITH (NOLOCK)  
					ON RL.RequirementID = RM.RequirementID 
				LEFT JOIN [dbo].[vw_SC_AddressDetail] AD WITH(NOLOCK) 
					ON AD.AddressID=RL.AddressID 
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK)  
					ON JTM.JobtitleID=RM.JobTitleID	 
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) 
					ON RST.RequirementID = RM.RequirementID 
				WHERE RM.SupportProviderID=@SupportProviderID 
 
 
    END TRY 
        BEGIN CATCH 
            EXEC uspErrorHandling; 
        END CATCH; 
    END;

GO

