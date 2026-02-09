
CREATE PROCEDURE [dbo].[Usp_RangamWorks_GET_RequirementsByCandidateJobAlertlocation]   
-- =============================================   
-- Author      : Sunil Jadhav 
-- Create date : 14-11-2025   
-- Description : Get Requirements by CandidateJobAlert Location    
-- Parameters desc:  
--==============================================   
/*Change History  
---------------------------------------------------------  
SrNo	Updated Date		UpdatedBy			DESC  
--1        24 Nov 2025        Sunil Jadhav    CAB 12292  added DE jobs with link server logic 
--2        03 Dec 2025        Sunil Jadhav    Added MILES varciable for flexy miles range based on candidate prefrence 
*/  
--DECLARE 
    @CandidateJobAlertID INT = 0

AS 
BEGIN 
BEGIN TRY 
    SET NOCOUNT ON;

    DECLARE  
        @ZipCode        VARCHAR(30)= '', 
        @CityID         INT = NULL,  
        @StateID        INT = NULL,  
        @CountryID      INT = NULL, 
        @StartLatitude  FLOAT = NULL, 
        @StartLongitude FLOAT = NULL, 
        @MILES          INT = NULL, 
        @GEO1           GEOGRAPHY, 
        @ZipCode1       VARCHAR(30) = '';

    /*========================================================
      FETCH ZIP, CITY, STATE, COUNTRY
    ========================================================*/
    SELECT  
        @ZipCode    = (SELECT TOP 1 ZIPCode FROM ZIPCodeMaster WITH(NOLOCK) WHERE ZIPCodeID = JALT.ZIPCode),
        @CityID     = VW.CityID,
        @StateID    = VW.StateID,
        @CountryID  = VW.CountryID,
        @MILES      = JALT.Radius,
        @ZipCode1   = VW.ZipCode
    FROM CandidateJobAlertLocationTxn JALT WITH (NOLOCK)
         LEFT JOIN CandidateJobAlert CJA WITH (NOLOCK) ON JALT.CandidateJobAlertID = CJA.CandidateJobAlertID
         LEFT JOIN Beta_vw_Candidate_Address VW WITH (NOLOCK) ON VW.CandidateID = CJA.CandidateID
    WHERE JALT.CandidateJobAlertID = @CandidateJobAlertID;


	IF @MILES IS NULL Or @MILES ='' 
	BEGIN
	 SET @MILES=15
	END 
	
    /*========================================================
      FETCH LAT/LONG IF ZIP FOUND
    ========================================================*/
    IF @ZipCode IS NOT NULL
    BEGIN
        SELECT  
            @StartLatitude  = Latitude,
            @StartLongitude = Longitude
        FROM Zipcodemaster ZM WITH (NOLOCK)
             INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.ZipCodeID = ZM.ZipCodeID
        WHERE ZM.ZipCode = @ZipCode;
    END;

    /*========================================================
      TEMP TABLE
    ========================================================*/
    CREATE TABLE #BasicTemp 
    (      
        RequirementID INT,
        StateName VARCHAR(250),
        RequirementSourceID INT
    );

    DECLARE 
        @IsLinked BIT,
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

    /*========================================================
      GET LINKED SERVER DETAILS
    ========================================================*/
    SELECT      
        @LinkedServerName = LinkedServerName,
        @DatabaseName = DatabaseName,
        @IsLinkedServer = IsLinkedServer,
        @IsActive = IsActive,
        @CompanyID = CompanyID
    FROM LinkedServerMaster WITH (NOLOCK)
    WHERE LinkedServerID = @LinkedServerID
      AND (@TalentChannelID IS NULL OR @TalentChannelID = 0 OR @TalentChannelID = TalentChannelID);

    /*========================================================
      CHECK IF REMOTE PROC EXISTS
    ========================================================*/
    IF (@IsActive = 1)
    BEGIN
        DECLARE @SqlQuery NVARCHAR(MAX) = '
        IF EXISTS (
            SELECT 1 FROM [' + @LinkedServerName + '].[' + @DatabaseName + '].sys.procedures 
            WHERE name = ''Usp_RangamWorks_GetAll_RequirementsByCandidateJobAlertlocation''
        )
        SET @Result = 1
        ELSE
        SET @Result = 0';

        EXEC sp_executesql @SqlQuery, N'@Result INT OUTPUT', @Result OUTPUT;

        IF (@IsLinkedServer = 1 AND @Result = 1)
        BEGIN
            IF EXISTS (SELECT 1 
                       FROM sys.servers 
                       WHERE name = @LinkedServerName AND is_linked = 1)
            BEGIN
                SET @IsLinked = 1;
            END;

            IF (@IsLinked = 1)
            BEGIN
                /*========================================================
                  BUILD SAFE DYNAMIC SQL (FIXED)
                ========================================================*/
                SET @query = 
                    'EXEC [' + @LinkedServerName + '].' + @DatabaseName + '.dbo.Usp_RangamWorks_GetAll_RequirementsByCandidateJobAlertlocation ' +
                    '@CityID = ' + ISNULL(CAST(@CityID AS NVARCHAR(20)), 'NULL') + ',' +
                    ' @StateID = ' + ISNULL(CAST(@StateID AS NVARCHAR(20)), 'NULL') + ',' +
                    ' @ZipCode = ' + CASE WHEN @ZipCode IS NULL THEN 'NULL' ELSE '''' + @ZipCode + '''' END + ',' +
                    ' @StartLatitude = ' + ISNULL(CAST(@StartLatitude AS NVARCHAR(50)), 'NULL') + ',' +
                    ' @StartLongitude = ' + ISNULL(CAST(@StartLongitude AS NVARCHAR(50)), 'NULL')+ ',' +
					' @ZipCode1='+CASE WHEN @ZipCode1 IS NULL THEN 'NULL' ELSE '''' + @ZipCode1 + '''' END +','+
					' @MILES='+ ISNULL(CAST(@MILES AS NVARCHAR(20)), 'NULL')
					;

                PRINT @query;

                INSERT INTO #BasicTemp (RequirementID, StateName, RequirementSourceID)
                EXEC(@query);
            END;
        END;

        SELECT Top 100 RequirementID, StateName, RequirementSourceID FROM #BasicTemp;

        DROP TABLE #BasicTemp;
    END;

END TRY 
BEGIN CATCH 
    EXEC dbo.uspErrorHandling;
    SELECT 0 AS CandidateID;
END CATCH;

SET NOCOUNT OFF;
END;

GO

