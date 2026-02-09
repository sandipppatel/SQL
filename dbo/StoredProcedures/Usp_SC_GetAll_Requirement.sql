
CREATE PROCEDURE[Usp_SC_GetAll_Requirement]

/*
	Author		 :	Haresh 
	Created date :	28-Aug-2014
	Description	 :	List Of open requirement to display in career.rangam.com
 	Parameters	 :	EXEC	 [dbo].[Usp_SC_GetAll_Requirement]
							@PageNo = 0,
							@PageSize = 20,
							@Keywords = null,
							@CityIDs = NULL,
							@StateIDs = NULL,
							@JobWithinDay=0,
							@CategoryID = NULL,
							@CandidateID =0,
							@ZipCode = NULL,
							@Miles = 0,
							@ClientID  = 3403,
							@CompanyID =0,
							@JobTypes = NULL,
							@SortBy = 2,
							@OrderBy = NULL,
							@CountryID = 1,
							@ZipCodeIds = NULL,
							@IsNationwideJob = 1,
							@IsRemoteJob = 0
  
 Updated By : Haresh Kyada
 Updated Date : 27 SEPT 2022
 DESC : All SP logic updated as existing ATS client wise Requirement list
 Update by: Nevish on 3rd January, 2023 -> Only show jobs which are Min and Max Pay Rate grater than 0
 /*===========================================================================
--Restructure by :  Nevish Jariwala
--Restructure by :  19/Jan/2023
--Purposed : Show salary only on location which have california low
--=============================================================================
--Change History :
--Sr.No      Name			Date            CAB ID          Changes 
--1)		 Sunil Jadhav   10 Feb 2023     8801	        keyword & miles search does not work correctly.
2			 Suchit			15-08-2023		9800			Condition added for IsTLApproved ()
3			 Suchit			13-09-2023		9927			Condition added for Total Count
===============================================================================*/
	*/
