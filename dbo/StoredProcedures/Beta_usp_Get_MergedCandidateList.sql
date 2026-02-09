CREATE PROCEDURE [Beta_usp_Get_MergedCandidateList] 
--======================================================
--	Author		: Ravisha Joshi
--	Updated On	: 11 Mar 2024
--	Description	: Fetch Basic Details for Duplicate Candidates
--	Parameters	: 
/*			 @CandidateId	INT	= 0,
			 @MergeCandidateIds	INT  = 0,
			 @CreatedOrModifiedBy	INT  = 0

		  Exec  : [Beta_usp_IU_MergeCandidate] 1, '2,3', 2424 

--==================================================================*/
@CompanyID INT
,@CandidateID INT
AS
BEGIN
	BEGIN TRY
		BEGIN
			SET NOCOUNT ON;	

			--====================================================================
			--Delete Temp if Exists
			
			IF OBJECT_ID('tempdb..#FinalCandidateList') IS NOT NULL
				BEGIN
					DROP TABLE #FinalCandidateList
				END 
			 CREATE TABLE #FinalCandidateList (ID INT IDENTITY(1,1) PRIMARY KEY, CandidateID INT, TotalCNT INT)	 
			----==================================================================
				
			;WITH CList as(
				Select MergedCandidateID AS CandidateID, Count(1) OVER() as TotalCNT
				  FROM CandidateMergeTxn C
				 WHERE C.CandidateID = @CandidateId 
				 --AND NOT EXISTS
					--		  (Select 1 from CandidateFlag CF WITH (NOLOCK)  
					--			WHERE CF.FlagID IN (8,11,14) AND CF.CandidateID = C.CandidateID
					--		  )
				)
			INSERT INTO #FinalCandidateList(CandidateID, TotalCNT)
			Select CC.CandidateID, CC.TotalCNT FROM CList CC
			INNER JOIN CandidateMaster CM1 WITH(NOLOCK) ON CC.CandidateID = CM1.CandidateID
			ORDER BY CM1.ProfileUpdatedOn  DESC				
			--OFFSET @FirstRec Rows
			--FETCH NEXT @PageSize Rows ONLY
			--OPTION (RECOMPILE);		


			 --Select * from #FinalCandidateList
			 ---==================================================================	
			 
			SELECT  CM.CandidateID
				,ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),Email)AS CandidateName				
				,AM.ZIPCode
				,AM.MainAddress
				,CM.Email
				--,CM.Home
				--,CM.Mobile				
				--,CM.Work
				,Home=CASE WHEN CF.candidateID>0 THEN  'XXX-XXX-' + RIGHT(CM.Home,4) ELSE CM.Home END
				,Mobile=CASE WHEN CF.candidateID>0 THEN 'XXX-XXX-' + RIGHT(CM.Mobile,4) ELSE CM.Mobile END
				,Work=CASE WHEN CF.candidateID>0 THEN 'XXX-XXX-' + RIGHT(CM.Work,4) ELSE CM.Work END
				
				,CM.CreatedDate
				,cand.SubmissionHistory
				,FLAGS.IsHotListed
				,FLAGS.IsDNC
				,CM.VerifiedByEmail
				,cm.ProfileUpdatedOn
				,CJT.JobTypes AS JobType
				,cm.Relocation
				,vm.VisaName
				,TotalYears = (Select top 1 TotalYears from ResumeExperiences RE WITH (NOLOCK) 
								LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
								 Where RE.ResumeID = CR.ResumeID Order by ExperienceDetailID ASC)
				,cs.MinSalary
				,cs.MaxSalary
				,CandidateSkills=STUFF((
					SELECT ', ' + sm.SkillName
					FROM SkillMaster SM WITH (NOLOCK)
						INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID
						INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
						INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID
					WHERE CR.CandidateID = Cm.CandidateID						
					FOR XML Path('')
					), 1, 1, '')
				,PreferredCity = STUFF((SELECT ', ' + RCityM.CityName FROM CandidateRelocation CRL 
					LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID
						WHERE CRL.CandidateID = ttt.CandidateID
						FOR XML PATH ('')),1,2,'')
				,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL 
					LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID 
						WHERE CRL.CandidateID = ttt.CandidateID
						FOR XML PATH ('')),1,2,'')
				,TestName
				,QuestionsCorrect
				,ElapsedTime
				,PercentCorrect
				,PercentileRanking
				,GlobalAverage
				,CandidateLoc=CONCAT( AM.Latitude, ',',AM.Longitude)
				--,RequirmentLoc=CONCAT( @OLat,',',@OLong )
				--,Miles=ROUND(ISNULL(zip.Miles,0), 2)
				--,Miles 
				,TotalCNT AS TotalCount 
				,IsTalentShowcase
				,CM.IsRAR
				,CP.PortalNameID			
				FROM #FinalCandidateList  ttt 
				INNER JOIN CandidateMaster CM WITH (NOLOCK) on cm.CandidateID=ttt.CandidateID
				LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
				LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID				
				LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.addressID = CCT.addressID
				LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON CP.CandidateID = CM.CandidateID
				--LEFT JOIN #tmpZip zip ON zip.ZIPCodeID=AM.ZIPCodeID
				LEFT JOIN CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = CM.CandidateID
				LEFT JOIN VisaMaster VM WITH (NOLOCK) ON vm.VisaID = cv.VisaID
				--LEFT JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID
				--LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
				--LEFT JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID
				LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON cs.CandidateID = cm.CandidateID
				LEFT JOIN dbo.Beta_vw_CandidateJobTypes CJT WITH (NOLOCK) ON CJT.CandidateID = CM.CandidateID
				LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)
					ON CF.CandidateID = ttt.CandidateID
				LEFT OUTER JOIN ( SELECT s.CandidateID ,COUNT(1) AS SubmissionHistory
						FROM Selection S WITH (NOLOCK)
							INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
						WHERE ms.ActionTaken>=3
						GROUP BY s.CandidateID
					) AS cand ON cand.CandidateID = CM.CandidateID
				LEFT JOIN (SELECT CandidateID
							,SUM(CASE WHEN cfg.Flagid=5 THEN 1 ELSE 0 END) IsHotListed
							,SUM(CASE WHEN cfg.Flagid=14 THEN  1 ELSE 0 END) IsDNC
							,SUM(CASE WHEN cfg.Flagid=27 THEN  1 ELSE 0 END) IsTalentShowcase
						FROM CandidateFlag cfg WITH (NOLOCK)
                        WHERE  cfg.FlagID IN( 5,14,27) 
						GROUP BY cfg.CandidateID
						) FLAGS on FLAGS.CandidateID=cm.CandidateID
				LEFT OUTER JOIN (	--addedd for Kenexa result visual display				
					SELECT CandidateID, TestName,QuestionsCorrect,ElapsedTime,PercentCorrect,PercentileRanking,GlobalAverage
					 ,ROW_NUMBER() OVER (PARTITION BY CandidateID ORDER BY TestDate DESC) AS row_num
						FROM CandidateTestResult WITH(NOLOCK)
					) AS KenexaResult
						ON KenexaResult.row_num = 1
						AND cm.CandidateID = KenexaResult.CandidateID --end for Kenexa result visual display		
				ORDER BY ttt.CandidateID

			DROP TABLE #FinalCandidateList

			SET NOCOUNT OFF;
		END
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling		
		 
		IF OBJECT_ID('tempdb..#MergedCandidate') IS NOT NULL
		BEGIN
			DROP TABLE #MergedCandidate
		END 
		
	END CATCH;
END

GO

