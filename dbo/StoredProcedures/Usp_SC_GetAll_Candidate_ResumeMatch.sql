
CREATE PROCEDURE [Usp_SC_GetAll_Candidate_ResumeMatch]
-----------------------------------------------------------
-- Created By  : Suchit Khunt
-- Replica [Usp_GetAll_Candidate_ResumeMatch]
-- Created On  : 04-03-2022
-- Description : To get req matching candidates using AI
-- EXEC Usp_SC_GetAll_Candidate_ResumeMatch 1, 20, 1559, 1, 'Score', 'DESC', 1, null
-----------------------------------------------------------
--DECLARE
@PageNo INT= 1
,@PageSize INT= 20 
,@RequirementID INT= 0
,@CompanyID INT= 1
,@OrderBy VARCHAR(50)		 = 'Score'
,@SortBy VARCHAR(5)			 = 'DESC',
@RequirementSourceID	INT			= 1, 
@MinScore				DECIMAL(5,2)= NULL
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		DECLARE @FirstRec INT
		SELECT @FirstRec = (@PageNo - 1) * @PageSize
		
		DECLARE @OLat FLOAT,@OLong FLOAT,@IsRemote BIT, @StartLatitude FLOAT, @StartLongitude FLOAT	
		,@ZipCode Varchar(20)

		SELECT
			@OLat = ZM.Latitude
		   ,@OLong = ZM.Longitude
		FROM RequirementMaster rm WITH (NOLOCK)
		INNER JOIN RequirementLocation RL WITH (NOLOCK)
			ON RL.RequirementID = rm.RequirementID
		INNER JOIN AddressMaster AM WITH (NOLOCK)
			ON AM.AddressID = RL.AddressID
		INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK)
			ON AM.ZIPCodeID = ZM.ZIPCodeID
		WHERE rm.RequirementID = @RequirementID;
		DECLARE @GEO1 GEOGRAPHY;

			
			SELECT @StartLatitude = Latitude,@StartLongitude = Longitude
						FROM Zipcodemaster WITH (NOLOCK)
						WHERE ZipCode = @ZipCode 
																
					IF @OLat IS NOT NULL
						AND @OLong IS NOT NULL
					BEGIN
						SET @GEO1 = GEOGRAPHY::Point(@OLat, @OLong, 4326);
					END
				
				;WITH CTE AS( 
						 SELECT DISTINCT canM.CandidateID,
                             canM.CompanyID,
                             ISNULL(NULLIF(CONCAT(canM.FirstName,' ',NULLIF(CONCAT(canM.LastName,' '),' ')),''),ISNULL(canM.Email,'cm'))AS CandidateName				
							 ,AM.ZIPCode
							 ,AM.MainAddress
							 ,canM.Email
							 ,canM.Home
							 ,canM.Mobile				
							 ,canM.Work				
							 ,CanM.CreatedDate,
                             canM.ProfileUpdatedOn,
							 CSK.CandidateSkills,
                             cand.SubmissionHistory,                             
                             canM.VerifiedByEmail, --------------•	For Task:   Task 1462:Highlight Invalid Emails
                             PreferredCity = STUFF(
                                                  (
                                                      SELECT ', '+ RCityM.CityName
                                                      FROM CandidateRelocation CRL
                                                           INNER JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID
                                                      WHERE CRL.CandidateID = canM.CandidateID
                                                      FOR XML PATH('')
                                                  ), 1, 2, ''),
                             PreferredState = STUFF(
                                                   (
                                                       SELECT ', '+ RSM.StateName
                                                       FROM CandidateRelocation CRL
                                                           INNER JOIN StateMaster RSM WITH (NOLOCK) ON RSM.StateID = CRL.StateID
                                                       WHERE CRL.CandidateID = canM.CandidateID
                                                       FOR XML PATH('')
                                                   ), 1, 2, ''),
                             Company.CompanyName,
                      (
                          SELECT ISNULL(STUFF(
                                             (
                                                 SELECT ','+ CandidateTypeText
                                                 
FROM CandidateTypeMaster CTT WITH (NOLOCK)
                                                 WHERE Exists
                                                 (
                                                     SELECT 1
                                                     FROM CandidateTypeTxn c WITH (NOLOCK)
                                                     WHERE c.CandidateID = canM.CandidateID AND CTT.CandidateTypeId = c.CandidateTypeId
                                                 )
                                                 ORDER BY ctt.CandidateTypeId
                                                 FOR XML PATH('')
                                             ), 1, 1, ''), '-')
                      ) AS CandidateType,
                      (
                          SELECT ISNULL(STUFF(
                                             (
                                                 SELECT DISTINCT ',' +  LTRIM(RTRIM(str(CandidateTypeId)))
                                                 FROM CandidateTypeTxn CTT1 WITH (NOLOCK)
                                                     WHERE CTT1.CandidateID = 11316 
                                                 FOR XML PATH('')
                                             ), 1, 1, ''), 0)
                      ) AS CandidateTypeIds,
                             CASE
                                 WHEN EXISTS
								  (
									  SELECT 1
									  FROM EmailNotificationToUser ENU WITH (NOLOCK)
									  WHERE CandidateID = canM.CandidateID
											AND EmailTo IS NOT NULL
											AND EmailBody IS NOT NULL
											AND EmailSubject IS NOT NULL
											AND EmailSentTypeID IS NOT NULL
											AND CandidateID IS NOT NULL
											AND CAST(SentDate AS DATE) = CAST(GETDATE() AS DATE)
								  )
                                 THEN 1
                                 ELSE 0
                             END AS IfSendVerification,

                             RCreate =
								  (
									  SELECT TOP 1 CreatedDate
									  FROM CandidateResume WITH (NOLOCK)
									  WHERE CandidateID = canM.CandidateID
									  ORDER BY CreatedDate DESC
								  ),
							 CanM.FirstName,
                             AM.CityID,
                             AM.StateID,
                             AM.CityName,
                             AM.StateName,
								  (
									  SELECT ISNULL(STUFF(
														 (
															 SELECT ', '+DisplayUserName
															 FROM UserMaster U WITH (NOLOCK)
															 WHERE U.UserID IN
															 (
																 SELECT UserID
																 FROM CandidateAssignTxn WITH (NOLOCK)
																 WHERE CandidateID = canM.CandidateID
																 UNION
																 SELECT AssignedJobCoach
																 FROM CandidateMaster WITH (NOLOCK)
																 WHERE CandidateID = canM.CandidateID
															 )
															 ORDER BY UserID
															 FOR XML PATH('')
														 ), 1, 1, ''), '-')
								  ) AS JobCoaches,													  
						canM.CandidateCode,
						CJT.JobTypes	
				,Rmatch.Score
				,CASE
					WHEN @OLat IS NOT NULL THEN ROUND((@GEO1.STDistance(GEOGRAPHY::Point(ISNULL(AM.Latitude, 0), ISNULL(AM.Longitude, 0), 4326))) / 1609.344, 2)
					ELSE 0
					END AS Miles
				,CONCAT(str(AM.Latitude), ',', str(AM.Longitude)) AS CandidateLoc
				,CONCAT(@OLat, ',', @OLong) AS RequirmentLoc
				,ISNULL(canM.Relocation,0) AS Relocation
				,vm.VisaName
				,ed.TotalYears
				,cs.MinSalary
				,cs.MaxSalary				
				FROM ResumeMatch Rmatch WITH(NOLOCK) 
				--INNER JOIN vw_CandidateBasicDetail CM WITH (NOLOCK) ON Rmatch.CandidateID=CM.CandidateID
				INNER JOIN CandidateMaster canM WITH (NOLOCK) ON canM.CandidateID = Rmatch.CandidateID
                LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = canM.CandidateID
                INNER JOIN CompanyMaster Company WITH (NOLOCK)
 ON Company.CompanyID = canM.CompanyID 
                LEFT JOIN dbo.vw_CandidateJobTypes CJT WITH (NOLOCK) ON CJT.CandidateID = canM.CandidateID
				LEFT JOIN dbo.vw_CandidateSkills CSK WITH (NOLOCK) ON CSK.CandidateID = canM.CandidateID
				LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON canM.CandidateID = CCT.candidateID				
				LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.addressID = CCT.addressID				
				LEFT JOIN CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = canM.CandidateID
				LEFT JOIN VisaMaster VM WITH (NOLOCK) ON vm.VisaID = cv.VisaID
				LEFT JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID
				LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
				LEFT JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID
				LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON cs.CandidateID = canM.CandidateID
				LEFT OUTER JOIN ( SELECT s.CandidateID ,COUNT(1) AS SubmissionHistory
						FROM Selection S WITH (NOLOCK)
							INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
						WHERE ms.ActionTaken>=3
						GROUP BY s.CandidateID
					) AS cand ON cand.CandidateID = canM.CandidateID
				LEFT JOIN
                      (
                          SELECT DISTINCT
                                 CandidateID,
                                 SUM(CASE
                                         WHEN cfg.Flagid = 5
                                         THEN 1
                                         ELSE 0
                                     END) hotlisted,
                                 SUM(CASE
                                         WHEN cfg.Flagid = 9
                                         THEN 1
                                         ELSE 0
                                     END) DNC,
                                 SUM(CASE
                                         WHEN cfg.Flagid = 8
                                         THEN 1
                                         ELSE 0
                                     END) UnSubscribe,
                                 SUM(CASE
                                         WHEN cfg.Flagid = 10
                                         THEN 1
                                         ELSE 0
                                     END) Nothireable
                          FROM CandidateFlag cfg WITH (NOLOCK)
                          WHERE cfg.FlagID IN(5, 8, 9, 10)
                          GROUP BY cfg.CandidateID
                      ) FLAGS ON FLAGS.CandidateID = canM.CandidateID
				
				WHERE Rmatch.RequirementID=@RequirementID 
				AND ((@RequirementSourceID IS NOT NULL AND Rmatch.RequirementSourceID = @RequirementSourceID )
					OR RMatch.RequirementSourceID = 1)
				AND ((@MinScore IS NOT NULL AND @MinScore > 0 AND Rmatch.Score >= @MinScore) OR 1=1)
      )
				SELECT *, COUNT(0) OVER() AS TotalCount FROM CTE
				ORDER BY 				
						CASE WHEN @OrderBy = 'Email' and @SortBy='ASC' THEN Email
							END ASC,
						CASE WHEN @OrderBy = 'Email' and @SortBy='DESC' THEN Email
							END DESC, 
						CASE WHEN @OrderBy = 'FirstName' and @SortBy='ASC'  THEN FirstName
							END ASC,
						CASE WHEN @OrderBy = 'FirstName' and @SortBy='DESC' THEN FirstName
							END DESC,
					    CASE WHEN @OrderBy = 'CandidateID' and @SortBy='ASC'  THEN CandidateID
						     END DESC,
					    CASE WHEN @OrderBy = 'CandidateID' and @SortBy='DESC' THEN CandidateID
						     END DESC,
						CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='ASC'  THEN ProfileUpdatedOn
						     END ASC,
						CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='DESC' THEN ProfileUpdatedOn
						     END DESC,
						CASE WHEN @OrderBy = 'Score' and @SortBy='ASC'  THEN Score
						     END ASC,
						CASE WHEN @OrderBy = 'Score' and @SortBy='DESC' THEN Score
						     END DESC						
				OFFSET @FirstRec Rows

				FETCH NEXT @PageSize Rows ONLY
				OPTION (RECOMPILE);		
		 
			SET NOCOUNT OFF;
	END TRY
	
	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