--DECLARE  
@PageNo INT = 1,
@PageSize INT = 10,
@Keywords NVARCHAR(500) = NULL,
@CityIDs VARCHAR(200) = NULL,
@StateIDs VARCHAR(200) = NULL,
@JobWithinDay INT = 0,
@CategoryID VARCHAR(200) = 0,
@CandidateID INT = 0,
@ZipCode CHAR(11) = NULL,
@Miles INT = 30,
@ClientID INT = 1307,
@CompanyID INT = 0,
@JobTypes VARCHAR(25) = NULL,
@SortBy INT = 2,
@OrderBy VARCHAR(25) = NULL,
@CountryID INT = 1,
@ZipCodeIds AS NVARCHAR(500) = NULL,
@IsNationwideJob AS BIT = 1,
@IsRemoteJob AS BIT = 0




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

		IF @ZipCode = '0' OR @ZipCode = ''
			BEGIN
				SET @ZipCode = NULL;
			END;
		IF @ClientID IS NULL
			BEGIN
				SET @ClientID = 0;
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
		CREATE TABLE #LocationSalaryTxnData (RequirementID INT, IsSalaryVisible BIT);
		
		--==========================================================
		--By Client and Display the default Open Status/Pipeline
		--==========================================================
		IF @ClientID IS NOT NULL AND @ClientID <> 0 
			BEGIN
				INSERT INTO #BasicSearchRequirement
				SELECT DISTINCT RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN ClientMaster CM WITH (NOLOCK)
					ON CM.ClientID = RM.ClientID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)
					ON RST.RequirementID = RM.RequirementID
				LEFT JOIN RequirementVisibilityTxn RVT WITH (NOLOCK)  
					ON RST.RequirementID = RVT.RequirementID
				WHERE 
				StatusID IN (1, 7, 14) 		 
					AND (RVT.IsNotVisibleOnPortal IS NULL OR RVT.IsNotVisibleOnPortal = 0)
				--StatusID IN (1, 7) -- Open Status/Pipeline
					AND CM.ClientID = @ClientID
				--SET @SCNT = @SCNT + 1;

				-- Only show jobs which are Min and Max Pay Rate grater than 0.				
				Insert into #LocationSalaryTxnData
					SELECT RM.RequirementID, ISNULL(LST.IsSalaryVisible,0) AS IsSalaryVisible
					FROM RequirementMaster RM WITH(NOLOCK)
					INNER JOIN vw_RequirementLocation ReqL WITH(NOLOCK) ON ReqL.RequirementID = RM.RequirementID
					INNER JOIN LocationSalaryTxn LST WITH(NOLOCK) ON LST.CountryID = ReqL.CountryID AND LST.StateID = ReqL.StateID	
						AND ((LST.CityID = 0 AND 1=1) OR (LST.CityID > 0 AND LST.CityID = ReqL.CityID))
						AND IsSalaryVisible = 1;

				Insert into #BasicSearchRequirement
				SELECT RM.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK)
						LEFT JOIN RequirementRate RATE WITH (NOLOCK) ON RATE.RequirementID = RM.RequirementID
						LEFT OUTER JOIN #LocationSalaryTxnData LST WITH (NOLOCK) ON LST.RequirementID = RM.RequirementID
					--WHERE RATE.MinPayRate > 0 AND RATE.MaxPayRate > 0 AND RM.ClientID = @ClientID
					WHERE ((LST.RequirementID IS NULL AND 1 = 1) OR 
					(LST.RequirementID IS NOT NULL AND RATE.MinPayRate > 0 AND RATE.MaxPayRate > 0)) AND RM.ClientID = @ClientID;
				set @SCNT = @SCNT+1;				
		END;
		
		--==========================================================
		--Based on past job how many days past job to view or search
		--==========================================================
		IF @JobWithinDay IS NOT NULL AND @JobWithinDay > 0
			BEGIN 
				DECLARE @Days int=-1				
				IF @JobWithinDay = 2
					BEGIN
						SET @Days=-5
					END
				ELSE IF @JobWithinDay = 3
					BEGIN
						SET @Days=-10
					END
				ELSE IF @JobWithinDay = 4
					BEGIN
						SET @Days=-30
					END
				
				INSERT INTO #BasicSearchRequirement
						SELECT RM.RequirementID
						FROM RequirementMaster RM WITH (NOLOCK)
						INNER JOIN #BasicSearchRequirement tmp 
							ON tmp.RequirementID=RM.RequirementID
						INNER JOIN RequirementDates RD WITH (NOLOCK)
							ON RD.RequirementID = RM.RequirementID
						INNER JOIN RequirementStatusTxn RSS WITH (NOLOCK)
							ON RSS.RequirementID = RM.RequirementID
							LEFT JOIN RequirementVisibilityTxn RVT WITH (NOLOCK)  
					ON RST.RequirementID = RVT.RequirementID
						WHERE RD.CreatedDate >= DATEADD(DAY, @Days, GETDATE())
						AND StatusID IN (1, 7, 14) 		 
					AND (RVT.IsNotVisibleOnPortal IS NULL OR RVT.IsNotVisibleOnPortal = 0);
				SET @SCNT = @SCNT + 1;
			END
		
		--select @SCNT 'after past job'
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
				WHERE CategoryID IN (SELECT Data FROM dbo.Udf_SC_Split(@CategoryID, ','));
			
				SET @SCNT = @SCNT + 1;
				SET @IsFilter = 1;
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
		--==========================================================
		--By Remote wise
		--==========================================================
		IF @IsRemoteJob = 1
			BEGIN
				DELETE FROM #BasicSearchRequirement 
				WHERE RequirementID IN 
					(SELECT RM.RequirementID 
					FROM RequirementMaster RM WITH (NOLOCK)
						WHERE RM.RemoteOptionTypeID = 2
						OR RM.RemoteOptionTypeID IS NULL)

				--DELETE FROM #IsNationwideRequirement
				--WHERE RequirementID IN 
				--	(SELECT RM.RequirementID
				--	FROM RequirementMaster RM WITH (NOLOCK)
				--	WHERE RM.RemoteOptionTypeID = 2
				--		OR RM.RemoteOptionTypeID IS NULL)
			END
		--==========================================================

		--==========================================================
		--By Nationwide
		--==========================================================
		IF @IsNationwideJob = 0
			BEGIN
				DELETE FROM #BasicSearchRequirement
				WHERE RequirementID IN (SELECT
							RM.RequirementID
						FROM RequirementMaster RM WITH (NOLOCK)
						WHERE RM.IsNationwide = 1)

				--DELETE FROM #IsNationwideRequirement
				--WHERE RequirementID IN (SELECT
				--			RM.RequirementID
				--		FROM RequirementMaster RM WITH (NOLOCK)
				--		WHERE RM.IsNationwide = 1)
			END
		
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

	----Extra filter for Keywords Search -----------------------------------

