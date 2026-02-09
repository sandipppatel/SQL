
CREATE PROCEDURE[Usp_SC_GetAll_RequirementByCandidateSearch] 
/*
	Author		:	Sandip Patel 
	Created date	:	04-12-2017
	Description	:	List Of open requirement to display in career.rangam.com
 	Parameters	:	EXEC	[dbo].Usp_SC_GetAll_RequirementByCandidateSearch
							@CandidateID =1301571

*/
     @CandidateID INT = 0
	,@PageNo INT = 1
	,@PageSize INT = 10
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
 		
		DECLARE @FirstRec INT
			SELECT @FirstRec = (@PageNo - 1) * @PageSize

		DECLARE   @SCNT int = 1,
				@IsZipCode INT= 0, 
				@Keywords NVARCHAR(500)= NULL, 
				@CityIDs VARCHAR(200)= NULL, 
				@ZipCode CHAR(11)= NULL, 
				@Miles INT= 10;

		SELECT @ZipCode = ZIPCode, @CityIDs = @CityIDs  FROM [dbo].[vw_SC_Candidate_Address] WITH(NOLOCK) WHERE CandidateID =@CandidateID
		--SELECT @Keywords =  CandidateSkills  FROM [dbo].vw_SC_CandidateSkills WITH(NOLOCK) WHERE CandidateID = @CandidateID
		SELECT @Keywords =  '"' + LTRIM(REPLACE(REPLACE(CandidateSkills,'"',''),',','" OR "')) + '"'   FROM [dbo].vw_SC_CandidateSkills WITH(NOLOCK) WHERE CandidateID =@CandidateID
		--SELECT @Keywords


		IF @CityIDs = '0' OR @CityIDs = ''
		  SET @CityIDs = NULL
		 
		
		IF @ZipCode = '0' OR @ZipCode = ''
		  SET @ZipCode = NULL  
		  
		DECLARE @HighLatitude FLOAT
		DECLARE @LowLatitude FLOAT
		DECLARE @HighLongitude FLOAT
		DECLARE @LowLongitude FLOAT
		DECLARE @StartLatitude FLOAT
		DECLARE @StartLongitude FLOAT
		DECLARE @LatitudeRange FLOAT
		DECLARE @LongitudeRange FLOAT

		IF (@Zipcode <> 0 AND @Zipcode <> '' AND @ZipCode IS NOT NULL)
		BEGIN
			--PRINT @Zipcode
			SET @IsZipCode = 1

			IF (@Miles = '' OR @Miles IS NULL)
				SET @Miles = 10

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


		IF OBJECT_ID('tempdb..#BasicSearchRequirement') IS NOT NULL
		  BEGIN
			 DROP TABLE #BasicSearchRequirement
		  END

		  IF OBJECT_ID('tempdb..#TempRequirementIDs') IS NOT NULL
		  BEGIN
			 DROP TABLE #TempRequirementIDs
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
			WHERE StatusID = 1 

		--==========================================================
		--==========================================================
		--By Location
		--==========================================================
		IF @CityIDs IS NOT NULL and @CityIDs <> '' and @IsZipCode = 1
		BEGIN
			INSERT #BasicSearchRequirement

			SELECT DISTINCT RM.RequirementID
			FROM RequirementMASter RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			LEFT OUTER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
			LEFT OUTER JOIN AddressMASter AM WITH(NOLOCK) ON RL.AddressID = AM.AddressID
			LEFT OUTER JOIN ZIPCodeMASter ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
			LEFT OUTER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = ZCM.CityID
			LEFT OUTER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID= CM.StateID
			Where CM.CityID in (Select DATA from DBO.Udf_SC_Split(@CityIDs,','))

			UNION 

			SELECT DISTINCT RM.RequirementID
			FROM RequirementMASter RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			LEFT OUTER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
			LEFT OUTER JOIN AddressMASter AM WITH(NOLOCK) ON RL.AddressID = AM.AddressID
			LEFT OUTER JOIN ZIPCodeMASter ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
			LEFT OUTER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = ZCM.CityID
			LEFT OUTER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID= CM.StateID
			Where  
			zcm.Longitude BETWEEN @LowLongitude
							AND @HighLongitude
						AND ZCM.Latitude BETWEEN @LowLatitude
							AND @HighLatitude


			set @SCNT = @SCNT+1
		END
		 
		--==========================================================
		--==========================================================
		--By Jobtitle and Keywords
		--==========================================================
		IF @Keywords IS NOT NULL and @Keywords <> ''
		BEGIN
		  --Select 'Search ',  str(@SCNT), @Keywords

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

		 --Select @SCNT, * from #BasicSearchRequirement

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
		AND NOT EXISTS (SELECT 1 FROM CandidateRequirementActivityTxn t WITH(NOLOCK)	  
								    WHERE t.JobActivityTypeID = 1 
									   and t.RequirementID = CTE.RequirementID 
									   and t.CandidateID = @CandidateID
									   )
		AND NOT EXISTS(SELECT 1 FROM Selection S WITH(NOLOCK) WHERE S.CandidateID =@CandidateID AND S.RequirementID = CTE.RequirementID)
		
		IF NOT EXISTS (SELECT 1 FROM #TempRequirementIDs)
		 BEGIN
	   		 SELECT * FROM dbo.UDF_SC_GetSPStatusAndMessage(0, 138)
			RETURN; 
		 END 

		SELECT	RM.RequirementID
		,RM.RequirementCode
		,coalesce(CM.CityName+', ', '')+ coalesce(SM.StateShortName+' ', '') + isnull(ZCM.ZIPCode, '') AS RequirementAddress
		,JT.JobTitleText
		,RD.CreatedDate
		,RM.RequirementOpenDate
		,LTRIM(RTRIM(REPLACE(RM.RequirementDuration,'Perm','Permanent'))) as RequirementDuration
		,RR.BillRateFromClient 
		,RR.PayRateToCandidate
		,RM.RequirementCloseTentativeDate
		,RM.RequirementJobDescription
		,REPLACE(REPLACE(REPLACE(REPLACE([dbo].[Udf_SC_StripHTML](RM.RequirementJobDescription),'&amp;',''),'&nbsp;',''),'\r\n',''),'&rsquo;','''')  AS RequirementJobDescriptionText
		,S.SelectionID
		,COUNT(RM.RequirementID) Over() as TotalCount
		,ZCM.Latitude
		,ZCM.Longitude
		,IsApplyThrough = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = @CandidateID and JobActivityTypeID = 1) THEN 1 ELSE 0 END)
		,IsSavedThrough = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = @CandidateID and JobActivityTypeID = 2) THEN 1 ELSE 0 END)
		,IsSharedThrough = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = @CandidateID and JobActivityTypeID = 3) THEN 1 ELSE 0 END)
		,IsViewedThrough = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = @CandidateID and JobActivityTypeID = 4) THEN 1 ELSE 0 END)
        ,ViewedThroughDate = CASE WHEN EXISTS (SELECT 1 FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK) WHERE CRA.RequirementID = RM.RequirementID AND Candidateid = @CandidateID AND JobActivityTypeID = 4) 
                            THEN (SELECT TOP 1 CONVERT(VARCHAR(19), CRA.JobActivityDate, 126) FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK) WHERE CRA.RequirementID = RM.RequirementID AND CRA.CandidateID = @CandidateID AND CRA.JobActivityTypeID =






 4 ORDER BY 1 DESC)
                            ELSE NULL
                        END
		,CASE WHEN ACM.ActionID in (1,2) THEN 'Applied'
							 WHEN ACM.ActionID = 3 THEN 'Submission'
							 WHEN ACM.ActionID = 4 THEN 'Shortlisted'
							 WHEN ACM.ActionID = 5 THEN 'Interview'
							 WHEN ACM.ActionID = 6 THEN ACM.ActionName
							 WHEN ACM.ActionID = 7 THEN 
								CASE WHEN OAM.HiringStatusID = 1 THEN 'On Boarding'
								  WHEN OAM.HiringStatusID = 2 THEN 'Hired' 
								  WHEN OAM.HiringStatusID = 3 THEN 'Not Hired' 
								  END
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
			,ISNULL(UM.DisplayUserName,'SourceAbled Team') AS DisplayUserName
			,ISNULL(UM.UserEmail, 'contact@sourceabled.com') AS  UserEmail
			,CASE WHEN ISNULL(UM.CellPhone, UM.WorkPhone) is null then '908-704-8843 ✖ '+ LTRIM(STR(ISNULL(UM.Extension,'124')))
			 ELSE ISNULL(UM.CellPhone, UM.WorkPhone) END  Mobile
			 ,(Select [URLName] from [dbo].[WebsiteURL] Where [URLID] = 2) + LTRIM(STR(RM.RequirementID)) + '/' AS ShareUrl 
			 ,CM.CityName AS RequirementCityName
			,SM.StateShortName AS RequirementState
			,ZCM.ZIPCode AS RequirementZipcode
			 ,SimilarKeywords = CASE WHEN @Keywords IS NOT NULL THEN (SELECT STUFF((
				SELECT DISTINCT TOP 12  ', ' + JT.JobTitleText 
				 FROM JobTitleMASter JT WITH(NOLOCK) 
				WHERE CONTAINS(JT.JobTitleText,@Keywords) FOR XML PATH('') ),1,1,'')) 
				ELSE '' END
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
		ORDER BY bsm.RequirementID DESC
			 OFFSET @FirstRec Rows
						 FETCH NEXT @pageSize rows ONLY
						 OPTION (RECOMPILE);

		drop Table #BasicSearchRequirement
		drop Table #TempRequirementIDs
		 
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
		SELECT * FROM dbo.UDF_SC_GetSPStatusAndMessage(0, 138)
	END CATCH;
END

GO

