
CREATE PROCEDURE [Usp_Candidate_GetAll_Sourcevets]
	/*
Author		: Haresh Kyada
Updated On	: 02/06/2017
Description	: Search the sourcevets candidate
Parameters	: Exec [Usp_Candidate_GetAll_Sourcevets]  
			  @PageNo = 1,
			  @PageSize = 50,
			  @FirstName=''
			  ,@LastName=''
			  ,@Email=''
			  ,@ContactNumber=''
			  ,@SearchString = '',
			  @ZipCode = '',
			  @Miles  = 0,
			  @StateIDs = '' --with or consition in zipcode 

*/
  	 @PageNo INT = 1
	,@PageSize INT = 20 
	,@FirstName VARCHAR(50)=NULL
	,@LastName VARCHAR(50)=NULL
	,@Email VARCHAR(255)=NULL
	,@ContactNumber VARCHAR(15)=NULL
	,@SearchString VARCHAR(1200) = NULL
	,@ZipCode CHAR(11) = NULL
	,@Miles INT = 0
	,@StateIDs varchar(50) = NULL
	,@OrderBy VARCHAR(50) = 'FirstName'
	,@SortBy VARCHAR(5) = 'ASC'
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		-- Determine the first record and last record 
			DECLARE @FirstRec INT
			,@IsZipCode INT = 0
			,@cmd VARCHAR(MAX)

		SELECT @FirstRec = (@PageNo - 1) * @PageSize
		
		DECLARE @HighLatitude FLOAT
		DECLARE @LowLatitude FLOAT
		DECLARE @HighLongitude FLOAT
		DECLARE @LowLongitude FLOAT
		DECLARE @StartLatitude FLOAT
		DECLARE @StartLongitude FLOAT
		DECLARE @LatitudeRange FLOAT
		DECLARE @LongitudeRange FLOAT

		--CREATE TABLE #CandidateResult(CandidateID int)
		--CREATE TABLE #NotInclde(CandidateID int)
		CREATE TABLE #FinalResult(CandidateID int,rownum int)
		CREATE TABLE #SourceVets(CandidateID int)
		
		CREATE NONCLUSTERED INDEX IX_FinalResult_CandidateID ON  #FinalResult
		(
			CandidateID DESC
		)
		CREATE NONCLUSTERED INDEX IX_SourceVets_CandidateID ON  #SourceVets
		(
			CandidateID DESC
		)

		--find only Sourcevets
		INSERT INTO #SourceVets 	
		SELECT CandidateID FROM CandidatePortal  CP WITH(NOLOCK)									
			WHERE CP.PortalNameID = 12
		
		DELETE FROM #SourceVets WHERE CandidateID IN(
			SELECT CandidateID FROM vw_HiredCandidateList CM WITH(NOLOCK) 
			--UNION
			--SELECT CandidateID FROM [vw_FlagCandidateList] a1
			)
			
		--EITHER ZIPCODE OR MULTIPLE STATE
		DECLARE @MAX INT=1			
		IF (@Zipcode <> '' AND @ZipCode IS NOT NULL)
			BEGIN
				IF (@Miles = '' OR @Miles IS NULL OR @Miles = 0) -----  Add Condition for @Mile is Zero then handle minimum Miles = 5
					BEGIN
						SET @Miles = 5
					END
			
				SELECT @StartLatitude = Latitude
  					  ,@StartLongitude = Longitude
				FROM Zipcodemaster WITH (NOLOCK)
				WHERE ZipCode = @Zipcode
				SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60)
				SET @LatitudeRange = @Miles / 69.045454545454545454545454545455
				SET @HighLatitude = @StartLatitude + Sqrt(@Miles * @Miles / 4766.8999155991)
				SET @LowLatitude = 2 * @StartLatitude - @HighLatitude
				SET @HighLongitude = (@StartLongitude + Sqrt(@Miles * @Miles / (4784.39411916406 * Cos(2 * @StartLatitude / 114.591559026165) * Cos(2 * @StartLatitude / 114.591559026165))))
				SET @LowLongitude = 2 * @StartLongitude - @HighLongitude			

				INSERT INTO #SourceVets
					SELECT CM.CandidateID FROM vw_CandidateBasicDetail CM
						INNER JOIN #SourceVets SV ON SV.CandidateID=CM.CandidateID
						WHERE CM.Longitude BETWEEN 
								@LowLongitude AND @HighLongitude 
							AND CM.Latitude BETWEEN 
								@LowLatitude AND @HighLatitude
				SET @MAX=@MAX+1
			END
		ELSE
			BEGIN
				IF (@StateIDs <> '' AND @StateIDs IS NOT NULL)
					BEGIN
						INSERT INTO #SourceVets
								SELECT CRL.CandidateID FROM CandidateRelocation CRL WITH(NOLOCK)
									INNER JOIN #SourceVets SV ON SV.CandidateID=CRL.CandidateID
								WHERE CRL.StateID IN (Select Data from dbo.Split(@StateIDs,','))									
							UNION 
								SELECT CRL.CandidateID FROM vw_CandidateBasicDetail CRL WITH(NOLOCK) 
									INNER JOIN #SourceVets SV ON SV.CandidateID=CRL.CandidateID
								WHERE CRL.StateID IN (Select Data from dbo.Split(@StateIDs,','))									
						SET @MAX=@MAX+1
					END
			END
		--FIRST NAME
		IF (@FirstName <> '' and @FirstName is not null)
			BEGIN 
				INSERT INTO #SourceVets
					SELECT CM.CandidateID FROM CandidateMaster CM WITH (NOLOCK)
						INNER JOIN (SELECT CandidateID from #SourceVets ss
							GROUP BY CandidateID
								HAVING COUNT(0)>=@MAX )SV ON SV.CandidateID=CM.CandidateID
					WHERE CONTAINS(FirstName,@FirstName)
				SET @MAX=@MAX+1
			END
		
		--LAST NAME
		IF (@LastName <> '' and @LastName is not null)
			BEGIN 
				INSERT INTO #SourceVets
					SELECT CM.CandidateID FROM CandidateMaster CM WITH (NOLOCK)
						INNER JOIN (SELECT CandidateID from #SourceVets ss
							GROUP BY CandidateID
								HAVING COUNT(0)>=@MAX )SV ON SV.CandidateID=CM.CandidateID
					Where Contains(LastName,@LastName)	
				SET @MAX=@MAX+1					
			END
		
		--EMAIL
		IF (@Email <> '' AND @Email IS NOT NULL)
			BEGIN 
				
				 INSERT INTO #SourceVets
					SELECT CM.CandidateID FROM CandidateMaster CM WITH (NOLOCK) 
						INNER JOIN (SELECT CandidateID from #SourceVets ss
							GROUP BY CandidateID
								HAVING COUNT(0)>=@MAX )SV ON SV.CandidateID=CM.CandidateID
					WHERE CONTAINS(Email,@Email)						
				UNION 
					SELECT DISTINCT CAE.CandidateID FROM CandidateAdditionalEmail CAE WITH (NOLOCK) 
						INNER JOIN (SELECT CandidateID from #SourceVets ss
							GROUP BY CandidateID
								HAVING COUNT(0)>=@MAX )SV ON SV.CandidateID=CAE.CandidateID
					WHERE CONTAINS(AdditionalEmail, @Email)		 						
				SET @MAX=@MAX+1
			END
		
		--CONTACT NUMBER
		IF (@ContactNumber IS NOT NULL and @ContactNumber <> '')
			BEGIN
				INSERT  INTO #SourceVets
					SELECT  CM.CandidateID FROM  CandidateMaster CM WITH (NOLOCK) 
						INNER JOIN (SELECT CandidateID from #SourceVets ss
							GROUP BY CandidateID
								HAVING COUNT(0)>=@MAX )SV ON SV.CandidateID=CM.CandidateID
					WHERE CONTAINS((Home,Mobile,Fax,Work,WorkExt), @ContactNumber)
				SET @MAX=@MAX+1	
			END
		
		--SEARCH STRING 
		IF (@SearchString IS NOT NULL AND @SearchString <> '' )
			BEGIN
				
				INSERT  INTO #SourceVets			
				SELECT CR.CandidateID FROM CandidateResume CR WITH(NOLOCK) 
						INNER JOIN (SELECT CandidateID from #SourceVets ss
							GROUP BY CandidateID
								HAVING COUNT(0)>=@MAX )SV ON SV.CandidateID=CR.CandidateID
					WHERE CONTAINS (CR.ResumeContent,@SearchString) 
									
				UNION 
					SELECT CMM.CandidateID FROM CandidateMaster CMM WITH(NOLOCK) 
							INNER JOIN (SELECT CandidateID from #SourceVets ss
								GROUP BY CandidateID
									HAVING COUNT(0)>=@MAX )SV ON SV.CandidateID=CMM.CandidateID
						WHERE CONTAINS((CMM.FirstName,LastName, CMM.Email, CMM.Mobile, CMM.Work, CMM.Fax),@SearchString ) 	
							
				UNION 
					SELECT CM.CandidateID
						FROM CandidateMaster CM WITH (NOLOCK) 
							INNER JOIN CandidateResume CR 
								ON CR.CandidateID=CM.CandidateID
							INNER JOIN ResumeSkills RS WITH (NOLOCK)
								ON RS.ResumeID=CR.ResumeID
							INNER JOIN SkillDetail SD WITH (NOLOCK)
								ON SD.SkillsID=RS.SkillsID
							INNER JOIN SkillMaster SM WITH (NOLOCK)
								ON SM.SkillID=SD.SkillID
							INNER JOIN (SELECT CandidateID from #SourceVets ss
								GROUP BY CandidateID
									HAVING COUNT(0)>=@MAX )SV ON SV.CandidateID=CM.CandidateID
							WHERE CONTAINS (SM.SkillName,@SearchString)
								
		 
				 
				SET @MAX=@MAX+1
			END
		--ROW NUMBER OVER CANDIDATE REMOVE DUPLICATE 
		;WITH CTE AS(
			SELECT CandidateID,ROW_NUMBER() OVER(PARTITION BY CandidateID  ORDER BY CandidateID) RN
				FROM #SourceVets 
		 )
		INSERT INTO #FinalResult
			SELECT CandidateID,RN FROM cte
			WHERE RN = @MAX
	
	
		SELECT  CM.CandidateID
				,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName
				,coalesce(CityM.CityName +',','')+ coalesce(SM.StateShortName +',','')   + isnull(ZM.ZIPCode, '') AS CandidateAddress
				,CM.Email
				,CM.Home
				,CM.Mobile
				,CM.Fax
				,CM.Work
				,CM.WorkExt
				,CR.CreatedDate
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
				,IsHotListed = CASE WHEN (FLAGS.hotlisted>= 1)
									THEN 1 ELSE 0 END
				,IsDNC = CASE WHEN (FLAGS.DNC>= 1)
									THEN 1 ELSE 0 END
				,CM.VerifiedByEmail
				,PreferredCity = STUFF((SELECT ', ' + RCityM.CityName FROM CandidateRelocation CRL 
											LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID
											WHERE CRL.CandidateID = tt.CandidateID
											FOR XML PATH ('')),1,2,'')
				,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL 
											LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID 
											WHERE CRL.CandidateID = tt.CandidateID
											FOR XML PATH ('')),1,2,'')
				,COUNT(tt.CandidateID) OVER () TotalCount
				,CM.ProfileUpdatedOn as ProfileupdatedDate
				FROM #FinalResult tt inner join CandidateMaster CM WITH (NOLOCK) on cm.CandidateID=tt.CandidateID
				LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
				LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID				
				LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.addressID = CCT.addressID
				LEFT JOIN Zipcodemaster ZM WITH (NOLOCK) ON AM.ZipCodeID = ZM.zipcodeID
				LEFT JOIN CityMaster CityM WITH (NOLOCK) ON CityM.CityID = ZM.CityID
				LEFT JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CityM.StateID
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
				ORDER BY 				
						CASE WHEN @OrderBy = 'Email' and @SortBy='ASC' THEN Email
							END ASC,
						CASE WHEN @OrderBy = 'Email' and @SortBy='DESC' THEN Email
							END DESC, 
						CASE WHEN @OrderBy = 'FirstName' and @SortBy='ASC'  THEN FirstName
							END ASC,
						CASE WHEN @OrderBy = 'FirstName' and @SortBy='DESC' THEN FirstName
							END DESC,
					    CASE WHEN @OrderBy = 'CandidateID' and @SortBy='ASC'  THEN CAST(ISNULL(CM.ProfileUpdatedOn,CM.CreatedDate) AS DATETIME)
						     END DESC,
					    CASE WHEN @OrderBy = 'CandidateID' and @SortBy='DESC' THEN CAST(ISNULL(CM.ProfileUpdatedOn,CM.CreatedDate) AS DATETIME)
						     END DESC
					OFFSET @FirstRec Rows
					FETCH NEXT @PageSize Rows ONLY
					OPTION (RECOMPILE);
		
		
		DROP TABLE #FinalResult
		DROP TABLE #SourceVets
		--DROP TABLE #CandidateResult 
		--DROP TABLE #NotInclde  

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		IF (@@ERROR <> 0)
			EXEC uspErrorHandling
	END CATCH;
END

GO

