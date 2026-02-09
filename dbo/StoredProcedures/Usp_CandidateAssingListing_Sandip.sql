

CREATE PROCEDURE [Usp_CandidateAssingListing_Sandip]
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
				  @ResumePostedStart = NULL,
				  @ResumePostedEnd =NULL,
				  @RequirementID = 33551
				  
Exec [Usp_CandidateAssingListing]  
				  @PageNo = 1,
				  @PageSize = 500,
				  --@SearchString = '(Windows or Excel or PowerPoint or Access or EERS or PCARD or TIM or Passport or PeopleSoft) and ("Administrative Assistant" or "Admin Assistant" or "executive assistant" or "office assistant" or "admin associate" or "office coordinator" or "admin representative" or "Administrative Coordinator" or "Administrative rep*" or "Administrative clerk" or "Administrative intern" or "Administrative Associate") AND Exelon',
				  @SearchString ='',
				  @ZipCode = '21202',
				  @Miles  = 15,
				  @ResumePostedStart = NULL,
				  @ResumePostedEnd =NULL,
				  @RequirementID = 33687
				  				  
				  
				  
*/
--==============================================================
--declare	 
	@PageNo INT = 1
	,@PageSize INT = 20
	,@SearchString VARCHAR(2000) = NULL
	,@ZipCode CHAR(11) = NULL
	,@Miles INT = 0
	,@ResumePostedStart DATETIME = NULL
	,@ResumePostedEnd DATETIME = NULL
	,@RequirementID int = 0
	,@OrderBy varchar(50)='CandidateID'
	,@SortBy varchar(5)='DESC'
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	 
		SET NOCOUNT ON

		DECLARE @FirstRec INT
			,@IsZipCode INT = 0
			,@cmd VARCHAR(MAX), @SearchByDate int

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
				--set @ResumePostedStart=cast('1753-1-1' as datetime) 
		END

		----------------------------    Temp Table for Searching CAndidateID based on Given Start DAte to End Date......................
		IF OBJECT_ID('tempdb..#CandidateGetByDate') IS NOT NULL
		BEGIN
			DROP TABLE #CandidateGetByDate
		END
		
		CREATE TABLE #CandidateGetByDate (CANDIDATEID int)
					
		IF @ResumePostedStart <> CAST('1753-1-1' AS DATETIME)
			BEGIN
				--select 'With date'
				INSERT INTO #CandidateGetByDate(CANDIDATEID)
				Select CM.CandidateID FROM CandidateMaster CM WITH (NOLOCK)
				INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
				Where 	(CAST(CR.CreatedDate as date) >= CAST(@ResumePostedStart as date)
					AND CAST(CR.CreatedDate as date) <= CAST(@ResumePostedEnd as date) )
				SET @SearchByDate = 1
			END
		ELSE
			BEGIN
				--Select 'Not date'
				SET @SearchByDate = 0
			END

 

		IF (@SearchString IS NULL OR @SearchString = '')
		BEGIN
			SET @SearchString = '""'
		END

		IF (@Zipcode <> 0 AND @Zipcode <> '' AND @ZipCode IS NOT NULL)
		BEGIN
			SET @IsZipCode = 1

			IF (@Miles = '' OR @Miles IS NULL)
				SET @Miles = 5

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
		END
 
		IF OBJECT_ID('tempdb..#HIREDCANDIDATELIST') IS NOT NULL
		BEGIN
			DROP TABLE #HIREDCANDIDATELIST
		END
		CREATE TABLE #HIREDCANDIDATELIST (CANDIDATEID int)
 
		INSERT INTO #HIREDCANDIDATELIST (CANDIDATEID)
		SELECT CANDIDATEID
				FROM VW_HIREDCANDIDATELIST A
		UNION
		SELECT CANDIDATEID FROM EMAILTOCANDIDATETXN ETC WITH(NOLOCK) 
					INNER JOIN EMAILTOCANDIDATE ET WITH(NOLOCK) 
						ON ETC.EMAILTOCANDIDATEID=ET.EMAILTOCANDIDATEID 
				WHERE ET.EMAILSENTTYPEID=2 and ET.RequirementID = @RequirementID
				
		CREATE CLUSTERED INDEX IX_HIREDCANDIDATELIST_CandidateID ON  #HIREDCANDIDATELIST(CandidateID DESC)
				


		SELECT CM.CandidateID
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
			,(COUNT(1) OVER ()) AS TotalCount
		FROM [vw_CandidateBasicDetail] CM WITH (NOLOCK)
		INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
		LEFT JOIN CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = CM.CandidateID
		LEFT JOIN VisaMaster VM WITH (NOLOCK) ON vm.VisaID = cv.VisaID
		LEFT JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID
		LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
		LEFT JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID
		LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON cs.CandidateID = cm.CandidateID
		LEFT JOIN PayRateTypeMaster pt WITH (NOLOCK) ON pt.PayRateTypeID = cs.PayRateTypeID
		LEFT JOIN dbo.vw_CandidateJobTypes CJT WITH (NOLOCK) ON CJT.CandidateID = CM.CandidateID
		LEFT JOIN dbo.vw_CandidateSkills CSK WITH (NOLOCK) ON CSK.CandidateID = CM.CandidateID
		WHERE 
			NOT EXISTS (
				SELECT CandidateID
				FROM #HIREDCANDIDATELIST a 
				WHERE a.CandidateID = CM.CandidateID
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
		 
			AND (
					((@SearchByDate <> 1 and 1=1 )
						OR 
					((@SearchByDate = 1 ) and Exists (Select 1 from #CandidateGetByDate CD Where CD.CANDIDATEID = CM.CandidateID )))
			  )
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
			
		ORDER BY CASE 
				WHEN @OrderBy = 'Email'
					AND @SortBy = 'ASC'
					THEN CM.Email
				END ASC
			,CASE 
				WHEN @OrderBy = 'Email'
					AND @SortBy = 'DESC'
					THEN CM.Email
				END DESC
			,CASE 
				WHEN @OrderBy = 'FirstName'
					AND @SortBy = 'ASC'
					THEN CM.CandidateName
				END ASC
			,CASE 
				WHEN @OrderBy = 'FirstName'
					AND @SortBy = 'DESC'
					THEN CM.CandidateName
				END DESC
			,CASE 
				WHEN @OrderBy = 'CandidateID'
					AND @SortBy = 'ASC'
					THEN CM.CandidateID
				END DESC
			,CASE 
				WHEN @OrderBy = 'CandidateID'
					AND @SortBy = 'DESC'
					THEN CM.CandidateID
				END DESC OFFSET @FirstRec Rows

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

