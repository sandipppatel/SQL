
CREATE PROCEDURE[Usp_SC_JobSeeker_GetAll_Requirement_Kunal]

/*
	Author		 :	Haresh 
	Created date :	07 NOV 2022
	Description	 :	List Of open requirement to display in TalentArbor job seeker search requirement
 	Parameters	 :	EXEC	 [dbo].[Usp_SC_JobSeeker_GetAll_Requirement]
					@PageNo = 1,
					@PageSize = 20,
					@Keywords = 'Asp.net Application Tester',
					@CityIDs = NULL,
					@StateIDs = NULL,
					@CountryID = 1,
					@ZipCodeIds = '21237',
					@ZipCode = NULL,
					@Miles = 0,
					@CategoryID = NULL,
					@RemoteOptionTypeID='Completely Remote,On-site',
					@JobTypes = NULL,
					@CandidateID =0,				
					@CompanyID =0,					
					@SortBy = 2,
					@OrderBy = NULL
					
  
 */
@PageNo INT = 1,
@PageSize INT = 50,
@Keywords NVARCHAR(500) = '""',
@CityIDs VARCHAR(200) = NULL,
@StateIDs VARCHAR(200) = NULL,
@CountryID INT = 1,
@ZipCodeIds AS NVARCHAR(500) = NULL,
@ZipCode CHAR(11) = NULL,
@Miles INT = 0,
@CategoryID VARCHAR(200) = 0,
@RemoteOptionTypeID VARCHAR(200) = NULL,
@JobTypes VARCHAR(25) = NULL,
@CandidateID INT = 0,
@CompanyID INT = 0,
@SortBy INT = 2,
@OrderBy VARCHAR(25) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		DECLARE @FirstRec INT
			   ,@SCNT INT = 1
			   ,@IsZipCode INT = 0
			   ,@SaveKeyword VARCHAR(500) = ''
			   ,@IsFilter BIT = 0;

		IF @PageNo = 0
			BEGIN
				SET @PageNo = 1;
			END;
		SET @SaveKeyword = @Keywords;

		IF @Keywords IS NULL
			BEGIN
				SET @Keywords = '""';
			END;
		IF @Keywords != '""'
			BEGIN
				SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords);
			END;

		IF @ZipCodeIds IS NULL OR @ZipCodeIds = '0' OR @ZipCodeIds = ''
			BEGIN
				SET @ZipCodeIds = NULL;
			END
		ELSE
			BEGIN
				SET @IsFilter = 1;
			END;

		IF @CityIDs IS NULL OR @CityIDs = '0' OR @CityIDs = '' 
			BEGIN
				SET @CityIDs = NULL;
			END
		ELSE
			BEGIN
				SET @IsFilter = 1;
			END;
		IF @StateIDs IS NULL OR @StateIDs = '0' OR @StateIDs = ''
			BEGIN
				SET @StateIDs = NULL;
			END
		ELSE
			BEGIN
				SET @IsFilter = 1;
			END;

		IF @RemoteOptionTypeID=''
			BEGIN
				SET @RemoteOptionTypeID=NULL
			END

		IF @ZipCode = '0' OR @ZipCode = ''
			BEGIN
				SET @ZipCode = NULL;
			END;
		IF @CategoryID = '0' OR @CategoryID = '' 
			BEGIN
				SET @CategoryID = NULL;
			END
		SELECT @FirstRec = (@PageNo - 1) * @PageSize;
		
		DECLARE @HighLatitude FLOAT;
		DECLARE @LowLatitude FLOAT;
		DECLARE @HighLongitude FLOAT;
		DECLARE @LowLongitude FLOAT;
		DECLARE @StartLatitude FLOAT;
		DECLARE @StartLongitude FLOAT;
		DECLARE @LatitudeRange FLOAT;
		DECLARE @LongitudeRange FLOAT;
		
		CREATE TABLE #BasicSearchRequirement (RequirementID INT);
		CREATE TABLE #IsNationwideRequirement (RequirementID INT);
		CREATE TABLE #TempRequirementIDs (RequirementID INT);
		CREATE TABLE #TempReq (RequirementID INT,IsSearchPriority BIT,[NO] INT,TotalCount INT);

		
		--==========================================================
		INSERT INTO #BasicSearchRequirement
		SELECT DISTINCT RM.RequirementID
		FROM RequirementMaster RM WITH (NOLOCK)
		INNER JOIN ClientMaster CM WITH (NOLOCK)
			ON CM.ClientID = RM.ClientID
		INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)
			ON RST.RequirementID = RM.RequirementID
		WHERE StatusID IN (1, 7) -- Open Status/Pipeline
		
		
		--==========================================================
		--by Requirement Job Type
		--==========================================================
		IF LEN(ISNULL(@JobTypes,''))>0
			BEGIN
				INSERT INTO #BasicSearchRequirement
				SELECT RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN #BasicSearchRequirement tmp 
					ON tmp.RequirementID=RM.RequirementID
				WHERE JobTypeID IN (SELECT Data FROM dbo.Udf_SC_Split(@JobTypes, ','));
				
				SET @SCNT = @SCNT + 1;
				SET @IsFilter = 1;
			END

		--==========================================================
		--by Category
		--==========================================================
		IF @CategoryID IS NOT NULL
			BEGIN
				INSERT INTO #BasicSearchRequirement
				SELECT RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN #BasicSearchRequirement tmp 
					ON tmp.RequirementID=RM.RequirementID
				Inner join Categorymaster cat WITH(NOLOCK)
					ON cat.CategoryID=RM.CategoryID
				WHERE CategoryNAme IN (SELECT Data FROM dbo.Udf_SC_Split(@CategoryID, ','));
			
				SET @SCNT = @SCNT + 1;
				SET @IsFilter = 1;
			END	
		--==========================================================
		--Remote Option type
		--==========================================================

		IF @RemoteOptionTypeID IS NOT NULL
			BEGIN
				INSERT INTO #BasicSearchRequirement
				SELECT RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN #BasicSearchRequirement tmp 
					ON tmp.RequirementID=RM.RequirementID
				INNER JOIN RemoteOptionTypeMaster ROTM WITH(NOLOCK)
					ON ROTM.RemoteOptionTypeID=RM.RemoteOptionTypeID
					-- Code added by kunal---
                LEFT JOIN JobTitleMASter JT WITH (NOLOCK)
					ON RM.JobTitleID = JT.JobTitleID
					--code added by kunal--
				WHERE DisplayCaption IN (SELECT Data FROM dbo.Udf_SC_Split(@RemoteOptionTypeID, ','))
			    AND CONTAINS(JT.JobTitleText, @Keywords);
				--AND JT.JobTitleText=ISNULL(@Keywords,JT.JobTitleText)
				--AND @Keywords is null or JT.JobTitleText like '%' + @Keywords + '%';
				SET @SCNT = @SCNT + 1;				
			END	
			
		--==========================================================
		--By Location
		--==========================================================
		IF (@CountryID IS NOT NULL AND @CountryID > 0)
			BEGIN
				IF @StateIDs IS NULL AND @CityIDs IS NULL AND @ZipCodeIds IS NULL
					BEGIN
						INSERT INTO #BasicSearchRequirement
						SELECT RM.RequirementID
						FROM RequirementMaster RM WITH (NOLOCK)
						INNER JOIN #BasicSearchRequirement tmp 
							ON tmp.RequirementID=RM.RequirementID
						INNER JOIN RequirementLocation RL WITH (NOLOCK)
							ON RM.RequirementID = RL.RequirementID
						INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)
							ON RL.AddressID=RLOC.AddressID
						WHERE RLOC.CountryID=@CountryID
					END
				ELSE
					BEGIN
						INSERT INTO #BasicSearchRequirement
						SELECT RM.RequirementID
						FROM RequirementMaster RM WITH (NOLOCK)
						INNER JOIN #BasicSearchRequirement tmp 
							ON tmp.RequirementID=RM.RequirementID
						INNER JOIN RequirementLocation RL WITH (NOLOCK)
							ON RM.RequirementID = RL.RequirementID
						INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)
							ON RL.AddressID=RLOC.AddressID
						INNER JOIN (
							SELECT ZIPCodeID
							FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)
								WHERE ZCM.CountryID=@CountryID AND ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ','))
							UNION 
							SELECT ZIPCodeID
							FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)
								WHERE ZCM.CountryID=@CountryID AND ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ','))
							UNION 
							SELECT ZIPCodeID
							FROM ZIPCodeMaster ZCM WITH(NOLOCK)
							WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))
						)x on x.ZIPCodeID=RLOC.ZIPCodeID				
				
					END
				SET @SCNT = @SCNT + 1;
			END
		
		--==========================================================
		--By Zipcode with given mile within a redius
		--==========================================================
		IF @ZipCode IS NOT NULL
			BEGIN
				IF @Miles = 0 OR @Miles IS NULL
					BEGIN
						SET @Miles = 10;
					END

				SELECT @StartLatitude = Latitude
				   ,@StartLongitude = Longitude
				FROM Zipcodemaster WITH (NOLOCK)
				WHERE ZipCode = @ZipCode;
				
				SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);
				SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;
				SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);
				SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;
				SET @HighLongitude = @StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165)));
				SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;
				SET @IsFilter = 1;
			
				INSERT INTO #BasicSearchRequirement
				SELECT RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN #BasicSearchRequirement tmp 
					ON tmp.RequirementID=RM.RequirementID
				INNER JOIN RequirementLocation RL WITH (NOLOCK)
					ON RM.RequirementID = RL.RequirementID
				INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)
					ON RL.AddressID=RLOC.AddressID
				WHERE RLOC.CountryID=@CountryID
					AND (RLOC.Longitude BETWEEN @LowLongitude AND @HighLongitude
					AND RLOC.Latitude BETWEEN @LowLatitude AND @HighLatitude)
				
				SET @SCNT = @SCNT + 1
				SET @IsFilter = 1
			END
		
		--==========================================================
		--By Jobtitle and Keywords
		--==========================================================
		IF @Keywords IS NOT NULL AND @Keywords <> '""'
			BEGIN
				INSERT INTO #BasicSearchRequirement
				SELECT DISTINCT RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN #BasicSearchRequirement tmp 
					ON tmp.RequirementID=RM.RequirementID
				INNER JOIN JobTitleMASter JT WITH (NOLOCK)
					ON RM.JobTitleID = JT.JobTitleID
				WHERE CONTAINS(JT.JobTitleText, @Keywords)
				UNION
				SELECT DISTINCT
					RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN #BasicSearchRequirement tmp 
					ON tmp.RequirementID=RM.RequirementID
				WHERE CONTAINS(RM.RequirementJobDescription, @Keywords)

				SET @SCNT = @SCNT + 1
				SET @IsFilter = 1
			END
		
		--==========================================================
		--By Company
		--==========================================================
		IF @CompanyID IS NOT NULL AND @CompanyID <> 0
			BEGIN
				INSERT INTO #BasicSearchRequirement
				SELECT DISTINCT RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK)
					ON RUT.RequirementID = RM.RequirementID AND RUT.IsRequirementAssignedActive = 1
				WHERE RUT.CompanyID = @CompanyID;
			SET @SCNT = @SCNT + 1
		END;
		
		--==========================================================
		--Final Compare
		--==========================================================
		;WITH CTE AS (SELECT ROW_NUMBER() OVER (PARTITION BY RequirementID ORDER BY RequirementID) RN,RequirementID
			FROM #BasicSearchRequirement
		)		
		INSERT INTO #TempRequirementIDs
			SELECT CTE.RequirementID 
			FROM CTE
			INNER JOIN RequirementMaster RM
				ON CTE.RequirementID = RM.RequirementID
			WHERE RN = @SCNT
			ORDER BY RM.CreatedDate DESC,RM.RequirementID DESC



		;WITH t1 AS (SELECT bsm.RequirementID
			,IsSearchPriority
			,[NO]=CASE
					WHEN ReqPrioritySearch.IsSearchPriority IS NULL OR ReqPrioritySearch.IsSearchPriority = 0 THEN 
					CASE WHEN @IsFilter = 1 THEN 4 
						ELSE 
							CASE WHEN RM.RemoteOptionTypeID = 2 OR RM.RemoteOptionTypeID IS NULL THEN 0 ELSE 2 END
						END
					ELSE 
						CASE WHEN @IsFilter = 1 THEN 4 ELSE 3 END
				END

			FROM #TempRequirementIDs bsm
			INNER JOIN RequirementMaster RM WITH (NOLOCK) ON bsm.RequirementID = RM.RequirementID
			LEFT JOIN (SELECT RequirementID,IsSearchPriority
				FROM RequirementPriorityTxn WITH (NOLOCK)
				WHERE IsSearchPriority = 1
				GROUP BY RequirementID,IsSearchPriority
				) ReqPrioritySearch ON ReqPrioritySearch.RequirementID = bsm.RequirementID
			)

		INSERT INTO #TempReq
		SELECT RequirementID
			  ,IsSearchPriority
			  ,[NO]
			  ,COUNT(1) OVER () TotalCount
		FROM t1		
		

		--SELECT * FROM #TempReq
		

		SELECT
			RM.RequirementID
		   ,RM.RequirementCode
		   ,CAST(ISNULL(RM.IsNationwide, 0) AS BIT) AS IsNationwide
		   ,ISNULL(RM.RemoteOptionTypeID, 0) AS RemoteOptionTypeID
		   ,RemoteOptionTypeName=(CASE
				WHEN ROTM.DisplayText = 'Yes' THEN 'Remote'
				WHEN ROTM.DisplayText = 'Possible' THEN 'Possibly remote'
				WHEN ROTM.DisplayText = 'Temporary' THEN 'Temporarily remote'
				WHEN ROTM.DisplayText = 'Partial' THEN 'Partially remote'
				ELSE ''
			END) 
		   ,JT.JobTitleText
		   ,RD.CreatedDate
		   ,RM.RequirementOpenDate
		   ,RequirementDuration=CASE WHEN RM.JobTypeID = 5 THEN 'Permanent'
				ELSE ISNULL(RM.RequirementDuration, '0')
			END 
		   ,RR.BillRateFromClient
		   ,RR.PayRateToCandidate
		   ,RM.RequirementCloseTentativeDate
		   ,RM.RequirementJobDescription
		   ,RequirementJobDescriptionText=REPLACE(REPLACE(REPLACE(dbo.Udf_SC_StripHTML(RM.RequirementJobDescription), '&amp;', ''), '&nbsp;', ''), '\r\n', '')
		   ,S.SelectionID
		   ,RequirementCityName=CM.CityName
		   ,RequirementState=SM.StateShortName
		   ,RequirementZipcode=ZCM.ZIPCode		   
		   ,SM.StateName
		   ,RequirementAddress=COALESCE(CM.CityName + ', ', '') + COALESCE(SM.StateShortName + ' ', '') + ISNULL(ZCM.ZIPCode, '') 		   
		   ,ZCM.Latitude
		   ,ZCM.Longitude
           ,UPPER(ISNULL(NULLIF(RST.RequirementShiftTimingFrom, '') + ' To ' + RST.RequirementShiftTimingTo, '')) AS ShiftTimeOne
           ,UPPER(ISNULL(NULLIF(RST.RequirementSecondShiftTimingFrom, '') + ' To ' + RST.RequirementSecondShiftTimingTo, '')) AS ShiftTimeTwo
           ,UPPER(ISNULL(NULLIF(RST.RequirementThirdShiftTimingFrom, '') + ' To ' + RST.RequirementThirdShiftTimingTo, '')) AS ShiftTimeThree
		   ,StatusName=CASE
				WHEN ACM.ActionID IN (1, 2) THEN 'Applied'
				WHEN ACM.ActionID = 3 THEN 'Submission'
				WHEN ACM.ActionID = 4 THEN 'Shortlisted'
				WHEN ACM.ActionID = 5 THEN 'Interview'
				WHEN ACM.ActionID = 6 THEN 'Offer Received'
				WHEN ACM.ActionID = 7 THEN 'Hired'
				WHEN ACM.ActionID = 8 THEN 'Not Selected'
				ELSE ''
			END 
		   ,CTM.CategoryName
		   ,JobPostDuration=CASE
				WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 12 THEN CONVERT(VARCHAR(20), RM.CreatedDate, 107)
				WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 8 THEN '8 Month ago'
				WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 6 THEN '6 Month ago'
				WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 4 THEN '4 Month ago'
				WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 2 THEN '2 Month ago'
				WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 1 THEN '1 Month ago'
				WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 15 THEN '15 Days ago'
				WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 7 THEN '7 Days ago'
				WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 1 THEN '1 Days ago'
				WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) <= 1 THEN 'Today'
			END
		   ,ShareUrl=(SELECT URLName FROM dbo.WebsiteURL WITH(NOLOCK) WHERE URLID = 2)+ LTRIM(STR(RM.RequirementID))		   
		   ,bsm.TotalCount
		   ,RM.ClientID
		   ,TalentChannelID=2		   
		FROM #TempReq bsm
		INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = RM.RequirementID
		LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
		LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
		LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
		LEFT OUTER JOIN CityMaster CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
		LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) ON CM.StateID = SM.StateID
		LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
		LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
		LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID
		LEFT OUTER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID AND S.CandidateID = @CandidateID
		LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
		LEFT OUTER JOIN ActionMaster ACM WITH (NOLOCK) ON ACM.ActionID = SS.ActionID
		LEFT OUTER JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = RM.CategoryID
		LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
		LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON RUT.TeamLead = UM.UserID
		LEFT OUTER JOIN CompanyMaster COM WITH (NOLOCK) ON COM.CompanyID = UM.CompanyID
		LEFT OUTER JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK) ON ROTM.RemoteOptionTypeID = RM.RemoteOptionTypeID 
        LEFT OUTER JOIN RequirementPriorityTxn RPT WITH (NOLOCK) ON RM.RequirementID = RPT.RequirementID
        LEFT JOIN (SELECT RST.RequirementID,RequirementShiftTimingID=MIN(RequirementShiftTimingID)  FROM RequirementShiftTimings RST WITH (NOLOCK) 
			INNER JOIN #TempReq TT
				ON TT.RequirementID = RST.RequirementID
			GROUP BY RST.RequirementID				
			)ShiftTime ON ShiftTime.RequirementID=RM.RequirementID
		LEFT JOIN RequirementShiftTimings RST WITH (NOLOCK) ON RST.RequirementShiftTimingID = ShiftTime.RequirementShiftTimingID
		ORDER BY bsm.[NO] DESC
			,ISNULL(RequirementOpenDate,RM.CreatedDate) DESC
		OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY

		--drop table 
		DROP TABLE #BasicSearchRequirement;
		DROP TABLE #IsNationwideRequirement;
		DROP TABLE #TempRequirementIDs;
		DROP TABLE #TempReq;

		IF ((@SaveKeyword IS NOT NULL
			AND @SaveKeyword <> ''
			AND @SaveKeyword <> '""')
			OR (@CityIDs IS NOT NULL
			AND @CityIDs <> '')
			OR (@ZipCodeIds IS NOT NULL
			AND @ZipCodeIds <> '')
			OR (@StateIDs IS NOT NULL
			AND @StateIDs <> '')
			OR (@ZipCode IS NOT NULL
			AND @ZipCode <> ''
			AND @ZipCode <> '0'))
			AND @CandidateID IS NOT NULL
			AND @CandidateID > 0
			BEGIN
				EXEC dbo.usp_RTN_IU_CandidateSearchHistory @CandidateID = @CandidateID
					, ---1241107
					 @SearchKeywords = @SaveKeyword
					, ----N'SQL,JAVA,DOTNET,SERVICE,Analyst'
					 @ZipCode = @ZipCode
					,@Miles = @Miles
					,@Cities = @CityIDs
					,@States = @StateIDs;
			END
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	END CATCH;
END;

GO

