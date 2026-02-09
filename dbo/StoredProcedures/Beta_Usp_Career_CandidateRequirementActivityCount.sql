CREATE PROCEDURE [Beta_Usp_Career_CandidateRequirementActivityCount]
-- =============================================
-- Author		 : Vaibhavi Raval
-- Create date	 : 14/03/2019
-- Description	 : [CandidateRequirementActivityTxn] Get count of Candidate applied, saved and shared job.
-- Para.		 :  EXEC  [dbo].[Beta_Usp_Career_CandidateRequirementActivityCount]	 1242713
-- EXEC  [dbo].[Beta_Usp_Career_CandidateRequirementActivityCount]	 1242565
-- EXEC  [dbo].[Beta_Usp_Career_CandidateRequirementActivityCount]	 1242510
-- =============================================
/*
	Chnaged History 
	SrNo		Updated On		Updated By		DESC
	1			25-Sept-2023   Sunil Jadhav		Solved the zipcode value not converted to varchar. 
*/
--DECLARE		  
@CandidateID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT= 0, @TotalRCnt INT= 0;
             DECLARE @SCNT INT= 1, @IsZipCode INT= 0, @Keywords NVARCHAR(4000)= NULL, @CityIDs VARCHAR(200)= NULL, @ZipCode NVARCHAR(15)= '', @Miles INT= 10;
             SELECT @ZipCode = ZIPCode,
                    @CityIDs = @CityIDs
             FROM [dbo].[View_Candidate_Address] WITH (NOLOCK)
             WHERE CandidateID = @CandidateID;
             --SELECT @Keywords =  CandidateSkills  FROM [dbo].vw_CandidateSkills WITH(NOLOCK) WHERE CandidateID = @CandidateID
             SELECT @Keywords = '"'+LTRIM(REPLACE(REPLACE(CandidateSkills, '"', ''), ', ', '" OR "'))+'"'
             FROM [dbo].vw_CandidateSkills WITH (NOLOCK)
             WHERE CandidateID = @CandidateID;
             --SELECT @Keywords

 

 

             IF @CityIDs = '0'
                OR @CityIDs = ''
                 SET @CityIDs = NULL;
             IF @ZipCode = '0'
                OR @ZipCode = ''
                 SET @ZipCode = NULL;
             DECLARE @HighLatitude FLOAT;
             DECLARE @LowLatitude FLOAT;
             DECLARE @HighLongitude FLOAT;
             DECLARE @LowLongitude FLOAT;
             DECLARE @StartLatitude FLOAT;
             DECLARE @StartLongitude FLOAT;
             DECLARE @LatitudeRange FLOAT;
             DECLARE @LongitudeRange FLOAT;
             IF( /*@Zipcode <> 0
                AND */ @Zipcode <> ''
                AND @ZipCode IS NOT NULL)
                 BEGIN
                     --PRINT @Zipcode
                     SET @IsZipCode = 1;
                     IF(@Miles = ''
                        OR @Miles IS NULL)
                         SET @Miles = 10;
                     SELECT @StartLatitude = Latitude,
                            @StartLongitude = Longitude
                     FROM Zipcodemaster WITH (NOLOCK)
                     WHERE ZipCode = @Zipcode;
                     SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);
                     SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;
                     SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);
                     SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;
                     SET @HighLongitude = (@StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165))));
                     SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;
                 END;
             IF OBJECT_ID('tempdb..#BasicSearchRequirement') IS NOT NULL
                 BEGIN
                     DROP TABLE #BasicSearchRequirement;
                 END;
             IF OBJECT_ID('tempdb..#TempRequirementIDs') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempRequirementIDs;
                 END;
             IF OBJECT_ID('tempdb..#OpenRequirementIDs') IS NOT NULL
                 BEGIN
                     DROP TABLE #OpenRequirementIDs;
                 END;
             CREATE TABLE #BasicSearchRequirement(RequirementID INT);
             CREATE TABLE #TempRequirementIDs(RequirementID INT);
             CREATE TABLE #OpenRequirementIDs(RequirementID INT);

 

             --==========================================================
             --Main Result based on created Date and Requirement Status
             --==========================================================
             ---- FIRST INSERT ALL OPEN REQUIREMENT 
             ---- REQ STATUS OPEN AND OPEN/SLOT OVER - ADDED BY NEHAL T - 05/11/2017

 

             INSERT INTO #BasicSearchRequirement
                    SELECT RequirementID
                    FROM RequirementStatusTxn WITH (NOLOCK)
                    WHERE StatusID = 1
                    UNION ALL
                    SELECT RST.RequirementID ---, RD.ModifiedDate, rm.CreatedDate
                    FROM RequirementStatusTxn RST WITH (NOLOCK)
                         INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
                         INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                    WHERE StatusID = 6
                          AND ISNULL(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE());
             INSERT INTO #OpenRequirementIDs(RequirementID)
                    SELECT RequirementID
                    FROM #BasicSearchRequirement;

             --==========================================================
             --==========================================================
             --By Location
             --==========================================================
             IF @CityIDs IS NOT NULL
                AND @CityIDs <> ''
                AND @IsZipCode = 1
                 BEGIN
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                                 INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
                                 LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                                 LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                                 LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                                 LEFT OUTER JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID = ZCM.CityID
                                 LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.StateID
                            WHERE CM.CityID IN
                            (
                                SELECT DATA
                                FROM DBO.Split(@CityIDs, ',')
                            )
                            UNION
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                                 INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
                                 LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                                 LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                                 LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                                 LEFT OUTER JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID = ZCM.CityID
                                 LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.StateID
                            WHERE zcm.Longitude BETWEEN @LowLongitude AND @HighLongitude
                                  AND ZCM.Latitude BETWEEN @LowLatitude AND @HighLatitude;
        SET @SCNT = @SCNT + 1;
                 END;

             --==========================================================
             --==========================================================
             --By Jobtitle and Keywords
             --==========================================================
             IF @Keywords IS NOT NULL
                AND @Keywords <> ''
                 BEGIN
                     --Select 'Search ',  str(@SCNT), @Keywords

 

                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                                 INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
                                 LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
                            WHERE CONTAINS(JT.JobTitleText, @Keywords)
                            UNION
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                                 INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
                                 LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
                            WHERE CONTAINS(RM.RequirementJobDescription, @Keywords);
                     SET @SCNT = @SCNT + 1;
                 END;

 

             --Select   * from #BasicSearchRequirement
             --==========================================================
             --==========================================================
             --Final Compare
             --==========================================================
             WITH CTE
                  AS (SELECT ROW_NUMBER() OVER(PARTITION BY RequirementID ORDER BY RequirementID) RN,
                             RequirementID
                      FROM #BasicSearchRequirement
                      WHERE NOT EXISTS
                      (
                          SELECT *
                          FROM CandidateRequirementActivityTxn t
                          WHERE t.JobActivityTypeID = 1
                                AND t.RequirementID = #BasicSearchRequirement.RequirementID
                                AND t.CandidateID = @CandidateID
                      ))
                  SELECT @TotalRCnt = COUNT(1)
                  FROM CTE
                  WHERE RN = @SCNT;
             -------------------------------------------------------------------------
             IF(@CandidateID > 0
                AND @CandidateID IS NOT NULL)
                 BEGIN

 

				
                     SELECT  distinct JAT.JobActivityTypeID,
					   JAT.JobActivityTypeText+'s',
				 	   (select count(0) FROM Selection sa WITH (NOLOCK) where sa.CandidateID=@CandidateID) [Count],
                     @CandidateID AS CandidateID,
				  SetColor
				 FROM JobActivityType JAT WITH (NOLOCK)
                         where  JAT.JobActivityTypeID=1 
				 UNION ALL
                     SELECT JAT.JobActivityTypeID,
                            CASE
                                WHEN SUM(CASE
                                             WHEN CRA.CandidateID IS NOT NULL
                                             THEN 1
                                             ELSE 0
                                         END) > 1
                                THEN JAT.JobActivityTypeText+'s'
                                ELSE JAT.JobActivityTypeText+'s'
                            END JobActivityTypeText,
                            SUM(CASE
                                    WHEN CRA.CandidateID IS NOT NULL
                                    THEN 1
ELSE 0
                                END) [Count],
                            @CandidateID AS CandidateID,
                            SetColor
                     FROM JobActivityType JAT WITH (NOLOCK)
                          LEFT JOIN CandidateRequirementActivityTxn CRA WITH (NOLOCK) ON JAT.JobActivityTypeID = CRA.JobActivityTypeID
                                                                                         AND CRA.CandidateID = @CandidateID
                                                                                         AND (((JAT.JobActivityTypeID IN(2, 4) 
																			  --AND EXISTS
																				 --  (
																					--  SELECT 1
																					--  FROM #OpenRequirementIDs BR
																					--  WHERE BR.RequirementID = CRA.RequirementID
																				 --  )
																				   )
																					 --OR (JAT.JobActivityTypeID = 1)
																					 --AND 1 = 1)
																					 ))
                     WHERE JAT.JobActivityTypeID NOT IN(5, 3,1)
                     GROUP BY JAT.JobActivityTypeID,
                              JAT.JobActivityTypeText,
                              CRA.CandidateID,
                              SetColor
                     UNION ALL

				 SELECT jat.JobActivityTypeID,
                            CASE
                                WHEN @TotalRCnt > 1
                                THEN jat.JobActivityTypeText+'s'
                                ELSE jat.JobActivityTypeText+'s'
                            END JobActivityTypeText,
                            @TotalRCnt AS [Count],
                            @CandidateID AS CandidateID,
                            '#015876' AS SetColor
                     FROM JobActivityType JAT WITH (NOLOCK)
                     WHERE JobActivityTypeID = 5;
                 END;
             ELSE
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(0, 207);
                     RETURN;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
             SELECT *
             FROM dbo.UDF_GetSPStatusAndMessage(0, 207);
         END CATCH;
     END;

GO

