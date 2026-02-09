




CREATE PROCEDURE [Usp_Candidate_WithRegistered_FilterDetails]
/*
Author		: Sandip Patel
Updated On	: 08/30/2017
Description	: Search with registered Candidate only from CandidateMaster, those candidate flag should be 12 because of in flag master table flagid is 12, it means candidate registered FROM RCI (SourcePros Career Site). 
Parameters	: Exec [Usp_Candidate_WithRegistered_FilterDetails] 1,800,'ball.jerry35@gmail.com',12
 
*/
 
--DECLARE	
	 @PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(2000) = '""'
	,@CandidateFlagStatus INT = 12  ---- For searching only With registered candidate. flagid is 12 = From RCI
	,@OrderBy varchar(50)='CreatedDate'
	,@SortBy varchar(5)='DESC',
	@StartDate           DATETIME      = NULL,
	@EndDate             DATETIME      = NULL,
	@RequirementID       INT           = 0,
	@ClientID            INT           = 0
AS
BEGIN
	BEGIN TRAN
		BEGIN TRY
			BEGIN
			SET NOCOUNT ON

			SET @SearchString = LTRIM(RTRIM(@SearchString)) 
			IF @SearchString IS NULL OR @SearchString = '' 
				BEGIN 
					SET @SearchString = '""' 
				END

			DECLARE @FirstRec INT

			SELECT @FirstRec = (@PageNo - 1) * @PageSize
	  
			IF OBJECT_ID('tempdb..#candidate') IS NOT NULL
				BEGIN
				    DROP TABLE #candidate
				END

			CREATE TABLE #candidate (RowID INT IDENTITY(1, 1),CandidateID INT)
			 
  
			--	INSERT #candidate								
			--		   SELECT DISTINCT CM.CandidateID
			--		   FROM [CandidateMaster] CM WITH (NOLOCK)
			--		   LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
			--		   LEFT JOIN  CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID								
			--		   WHERE CF.FlagID = @CandidateFlagStatus  
			--			  AND ( (( @SearchString is null or  @SearchString = '' or @SearchString = '""' )and 1=1)
			--					OR 
			--					((@SearchString is not null and @SearchString <> '' and @SearchString <> '""') and 
			--							CONTAINS (CR.ResumeContent,@SearchString) )
			--				 ) 
			--			  AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14))
			--	UNION	 								
			--		   SELECT DISTINCT CM.CandidateID
			--		   FROM [CandidateMaster] CM WITH (NOLOCK)
			--		   LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
			--		   LEFT JOIN  CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID								
			--		   WHERE  CF.FlagID = @CandidateFlagStatus
			--			  AND ( (( @SearchString is null or  @SearchString = '' or @SearchString = '""' )and 1=1)
			--					OR 
			--					((@SearchString is not null and @SearchString <> '' and @SearchString <> '""') and 
			--							CONTAINS ((CM.FirstName, CM.LastName, CM.Mobile, CM.Home, CM.Work, CM.Email)
			--							  ,@SearchString ) )
			--				 )
			--			  AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14))
		 

			----select COUNT(1) from #candidate 


			IF(@SearchString IS NOT NULL
                    AND @SearchString <> ''
                    AND @SearchString <> '""')
                     BEGIN
                         INSERT INTO #candidate
                                SELECT DISTINCT
                                       CM.CandidateID
                                FROM vw_CandidateBasicSearch CM WITH (NOLOCK)
                                     LEFT JOIN Selection s WITH (NOLOCK) ON S.CandidateID = CM.CandidateID --LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                                     LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
                                     LEFT JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
                                     LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                                     LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                                WHERE((CONTAINS((CM.CandidateName,
                                                 CM.Mobile,
                                                 CM.Home,
                                                 CM.Work,
                                                 CM.Email), @SearchString)
                                       OR CONTAINS(CR.ResumeContent, @SearchString)
                                       OR CONTAINS(RM.RequirementCode, @SearchString)
                                       OR CONTAINS(JTM.JobTitleText, @SearchString)))
                                     AND (((@CandidateFlagStatus IS NULL
                                            OR @CandidateFlagStatus = 0)
                                           AND 1 = 1)
                                          OR ((@CandidateFlagStatus IS NOT NULL
                                               AND @CandidateFlagStatus <> 0)
                                              AND CF.FlagID = @CandidateFlagStatus))
                                     AND ((@RequirementID > 0
                                           AND S.RequirementID = @RequirementID)
                                          OR (@RequirementID <= 0
                                              AND 1 = 1))
                                     AND ((@ClientID > 0
                                           AND RM.ClientID = @ClientID)
                                          OR (@ClientID <= 0
                                              AND 1 = 1))
                                UNION
                                SELECT DISTINCT
                                       CM.CandidateID
                                FROM vw_CandidateBasicSearch CM WITH (NOLOCK)
                                     LEFT JOIN Selection s WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                                     LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
                                     LEFT JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
                                     LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                                     LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                                WHERE(CONTAINS((CM.CandidateName,
                                                CM.Mobile,
                                                CM.Home,
                                                CM.Work,
                                                CM.Email), @SearchString)
                                      OR CONTAINS(RM.RequirementCode, @SearchString)
                                      OR CONTAINS(JTM.JobTitleText, @SearchString))
                                     AND (((@CandidateFlagStatus IS NULL
                                            OR @CandidateFlagStatus = 0)
                                           AND 1 = 1)
                                          OR ((@CandidateFlagStatus IS NOT NULL
                                               AND @CandidateFlagStatus <> 0)
                                              AND CF.FlagID = @CandidateFlagStatus))
                                     AND ((@RequirementID > 0
                                           AND S.RequirementID = @RequirementID)
                                          OR (@RequirementID <= 0
                                              AND 1 = 1))
                                     AND ((@ClientID > 0
                                           AND RM.ClientID = @ClientID)
                                          OR (@ClientID <= 0
                                              AND 1 = 1));
                     END;
                 ELSE
                     BEGIN
                         INSERT INTO #candidate
                                SELECT DISTINCT
                                       CM.CandidateID
                                FROM [CandidateMaster] CM WITH (NOLOCK)
                                     LEFT JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
                                     LEFT JOIN Selection s WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                                     LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                                WHERE(((@CandidateFlagStatus IS NULL
                                        OR @CandidateFlagStatus = 0)
                                       AND 1 = 1)
                                      OR ((@CandidateFlagStatus IS NOT NULL
                                           AND @CandidateFlagStatus <> 0)
                                          AND CF.FlagID = @CandidateFlagStatus))
                                     AND ((@RequirementID > 0
                                           AND S.RequirementID = @RequirementID)
                                          OR (@RequirementID <= 0
                                              AND 1 = 1))
                                     AND ((@ClientID > 0
                                           AND RM.ClientID = @ClientID)
                                          OR (@ClientID <= 0
                                              AND 1 = 1));
                     END;


			;WITH CandidateIDs  AS 
			(
				select ROW_NUMBER() OVER(PARTITION BY CANDIDATEID ORDER BY CANDIDATEID) RN, CANDIDATEID from #candidate 
			)
			SELECT CM.CandidateID
				,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName
				,isnull(CityM.CityName, '') + ',' + isnull(SM.StateShortName, '') + ',' + isnull(ZM.ZIPCode, '') AS CandidateAddress
				,CM.Email
				,Home = CASE WHEN CM.Home IS NOT NULL AND @CandidateFlagStatus IN (8,11,14) THEN STUFF(CM.Home,1,6,'XXX-XXX-') ELSE CM.Home END 
				,CM.Fax
				,Mobile = CASE WHEN CM.Mobile IS NOT NULL AND @CandidateFlagStatus IN (8,11,14) THEN STUFF(CM.Mobile,1,6,'XXX-XXX-') ELSE CM.Mobile END 
				,Work = CASE WHEN CM.Work IS NOT NULL AND @CandidateFlagStatus IN (8,11,14) THEN STUFF(CM.Work,1,6,'XXX-XXX-') ELSE CM.Work END 
				,CM.WorkExt
				,CR.CreatedDate AS CandidateResumeCreatedDate
				,CM.CreatedDate 
				,STUFF((
						SELECT ', ' + sm.SkillName
						FROM SkillMaster SM WITH (NOLOCK)
						INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID
						INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
						INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID
						WHERE CR.CandidateID = Cm.CandidateID
						--And Not exists(Select 1 from #HiredCandidate hc Where hc.CandidateID = CM.CandidateID)		
						FOR XML Path('')
						), 1, 1, '') AS CandidateSkills
				,cand.SubmissionHistory
				,(COUNT(1) OVER ()) AS TotalCount
				,IsHotListed = CASE WHEN (FLAGS.hotlisted>= 1)
										THEN 1 ELSE 0 END
				,IsDNC = CASE WHEN (FLAGS.DNC>= 1)
										THEN 1 ELSE 0 END
				,CM.VerifiedByEmail --------------•	For Task:   Task 1462:Highlight Invalid Emails
				,CandidateFlagStatus = @CandidateFlagStatus
				,PreferredCity = STUFF((SELECT ', ' + RCityM.CityName FROM CandidateRelocation CRL 
												LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID
												WHERE CRL.CandidateID = tt.CandidateID
												FOR XML PATH ('')),1,2,'')
				,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL 
												LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID 
												WHERE CRL.CandidateID = tt.CandidateID
												FOR XML PATH ('')),1,2,'')
				,cm.ProfileUpdatedOn AS ProfileupdatedDate
			FROM CandidateIDs tt
			INNER JOIN CandidateMaster CM WITH (NOLOCK) ON tt.CandidateID = cm.CandidateID
			Left JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
			Left JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID
			Left JOIN AddressMaster AM WITH (NOLOCK) ON AM.addressID = CCT.addressID
			Left JOIN Zipcodemaster ZM WITH (NOLOCK) ON AM.ZipCodeID = ZM.zipcodeID
			Left JOIN CityMaster CityM WITH (NOLOCK) ON CityM.CityID = ZM.CityID
			Left JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CityM.StateID
			LEFT OUTER JOIN (
				SELECT s.CandidateID
					,COUNT(1) AS SubmissionHistory
				FROM Selection S WITH (NOLOCK)
				INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
				WHERE ms.ActionTaken >= 3
				GROUP BY s.CandidateID
				) AS cand ON cand.CandidateID = CM.CandidateID
			LEFT OUTER JOIN (SELECT CandidateID
								,Sum(case when cfg.Flagid=5 then 1 else 0 end) hotlisted
								,Sum(case when cfg.Flagid=14 then  1 else 0 end) DNC
								 FROM CandidateFlag cfg WITH (NOLOCK)
                                      WHERE  cfg.FlagID IN( 5,14) 
									  GROUP BY cfg.CandidateID
									  ) FLAGS on FLAGS.CandidateID=cm.CandidateID			
			WHERE tt.RN = 1
				--AND CM.IsRAR = @IsRAR
				AND  NOT EXISTS ( 
					SELECT candidateid
					FROM vw_HiredCandidateList a
					WHERE a.CandidateID = tt.CandidateID
					) -------------------   Uncommented by Sandip patel on 27-06-2016 because of hired and On-boarding candidate should not be search here. 
					AND CAST(CM.CreatedDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, CM.CreatedDate) AS DATE) AND CAST(ISNULL(@EndDate, CM.CreatedDate) AS DATE)--Added by Drashti on 27th DEC 2017 fro Feedback ID 95
			ORDER BY 				
					CASE WHEN @OrderBy = 'Email' and @SortBy='ASC' THEN Email
						END ASC,
					CASE WHEN @OrderBy = 'Email' and @SortBy='DESC' THEN Email
						END DESC, 
					CASE WHEN @OrderBy = 'FirstName' and @SortBy='ASC'  THEN FirstName
						END ASC,
					CASE WHEN @OrderBy = 'FirstName' and @SortBy='DESC' THEN FirstName
						END DESC,
					CASE WHEN @OrderBy = 'CandidateID' and @SortBy='ASC'  THEN CM.CandidateID
						END ASC,
					CASE WHEN @OrderBy = 'CandidateID' and @SortBy='DESC' THEN CM.CandidateID
						END DESC
					,CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='ASC'  THEN CM.ProfileUpdatedOn
						     END ASC
					,CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='DESC' THEN CM.ProfileUpdatedOn
						     END DESC
					,CASE WHEN @OrderBy = 'CreatedDate' and @SortBy='ASC'  THEN CM.CreatedDate
						     END ASC
					,CASE WHEN @OrderBy = 'CreatedDate' and @SortBy='DESC' THEN CM.CreatedDate
						     END DESC
			OFFSET @FirstRec Rows

			FETCH NEXT @pageSize rows ONLY
			OPTION (RECOMPILE);

			 
		END
			COMMIT;
		END TRY

		BEGIN CATCH
			if (@@ERROR <> 0 )
			BEGIN
				IF @@TRANCOUNT > 0
					Rollback Transaction;
			END
			EXEC uspErrorHandling
		END CATCH;
END

GO

