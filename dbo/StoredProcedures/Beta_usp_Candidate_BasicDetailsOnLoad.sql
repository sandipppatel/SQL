CREATE PROCEDURE [Beta_usp_Candidate_BasicDetailsOnLoad]
  --==========================================
  --	Author		: Haresh Kyada
  --	Updated On	: 03/01/2018
  --	Description	: Fetch Basic Details for Candidate...
  --	Parameters	: 
  --------==================================================================
  --DECLARE	
      @PageNo INT				 = 1
  	,@PageSize INT				 = 20 
  	,@SearchString VARCHAR(2000)	 = '""'---sherifshakir@live.com'
  	,@ZipCode VARCHAR(20)		 = null
  	,@Miles INT				 = 0
  	,@States VARCHAR(500)		 = NULL
  	,@PortalID INT				 = NULL
  	,@FlagID INT				 = NULL
  	,@ResumePostedStart DATETIME	 = NULL
  	,@ResumePostedEnd DATETIME	 = NULL
  	,@MinSalary DECIMAL(9,2)		 = NULL
  	,@MaxSalary DECIMAL(9,2)		 = NULL
  	,@Experiences VARCHAR(20)	 = NULL
  	,@IsRecentlySub BIT			 = 0
  	,@IsHired BIT				 = 0
  	,@IsTSC BIT				 = 0  -------IsRAR 
  	,@UserID INT				 = 0
  	,@CompanyID TINYINT			 = 1
  	,@OrderBy VARCHAR(50)		 = 'ProfileUpdatedOn'
  	,@SortBy VARCHAR(5)			 = 'DESC'
	,@ZIPCodeID INT=0
  	
  AS
  BEGIN
  	BEGIN TRY
  		BEGIN
  			SET NOCOUNT ON;
  
  			DECLARE @FirstRec INT, @Count INT  = 0;
  			SELECT @FirstRec = (@PageNo - 1) * @PageSize
  				SELECT  @Count = Count(1)  FROM CandidateMaster CM WITH(NOLOCK)
					WHERE NOT EXISTS(Select 1 from Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID 
  						   )
  				    AND  NOT EXISTS(Select 1 from CandidateFlag CF WITH (NOLOCK)  
  						    WHERE CF.FlagID IN (8,11,14) AND CF.CandidateID=CM.CandidateID)
					AND CM.CompanyID=@CompanyID

  			SELECT  CM.CandidateID
  				,ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),ISNULL(Email,'cm'))AS CandidateName				
  				,AM.ZIPCode
  				,AM.MainAddress
  				,CM.Email
				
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
  				,ed.TotalYears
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
  						WHERE CRL.CandidateID = CM.CandidateID
  						FOR XML PATH ('')),1,2,'')
  				,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL 
  					LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID 
  						WHERE CRL.CandidateID = CM.CandidateID
  						FOR XML PATH ('')),1,2,'')

  				--,Null AS TestName
  				--,NULL AS QuestionsCorrect
  				--,NULL AS ElapsedTime
  				--,NULL AS PercentCorrect
  				--,NULL AS PercentileRanking
  				--,NULL AS GlobalAverage
  				--,Count(1) Over() 
				, @Count AS TotalCount 
  				FROM CandidateMaster CM WITH (NOLOCK) 
  				LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
  				LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID				
  				LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.addressID = CCT.addressID
  				
  				LEFT JOIN CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = CM.CandidateID
  				LEFT JOIN VisaMaster VM WITH (NOLOCK) ON vm.VisaID = cv.VisaID
  				LEFT JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID
  				LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
  				LEFT JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID
  				LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON cs.CandidateID = cm.CandidateID
  				LEFT JOIN dbo.Beta_vw_CandidateJobTypes CJT WITH (NOLOCK) ON CJT.CandidateID = CM.CandidateID
  				LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)
  					ON CF.CandidateID = cm.CandidateID
  				LEFT OUTER JOIN ( SELECT s.CandidateID ,COUNT(1) AS SubmissionHistory
  						FROM Selection S WITH (NOLOCK)
  							INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
  						WHERE ms.ActionTaken>=3
  						GROUP BY s.CandidateID
  					) AS cand ON cand.CandidateID = CM.CandidateID
  				LEFT JOIN (SELECT CandidateID
  							,SUM(CASE WHEN cfg.Flagid=5 THEN 1 ELSE 0 END) IsHotListed
  							,SUM(CASE WHEN cfg.Flagid=14 THEN  1 ELSE 0 END) IsDNC
							,SUM(CASE WHEN cfg.Flagid=25 THEN  1 ELSE 0 END) IsTalentShowcase
  						FROM CandidateFlag cfg WITH (NOLOCK)
                          WHERE  cfg.FlagID IN(5,14,25) 
  						GROUP BY cfg.CandidateID
  						) FLAGS on FLAGS.CandidateID=cm.CandidateID
  				--LEFT OUTER JOIN (	--addedd for Kenexa result visual display				
  				--	SELECT CandidateID, TestName,QuestionsCorrect,ElapsedTime,PercentCorrect,PercentileRanking,GlobalAverage
  				--	 ,ROW_NUMBER() OVER (PARTITION BY CandidateID ORDER BY TestDate DESC) AS row_num
  				--		FROM CandidateTestResult WITH(NOLOCK)
  				--	) AS KenexaResult
  				--		ON KenexaResult.row_num = 1
  				--		AND cm.CandidateID = KenexaResult.CandidateID --end for Kenexa result visual display	
			WHERE NOT EXISTS(Select 1 from Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID 
  						   )
  					   AND  NOT EXISTS(Select 1 from CandidateFlag CF WITH (NOLOCK)  
  						    WHERE CF.FlagID IN (8,11,14) AND CF.CandidateID=CM.CandidateID)
					AND CM.CompanyID=@CompanyID
					AND CM.CreatedDate > DATEADD(MONTH,-3,Getdate())

  				ORDER BY CM.CandidateID DESC
  						OFFSET @FirstRec Rows
  						FETCH NEXT @PageSize Rows ONLY
  						OPTION (RECOMPILE);
   	 
  
  			SET NOCOUNT OFF;
  
  		END
  	END TRY
  
  	BEGIN CATCH
  		EXEC uspErrorHandling
  	END CATCH;
  END

GO

