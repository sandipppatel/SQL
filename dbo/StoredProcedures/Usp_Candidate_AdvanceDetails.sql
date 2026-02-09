CREATE PROCEDURE [Usp_Candidate_AdvanceDetails]
  	/*
  Author		: Nehal
  Updated On	: 19/08/2015
  Description	: Advance Search for Candidate details...............
  Parameters	: Exec [Usp_Candidate_AdvanceDetails]  
  			  @PageNo = 1,
  			  @PageSize = 50,
  			  @SearchString = '(".net developer" or "dotnet developer" or ".net programmer" or "dotnet programmer" or ".net architect" or "dotnet architect") and "appli*" and "develop*" and ("asp.net" or "ado.net") and "C#" and SQL and ("java Script" or "javascript" or Ajax) and "test*" and "debug*" and "document*" and "implement*"',
  			  @ZipCode = '07302',
  			  @Miles  = 50,
  			  @ResumePostedStart = NULL,
  			  @ResumePostedEnd =NULL,
  			  @IsHotList = 0,
  			  @IsRecentlySub = 0
  
   Exec [Usp_Candidate_AdvanceDetails]  
  			  @PageNo = 1,
  			  @PageSize = 50,
  			  @SearchString = 'haresh@rangam.com',
  			  @ZipCode = NULL,
  			  @Miles  = 0 ,
  			  @ResumePostedStart = NULL,
  			  @ResumePostedEnd =NULL,
  			  @IsHotList = 0,
  			  @IsRecentlySub = 0
  
   Exec [Usp_Candidate_AdvanceDetails]  
  			 @PageNo = 1
  			  ,@PageSize = 20
  			  ,@SearchString = ''
  			  ,@ZipCode = ''
  			  ,@Miles  = 0
  			  ,@ResumePostedStart = NULL
  			  ,@ResumePostedEnd  = NULL
  			  ,@IsHotList   = 0
  			  ,@IsRecentlySub   = 0
  			  ,@IsRAR    = 0
  			  ,@OrderBy   = 'CandidateID'
  			  ,@SortBy   = 'ASC'
  			  ,@StateIDs   = '35'
  
   Exec [Usp_Candidate_AdvanceDetails]  
  	      @SearchString  = '""'
  	    ,@ZipCode  = NULL
  	    ,@Miles  = 0
  	    ,@ResumePostedStart = NULL
  	    ,@ResumePostedEnd  = NULL
  	    ,@IsHotList = 0
  	    ,@IsRecentlySub = 0
  	    ,@IsRAR = 0
  	    ,@OrderBy = 'FirstName'
  	    ,@SortBy = 'ASC'
  	    ,@StateIDs = 7
  	    ,@CandidateFlagStatus  = 16
  
  
  DECLARE 
  */
    	  @PageNo INT = 1
  	,@PageSize INT = 20
  	,@SearchString VARCHAR(8000) = NULL
  	,@ZipCode CHAR(11) = null
  	,@Miles INT = 0
  	,@ResumePostedStart DATETIME = NULL
  	,@ResumePostedEnd DATETIME = NULL
  	,@IsHotList BIT = 0
  	,@IsRecentlySub BIT = 0
  	,@IsRAR BIT  = 0
  	,@OrderBy VARCHAR(50) = 'ProfileUpdatedOn'
  	,@SortBy VARCHAR(5) = 'DESC'
  	,@StateIDs varchar(50) = NULL
  	,@CandidateFlagStatus INT = 0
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
  
  		 
  			declare @IsVeteran bit = 0, @IsSDate bit = 1, @IsRCI bit = 0
  
  			IF @CandidateFlagStatus = 16 OR @CandidateFlagStatus = 17 
  				BEGIN
  					SET @IsVeteran = 1
  
  					   IF @CandidateFlagStatus = 16 
  						  BEGIN 
  							 SET @CandidateFlagStatus = 12
  						  END				
  					   ELSE IF @CandidateFlagStatus = 17
  						  BEGIN
  							 SET @CandidateFlagStatus = 11
  						  END
  
  				END
  			ELSE IF @CandidateFlagStatus = 15 
  				BEGIN
  					set @IsRAR = 1
  					SET @CandidateFlagStatus = 0
  				end
 			ELSE IF  @CandidateFlagStatus = 12 or @CandidateFlagStatus = 19
  				BEGIN
  					set @IsRCI = 1
  				END
  			ELSE 
  				BEGIN
  				    SET @CandidateFlagStatus = 0
  				END
  
  
  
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
  			--SET @ResumePostedStart = CAST('1753-1-1' AS DATETIME)
  			set @IsSDate = 0
  		END
  
  		IF (@ResumePostedEnd IS NULL OR @ResumePostedEnd = '')
  		BEGIN
  			SET @ResumePostedEnd = GETDATE()
  				--set @ResumePostedStart=cast('1753-1-1' as datetime) 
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
  		
  		DECLARE @CndIDs TABLE(CandidateID INT) 
  
  		  INSERT INTO @CndIDs(CandidateID)
  			 SELECT CRL1.CandidateID FROM CandidateRelocation CRL1 WITH(NOLOCK) WHERE CRL1.StateID IN (Select Data from dbo.Split(@StateIDs,','))
  			 UNION 
  			 SELECT CRL.CandidateID FROM vw_CandidateBasicDetail CRL WITH(NOLOCK) WHERE
  				CRL.StateID IN (Select Data from dbo.Split(@StateIDs,','))
  
  
  	   
  	   
  
  ;WITH CT1
  AS (
  		SELECT CM.CandidateID
  			,ISNULL(nullif(CONCAT (CM.FirstName,' ',NULLIF(CONCAT (CM.LastName,' '), ' ')), ''), CM.Email) AS CandidateName
  			,'' as CandidateAddress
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
  			,PreferredCity = STUFF((SELECT ', ' + RCityM.CityName FROM CandidateRelocation CRL 
  												LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID
  												WHERE CRL.CandidateID = CM.CandidateID
  												FOR XML PATH ('')),1,2,'')
  			,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL 
  												LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID 
  												WHERE CRL.CandidateID = CM.CandidateID
  												FOR XML PATH ('')),1,2,'')
  			,CM.ProfileUpdatedOn as ProfileupdatedDate
  			,Miles = CAST(dbo.UDF_FindDistanceInMiles(cm.Latitude, cm.Longitude, @StartLatitude ,@StartLongitude) as REAL)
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
  		WHERE 
  			CM.IsRAR = @IsRAR 
  			AND 
  			NOT EXISTS (
  				SELECT CandidateID
  				FROM vw_HiredCandidateList a
  				WHERE a.CandidateID = CM.CandidateID
  				)
  			 AND 
  			NOT EXISTS (
  				SELECT CandidateID
  				FROM [vw_FlagCandidateList] a1
  				WHERE a1.CandidateID = CM.CandidateID
  				)
  			AND 
  			(((@StateIDs IS NULL OR @StateIDs = '') AND 1=1)
  				OR 
  				((@StateIDs IS NOT NULL AND @StateIDs <> '') AND 
  				   EXISTS (
  				    SELECT 1 FROM @CndIDs WHERE CandidateID = CM.CandidateID
  					))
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
  						AND Exists (Select 1 from 
  							 (Select CandidateID from CandidateResume CR where CONTAINS (CR.ResumeContent,@SearchString) 
  								
  								UNION 
  							 SELECT CandidateID from vw_CandidateBasicSearch CMM where CONTAINS((CMM.CandidateName, CMM.Email, CMM.Mobile, CMM.Work, CMM.Fax),@SearchString ) 	
  							 UNION 
  								SELECT CR.CandidateID
  									FROM SkillMaster SM WITH (NOLOCK)
  									CROSS APPLY (Select SkillID,SkillsID from SkillDetail   WITH (NOLOCK) WHERE SkillID = SM.SkillID) sd 
  									CROSS APPLY (SELECT SkillsID,ResumeID FROM ResumeSkills WITH (NOLOCK) WHERE SkillsID = SD.SkillsID ) RS 
  									CROSS APPLY (SELECT CandidateID FROM CandidateResume WITH (NOLOCK) WHERE ResumeID = RS.ResumeID ) CR 
  									where CONTAINS (SM.SkillName,@SearchString) 
  							  )x	Where x.CandidateID = CM.CandidateID)
  					)
  				 
  				)
  			AND 
  				(
  					
  					(
  					(	
  						@IsVeteran IS NULL
  						OR @IsVeteran = 0
  					)
  						AND (1 = 1)
  				   )
  				   OR	
  					(
  						@IsVeteran IS NOT NULL
  						AND @IsVeteran = 1
  						AND EXISTS (SELECT 1 FROM [CandidatePortal]  CP WITH(NOLOCK)									
  											WHERE CP.PortalNameID = @CandidateFlagStatus and  CM.CandidateID = CP.CandidateID	)
  					)
  				)
  			AND ((@IsSDate = 0 and 1 = 1)
  				   OR
  				(@IsSDate > 0 and	
  				CR.CreatedDate BETWEEN @ResumePostedStart
  				AND @ResumePostedEnd
  				))
  			AND 
  			(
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
  			(
  					(
  						(@IsRCI = 1
  							AND EXISTS (
  									SELECT 1
  									FROM CandidateFlag Cfg WITH (NOLOCK)
  									WHERE Cfg.CandidateID = CM.CandidateID
  										AND cfg.FlagID = @CandidateFlagStatus
  								)
  						) 
  						OR 
  						(@IsRCI = 0
  							AND 1=1)
  						)
  					)
  			AND 
  			(
  				(
  					@IsHotList <> 0
  					AND EXISTS (
  						SELECT 1
  						FROM CandidateFlag Cfg WITH (NOLOCK)
  						WHERE Cfg.CandidateID = CM.CandidateID
  							AND cfg.FlagID = 5
  						)
  					)
  				OR (
  					(
  						(@IsHotList = 0
  							AND EXISTS (
  									SELECT 1
  									FROM CandidateFlag Cfg WITH (NOLOCK)
  									WHERE Cfg.CandidateID = CM.CandidateID
  										AND cfg.FlagID NOT IN (4,8,11)
  								)
  						) 
  						OR 
  						(@IsHotList = 0
  							AND 1=1)
  						)
  					)
  				)
  			AND (
  				(
  					@IsRecentlySub <> 0
  					AND EXISTS (
  						SELECT 1
  						FROM Selection S WITH (NOLOCK)
  						INNER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = s.SelectionID
  						WHERE ms.ActionTaken > 2
  							AND ms.ActionTakenDate BETWEEN DATEADD(month, - 1, GETDATE())
  								AND GETDATE()
  							AND s.CandidateID = CM.CandidateID
  						)
  					)
  				OR (
  					@IsRecentlySub = 0
  					AND 1 = 1
  					)
  				)
  		
  		)
  Select  CandidateID
  	   ,CandidateName
  	   ,CandidateAddress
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
  	   ,Count(1)over() TotalCount 
  	   ,IsHotListed
  	   ,IsDNC
  	   ,VerifiedByEmail
  	   ,PreferredCity
  	   ,PreferredState
  	   ,ProfileupdatedDate
  	   FROM CT1 WHERE 
  			(((@Miles = '' OR @Miles IS NULL OR @Miles = 0) AND 1=1) OR 
  			( @Miles > 0 AND (CAST(Miles as numeric) <=  CAST(@Miles as numeric))))
  
  
  		ORDER BY CASE 
  				WHEN @OrderBy = 'Email'
  					AND @SortBy = 'ASC'
  					THEN  Email
  				END ASC
  			,CASE 
  				WHEN @OrderBy = 'Email'
  					AND @SortBy = 'DESC'
  					THEN  Email
  				END DESC
  			,CASE 
  				WHEN @OrderBy = 'FirstName'
  					AND @SortBy = 'ASC'
  					THEN  CandidateName
  				END ASC
  			,CASE 
  				WHEN @OrderBy = 'FirstName'
  					AND @SortBy = 'DESC'
  					THEN  CandidateName
  				END DESC
  			,CASE 
  				WHEN @OrderBy = 'CandidateID'
  					AND @SortBy = 'ASC'
  					THEN  CandidateID
  				END DESC
  			,CASE 
  				WHEN @OrderBy = 'CandidateID'
  					AND @SortBy = 'DESC'
  					THEN  CandidateID
  					
  				END DESC 
  			,CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='ASC'  THEN ProfileupdatedDate
  						     END ASC
  			,CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='DESC' THEN ProfileupdatedDate
  						     END DESC
  				OFFSET @FirstRec Rows
  
  		FETCH NEXT @pageSize rows ONLY
  		OPTION (RECOMPILE);
  
  		SET NOCOUNT OFF
  	END TRY
  
  	BEGIN CATCH
  		IF (@@ERROR <> 0)
  			EXEC uspErrorHandling
  	END CATCH;
  END

GO

