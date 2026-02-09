

CREATE PROCEDURE [Usp_Candidate_BasicDetails]
	/*
Author		: Sandip PAtel
Updated On	: 26/11/2015
Description	: Fetch Basic Details for Candidate...
Parameters	: Exec [Usp_Candidate_BasicDetails] 1,50, 'dotnet'
--*/
	@PageNo INT = 0
	,@PageSize INT = 20
	,@SearchString VARCHAR(2000) = '""'
	,@IsRAR BIT = 0
	,@OrderBy varchar(50)='ProfileUpdatedOn'
	,@SortBy varchar(5)='DESC'
	,@UserID INT  = 0 
AS
BEGIN
	BEGIN TRY
		BEGIN
			SET NOCOUNT ON

			DECLARE @FirstRec INT
			DECLARE @CandCnt int,  @IsVQCaseWorker bit = 0 

			SELECT @FirstRec = (@PageNo - 1) * @PageSize
			--print str(@FirstRec)
			IF (@OrderBy is null or @OrderBy='')
				BEGIN
					SET @OrderBy='Email'
				END


			IF @UserID <> 0 AND @UserID IS NOT NULL
				BEGIN
					SET @IsVQCaseWorker = CASE WHEN EXISTS (Select 1 from UserMaster UM WITH(NOLOCK) INNER JOIN RoleMaster RM WITH(NOLOCK) ON UM.RoleID = RM.RoleID WHERE RM.RoleName = 'Case Worker' and UM.UserID = @UserID) THEN 1
												ELSE 0 END 
				END  
			
			IF OBJECT_ID('tempdb..#Candidate') IS NOT NULL
				BEGIN
					DROP TABLE #Candidate
				END 

			CREATE TABLE #Candidate (CandidateID INT)

		
			IF @SearchString IS NULL OR @SearchString = '' OR @SearchString = '""'
			BEGIN
			------------------------------
			Select @CandCnt = count(0) FROM CandidateMaster CM WITH (NOLOCK)
			LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK) ON CM.CandidateID = CP.CandidateID
						LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK) ON PNM.PortalNameID = CP.PortalNameID
						WHERE (((@IsVQCaseWorker = 0 OR @IsVQCaseWorker is null) and 1=1)
									OR
									(@IsVQCaseWorker <> 0 and PNM.PortalNameText = 'SourceVets (ViaQuest)'))
							AND NOT EXISTS(SELECT 1 FROM vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)
							AND cm.CandidateId >= 1202779	

				INSERT INTO #Candidate	
					SELECT CM.CandidateID ---,count(0) over() AS TotalCount
						FROM CandidateMaster CM WITH (NOLOCK)
						LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK) ON CM.CandidateID = CP.CandidateID
						LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK) ON PNM.PortalNameID = CP.PortalNameID
						WHERE ((@IsVQCaseWorker = 0 and 1=1)
									OR
									(@IsVQCaseWorker <> 0 and PNM.PortalNameText = 'SourceVets (ViaQuest)'))
									AND cm.CandidateId >= 1202779	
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
								END DESC,
							CASE WHEN @OrderBy = 'CandidateID' and @SortBy='DESC' THEN CM.CandidateID
								 END DESC,
							CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='ASC'  THEN CM.ProfileUpdatedOn
								 END ASC,
							CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='DESC' THEN CM.ProfileUpdatedOn
								 END DESC
							OFFSET @FirstRec Rows
							FETCH NEXT @PageSize Rows ONLY
				set @FirstRec  = 0
			END
			ELSE  
			BEGIN
			
				Select   @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString)
				INSERT INTO #Candidate	
				SELECT CM.CandidateID --,count(0) over() AS TotalCount
				FROM CandidateMaster CM WITH (NOLOCK)
				INNER JOIN (
					Select CandidateID From CandidateResume WITH (NOLOCK)  WHERE CONTAINS(ResumeContent, @SearchString)
							
					UNION
					SELECT CCT.CandidateID
						FROM CandidateContactTxn  CCT WITH (NOLOCK)
							INNER JOIN AddressMaster AM With (NOLOCK) on AM.AddressID = CCT.AddressID
							INNER JOIN ZIPCodeMASter With (NOLOCK)  ON ZIPCodeMASter.ZIPCodeID = Am.ZIPCodeID
						WHERE  CONTAINS(ZIPCode, @SearchString)
					UNION
					Select CandidateID From CandidateMaster WITH (NOLOCK)  WHERE CONTAINS((Email,FirstName,LastName,Home,Fax,Mobile,Work,WorkExt), @SearchString)
					
					UNION
					Select CandidateID From vw_CandidateBasicSearch WITH (NOLOCK)  WHERE CandidateName LIKE '%' + @SearchString + '%'
					
					UNION
					Select CandidateID From CandidateAdditionalEmail WITH (NOLOCK)  WHERE AdditionalEmail LIKE '%' + @SearchString + '%'

					) AS searchCand ON searchCand.CandidateID = Cm.CandidateID
					LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK) ON CM.CandidateID = CP.CandidateID
					LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK) ON PNM.PortalNameID = CP.PortalNameID
				WHERE 

				((@IsVQCaseWorker = 0 and 1=1)
									OR
									(@IsVQCaseWorker <> 0 and @IsVQCaseWorker IS NOT NULL and PNM.PortalNameText = 'SourceVets (ViaQuest)'))
				AND cm.CandidateId >= 1202779	

					UNION
					SELECT CRLSM.CandidateID FROM CandidateRelocation CRLSM WITH(NOLOCK) 
							INNER JOIN StateMaster SM WITH (NOLOCK) 
								ON SM.StateID=CRLSM.StateID
							WHERE CONTAINS(SM.StateName, @SearchString) 
								 AND CRLSM.CandidateId >= 1202779	

					UNION 
					SELECT CRLCM.CandidateID FROM CandidateRelocation CRLCM WITH(NOLOCK) 
							INNER JOIN CityMaster City WITH (NOLOCK) 
								ON City.CityID=CRLCM.CityID
							WHERE CONTAINS(City.CityName, @SearchString) 
							AND CRLCM.CandidateId >= 1202779	

				Select @CandCnt = count(0) FROM #Candidate CM   
				    Where Not exists(Select 1 from vw_HiredCandidateList hc With (NOLOCK)  Where hc.CandidateID = CM.CandidateID)
					   AND cm.CandidateId >= 1202779	
			
			END




	
		---select * from #Candidate

			SELECT  CM.CandidateID
					,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName
					,coalesce(CityM.CityName +',','')+ coalesce(SM.StateShortName +',','')   + isnull(ZM.ZIPCode, '') AS CandidateAddress
					,CM.Email
					,CM.Home
					,CM.Mobile
					,CM.Fax
					,CM.Work
					,CM.WorkExt
					,CM.CreatedDate
					,STUFF((
							SELECT ', ' + sm.SkillName
							FROM SkillMaster SM WITH (NOLOCK)
							INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID
							INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
							INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID
							WHERE CR.CandidateID = Cm.CandidateID
								AND NOT EXISTS(SELECT 1 FROM vw_HiredCandidateList hc WITH(NOLOCK)  Where hc.CandidateID = CM.CandidateID)		
							FOR XML Path('')
							), 1, 1, '') AS CandidateSkills
					,cand.SubmissionHistory
					-- ,tt.totalCount
					, @CandCnt  as TotalCount 
					--,IsHotListed = CASE WHEN (SELECT 1 FROM CandidateFlag Cfg WITH (NOLOCK)
     --                                                 WHERE Cfg.CandidateID = CM.CandidateID AND cfg.FlagID = 5) >= 1
     --                                           THEN 1
     --                                           ELSE 0
					--							END
					,IsHotListed = CASE WHEN (FLAGS.hotlisted>= 1)
										THEN 1 ELSE 0 END
					,IsDNC = CASE WHEN (FLAGS.DNC>= 1)
										THEN 1 ELSE 0 END
					,CM.VerifiedByEmail --------------•	For Task:   Task 1462:Highlight Invalid Emails
					,PreferredCity = STUFF((SELECT ', ' + RCityM.CityName FROM CandidateRelocation CRL 
												LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID
												WHERE CRL.CandidateID = tt.CandidateID
												FOR XML PATH ('')),1,2,'')
					,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL 
												LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID 
												WHERE CRL.CandidateID = tt.CandidateID
												FOR XML PATH ('')),1,2,'')
					,CM.ProfileUpdatedOn as ProfileupdatedDate
					--below column for kenexa result
					,TestName
					,QuestionsCorrect
					,ElapsedTime
					,PercentCorrect
					,PercentileRanking
					,GlobalAverage
				FROM #Candidate tt inner join CandidateMaster CM WITH (NOLOCK) on cm.CandidateID=tt.CandidateID
				LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
				LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID				
				LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.addressID = CCT.addressID
				LEFT JOIN Zipcodemaster ZM WITH (NOLOCK) ON AM.ZipCodeID = ZM.zipcodeID
				LEFT JOIN CityMaster CityM WITH (NOLOCK) ON CityM.CityID = ZM.CityID
				LEFT JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CityM.StateID
				--LEFT JOIN CandidateRelocation CRL WITH (NOLOCK) ON CM.CandidateID = CRL.candidateID
				--LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID
				--LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID
				LEFT OUTER JOIN (
					SELECT s.CandidateID
						,COUNT(1) AS SubmissionHistory
					FROM Selection S WITH (NOLOCK)
					INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
					where ms.ActionTaken>=3
					GROUP BY s.CandidateID
					) AS cand ON cand.CandidateID = CM.CandidateID
				Left JOIN (SELECT CandidateID
								,Sum(case when cfg.Flagid=5 then 1 else 0 end) hotlisted
								,Sum(case when cfg.Flagid=14 then  1 else 0 end) DNC
								 FROM CandidateFlag cfg WITH (NOLOCK)
                                      WHERE  cfg.FlagID IN( 5,14) 
									  GROUP BY cfg.CandidateID
									  ) FLAGS on FLAGS.CandidateID=cm.CandidateID
				LEFT OUTER JOIN (	--addedd for Kenexa result visual display				
					SELECT CandidateID, TestName,QuestionsCorrect,ElapsedTime,PercentCorrect,PercentileRanking,GlobalAverage
					 ,ROW_NUMBER() OVER (PARTITION BY CandidateID ORDER BY TestDate DESC) AS row_num
						FROM CandidateTestResult WITH(NOLOCK)
					) AS KenexaResult
						ON KenexaResult.row_num = 1
						AND cm.CandidateID = KenexaResult.CandidateID --end for Kenexa result visual display			
				WHERE 
					CM.IsRAR = @IsRAR 
							 AND cm.CandidateId >= 1202779	 
					AND NOT EXISTS ( 
						SELECT 1 FROM vw_HiredCandidateList hc WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)
					AND NOT EXISTS (
						SELECT CandidateID
						FROM [vw_FlagCandidateList] a1
						WHERE a1.CandidateID = CM.CandidateID
						)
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
						     END DESC,
					    CASE WHEN @OrderBy = 'CandidateID' and @SortBy='DESC' THEN CM.CandidateID
						     END DESC,
						CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='ASC'  THEN CM.ProfileUpdatedOn
						     END ASC,
						CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='DESC' THEN CM.ProfileUpdatedOn
						     END DESC
						OFFSET @FirstRec Rows
						FETCH NEXT @PageSize Rows ONLY
						OPTION (RECOMPILE);
				
				
			DROP TABLE #Candidate
			 

			
			
			
		END
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

