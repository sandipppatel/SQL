
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAll_CandidateStatus_RemoteType] 
-- ============================================= 
-- Author		: Shilpa Kulkarni
-- Create date	: 28-07-2024 
-- Description	: Get all remote type with count for candidate status page 
-- EXEC Usp_SC_SupportProvider_GetAll_CandidateStatus_RemoteType   null,1,null,null,NULL,32,12245,1 
-- ============================================= 
 
@Keywords NVARCHAR(500) = '""' 
,@CountryID INT = 1 
,@CityIDs VARCHAR(500) = NULL 
,@StateIDs VARCHAR(500) = NULL 
,@ZipCodeIds AS NVARCHAR(500) = NULL 
,@SupportProviderID INT=0 
AS 
BEGIN 
	BEGIN TRY 
	    SET NOCOUNT ON; 
	      DECLARE @SCNT INT = 1 
 
		IF @Keywords != '""' 
			BEGIN 
				SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords); 
			END; 
		CREATE TABLE #BasicSearchRequirement (RequirementID INT, SCNT INT); 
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
 
 
		INSERT INTO #BasicSearchRequirement(RequirementID,SCNT) 
		SELECT RM.RequirementID,@SCNT 
		FROM RequirementMaster RM WITH (NOLOCK) 
		INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID 
		INNER JOIN Selection S WITH(NOLOCK) ON RM.RequirementID = S.RequirementID 
		INNER JOIN SupportProviderCandidateConnection CCM WITH (NOLOCK) ON S.CandidateID = CCM.CandidateID 
		INNER JOIN #AssociateClient AC  
			ON AC.ClientID=RM.ClientID 
		WHERE RST.StatusID IN (1, 7) AND CCM.SupportProviderID = @SupportProviderID	AND CCM.StatusId IN (2,5) 
			 
		--========================================================== 
		--By Location 
		--========================================================== 
		IF (@CountryID IS NOT NULL AND @CountryID > 0) 
			BEGIN			 
			IF @StateIDs IS NULL AND @CityIDs IS NULL AND @ZipCodeIds IS NULL 
				BEGIN 
					INSERT INTO #BasicSearchRequirement(RequirementID,SCNT) 
					SELECT RM.RequirementID,@SCNT 
					FROM RequirementMaster RM WITH (NOLOCK) 
					INNER JOIN #BasicSearchRequirement tmp ON tmp.RequirementID=RM.RequirementID 
					INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID 
					INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK) ON RL.AddressID=RLOC.AddressID 
					WHERE RLOC.CountryID=@CountryID 
				END 
			ELSE 
				BEGIN						 
					INSERT INTO #BasicSearchRequirement(RequirementID,SCNT) 
					SELECT RM.RequirementID,@SCNT 
					FROM RequirementMaster RM WITH (NOLOCK) 
					INNER JOIN #BasicSearchRequirement tmp ON tmp.RequirementID=RM.RequirementID 
					INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID 
					INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK) ON RL.AddressID=RLOC.AddressID 
					INNER JOIN ( 
						SELECT ZIPCodeID 
						FROM vw_SC_AddressDetail ZCM WITH(NOLOCK) 
							WHERE ZCM.CountryID=@CountryID AND ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ',')) 
						UNION  
						SELECT ZIPCodeID 
						FROM vw_SC_AddressDetail ZCM WITH(NOLOCK) 
							WHERE ZCM.CountryID=@CountryID AND ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ',')) 
						UNION  						SELECT ZIPCodeID 
						FROM ZIPCodeMaster ZCM WITH(NOLOCK) 
						WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ',')) 
					)x on x.ZIPCodeID=RLOC.ZIPCodeID								 
				END 
				SET @SCNT = @SCNT + 1					 
			END 
		--========================================================== 
		--By Jobtitle and Keywords 
		--========================================================== 
		IF @Keywords IS NOT NULL AND @Keywords <> '""' 
			BEGIN						 
				INSERT INTO #BasicSearchRequirement(RequirementID,SCNT) 
				SELECT DISTINCT RM.RequirementID,@SCNT 
				FROM RequirementMaster RM WITH (NOLOCK) 
				INNER JOIN #BasicSearchRequirement tmp ON tmp.RequirementID=RM.RequirementID 
				LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 
				WHERE CONTAINS(JT.JobTitleText, @Keywords) 
				UNION 
				SELECT DISTINCT 
					RM.RequirementID,@SCNT 
				FROM RequirementMaster RM WITH (NOLOCK) 
				INNER JOIN #BasicSearchRequirement tmp ON tmp.RequirementID=RM.RequirementID 
				WHERE CONTAINS(RM.RequirementJobDescription, @Keywords) 
				SET @SCNT = @SCNT + 1 
			END 
 
		IF EXISTS (SELECT 1 FROM #BasicSearchRequirement) 
			BEGIN				 
				;WITH CTE AS (SELECT ROW_NUMBER() OVER (PARTITION BY RequirementID ORDER BY RequirementID) RN,RequirementID 
					FROM #BasicSearchRequirement 
				)		 
				 
				SELECT CTE.RequirementID  
				into #TempReqID FROM CTE				 
				WHERE RN = @SCNT 
				 
				SELECT ISNULL(ROTM.DisplayCaption,'On-Site') AS Label,  
					COUNT(RM.RequirementId) AS [Count] 
				FROM RemoteOptionTypeMaster ROTM  
				INNER JOIN (SELECT RM.RequirementID,RM.RemoteOptionTypeID 
					FROM  RequirementMaster RM WITH (NOLOCK)		 
					INNER JOIN #TempReqID BR ON BR.RequirementID=RM.RequirementID 
					INNER JOIN JobTypeMaster JType WITH(NOLOCK) ON JType.JobTypeID=RM.JobTypeID 
					INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID 
					INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID 
					INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK) ON RL.AddressID=RLOC.AddressID 
				)RM  ON ISNULL(RM.RemoteOptionTypeID, 2) = ROTM.RemoteOptionTypeID AND ROTM.IsActive = 1 
				GROUP BY ROTM.RemoteOptionTypeID, ROTM.DisplayCaption	 
				ORDER BY COUNT(RM.RequirementID) DESC  
				DROP TABLE #TempReqID 
			END 
		ELSE 
			BEGIN 
				 
				SELECT ISNULL(ROTM.DisplayCaption,'On-Site') AS Label,  
					COUNT(RM.RequirementId) AS [Count] 
				FROM RemoteOptionTypeMaster ROTM WITH (NOLOCK)		 
					INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON ROTM.RemoteOptionTypeID = ISNULL(RM.RemoteOptionTypeID, 2) AND ROTM.IsActive = 1 
					INNER JOIN Selection S WITH(NOLOCK) ON RM.RequirementID = S.RequirementID		 
					WHERE RM.RemoteOptionTypeID IS NOT NULL	AND RM.SupportProviderID = @SupportProviderID			 
					GROUP BY ROTM.RemoteOptionTypeID, ROTM.DisplayCaption	 
					ORDER BY COUNT(RM.RequirementID) DESC  
			END 
		 
		DROP TABLE #BasicSearchRequirement 
		SET NOCOUNT OFF; 
		 
	END TRY 
	BEGIN CATCH 
		EXEC uspErrorHandling; 
    END CATCH; 
END

GO

