
CREATE PROCEDURE[Usp_SC_GetAll_RTN_CandidateRequirementActivityCount]
-- =============================================
-- Author		 : Sandip Patel.
-- Create date	 : 28-12-2017 
-- Description	 : [CandidateRequirementActivityTxn] Get count of Candidate applied, saved and shared job.
-- Para.		 : EXEC  [dbo].[Usp_SC_GetAll_RTN_CandidateRequirementActivityCount]	 5009
-- =============================================
--DECLARE		  
@CandidateID INT = 0
AS
     BEGIN
         BEGIN TRY
             ---SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0, @TotalRCnt INT= 0;
             DECLARE @SCNT INT= 1, @IsZipCode INT= 0, @Keywords NVARCHAR(500)= NULL, @CityIDs VARCHAR(200)= NULL, @ZipCode CHAR(11)= NULL, @Miles INT= 10;
             SELECT @ZipCode = ZIPCode,
                    @CityIDs = @CityIDs
             FROM [dbo].[vw_SC_Candidate_Address] WITH (NOLOCK)
             WHERE CandidateID = @CandidateID;
             --SELECT @Keywords =  CandidateSkills  FROM [dbo].vw_SC_CandidateSkills WITH(NOLOCK) WHERE CandidateID = @CandidateID
             SELECT @Keywords = '"'+LTRIM(REPLACE(REPLACE(CandidateSkills, '"', ''), ', ', '" OR "'))+'"'
             FROM [dbo].vw_SC_CandidateSkills WITH (NOLOCK)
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
             IF(@Zipcode <> '0'
                AND @Zipcode <> ''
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

		  Insert Into #OpenRequirementIDs (RequirementID)
		  Select RequirementID from #BasicSearchRequirement
	  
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
                                FROM DBO.Udf_SC_Split(@CityIDs, ',')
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

             --Select @SCNT, * from #BasicSearchRequirement
             --==========================================================
             --==========================================================
             --Final Compare
             --==========================================================
             WITH CTE
                  AS (SELECT ROW_NUMBER() OVER(PARTITION BY RequirementID ORDER BY RequirementID) RN,
                             RequirementID
                      FROM #BasicSearchRequirement 
				  Where NOT EXISTS (SELECT * FROM CandidateRequirementActivityTxn t	  
								    WHERE t.JobActivityTypeID = 1 
									   and t.RequirementID = #BasicSearchRequirement.RequirementID 
									   and t.CandidateID = @CandidateID)
			 		AND NOT EXISTS(SELECT 1 FROM Selection S WITH(NOLOCK) WHERE S.CandidateID =@CandidateID AND S.RequirementID = #BasicSearchRequirement.RequirementID)
					)
                  SELECT @TotalRCnt = COUNT(1)
                  FROM CTE
                  WHERE RN = @SCNT;

		  -------------------------------------------------------------------------
             IF(@CandidateID > 0
                AND @CandidateID IS NOT NULL)
                 BEGIN

			 ;WITH CandidateActivity as(
    
SELECT  distinct JAT.JobActivityTypeID,
					   CASE WHEN JAT.JobActivityTypeID = 1 then 
						  JAT.JobActivityTypeText+'s' 
					   ELSE
						  JAT.JobActivityTypeText
					   END
					   AS JobActivityTypeText,
				 	   CASE WHEN JAT.JobActivityTypeID =1 THEN 
					   (select count(1) FROM Selection sa WITH (NOLOCK) where sa.CandidateID=@CandidateID) 
					   WHEN JAT.JobActivityTypeID = 6 THEN 
					   (select Count(1) FROM Selection sa WITH (NOLOCK) 
					   INNER JOIN MultipleSelection MS WITH(NOLOCK) ON SA.SelectionID = ms.SelectionID
					   INNER JOIN SingleSelection SS WITH(NOLOCK) ON SA.SelectionID = SS.SelectionID
     where sa.CandidateID = @CandidateID and Ms.ActionTaken = 5 AND SS.ActionId = Ms.ActionTaken
)
					   WHEN JAT.JobActivityTypeID = 7 THEN 
					   (select Count(1) FROM Selection sa WITH (NOLOCK) 
					   inner join MultipleSelection MS WITH(NOLOCK) ON SA.SelectionID = ms.SelectionID
					   INNER JOIN SingleSelection SS WITH(NOLOCK) ON SA.SelectionID = SS.SelectionID
     where sa.CandidateID = @CandidateID and Ms.ActionTaken = 6 AND SS.ActionId = Ms.ActionTaken
)
					   WHEN JAT.JobActivityTypeID = 7 THEN 
					   (select Count(1) FROM Selection sa WITH (NOLOCK) 
					   inner join MultipleSelection MS WITH(NOLOCK) ON SA.SelectionID = ms.SelectionID
					   INNER JOIN SingleSelection SS WITH(NOLOCK) ON SA.SelectionID = SS.SelectionID
     where sa.CandidateID = @CandidateID and Ms.ActionTaken = 6 AND SS.ActionId = Ms.ActionTaken
)
					   WHEN JAT.JobActivityTypeID = 8 THEN 
					   (select Count(1) FROM Selection sa WITH (NOLOCK) 
					   inner join MultipleSelection MS WITH(NOLOCK) ON SA.SelectionID = ms.SelectionID
					   INNER JOIN SingleSelection SS WITH(NOLOCK) ON SA.SelectionID = SS.SelectionID
					   inner join OfferAcceptedTXN oat WITH(NOLOCK) ON oat.MultipleSelectionID = ms.MultipleSelectionID
					   INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID				     where sa.CandidateID = @CandidateID and Ms.ActionTaken = 7 AND OAM.HiringStatusID = 1 AND SS.ActionId = Ms.ActionTaken
)					   
					   WHEN JAT.JobActivityTypeID = 9 THEN 
					   (select Count(1) FROM Selection sa WITH (NOLOCK) 
					   inner join MultipleSelection MS WITH(NOLOCK) ON SA.SelectionID = ms.SelectionID
					   INNER JOIN SingleSelection SS WITH(NOLOCK) ON SA.SelectionID = SS.SelectionID
					   inner join OfferAcceptedTXN oat WITH(NOLOCK) ON oat.MultipleSelectionID = ms.MultipleSelectionID
					   INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
     where sa.CandidateID = @CandidateID and Ms.ActionTaken = 7 AND OAM.HiringStatusID = 2 AND SS.ActionId = Ms.ActionTaken
)					   
END AS [Count],
                     @CandidateID AS CandidateID,
				  SetColor
				 FROM JobActivityType JAT WITH (NOLOCK)
                         where  JAT.JobActivityTypeID in (1,6,7,8,9) 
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
                        AND (JAT.JobActivityTypeID IN(2, 4))
                     WHERE JAT.JobActivityTypeID NOT IN(5,3,1,6,7,8,9)
                     GROUP BY JAT.JobActivityTypeID,
                              JAT.JobActivityTypeText,
                              CRA.CandidateID,
                              SetColor
				 UNION ALL

                     SELECT jat.JobActivityTypeID,
                            CASE WHEN @TotalRCnt > 1 THEN jat.JobActivityTypeText + 's'
					   ELSE jat.JobActivityTypeText + 's' END JobActivityTypeText,
                            @TotalRCnt AS [Count],
                            @CandidateID AS CandidateID,
                            '#015876' AS SetColor
                     FROM JobActivityType JAT WITH (NOLOCK)
                     WHERE JobActivityTypeID = 5


				 )
				 Select CA.* from CandidateActivity CA
				    INNER JOIN JobActivityType JAT WITH(NOLOCK) on CA.JobActivityTypeID = JAT.JobActivityTypeID
				 Order BY JAT.SetOrder ASC
                 END;
             ELSE
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_SC_GetSPStatusAndMessage(0, 207);
                     RETURN;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
             SELECT *
             FROM dbo.UDF_SC_GetSPStatusAndMessage(0, 207);
         END CATCH;
     END;

GO

