

CREATE PROCEDURE [dbo].[Usp_AI_Get_TA_JobListByJobAlertMasterIDV2]
-- =============================================
-- Author     : Sunil Jadhav
-- Create date: 31/12/2025
-- Description: GET Zipcode-wise Open and Active jobs list.
-- EXEC Usp_AI_Get_TA_JobListByJobAlertMasterIDV2 98
--
-- Sr.No   update on         updated by        reason
-- =============================================
----DECLARE
    @CandidateJobAlertID INT = 0
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
       DECLARE @ZipCode NVARCHAR(150) = '',
                @CityID VARCHAR(100) = NULL,
                @StateID VARCHAR(100) = NULL,
                @CountryID INT = NULL,
                @CandidateID INT = NULL,
                @FilterStateName NVARCHAR(350) = NULL,
				
				@keyWord VARCHAR (350)=(SELECT '(' + STRING_AGG('"' + value + '"', ' OR ') + ')'
                                                      FROM CandidateJobAlert WITH (NOLOCk)
                                                      CROSS APPLY STRING_SPLIT(keyWord, ',') 
				                                 WHERE CandidateJobAlertID =@CandidateJobAlertID)
         											 ;

        DECLARE @StartLatitude FLOAT, @StartLongitude FLOAT, @MILES INT = NULL;
        DECLARE @GEO1 GEOGRAPHY = NULL;

        /* 1) Load candidate context */
IF OBJECT_ID('tempdb..#Pref') IS NOT NULL
BEGIN
    DROP TABLE #Pref;
END

CREATE TABLE #Pref
(   SortID      INT IDENTITY(1,1) Primary Key,
    ZIPCode     INT,
    CityID      INT,
    StateID     INT,
    CountryID   INT,
    Radius      INT,
	CandidateID INT   
);

INSERT INTO #Pref (ZIPCode, CityID, StateID, CountryID, Radius,CandidateID)
SELECT JALT.ZIPCode, JALT.CityID, JALT.StateID, JALT.CountryID, JALT.Radius,CJA.CandidateID 
FROM CandidateJobAlertLocationTxn JALT WITH (NOLOCK)
LEFT JOIN CandidateJobAlert CJA WITH (NOLOCK) ON CJA.CandidateJobAlertID = JALT.CandidateJobAlertID
        WHERE JALT.CandidateJobAlertID = @CandidateJobAlertID;
