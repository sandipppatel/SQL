
CREATE PROCEDURE [dbo].[Usp_AI_Get_JobListByJobAlertMasterIDV2]
-- =============================================
-- Author     : Sunil Jadhav
-- Create date: 23/07/2025
-- Description: GET Zipcode-wise Open and Active jobs list.
-- EXEC Usp_AI_Get_JobListByJobAlertMasterIDV2 98
--
-- Sr.No   update on         updated by        reason
--1       01/Oct/2025        Namira Mujawar    Server was changed to RW UAT for candidate location
--2       06/Nov/2025        ChatGPT           Priority: JALT.StateID -> TenantMaster.StateID -> CandidateAddress.StateID; normalize state by name; scope remote by same location logic; include StateName in output
--3       24 Nov 2025        Sunil Jadhav      CAB 12292 added DE jobs with link server logic 
--4       03 Dec 2025        Sunil Jadhav      Added MILES varciable for flexy miles range based on candidate prefrence 
--5       10 Dec 2025        Sunil Jadhav      Added Enhancements related to Keyword search as well as location filters
-- =============================================
--DECLARE
    @CandidateJobAlertID INT = 1001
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
	                          FROM #Pref WHERE CityID   IS NOT NULL ),
    @StateID = (SELECT  '''' +STRING_AGG(CAST(StateID AS VARCHAR(20)), ',')+ ''''  
	                  FROM #Pref WHERE StateID  IS NOT NULL ),
    @CountryID = (SELECT TOP 1 ISNULL (CountryID,1) FROM #Pref WHERE CountryID IS NOT NULL ORDER BY SortID),
    @MILES = (SELECT TOP 1 Radius FROM #Pref ORDER BY SortID),
	@CandidateID =(SELECT TOP 1 CandidateID FROM #Pref)

----DROP TABLE #Pref
----SELECT @CandidateID,@ZipCode,@CityID,@StateID,@MILES,@CountryID,@keyword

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


        CREATE TABLE #BasicTemp 
        (  
            RequirementID INT,
            JobTitleText NVARCHAR(MAX),
            RequirementJobDescription NVARCHAR(MAX),
            StateName NVARCHAR (350),
            MetaDataSkill NVARCHAR(MAX),
            MetaDataJobTitle NVARCHAR(MAX),
			RequirementSourceID INT 
        );

        DECLARE 
            @IsLinked BIT = 0,
            @LinkedServerName NVARCHAR(100),
            @DatabaseName NVARCHAR(100),
            @CandidateIdRTN INT,
            @DynamicSQL NVARCHAR(MAX),
            @PageNoMax INT,
            @CompanyID INT = 1;

        DECLARE @LinkedServerID INT = 2,
                @TalentChannelID INT = 3,
                @IsLinkedServer BIT = 0,
                @IsActive BIT = 0,
                @Result BIT = 1,
                @query NVARCHAR(MAX);

        /* GET LINKED SERVER DETAILS */
        SELECT      
            @LinkedServerName = LinkedServerName,
            @DatabaseName = DatabaseName,
            @IsLinkedServer = IsLinkedServer,
            @IsActive = IsActive,
            @CompanyID = CompanyID
        FROM LinkedServerMaster WITH (NOLOCK)
        WHERE LinkedServerID = @LinkedServerID
          AND (@TalentChannelID IS NULL OR @TalentChannelID = 0 OR @TalentChannelID = TalentChannelID);

            IF (@IsLinkedServer = 1)
            BEGIN
                -- ensure the server is linked and reachable
                IF EXISTS (SELECT 1 FROM sys.servers WHERE name = @LinkedServerName AND is_linked = 1)
                BEGIN
                    SET @IsLinked = 1;
                END;
            END

            IF (@IsLinked = 1)
            BEGIN
                /*
                  Build dynamic call in a safer way: quote FilterStateName properly
                  and avoid NULL->'' pitfalls. This string will be executed locally,
                  which will call the linked server's four-part proc.
                */

----SELECT @CityID,@StateID,@ZipCode,@StartLatitude,@StartLongitude,@FilterStateName,@MILES,@keyword

      SET @query = 
       'EXEC [' + REPLACE(@LinkedServerName, ']', ']]') + '].' + QUOTENAME(@DatabaseName) + '.dbo.Usp_AI_GetAll_JobListByJobAlertMasterIDV2 ' +
       '@CityID = ' + ISNULL(CAST(@CityID AS NVARCHAR(100)), 'NULL') + ',' +
       ' @StateID = ' + ISNULL(CAST(@StateID AS NVARCHAR(100)), 'NULL') + ',' +
       ' @ZipCode = ' + CASE WHEN @ZipCode IS NULL THEN 'NULL' ELSE '''' + REPLACE(@ZipCode, '''', '''''') + '''' END + ',' +
       ' @StartLatitude = ' + ISNULL(CAST(@StartLatitude AS NVARCHAR(50)), 'NULL') + ',' +
       ' @StartLongitude = ' + ISNULL(CAST(@StartLongitude AS NVARCHAR(50)), 'NULL') + ',' +
       ' @FilterStateName = ' +
             CASE WHEN @FilterStateName IS NULL THEN 'NULL'
                  ELSE '''' + REPLACE(@FilterStateName, '''', '''''') + ''''
             END + ',' +
       ' @MILES = ' + ISNULL(CAST(@MILES AS NVARCHAR(20)), 'NULL') + ',' +
       ' @keyWord = ' +
             CASE WHEN @keyWord IS NULL THEN 'NULL'
                  ELSE '''' + REPLACE(@keyWord, '''', '''''') + ''''
             END;

                PRINT 'Dynamic linked-server exec: ' + @query;

				
                -- Execute and insert results
      INSERT INTO #BasicTemp (RequirementID, JobTitleText, RequirementJobDescription, StateName, 
	               MetaDataSkill, MetaDataJobTitle,RequirementSourceID)
             EXEC (@query);  -- if the remote proc is long-running, check remote_query_timeout on the server
            END;
        -- return whatever the remote proc returned (or empty if none)
        SELECT RequirementID, JobTitleText, RequirementJobDescription, StateName, MetaDataSkill, MetaDataJobTitle,RequirementSourceID
        FROM #BasicTemp;

        DROP TABLE #BasicTemp;
		DROP TABLE #Pref;
        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH
END

GO

