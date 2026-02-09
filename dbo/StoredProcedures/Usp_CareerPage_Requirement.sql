
--/****** Object:  StoredProcedure [dbo].[Usp_CareerPage_Requirement]    Script Date: 12-05-2023 16:07:41 ******/

CREATE PROCEDURE [Usp_CareerPage_Requirement] 
/*
	Author		:	Haresh 
	Created date	:	28-Aug-2014
	Description	:	List Of open requirement to display in career.rangam.com
 	Parameters	:	EXEC [dbo].[Usp_CareerPage_Requirement]
							@PageNo = 1,
							@PageSize = 100,
							@CandidateID = 1250876,
							@StateIDs  = '35,36',
							@ZipCode = '30022,08854',
							@CategoryID = 0,
							@Keywords = 'java',
							@CountryID = 1

			EXEC [dbo].[Usp_CareerPage_Requirement]
							@PageNo = 1,
							@PageSize = 100,
							@CandidateID = 0,
							@StateIDs  = NULL,
							@ZipCode = NULL,
							@CategoryID = 0,
							@Keywords = '""',
							@CountryID = 8

							Select * from CountryMaster
							Select * from requirementMaster Where requirementCode  = 'TA-SP-47412'

*/
--DECLARE  	
    @PageNo INT = 1
	,@PageSize INT = 20
	,@Keywords NVARCHAR(500) = NULL
	--,@JobTitle NVARCHAR(500) = NULL
	--,@Location NVARCHAR(500) = NULL
	,@CityIDs VARCHAR(50) = NULL
	,@StateIDs VARCHAR(50) = NULL
	,@JobWithinDay INT = 0
	,@CategoryID VARCHAR(200) = 0	
	,@CandidateID int=0
	,@ZipCode VARCHAR(200) = NULL
	,@Miles INT = 0
	,@JobTypes VARCHAR(25) = NULL
	,@CountryID INT = 1

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		
		--SET @Keywords = '"' + @Keywords + '"'
		--SET @JobTitle = '"' + @JobTitle + '"'
		--SET @Location = '"' + @Location + '"'

		DECLARE @FirstRec INT, @SCNT int = 1, @IsZipCode INT = 0, @SaveKeyword VARCHAR(500)

		SET @SaveKeyword = @Keywords
		--IF Charindex('"',@Keywords) <= 0
		--  BEGIN
		--	 IF Charindex('AND',@Keywords) <= 0 
		--		BEGIN
		--		    set @Keywords = REPLACE(@Keywords,' ', ' AND ') 
		--		END
		--  END
		IF @Keywords IS NOT NULL AND @Keywords <> ''
		  BEGIN
			 SET @Keywords =  [dbo].[udf_ProperStringforFullTextSearch](@Keywords)
		  END
		ELSE
		  BEGIN
			 SET @Keywords =  '""'
		  END 

		IF @CityIDs = '0' OR @CityIDs = ''
		  SET @CityIDs = NULL
		 
		IF @StateIDs = '0' OR @StateIDs = ''
		  SET @StateIDs = NULL  
		
		IF @CategoryID = '0' OR @CategoryID = ''
		  SET @CategoryID = NULL  

		IF @ZipCode = '0' OR @ZipCode = ''  
		  SET @ZipCode = NULL   
	

		SELECT @FirstRec = (@PageNo - 1) * @PageSize 

		DECLARE @HighLatitude FLOAT
		DECLARE @LowLatitude FLOAT
		DECLARE @HighLongitude FLOAT
		DECLARE @LowLongitude FLOAT
		DECLARE @StartLatitude FLOAT
		DECLARE @StartLongitude FLOAT
		DECLARE @LatitudeRange FLOAT
		DECLARE @LongitudeRange FLOAT

		IF ( @Zipcode <> '' AND @ZipCode IS NOT NULL)
		BEGIN
			--PRINT @Zipcode
			SET @IsZipCode = 1

			IF (@Miles = 0 OR @Miles IS NULL)
				SET @Miles = 10

			SELECT @StartLatitude = Latitude
  				  ,@StartLongitude = Longitude
			FROM Zipcodemaster WITH (NOLOCK)
			WHERE ZipCode IN (Select data from dbo.Split(@Zipcode,','))

			SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60)
			SET @LatitudeRange = @Miles / 69.045454545454545454545454545455
			SET @HighLatitude = @StartLatitude + Sqrt(@Miles * @Miles / 4766.8999155991)
			SET @LowLatitude = 2 * @StartLatitude - @HighLatitude
			SET @HighLongitude = (@StartLongitude + Sqrt(@Miles * @Miles / (4784.39411916406 * Cos(2 * @StartLatitude / 114.591559026165) * Cos(2 * @StartLatitude / 114.591559026165))))
			SET @LowLongitude = 2 * @StartLongitude - @HighLongitude
		END




		Create Table #BasicSearchRequirement (RequirementID int)
		create table #TempRequirementIDs (RequirementID int)
		--==========================================================
		--Main Result based on created Date and Requirement Status
		--==========================================================
		
		---- FIRST INSERT ALL OPEN REQUIREMENT 
		---- REQ STATUS OPEN AND OPEN/SLOT OVER - ADDED BY NEHAL T - 05/11/2017

		Insert into #BasicSearchRequirement
			SELECT RequirementID
			FROM RequirementStatusTxn WITH(NOLOCK)
			WHERE StatusID IN (1,11)

			Union all

			SELECT RST.RequirementID ---, RD.ModifiedDate, rm.CreatedDate
			FROM RequirementStatusTxn RST WITH(NOLOCK) 
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
				INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
			WHERE ((StatusID = 6 and isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE())) OR 
			(StatusID = 10 and isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -10, GETDATE())))
			 

		----------   Search By Country -------------------------
		--IF @CountryID > 0
		--BEGIN
		--	--INSERT #BasicSearchRequirement

		--	SELECT DISTINCT RM.RequirementID
		--	FROM RequirementMASter RM WITH(NOLOCK)
		--	INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
		--	INNER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
		--	INNER JOIN AddressMASter AM WITH(NOLOCK) ON RL.AddressID = AM.AddressID
		--	INNER JOIN ZIPCodeMASter ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
		--	INNER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = ZCM.CityID
		--	INNER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID= CM.StateID
		--	Where SM.CountryID  = @CountryID
		--	SET @SCNT = @SCNT+1
		--END


		if @JobWithinDay is not null and @JobWithinDay > 0
		BEGIN
		  if @JobWithinDay = 1 
			 BEGIN
				Insert into #BasicSearchRequirement
				SELECT RM.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK)
						INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
						INNER JOIN RequirementStatusTxn RSS WITH(NOLOCK) ON RSS.RequirementID = RM.RequirementID
					WHERE RD.CreatedDate >= DATEADD(day, - 1, GETDATE())
						 AND StatusID = 1
			 END
		  ELSE IF @JobWithinDay = 2
			 BEGIN
				Insert into #BasicSearchRequirement
				SELECT RM.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK)
						INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
						INNER JOIN RequirementStatusTxn RSS WITH(NOLOCK) ON RSS.RequirementID = RM.RequirementID
					WHERE RD.CreatedDate >= DATEADD(day, - 5, GETDATE()) --RD.CreatedDate BETWEEN DATEADD(day, - 7, GETDATE()) AND DATEADD(day, - 1, GETDATE())
						 AND StatusID = 1
			 END
		   ELSE IF @JobWithinDay = 3
			 BEGIN
				Insert into #BasicSearchRequirement
				SELECT RM.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK)
						INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
						INNER JOIN RequirementStatusTxn RSS WITH(NOLOCK) ON RSS.RequirementID = RM.RequirementID
					WHERE RD.CreatedDate >= DATEADD(day, - 10, GETDATE()) --RD.CreatedDate BETWEEN DATEADD(day, - 14, GETDATE()) AND DATEADD(day, - 7, GETDATE())
						 AND StatusID = 1
			 END
		   ELSE IF @JobWithinDay = 4
			 BEGIN
				Insert into #BasicSearchRequirement
				SELECT RM.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK)
						INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
						INNER JOIN RequirementStatusTxn RSS WITH(NOLOCK) ON RSS.RequirementID = RM.RequirementID
					WHERE RD.CreatedDate >= DATEADD(day, - 30, GETDATE()) --RD.CreatedDate BETWEEN DATEADD(day, - 14, GETDATE()) AND DATEADD(day, - 7, GETDATE())
						 AND StatusID = 1
			 END
			set @SCNT = @SCNT+1
		END
	
		--==========================================================
		--==========================================================
		--by Requirement Job Type
		--==========================================================
		IF @JobTypes IS NOT NULL and @JobTypes <> ''
		 
		BEGIN
			--print 'JobTypes not null'
			INSERT INTO #BasicSearchRequirement
			
			SELECT RM.RequirementID
			FROM RequirementMaster RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			WHERE JobTypeID  IN (Select Data from dbo.Split(@JobTypes,','))
			set @SCNT = @SCNT+1		
		END

		--==========================================================
		--==========================================================
		--by Category
		--==========================================================
		IF @CategoryID IS NOT NULL and @CategoryID <> ''
		--IF @CategoryID <> 0 
		BEGIN
			--print 'CategoryID not null'
			INSERT INTO #BasicSearchRequirement
			
			SELECT RM.RequirementID
			FROM RequirementMaster RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			WHERE CategoryID  IN (Select Data from dbo.Split(@CategoryID,','))
			set @SCNT = @SCNT+1		
		END
		 


		--==========================================================
		--==========================================================
		--By Location
		--==========================================================
		--Select @StateIDs
		IF @CityIDs IS NOT NULL OR @StateIDs IS NOT NULL   OR @ZipCode IS not NULL  
		BEGIN
			INSERT #BasicSearchRequirement

			SELECT DISTINCT RM.RequirementID
			FROM RequirementMASter RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			INNER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
			INNER JOIN AddressMASter AM WITH(NOLOCK) ON RL.AddressID = AM.AddressID
			INNER JOIN ZIPCodeMASter ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
			INNER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = ZCM.CityID
			INNER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID= CM.StateID
			Where CM.CityID in (Select DATA from DBO.Split(@CityIDs,','))
			 OR  SM.StateID in (Select DATA from DBO.Split(@StateIDs,','))
			 OR  ZCM.ZIPCode  IN (Select Data from dbo.Split(@ZipCode,','))
			 
				 

			set @SCNT = @SCNT+1
		END

		

		--==========================================================
		--==========================================================
		--By Location
		--==========================================================
		--IF @StateIDs IS NOT NULL and @StateIDs<>''
		--BEGIN
		--	INSERT #BasicSearchRequirement

		--	SELECT DISTINCT RM.RequirementID
		--	FROM RequirementMASter RM WITH(NOLOCK)
		--	INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
		--	LEFT OUTER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
		--	LEFT OUTER JOIN AddressMASter AM WITH(NOLOCK) ON RL.AddressID = AM.AddressID
		--	LEFT OUTER JOIN ZIPCodeMASter ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
		--	LEFT OUTER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = ZCM.CityID
		--	LEFT OUTER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID= CM.StateID
		--	Where SM.StateID in (Select DATA from DBO.Split(@StateIDs,','))
			 
		--	set @SCNT = @SCNT+1
		--END

		--==========================================================
		--==========================================================
		--By Zipcode with given mile within a redius
		--==========================================================
		--IF @IsZipCode = 1
		--BEGIN
		--	INSERT #BasicSearchRequirement

		--	SELECT DISTINCT RM.RequirementID
		--	FROM RequirementMASter RM WITH(NOLOCK)
		--	INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
		--	LEFT OUTER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
		--	LEFT OUTER JOIN AddressMASter AM WITH(NOLOCK) ON RL.AddressID = AM.AddressID
		--	LEFT OUTER JOIN ZIPCodeMASter ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
		--	LEFT OUTER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = ZCM.CityID
		--	LEFT OUTER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID= CM.StateID
		--	Where  ZCM.ZIPCode  IN (Select Data from dbo.Split(@ZipCode,','))
		--	--zcm.Longitude BETWEEN @LowLongitude
		--	--				AND @HighLongitude
		--	--			AND ZCM.Latitude BETWEEN @LowLatitude
		--	--				AND @HighLatitude

		--	set @SCNT = @SCNT+1
		--END


		--==========================================================
		--==========================================================
		--By Jobtitle and Keywords
		--==========================================================
		IF @Keywords IS NOT NULL and @Keywords <> '' and @Keywords <> '""'
		BEGIN
			INSERT #BasicSearchRequirement
			
			SELECT DISTINCT RM.RequirementID
			FROM RequirementMASter RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			LEFT OUTER JOIN JobTitleMASter JT WITH(NOLOCK) ON RM.JobTitleID = JT.JobTitleID
			WHERE CONTAINS(JT.JobTitleText,@Keywords)
			
			Union 
			
			SELECT DISTINCT RM.RequirementID
			FROM RequirementMASter RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			LEFT OUTER JOIN JobTitleMASter JT WITH(NOLOCK) ON RM.JobTitleID = JT.JobTitleID
			WHERE CONTAINS(RM.RequirementJobDescription,@Keywords)
					 						 	
			set @SCNT = @SCNT+1
		END
		ELSE 
		BEGIN
			 SET @Keywords = '""'
		END;
			 


		--==========================================================
		--==========================================================
		--Final Compare
		--==========================================================
		;with CTE as(
 			Select  row_number() over(partition by RequirementID  Order by  RequirementID) RN, RequirementID
			from #BasicSearchRequirement
		)

		insert into #TempRequirementIDs			
		Select  CTE.RequirementID from CTE  where RN=@SCNT
		
	
		SELECT	RM.RequirementID
		,RM.RequirementCode
		,cm.CityName
		,sm.StateName
		,coalesce(CM.CityName+', ', '')+ coalesce(SM.StateShortName+' ', '') + isnull(ZCM.ZIPCode, '') AS RequirementAddress
		,JT.JobTitleText
		,RD.CreatedDate
		,RM.RequirementOpenDate
		,REPLACE(RM.RequirementDuration,'Perm','Permanent') as RequirementDuration
		,RR.BillRateFromClient 
		,RR.PayRateToCandidate
		,RM.RequirementCloseTentativeDate
		,RM.RequirementJobDescription
		,REPLACE(REPLACE(REPLACE(REPLACE([dbo].[udf_StripHTML](RM.RequirementJobDescription),'&amp;',''),'&nbsp;',''),'\r\n',''),'&rsquo;','''')  AS RequirementJobDescriptionText
		,S.SelectionID
		,COUNT(RM.RequirementID) Over() as TotalCount
		,ZCM.Latitude
		,ZCM.Longitude
		,IsApplyThroughRTN = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = @CandidateID and JobActivityTypeID = 1) THEN 1 ELSE 0 END)
		,IsSavedThroughRTN = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = @CandidateID and JobActivityTypeID = 2) THEN 1 ELSE 0 END)
		,IsSharedThroughRTN = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = @CandidateID and JobActivityTypeID = 3) THEN 1 ELSE 0 END)
		,IsViewedThroughRTN = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = @CandidateID and JobActivityTypeID = 4) THEN 1 ELSE 0 END)
		, CASE WHEN ACM.ActionID = 1 THEN 'Application Received'
							 WHEN ACM.ActionID = 2 THEN 'In Review'
							 WHEN ACM.ActionID = 3 THEN 'Submitted'
							 WHEN ACM.ActionID = 4 THEN 'Shortlisted'
							 WHEN ACM.ActionID = 5 THEN 'Interviewed'
							 WHEN ACM.ActionID = 6 THEN 'Offer Received' 
							 WHEN ACM.ActionID = 7 THEN 'Hired' 
								--CASE WHEN OAM.HiringStatusID = 1  THEN 'On Boarding'
								--  WHEN OAM.HiringStatusID = 2  THEN 'Hired' 
								--  WHEN OAM.HiringStatusID = 3  THEN 'Not Hired' 
								--  END
						  ELSE ''
							END	AS StatusName
		,CTM.CategoryName
		,(CASE WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 12 THEN CONVERT(VARCHAR(20), RM.CreatedDate, 107) 
			  WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 8 THEN '8 Months ago'
			  WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 6 THEN '6 Months ago'
			  WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 4 THEN '4 Months ago'
			  WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 2 THEN '2 Months ago'
			  WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 1 THEN '1 Month ago'
			  WHEN DATEDIFF(DD,RM.CreatedDate,GETDATE()) > 15 THEN '15 Days ago'
			  WHEN DATEDIFF(DD,RM.CreatedDate,GETDATE()) > 7 THEN '7 Days ago'
			  WHEN DATEDIFF(DD,RM.CreatedDate,GETDATE()) > 1 THEN '1 Day ago'
			  WHEN DATEDIFF(DD,RM.CreatedDate,GETDATE()) <= 1 THEN 'Today'
			END 	 )  AS JobPostDuration
			,UM.DisplayUserName
			,UM.UserEmail
			,CASE WHEN ISNULL(UM.CellPhone, UM.WorkPhone) is null then '908-704-8843 ✖ '+ LTRIM(STR(UM.Extension))
			 ELSE ISNULL(UM.CellPhone, UM.WorkPhone) END  Mobile 
			--,(Select [URLName]  from [dbo].[WebsiteURL] where [URLID] = 3) + LTRIM(STR(RM.RequirementID)) + '/' AS ShareUrl
			,(Select [URLName]  from [dbo].[WebsiteURL] where [URLID] = 3) + LTRIM(STR(RM.RequirementID)) AS ShareUrl  
			,CM.CityName AS RequirementCityName
			,SM.StateShortName AS RequirementState
			,ZCM.ZIPCode AS RequirementZipcode
			,SimilarKeywords = 
			 CASE WHEN @Keywords IS NOT NULL THEN (SELECT STUFF((
				SELECT DISTINCT TOP 12   ', ' + JT.JobTitleText 
				 FROM JobTitleMASter JT WITH(NOLOCK) 
				WHERE CONTAINS(JT.JobTitleText,@Keywords) FOR XML PATH('') ),1,1,'')) 
				ELSE '' END
			, RM.CountryID
		FROM #TempRequirementIDs bsm 
			INNER JOIN RequirementMASter RM WITH (NOLOCK) on bsm.RequirementID=rm.RequirementID
			LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
			LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
			LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
			LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
			LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
			LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 
			LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID      
			LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID      
			LEFT OUTER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID and S.CandidateID=@CandidateID     
			LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
			
			LEFT OUTER JOIN MultipleSelection MS WITH(NOLOCK) ON Ms.SelectionID = S.SelectionID and MS.ActionTaken = SS.ActionID and MS.ActionTaken = 7
			LEFT OUTER JOIN OfferAcceptedTXN OAT  WITH(NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
			LEFT OUTER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID

			LEFT OUTER JOIN ActionMaster ACM WITH (NOLOCK) ON ACM.ActionID = SS.ActionID 
			LEFT OUTER JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = RM.CategoryID
			LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
			LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON RUT.TeamLead = um.UserID
		WHERE ((@CountryID = 0 and 1=1) OR (@CountryID > 0 AND RM.CountryID  = @CountryID))
		ORDER BY bsm.RequirementID DESC
		OFFSET @FirstRec ROWS  FETCH  NEXT @PageSize Rows ONLY 
		OPTION(RECOMPILE);
			
	--drop table
		drop Table #BasicSearchRequirement
		drop Table #TempRequirementIDs

		IF (( @SaveKeyword IS NOT NULL and @SaveKeyword <> '') OR (@CityIDs IS NOT NULL AND @CityIDs <> '') OR (@StateIDs IS NOT NULL AND @StateIDs <> '') 
			 OR (@ZipCode IS NOT NULL AND @ZipCode <> '')) AND @CandidateID IS NOT NULL AND @CandidateID > 0 
			 BEGIN
			 
				--Select @ZipCode = (CASE WHEN EXISTS(Select 1 from ZipcodeMaster Where Zipcode = @ZipCode) THEN @ZipCode  ELSE NULL END)

				EXEC [dbo].[usp_RTN_IU_CandidateSearchHistory]  @CandidateID  =  @CandidateID ---1241107
						 ,@SearchKeywords   =  @SaveKeyword	  ----N'SQL,JAVA,DOTNET,SERVICE,Analyst'
						 ,@Zipcode  = @ZipCode
						 ,@Miles  = @Miles
						 ,@Cities = @CityIDs
						 ,@States = @StateIDs
				         ,@countryid=@CountryID
			 END 
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
		--Select 'No record found!!!' as [Message];
		--SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 138)
	END CATCH;
END

GO