SELECT  
    @ZipCode = (SELECT '''' + STRING_AGG(CAST(ZM.ZIPCode AS VARCHAR(20)), ',') + '''' 
	                       FROM zipCodeMaster ZM WITH (NOLOCK)
	                   INNER JOIN #Pref ON ZM.ZipCodeID=#Pref.Zipcode
					   WHERE #Pref.ZIPCode IS NOT NULL ),
    @CityID =  (SELECT '''' + STRING_AGG(CAST(CityID AS VARCHAR(20)), ',') + '''' 
	                          FROM #Pref WHERE CityID IS NOT NULL ),
    @StateID = (SELECT  '''' +STRING_AGG(CAST(StateID AS VARCHAR(20)), ',')+ ''''  
	                  FROM #Pref WHERE StateID  IS NOT NULL ),
    @CountryID = (SELECT TOP 1 ISNULL (CountryID,1) FROM #Pref WHERE CountryID IS NOT NULL ORDER BY SortID),
    @MILES = (SELECT TOP 1 Radius FROM #Pref ORDER BY SortID),
	@CandidateID =(SELECT TOP 1 CandidateID FROM #Pref)

----DROP TABLE #Pref
------SELECT @CandidateID AS CandidateID ,@ZipCode AS ZipCode,@CityID AS CityID,@StateID AS StateID ,@MILES AS MILES,@CountryID AS CountryID,@keyword AS keyword

IF @MILES IS NULL or @MILES ='' OR @MILES=0
		BEGIN
		SET @MILES=15
		END 

    IF (@StateID IS NOT NULL)
        BEGIN
            SELECT  
               @FilterStateName = 
			   '''' + STRING_AGG(CAST(SM.StateName AS NVARCHAR(100)), ',') + ''''
                FROM StateMaster SM WITH (NOLOCK)
                WHERE SM.StateID IN (SELECT VALUE FROM STRING_SPLIT(SUBSTRING(@StateID, 2, LEN(@StateID) - 2),','))
        END   

 IF @ZipCode IS NOT NULL AND LTRIM(RTRIM(@ZipCode)) <> ''
        BEGIN
            SELECT TOP 1 @StartLatitude = Latitude,
                          @StartLongitude = Longitude
            FROM ZipCodeMaster ZM WITH (NOLOCK)
            JOIN AddressMaster AM WITH (NOLOCK) ON AM.ZIPCodeID = ZM.ZIPCodeID
            WHERE ZM.ZIPCode IN (SELECT VALUE FROM STRING_SPLIT(@zipcode, ','));

    IF @StartLatitude IS NOT NULL AND @StartLongitude IS NOT NULL
                SET @GEO1 = GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326);
            ELSE
                SET @ZipCode = NULL; -- fall back to City/State
        END

--IF Candidate has not prefred any location 
 IF ((@ZipCode IS NULL OR LTRIM(RTRIM(@ZipCode)) <> '') 
          AND (@StateID IS NULL OR @CityID IS NULL OR @CountryID IS NOT NULL))
 BEGIN
        /* 2) Fallback to TenantMaster.StateID */
     IF (@StateID IS NULL)
        BEGIN
            SELECT TOP 1 @StateID = TM.StateID
            FROM CandidateMaster CM WITH (NOLOCK)
            JOIN TenantMaster TM WITH (NOLOCK) ON TM.TenantMasterID = CM.TenantMasterID
            WHERE CM.CandidateID = @CandidateID;
        END

        /* 3) Fallback to Candidate Address view */
        IF (@StateID IS NULL OR @CityID IS NULL OR @CountryID IS NULL)
        BEGIN
            SELECT TOP 1
                   @CityID    = COALESCE(@CityID, CAST (VW.CityID AS VARCHAR(20))),
                   @StateID   = COALESCE(@StateID, CAST (VW.StateID AS VARCHAR(20))),
                   @CountryID = COALESCE(@CountryID, VW.CountryID)
            FROM Beta_vw_Candidate_Address VW WITH (NOLOCK)
            WHERE VW.CandidateID = @CandidateID;
        END

        /* 4) Normalize to StateName */
        IF (@StateID IS NOT NULL)
        BEGIN
            SELECT  
                 @FilterStateName = '''' + STRING_AGG(CAST(SM.StateName AS NVARCHAR(100)), ',') + ''''
        FROM StateMaster SM WITH (NOLOCK)
        WHERE --SM.StateID IN (SELECT VALUE FROM STRING_SPLIT(@StateID, ','))
		SM.StateID IN ( SELECT CAST(REPLACE(value, '''', '') AS INT)
                         FROM STRING_SPLIT(@StateID, ',')
                         WHERE TRY_CAST(REPLACE(value, '''', '') AS INT) IS NOT NULL
                          );
        END

        /* 5) Build geography from ZIP */
 IF @ZipCode IS NOT NULL AND LTRIM(RTRIM(@ZipCode)) <> ''
        BEGIN
            SELECT TOP 1 @StartLatitude = Latitude,
                          @StartLongitude = Longitude
            FROM ZipCodeMaster ZM WITH (NOLOCK)
            JOIN AddressMaster AM WITH (NOLOCK) ON AM.ZIPCodeID = ZM.ZIPCodeID
            WHERE ZM.ZIPCode = @ZipCode;

    IF @StartLatitude IS NOT NULL AND @StartLongitude IS NOT NULL
                SET @GEO1 = GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326);
            ELSE
                SET @ZipCode = NULL; -- fall back to City/State
        END
END

		-----------------------------
			-- DROP TEMP TABLES IF EXISTS
			-----------------------------
			IF OBJECT_ID('tempdb..#ZipLatLong') IS NOT NULL DROP TABLE #ZipLatLong;
			IF OBJECT_ID('tempdb..#FinalZipcodes') IS NOT NULL DROP TABLE #FinalZipcodes;

			-----------------------------
			-- TABLE TO STORE INPUT ZIP LAT/LONG
			-----------------------------
			CREATE TABLE #ZipLatLong
			(
				ID INT IDENTITY(1,1),
				ZipCode NVARCHAR(15),
				Latitude DECIMAL(9,5),
				Longitude DECIMAL(9,5)
			);

			-----------------------------
			-- INSERT LAT/LONG FOR INPUT ZIP CODES
			-----------------------------
			IF (@ZipCode IS NOT NULL AND @ZipCode <> '')
			BEGIN
				INSERT INTO #ZipLatLong (ZipCode, Latitude, Longitude)
				SELECT DISTINCT 
					   AD.ZipCode,
					   AD.Latitude,
					   AD.Longitude
				FROM Beta_vw_AddressDetail AD WITH (NOLOCK)
				WHERE AD.ZipCode IN (SELECT VALUE FROM STRING_SPLIT(@ZipCode, ','));
			END

			-----------------------------
			-- TABLE TO STORE FINAL ZIP LIST
			-----------------------------
			CREATE TABLE #FinalZipcodes
			(
				ID INT IDENTITY(1,1) PRIMARY KEY,
				ZipCode NVARCHAR(15)
			);

			-----------------------------
			-- LOOP THROUGH ALL INPUT ZIP LAT/LONG
			-----------------------------
			DECLARE @Loop INT = 1,
					@Max INT,
					@CurZip NVARCHAR(15),
					@Lat FLOAT,
					@Long FLOAT,
					@Geo GEOGRAPHY,
					@LatDelta FLOAT,
					@LonDelta FLOAT;

			SELECT @Max = COUNT(*) FROM #ZipLatLong;

			WHILE @Loop <= @Max
			BEGIN
				SELECT @CurZip = ZipCode,
					   @Lat    = Latitude,
					   @Long   = Longitude
				FROM #ZipLatLong
				WHERE ID = @Loop;

				-- Create geography point for this ZIP
				SET @Geo = GEOGRAPHY::Point(@Lat, @Long, 4326);

				----------------------------------------------------
				-- BOUNDING BOX CALCULATION FOR THIS ZIP (PER-ZIP)
				----------------------------------------------------
				SET @LatDelta = @MILES / 69.0;

				SET @LonDelta = CASE 
									WHEN ABS(@Lat) >= 89.9 THEN 180
									ELSE @MILES / (69.172 * ABS(COS(RADIANS(@Lat))))
								END;

				----------------------------------------------------
				-- FETCH ALL ZIPs WITHIN RANGE FOR THIS ZIP
				----------------------------------------------------
				INSERT INTO #FinalZipcodes (ZipCode)
				SELECT DISTINCT AD.ZipCode
				FROM Beta_vw_AddressDetail AD WITH (NOLOCK)
				WHERE 
					AD.Latitude BETWEEN (@Lat - @LatDelta) AND (@Lat + @LatDelta)
					AND AD.Longitude BETWEEN (@Long - @LonDelta) AND (@Long + @LonDelta)
					AND ROUND(@Geo.STDistance(
							GEOGRAPHY::Point(AD.Latitude, AD.Longitude, 4326)
					) / 1609.344, 2) <= @MILES
					AND CountryID=1;

				SET @Loop = @Loop + 1;
			END


        DECLARE @StartDate DATETIME = DATEADD(wk, DATEDIFF(wk, 0, GETDATE()), 0),
                @EndDate   DATETIME = DATEADD(wk, DATEDIFF(wk, 0, GETDATE()), 5);

        ----------------------------------------------------------------
        -- #ActiveFiledPos
        ----------------------------------------------------------------
IF OBJECT_ID('tempdb..#ActiveFiledPos') IS NOT NULL
BEGIN
    DROP TABLE #ActiveFiledPos;
END
        CREATE TABLE #ActiveFiledPos (
            RequirementID INT NOT NULL,
            ActiveFiledPos INT NOT NULL
        );

        INSERT INTO #ActiveFiledPos (RequirementID, ActiveFiledPos)
        SELECT S.RequirementID, COUNT(0) AS ActiveFiledPos
        FROM Selection S WITH (NOLOCK)
        JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
        JOIN OfferAcceptedTXN OTXN WITH (NOLOCK) ON OTXN.MultipleSelectionID = MS.MultipleSelectionID
        JOIN EmploymentOfferAcceptedTXN EOTXN WITH (NOLOCK) ON EOTXN.OfferAcceptedTXNID = OTXN.OfferAcceptedTXNID
        JOIN dbo.Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOTXN.EmploymentOATXNID
        JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
        WHERE RM.RequirementID IN
        (
            SELECT s.RequirementID
            FROM Selection s WITH (NOLOCK)
            JOIN MultipleSelection ms WITH (NOLOCK) ON ms.SelectionID = s.SelectionID
            WHERE ms.ActionTakenDate BETWEEN @StartDate AND @EndDate
        )
        GROUP BY S.RequirementID;

        CREATE CLUSTERED INDEX ix_ActiveFiledPos_ReqID ON #ActiveFiledPos(RequirementID);

        ----------------------------------------------------------------
        -- #ReqDtl: create temp table + insert using bounding box prefilter before STDistance
        ----------------------------------------------------------------
IF OBJECT_ID('tempdb..#ReqDtl') IS NOT NULL
BEGIN
    DROP TABLE #ReqDtl;
END
        CREATE TABLE #ReqDtl (
            RequirementID INT NOT NULL,
            JobTitleText VARCHAR(500) NULL,
            RequirementJobDescription NVARCHAR(MAX) NULL
        );

        INSERT INTO #ReqDtl (RequirementID, JobTitleText, RequirementJobDescription)
        SELECT DISTINCT RM.RequirementID, JTM.JobTitleText, RM.RequirementJobDescription
        FROM RequirementMaster RM WITH (NOLOCK)
        JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
        JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
        JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
        JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID
        LEFT JOIN StateMaster RSM WITH (NOLOCK) ON RSM.StateID = AD.StateID
        WHERE RM.CompanyID = 1
          AND RST.StatusID IN (1,6,11,10)
          AND CAST(RM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR,-1,GETDATE()) AS DATE)
          AND (RM.RequirementJobDescription IS NOT NULL AND RM.RequirementJobDescription <> '')
          AND (((@FilterStateName IS NULL AND @ZipCode IS NULL AND @CityID IS NULL) AND 1=2)
                OR( AD.ZIPCode  in (Select Distinct ZipCode FROM #FinalZipcodes))
                --OR (@CityID IS NOT NULL AND @CityID <>'' AND 
				            --       AD.CityID IN (SELECT VALUE FROM STRING_SPLIT(@CityID,',')))
							OR (
									@CityID IS NOT NULL 
									AND @CityID <>'' 
									AND AD.CityID IN (
										SELECT TRY_CAST(REPLACE(value, '''', '') AS INT)
										FROM STRING_SPLIT(@CityID, ',')
										WHERE TRY_CAST(REPLACE(value, '''', '') AS INT) IS NOT NULL
									)
								)
                OR (@FilterStateName IS NOT NULL AND @FilterStateName <>''
				                   AND RSM.StateName IN (SELECT VALUE FROM STRING_SPLIT(@FilterStateName,',')))
                )
              ;
       

        INSERT INTO #ReqDtl (RequirementID, JobTitleText, RequirementJobDescription)
        SELECT DISTINCT RM.RequirementID, JTM.JobTitleText, RM.RequirementJobDescription
        FROM RequirementMaster RM WITH (NOLOCK)
        JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
        JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
        JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
        JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID
        LEFT JOIN StateMaster RSM WITH (NOLOCK) ON RSM.StateID = AD.StateID
        WHERE RM.CompanyID = 1
          AND RM.RequirementID IN
            ( SELECT s.RequirementID
              FROM Selection s WITH (NOLOCK)
              JOIN MultipleSelection ms WITH (NOLOCK) ON ms.SelectionID = s.SelectionID
              WHERE ms.ActionTakenDate BETWEEN @StartDate AND @EndDate )
          AND (RM.PositionsOpened - ISNULL((SELECT T.ActiveFiledPos FROM #ActiveFiledPos T WHERE T.RequirementID = RM.RequirementID), 0)) >= 1
          AND CAST(RM.CreatedDate AS DATE) <> CAST(GETDATE() AS DATE)
          AND RST.StatusID IN (1,6,11)
          AND CAST(RM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR,-1,GETDATE()) AS DATE)
          AND (RM.RequirementJobDescription IS NOT NULL AND RM.RequirementJobDescription <> '')
		  AND (((@FilterStateName IS NULL AND @ZipCode IS NULL AND @CityID IS NULL) AND 1=2)
                OR( AD.ZIPCode  in (Select Distinct ZipCode FROM #FinalZipcodes))
                OR (@CityID IS NOT NULL AND @CityID <>'' AND 
				           AD.CityID IN-- (SELECT VALUE FROM STRING_SPLIT(@CityID,','))
						   (SELECT TRY_CAST(REPLACE(value, '''', '') AS INT) AS CityID
                                 FROM STRING_SPLIT(@CityID, ',')
                                 WHERE TRY_CAST(REPLACE(value, '''', '') AS INT) IS NOT NULL)
						   )
                OR (@FilterStateName IS NOT NULL AND @FilterStateName <>''
				                   AND RSM.StateName IN (SELECT VALUE FROM STRING_SPLIT(@FilterStateName,',')))
                )
              ;


        INSERT INTO #ReqDtl (RequirementID, JobTitleText, RequirementJobDescription)
        SELECT DISTINCT RM.RequirementID, JTM.JobTitleText, RM.RequirementJobDescription
        FROM RequirementMaster RM WITH (NOLOCK)
        JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
        JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
        JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
        JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID
        LEFT JOIN StateMaster RSM WITH (NOLOCK) ON RSM.StateID = AD.StateID
        WHERE RM.CompanyID = 1
          AND RST.StatusID IN (1,6,11,10)
          AND IsRemoteLocation = 1
          AND CAST(RM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR,-1,GETDATE()) AS DATE)
          AND (RM.RequirementJobDescription IS NOT NULL AND RM.RequirementJobDescription <> '')
		  AND (((@FilterStateName IS NULL AND @ZipCode IS NULL AND @CityID IS NULL) AND 1=2)
                OR( AD.ZIPCode  in (Select Distinct ZipCode FROM #FinalZipcodes))
                --OR (@CityID IS NOT NULL AND @CityID <>'' AND 
				            --       AD.CityID IN (SELECT VALUE FROM STRING_SPLIT(@CityID,',')))
							OR (
								@CityID IS NOT NULL 
								AND @CityID <>'' 
								AND AD.CityID IN (
									SELECT TRY_CAST(REPLACE(value, '''', '') AS INT)
									FROM STRING_SPLIT(@CityID, ',')
									WHERE TRY_CAST(REPLACE(value, '''', '') AS INT) IS NOT NULL
								)
							)
                OR (@FilterStateName IS NOT NULL AND @FilterStateName <>''
				                   AND RSM.StateName IN (SELECT VALUE FROM STRING_SPLIT(@FilterStateName,',')))
                )
              ;


        CREATE CLUSTERED INDEX ix_ReqDtl_ReqID ON #ReqDtl(RequirementID);

IF OBJECT_ID('tempdb..#finalReqDtl') IS NOT NULL
BEGIN
    DROP TABLE #finalReqDtl;
END
        CREATE TABLE #finalReqDtl (RequirementID INT ,
		       JobTitleText VARCHAR(200) ,
		       RequirementJobDescription VARCHAR(MAX))

        INSERT INTO #finalReqDtl (RequirementID, JobTitleText, RequirementJobDescription)
        
		SELECT R.RequirementID, R.JobTitleText, R.RequirementJobDescription 
		FROM #ReqDtl R
        INNER JOIN RequirementMaster RM WITH (NOLOCK) ON R.RequirementID=RM.RequirementID
        INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
        INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
        WHERE NULLIF(LTRIM(RTRIM(@keyWord)), '') IS NOT NULL AND CONTAINS(JTM.JobTitleText, @keyWord);

CREATE CLUSTERED INDEX ix_finalReqDtl_ReqID ON #finalReqDtl(RequirementID);

--SELECT * FROM #ReqDtl
--SELECT * FROM #finalReqDtl
        ----------------------------------------------------------------
        -- #JobCollectionRequirements (use bbox prefilter + null-check for @GEO1)
        ----------------------------------------------------------------
IF OBJECT_ID('tempdb..#JobCollectionRequirements') IS NOT NULL
BEGIN
    DROP TABLE #JobCollectionRequirements;
END
        CREATE TABLE #JobCollectionRequirements (
            RequirementID INT NOT NULL,
            StateName NVARCHAR(350) NULL,
            RequirementSourceID INT NULL
        );


     IF @ZipCode IS NOT NULL OR @CityID IS NOT NULL OR @FilterStateName IS NOT NULL
        BEGIN
            INSERT INTO #JobCollectionRequirements (RequirementID, StateName, RequirementSourceID)
            SELECT DISTINCT JC_Zipcode.JobCollectionID AS RequirementID,
                   JC_Zipcode.StateName,
                   3 AS RequirementSourceID
            FROM vw_JobCollectionWithLocationValueIndexed JC_Zipcode WITH (NOLOCK)
            WHERE 
			JC_Zipcode.ZipCode IN (
                SELECT DISTINCT ZipCode
                FROM Beta_vw_AddressDetail AD4 WITH (NOLOCK)
                WHERE (ZipCode IN (SELECT DISTINCT ZipCode FROM #FinalZipcodes) 
				  --OR-- CITY FILTER
      --              ( @CityID IS NOT NULL AND @CityID <>''
					 --               AND AD4.CityID IN(SELECT VALUE FROM STRING_SPLIT (@CityID,','))
					 OR (
						@CityID IS NOT NULL 
						AND @CityID <>'' 
						AND AD4.CityID IN (
							SELECT TRY_CAST(REPLACE(value, '''', '') AS INT)
							FROM STRING_SPLIT(@CityID, ',')
							WHERE TRY_CAST(REPLACE(value, '''', '') AS INT) IS NOT NULL
						)
					)
                    OR -- STATE FILTER
                    (@FilterStateName IS NOT NULL AND @FilterStateName <>''  
					             AND AD4.StateName IN (SELECT VALUE FROM STRING_SPLIT(@FilterStateName,',')))
                     )
	     ----AND EXISTS (Select 1 FROM AIDataLake.DBO.RequirementsMetaData RM WITH (NOLOCK)
				  ----                WHERE SourceID=3
						----		  AND RM.RequirementID=JC_Zipcode.JobCollectionID)
								  ) ; 
								  --;
        END
        ELSE
        BEGIN
            -- No geo filtering - keep original logic but ensure we don't evaluate STDistance when @GEO1 is NULL
            INSERT INTO #JobCollectionRequirements (RequirementID, StateName, RequirementSourceID)
            SELECT DISTINCT JC_Zipcode.JobCollectionID AS RequirementID,
                   JC_Zipcode.StateName,
                   3 AS RequirementSourceID
            FROM vw_JobCollectionWithLocationValueIndexed JC_Zipcode WITH (NOLOCK)
            WHERE JC_Zipcode.ZipCode IN (SELECT VALUE FROM STRING_SPLIT (@ZipCode,','))
			 AND EXISTS (Select 1 FROM AIDataLake.DBO.RequirementsMetaData RM WITH (NOLOCK)
				                  WHERE SourceID=3
								  AND RM.RequirementID=JC_Zipcode.JobCollectionID) ;
        END

CREATE CLUSTERED INDEX ix_JobCollectionReq_ReqID ON #JobCollectionRequirements(RequirementID);

CREATE TABLE #FinalJobCollectionRequirements( RequirementID INT NOT NULL,
            StateName NVARCHAR(350) NULL,
            RequirementSourceID INT NULL)
INSERT INTO #FinalJobCollectionRequirements (RequirementID, StateName, RequirementSourceID)
SELECT JC.RequirementID, JC.StateName, JC.RequirementSourceID 
from #JobCollectionRequirements JC
INNER JOIN vw_JobCollectionWithLocationValueIndexed JCI ON JC.RequirementID=JCI.JobCollectionID
INNER JOIN JobCollection Jobc WITH (NOLOCK) ON JC.RequirementID=JobC.JobCollectionID
WHERE NULLIF(LTRIM(RTRIM(@keyWord)), '') IS NOT NULL AND CONTAINS(JobC.JobTitle, @keyWord);

CREATE CLUSTERED INDEX ix_finalJobCollectionReq_ReqID ON #finalJobCollectionRequirements(RequirementID);
----SELECT *  FROM #JobCollectionRequirements
----SELECT * FROM #finalJobCollectionRequirements
        ----------------------------------------------------------------
        -- @RequMetaDataID table variable
        ----------------------------------------------------------------
        DECLARE @RequMetaDataID TABLE
        (
            ID INT IDENTITY(1,1),
            RequirementsMetaDataID INT,
            RequirementID INT,
            SourceID INT
        );

        INSERT INTO @RequMetaDataID (RequirementsMetaDataID, RequirementID, SourceID)
        SELECT RequirementsMetaDataID, RequirementID, SourceID
        FROM AIDataLake.DBO.RequirementsMetaData WITH (NOLOCK)
        WHERE RequirementID IN (SELECT DISTINCT RequirementID FROM #FinalReqDtl)
          AND SourceID IN (1,2);

        INSERT INTO @RequMetaDataID (RequirementsMetaDataID, RequirementID, SourceID)
        SELECT RequirementsMetaDataID, RequirementID, SourceID
        FROM AIDataLake.DBO.RequirementsMetaData WITH (NOLOCK)
        WHERE RequirementID IN (SELECT DISTINCT RequirementID FROM #FinalJobCollectionRequirements)
          AND SourceID = 3;

        ----------------------------------------------------------------
        -- Final output: join #FinalReqDtl and #FinalJobCollectionRequirements with metadata
        ----------------------------------------------------------------
        IF EXISTS (SELECT 1 FROM #FinalReqDtl) OR EXISTS (SELECT 1 FROM #FinalJobCollectionRequirements)
        BEGIN
            -- Part A: From #FinalReqDtl
            SELECT DISTINCT
                   RD.RequirementID,
                   RD.JobTitleText,
                   RD.RequirementJobDescription,
                   SM.StateName AS StateName,
                   MetaDataSkill =
                       STUFF((
                           SELECT ', ' + SMd.SkillName
                           FROM AIDataLake.DBO.SkillsMetadata SMd WITH (NOLOCK)
                           JOIN @RequMetaDataID RMD
                             ON SMd.RequirementsMetaDataID = RMD.RequirementsMetaDataID AND RMD.SourceID <> 3
                           WHERE RMD.RequirementID = RD.RequirementID
                           ORDER BY SMd.MetaDataSkillID DESC
                           FOR XML PATH(''), TYPE
                       ).value('.','NVARCHAR(MAX)'), 1, 2, ''),
                   MetaDataJobTitle =
                       STUFF((
                           SELECT ', ' + JTMD.JobTitleText
                           FROM AIDataLake.DBO.JobTitleMetaData JTMD WITH (NOLOCK)
                           JOIN @RequMetaDataID RMD
                             ON JTMD.RequirementsMetaDataID = RMD.RequirementsMetaDataID AND RMD.SourceID <> 3
                           WHERE RMD.RequirementID = RD.RequirementID
                           ORDER BY JTMD.JobTitleMetaDataID DESC
                           FOR XML PATH(''), TYPE
                       ).value('.','NVARCHAR(MAX)'), 1, 2, ''),
                CASE WHEN RL2.companyID = 1 THEN 1
                     WHEN RL2.companyID = 14 THEN 2
                     ELSE 1 END AS RequirementSourceID
            FROM #FinalReqDtl RD
            JOIN RequirementLocation RL2 WITH (NOLOCK) ON RL2.RequirementID = RD.RequirementID
            JOIN Beta_vw_AddressDetail AD2 WITH (NOLOCK) ON AD2.AddressID = RL2.AddressID
            LEFT JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = AD2.StateID

            UNION ALL

            -- Part B: From JobCollection (source 3)
            SELECT DISTINCT
                   JC.JobCollectionID AS RequirementID,
                   JC.JobTitle,
                   JC.JobDescription,
                   JC.StateName AS StateName,
                   MetaDataSkill =
                       STUFF((
                           SELECT ', ' + SMd.SkillName
                           FROM AIDataLake.DBO.SkillsMetadata SMd WITH (NOLOCK)
                           JOIN @RequMetaDataID RMD
                             ON SMd.RequirementsMetaDataID = RMD.RequirementsMetaDataID AND RMD.SourceID = 3
                           WHERE RMD.RequirementID = JC.JobCollectionID
                           ORDER BY SMd.MetaDataSkillID DESC
                           FOR XML PATH(''), TYPE
                       ).value('.','NVARCHAR(MAX)'), 1, 2, ''),
                   MetaDataJobTitle =
                       STUFF((
                           SELECT ', ' + JTMD.JobTitleText
                           FROM AIDataLake.DBO.JobTitleMetaData JTMD WITH (NOLOCK)
                           JOIN @RequMetaDataID RMD
                             ON JTMD.RequirementsMetaDataID = RMD.RequirementsMetaDataID AND RMD.SourceID = 3
                           WHERE RMD.RequirementID = JC.JobCollectionID
                           ORDER BY JTMD.JobTitleMetaDataID DESC
                           FOR XML PATH(''), TYPE
                       ).value('.','NVARCHAR(MAX)'), 1, 2, ''),
                   3 AS RequirementSourceID
            FROM JobCollection JC WITH (NOLOCK)
            INNER JOIN #FinalJobCollectionRequirements RD ON JC.JobCollectionID = RD.RequirementID
            ;
        END
        ELSE
        BEGIN
            SELECT
                NULL AS RequirementID,
                NULL AS JobTitleText,
                NULL AS RequirementJobDescription,
                NULL AS StateName,
                NULL AS MetaDataSkill,
                NULL AS MetaDataJobTitle,
				NULL AS RequirementSourceID;
        END

        ----------------------------------------------------------------
        -- Cleanup
        ----------------------------------------------------------------
        DROP TABLE #ActiveFiledPos;
        DROP TABLE #ReqDtl;
        DROP TABLE #JobCollectionRequirements;
		DROP TABLE #finalReqDtl;
		DROP TABLE #FinalJobCollectionRequirements;
		DROP TABLE #ZipLatLong;
		DROP TABLE #FinalZipcodes;
		DROP TABLE #Pref;
        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH
END

GO

