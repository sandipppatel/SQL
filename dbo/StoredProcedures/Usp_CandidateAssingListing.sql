


CREATE PROCEDURE [Usp_CandidateAssingListing]
--==============================================================
--Author		: HARESH KYADA.
--Updated On	: 09/02/2016 
--Description	: Search for Candidate Listing for Assign to Requirement...............
/*	
	Parameters	: Exec [Usp_CandidateAssingListing]  
				  @PageNo = 1,
				  @PageSize = 500,
				  --@SearchString = '(".net developer" or "dotnet developer" or ".net programmer" or "dotnet programmer" or ".net architect" or "dotnet architect") and "appli*" and "develop*" and ("asp.net" or "ado.net") and "C#" and SQL and ("java Script" or "javascript" or Ajax) and "test*" and "debug*" and "document*" and "implement*"',
				 @SearchString ='',
				  @ZipCode = '80111',
				  @Miles  = 10,
				  @ResumePostedStart = '2015-01-01',
				  @ResumePostedEnd ='2016-03-30',
				  @RequirementID = 33551
				  
		Exec [Usp_CandidateAssingListing]  
				  @PageNo = 1,
				  @PageSize = 500,
				  @SearchString = '(Windows or Excel or PowerPoint or Access or EERS or PCARD or TIM or Passport or PeopleSoft) and ("Administrative Assistant" or "Admin Assistant" or "executive assistant" or "office assistant" or "admin associate" or "office coordinator" or "admin representative" or "Administrative Coordinator" or "Administrative rep*" or "Administrative clerk" or "Administrative intern" or "Administrative Associate") AND Exelon',
				  @ZipCode = '60064',
				  @Miles  = 10,
				  @ResumePostedStart = '2014-01-01 00:00:00.00',
				  @ResumePostedEnd ='2016-03-30 00:00:00.000',
				  @RequirementID = 33684				  
				  
*/
----==============================================================
 --DECLARE   
	 @PageNo INT = 1
	,@PageSize INT = 20
	,@SearchString VARCHAR(2000) = '""'
	,@ZipCode CHAR(11) = null
	,@Miles INT = 10
	,@ResumePostedStart DATETIME = NULL
	,@ResumePostedEnd DATETIME = NULL
	,@RequirementID int = 0
	,@OrderBy varchar(50)='ProfileUpdatedOn'
	,@SortBy varchar(5)='DESC'
	,@StateIDs varchar(50) = NULL
	,@CandidateFlagStatus INT = 0
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	 
		SET NOCOUNT ON

		DECLARE @FirstRec INT
			,@IsZipCode INT = 0
			,@cmd VARCHAR(MAX)

		DECLARE @OLat float
				,@OLong float

		SELECT @OLat=zm.Latitude
				,@OLong=zm.Longitude 
				FROM RequirementMaster rm
				INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
				INNER JOIN AddressMaster AM WITH (NOLOCK) ON am.AddressID=RL.AddressID
				INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON AM.ZIPCodeID=ZM.ZIPCodeID
				WHERE rm.RequirementID=@RequirementID
 

		SELECT @FirstRec = (@PageNo - 1) * @PageSize

		-- If the GUID is null (first execution) -
		-- The global table is created, otherwise it will be queried only:
		DECLARE @HighLatitude FLOAT
		DECLARE @LowLatitude FLOAT
		DECLARE @HighLongitude FLOAT
		DECLARE @LowLongitude FLOAT
		DECLARE @StartLatitude FLOAT
		DECLARE @StartLongitude FLOAT
		DECLARE @LatitudeRange FLOAT
		DECLARE @LongitudeRange FLOAT

		IF (@ResumePostedStart IS NULL OR @ResumePostedStart = '')
		BEGIN
			--set @ResumePostedEnd=GETDATE()
			SET @ResumePostedStart = CAST('1753-1-1' AS DATETIME)
		END

		IF (@ResumePostedEnd IS NULL OR @ResumePostedEnd = '')
		BEGIN
			SET @ResumePostedEnd = GETDATE()
		END

		IF (@SearchString IS NULL OR @SearchString = '')
		BEGIN
			SET @SearchString = '""'
		END


		IF (@Zipcode <> 0 AND @Zipcode <> '' AND @ZipCode IS NOT NULL)
		BEGIN
			--PRINT @Zipcode
			SET @IsZipCode = 1

			IF (@Miles = '' OR @Miles IS NULL OR @Miles = 0) -----  Add Condition for @Mile is Zero then handle minimum Miles = 5
				SET @Miles = 5

			SELECT top 1 @StartLatitude = Latitude
  				  ,@StartLongitude = Longitude
			FROM Zipcodemaster WITH (NOLOCK)
			WHERE ZipCode = @Zipcode

			SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60)
			SET @LatitudeRange = @Miles / 69.045454545454545454545454545455
			SET @HighLatitude = @StartLatitude + Sqrt(@Miles * @Miles / 4766.8999155991)
			SET @LowLatitude = 2 * @StartLatitude - @HighLatitude
			SET @HighLongitude = (@StartLongitude + Sqrt(@Miles * @Miles / (4784.39411916406 * Cos(2 * @StartLatitude / 114.591559026165) * Cos(2 * @StartLatitude / 114.591559026165))))
			SET @LowLongitude = 2 * @StartLongitude - @HighLongitude

			SET @OLat = @StartLatitude -- If user want to search additional location of the req.  June 21, 2017 - V.S.
			SET @OLong = @StartLongitude -- If user want to search additional location of the req.  June 21, 2017 - V.S.
		END



		  DECLARE @CndIDs TABLE(CandidateID INT) 

		  INSERT INTO @CndIDs(CandidateID)
			 SELECT CRL1.CandidateID FROM CandidateRelocation CRL1 WITH(NOLOCK) WHERE CRL1.StateID IN (Select Data from dbo.Split(@StateIDs,','))
			 UNION 
			 SELECT CRL.CandidateID FROM vw_CandidateBasicDetail CRL WITH(NOLOCK) WHERE
				CRL.StateID IN (Select Data from dbo.Split(@StateIDs,','))
 

 ; WITH CANDI AS (
		SELECT CM.CandidateID
			,CM.FirstName
			,CM.LastName
			,ISNULL(nullif(CONCAT (CM.FirstName,' ',NULLIF(CONCAT (CM.LastName,' '), ' ')), ''), CM.Email) AS CandidateName
			,CM.CandidateAddress
			,CM.Email
			,CR.CreatedDate
			,CSK.CandidateSkills
			,CJT.JobTypes AS JobType
			,isnull(cm.Relocation, 0) AS Relocation
			,isnull(vm.VisaName, '') AS VisaName
			,isnull(ed.TotalYears, 0) AS TotalYears
			,isnull(cs.MinSalary, 0) AS MinSalary
			,isnull(cs.MaxSalary, 0) AS MaxSalary
			,isnull(pt.PayRateTypeText, '') AS PayRateTypeText
			
			,IsHotListed = CASE WHEN (FLAGS.hotlisted>= 1)
										THEN 1 ELSE 0 END
			,IsDNC = CASE WHEN (FLAGS.DNC>= 1)
								THEN 1 ELSE 0 END
			,CM.VerifiedByEmail --------------•	For Task:   Task 1462:Highlight Invalid Emails
			,concat( cm.Latitude, ',',cm.Longitude) as CandidateLoc	
			,concat( @OLat,',',@OLong ) as RequirmentLoc
			,Miles = CAST(dbo.UDF_FindDistanceInMiles(cm.Latitude,cm.Longitude, @OLat , @OLong ) as REAL)
			,cm.ProfileUpdatedOn
		FROM [vw_CandidateBasicDetail] CM WITH (NOLOCK)
		LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
		LEFT JOIN CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = CM.CandidateID
		LEFT JOIN VisaMaster VM WITH (NOLOCK) ON vm.VisaID = cv.VisaID
		LEFT JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID
		LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
		LEFT JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID
		LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON cs.CandidateID = cm.CandidateID
		LEFT JOIN PayRateTypeMaster pt WITH (NOLOCK) ON pt.PayRateTypeID = cs.PayRateTypeID
		LEFT JOIN dbo.vw_CandidateJobTypes CJT WITH (NOLOCK) ON CJT.CandidateID = CM.CandidateID
		LEFT JOIN dbo.vw_CandidateSkills CSK WITH (NOLOCK) ON CSK.CandidateID = CM.CandidateID
		LEFT OUTER JOIN (SELECT CandidateID
								,Sum(case when cfg.Flagid=5 then 1 else 0 end) hotlisted
								,Sum(case when cfg.Flagid=14 then  1 else 0 end) DNC
								 FROM CandidateFlag cfg WITH (NOLOCK)
                                      WHERE  cfg.FlagID IN( 5,14) 
									  GROUP BY cfg.CandidateID
						) FLAGS on FLAGS.CandidateID=cm.CandidateID
		LEFT OUTER JOIN [CandidatePortal] CP WITH (NOLOCK) ON CM.CandidateID = CP.CandidateID 
 		WHERE 
			(	(
				(@StateIDs <> '' AND @StateIDs IS NOT NULL) 
				AND Exists  (
				    SELECT 1 FROM @CndIDs WHERE CandidateID = CM.CandidateID
					)
				)
			OR
				((@StateIDs = '' OR @StateIDs IS NULL) AND 1 = 1)
			)
			AND NOT EXISTS (
				SELECT CandidateID
				FROM vw_HiredCandidateList a
				WHERE a.CandidateID = CM.CandidateID
				)
			AND NOT EXISTS (
						SELECT CandidateID
						FROM [vw_FlagCandidateList] a1
						WHERE a1.CandidateID = CM.CandidateID
						)
		 
			AND	NOT EXISTS(
				select CandidateID from EmailToCandidateTxn etc with(nolock) 
					INNER JOIN EmailToCandidate et with(nolock) 
						on etc.EmailToCandidateID=et.EmailToCandidateID 
				 where et.RequirementID=@RequirementID  and etc.CandidateID = Cr.CandidateID 
						and et.EmailSentTypeID=2 -- marketing note email
				)	
			AND 
				(
					
					(
					(	
						@SearchString IS NULL
						OR @SearchString = '""'
					)
						AND (1 = 1)
				   )
				   or	
					(
						@SearchString IS NOT NULL
						AND @SearchString <> '""'						
					AND CONTAINS (CR.ResumeContent,@SearchString)
					)
				 
				)
			AND ISNULL(CR.CreatedDate, CP.CreatedDate) BETWEEN @ResumePostedStart
				AND @ResumePostedEnd
			AND (
				(
					(
						CM.Longitude BETWEEN @LowLongitude
							AND @HighLongitude
						AND CM.Latitude BETWEEN @LowLatitude
							AND @HighLatitude
						)
					AND @IsZipCode = 1
					)
				OR (
					@IsZipCode = 0
					AND 1 = 1
					)
				)				
 
			AND  
			(((@CandidateFlagStatus IS NULL OR @CandidateFlagStatus = 0 ) AND 1=1)
					OR
					(@CandidateFlagStatus IS NOT NULL AND @CandidateFlagStatus NOT IN (17)
							AND EXISTS (SELECT 1 FROM CandidatePortal CPOR WHERE CM.CandidateID= CPOR.CandidateID AND CPOR.PortalNameID = @CandidateFlagStatus) )
					OR
					(@CandidateFlagStatus IS NOT NULL AND @CandidateFlagStatus = 10
							AND CM.IsRAR = 1  )
				) 
			) 
		SELECT CandidateID
				--,FirstName
				--,LastName
				,CandidateName
				,Email
				,CreatedDate
				,CandidateSkills
				,JobType
				,Relocation
				,VisaName
				,TotalYears
				,MinSalary
				,MaxSalary
				,PayRateTypeText
				,(COUNT(1) OVER ()) AS TotalCount
				,IsHotListed
				,IsDNC
				,VerifiedByEmail
				,CandidateLoc
				,RequirmentLoc
				,Miles
				,ProfileUpdatedOn as ProfileupdatedDate
		FROM CANDI
		 WHERE (((@Miles = '' OR @Miles IS NULL OR @Miles = 0) AND 1=1) OR 
			( @Miles > 0 AND (CAST(Miles as numeric) <=  CAST(@Miles as numeric))))
		ORDER BY 
		CASE 
				WHEN @OrderBy = 'Email'
					AND @SortBy = 'ASC'
					THEN Email
				END ASC
			,CASE 
				WHEN @OrderBy = 'Email'
					AND @SortBy = 'DESC'
					THEN Email
				END DESC
			,CASE 
				WHEN @OrderBy = 'FirstName'
					AND @SortBy = 'ASC'
					THEN FirstName
				END ASC
			,CASE 
				WHEN @OrderBy = 'FirstName'
					AND @SortBy = 'DESC'
					THEN FirstName
				END DESC
			,CASE 
				WHEN @OrderBy = 'LastName'
					AND @SortBy = 'ASC'
					THEN LastName
				END ASC
			,CASE 
				WHEN @OrderBy = 'LastName'
					AND @SortBy = 'DESC'
					THEN LastName
				END DESC
			,CASE 
				WHEN @OrderBy = 'ProfileUpdatedOn'
					AND @SortBy = 'ASC'
					THEN ProfileUpdatedOn
				END ASC
			,CASE 
				WHEN @OrderBy = 'ProfileUpdatedOn'
					AND @SortBy = 'DESC'
					THEN ProfileUpdatedOn
				END DESC
			,CASE 
				WHEN @OrderBy = 'Miles'
					AND @SortBy = 'ASC'
					THEN Miles
				END ASC
			,CASE 
				WHEN @OrderBy = 'Miles'
					AND @SortBy = 'DESC'
					THEN Miles			
				END DESC 
		OFFSET @FirstRec Rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
					
	


	SET NOCOUNT OFF
		
	END TRY
	BEGIN CATCH
		if (@@ERROR <> 0 )
		EXEC uspErrorHandling
	END CATCH;
END

GO