IF @Keywords IS NOT NULL AND @Keywords <> '""'
		BEGIN
		;WITH t1 AS (SELECT bsm.RequirementID
			,ReqPrioritySearch.IsSearchPriority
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
			INNER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
			LEFT JOIN (SELECT RequirementID,IsSearchPriority
				FROM RequirementPriorityTxn WITH (NOLOCK)
				WHERE IsSearchPriority = 1
				GROUP BY RequirementID ,IsSearchPriority
				) ReqPrioritySearch ON ReqPrioritySearch.RequirementID = bsm.RequirementID
             WHERE CONTAINS(RM.RequirementJobDescription, @Keywords) OR CONTAINS(JT.JobTitleText, @Keywords)
			)	
		INSERT INTO #TempReq
		SELECT RequirementID
			  ,IsSearchPriority
			  ,[NO]
			  ,COUNT(1) OVER () TotalCount
		FROM t1	
		END
	ELSE 
	BEGIN
		WITH t1 AS (
		
		SELECT bsm.RequirementID
			,ReqPrioritySearch.IsSearchPriority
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
				GROUP BY RequirementID ,IsSearchPriority
				) ReqPrioritySearch ON ReqPrioritySearch.RequirementID = bsm.RequirementID
			)	
		INSERT INTO #TempReq
		SELECT RequirementID
			  ,IsSearchPriority
			  ,[NO]
			  ,COUNT(1) OVER () TotalCount
		FROM t1	
		END
			
		--select * from #TempReq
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
		   ,CM.CityName
		   ,SM.StateName
		   ,RequirementAddress=COALESCE(CM.CityName + ', ', '') + COALESCE(SM.StateShortName + ' ', '') + ISNULL(ZCM.ZIPCode, '') 		   
		   ,ZCM.Latitude
		   ,ZCM.Longitude
           ,UPPER(ISNULL(NULLIF(RST.RequirementShiftTimingFrom, '') + ' To ' + RST.RequirementShiftTimingTo, '')) AS ShiftTimeOne
           ,UPPER(ISNULL(NULLIF(RST.RequirementSecondShiftTimingFrom, '') + ' To ' + RST.RequirementSecondShiftTimingTo, '')) AS ShiftTimeTwo
           ,UPPER(ISNULL(NULLIF(RST.RequirementThirdShiftTimingFrom, '') + ' To ' + RST.RequirementThirdShiftTimingTo, '')) AS ShiftTimeThree
		   ,IsApplyThroughSourceAbled =
			CASE
				WHEN EXISTS (SELECT
							1
						FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
						WHERE CRA.RequirementID = RM.RequirementID
						AND Candidateid = @CandidateID
						AND JobActivityTypeID = 1) THEN 1
				ELSE 0
			END
		   ,IsSavedThroughSourceAbled =
                CASE
                    WHEN EXISTS (SELECT
                                1
                            FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
                            WHERE CRA.RequirementID = RM.RequirementID
                            AND Candidateid = @CandidateID
                            AND JobActivityTypeID = 2) THEN 1
                    ELSE 0
                END
		   ,IsSharedThroughSourceAbled =
			CASE
				WHEN EXISTS (SELECT
							1
						FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
						WHERE CRA.RequirementID = RM.RequirementID
						AND Candidateid = @CandidateID
						AND JobActivityTypeID = 3) THEN 1
				ELSE 0
			END
		   ,IsViewedThroughSourceAbled =
			CASE
				WHEN EXISTS (SELECT
							1
						FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
						WHERE CRA.RequirementID = RM.RequirementID
						AND Candidateid = @CandidateID
						AND JobActivityTypeID = 4) THEN 1
				ELSE 0
			END
		   ,IsApplyThrough =
			CASE
				WHEN EXISTS (SELECT
							1
						FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
						WHERE CRA.RequirementID = RM.RequirementID
						AND Candidateid = @CandidateID
						AND JobActivityTypeID = 1) THEN 1
				ELSE 0
			END
		   ,IsSavedThrough =
			CASE
				WHEN EXISTS (SELECT
							1
						FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
						WHERE CRA.RequirementID = RM.RequirementID
						AND Candidateid = @CandidateID
						AND JobActivityTypeID = 2) THEN 1
				ELSE 0
			END
		   ,IsSharedThrough =
			CASE
				WHEN EXISTS (SELECT
							1
						FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
						WHERE CRA.RequirementID = RM.RequirementID
						AND Candidateid = @CandidateID
						AND JobActivityTypeID = 3) THEN 1
				ELSE 0
			END
		   ,IsViewedThrough =
			CASE
				WHEN EXISTS (SELECT
							1
						FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
						WHERE CRA.RequirementID = RM.RequirementID
						AND Candidateid = @CandidateID
						AND JobActivityTypeID = 4) THEN 1
				ELSE 0
			END
            ,ViewedThroughDate =
			CASE
				WHEN EXISTS (SELECT 1 FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK) WHERE CRA.RequirementID = RM.RequirementID AND Candidateid = @CandidateID AND JobActivityTypeID = 4) 
                    THEN (SELECT TOP 1 CONVERT(VARCHAR(19), CRA.JobActivityDate, 126) 
                            FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK) 
                            WHERE CRA.RequirementID = RM.RequirementID AND CRA.CandidateID = @CandidateID AND CRA.JobActivityTypeID = 4 ORDER BY 1 DESC)
				    ELSE NULL
			END
		   ,StatusName=CASE
				WHEN ACM.ActionID IN (1, 2) THEN 'Applied'
				WHEN ACM.ActionID = 3 THEN 'Submission'
				WHEN ACM.ActionID = 4 THEN 'Shortlisted'
				WHEN ACM.ActionID = 5 THEN 'Interview'
				WHEN ACM.ActionID = 6 THEN 'Offer Received'
				WHEN ACM.ActionID = 7 THEN 'Hired'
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
		   ,DisplayUserName=ISNULL(UM.DisplayUserName, 'SourceAbled Team')
		   ,UserEmail=ISNULL(UM.UserEmail, 'contact@sourceabled.com')
		   ,Mobile=CASE
				WHEN ISNULL(UM.CellPhone, UM.WorkPhone) IS NULL THEN CONCAT('908-704-8843 ', 'X', LTRIM(STR(ISNULL(UM.Extension, '124'))))
				ELSE ISNULL(UM.CellPhone, UM.WorkPhone)
			END 
		   ,ShareUrl=(SELECT URLName FROM dbo.WebsiteURL WITH(NOLOCK) WHERE URLID = 2)+ LTRIM(STR(RM.RequirementID))		   
		   ,IfAttachment=CASE WHEN EXISTS (SELECT 1
						FROM RequirementAttachment WITH (NOLOCK)
						WHERE RequirementID = bsm.RequirementID) THEN 1
				ELSE 0
			END 
		   ,bsm.IsSearchPriority
		   ,bsm.[NO]
		   ,IsPriority=CAST(ISNULL(RPT.IsSearchPriority, 0) AS BIT) 
		   --,bsm.TotalCount
		   ,COUNT(0) OVER () AS TotalCount
		   ,ISNULL(LST.IsSalaryVisible,0) AS IsSalaryVisible
		   ,JTM.JobTypeText
		FROM #TempReq bsm
		INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = RM.RequirementID
		LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
		LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
		LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
		LEFT OUTER JOIN CityMaster CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
		LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) ON CM.StateID = SM.StateID
		LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
		LEFT JOIN JobTypeMaster JTM WITH (NOLOCK)
			ON JTM.JobTypeID = rm.JobTypeID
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
		LEFT OUTER JOIN #LocationSalaryTxnData LST WITH (NOLOCK) ON LST.RequirementID = RM.RequirementID	
		WHERE 
		((RUT.IsTLApproved IS NOT NULL AND RUT.IsTLApproved = 1))
		AND ((RequirementCloseTentativeDate IS NOT NULL AND CAST(RequirementCloseTentativeDate AS DATE) 
		>= CAST(GETDATE() AS DATE)) OR (RequirementCloseTentativeDate IS NULL AND 1=1))		 
		ORDER BY bsm.[NO] DESC
			,ISNULL(RequirementOpenDate,RM.CreatedDate) DESC
		OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY

		--drop table 
		DROP TABLE #BasicSearchRequirement;
		DROP TABLE #IsNationwideRequirement;
		DROP TABLE #TempRequirementIDs;
		DROP TABLE #TempReq;
		DROP TABLE #LocationSalaryTxnData;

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

