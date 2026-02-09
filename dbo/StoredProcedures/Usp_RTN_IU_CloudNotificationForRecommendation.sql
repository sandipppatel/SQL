
CREATE PROCEDURE [Usp_RTN_IU_CloudNotificationForRecommendation]
--=============================================
--	Author		: Sandip Patel
--	Created On	: 19/01/2018
--	Description	: When New Requirement is created then send notification to candidate, whome skill is match with requirement skill.

/*  Select * from RTNCloudNotification Where NotificationID in (12)
	Parameters : EXEC [dbo].[Usp_RTN_IU_CloudNotificationForRecommendation]
*/
--Declare
@RequirementID INT = 0, --47369,
@Zipcode VARCHAR(11)= '0' --10005
--=============================================
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             --SELECT RequirementJobDescription from RequirementMaster  wHERE REQUIREMENTID = @RequirementID


             --DECLARE @ZipCode CHAR(11)= NULL, 
		   DECLARE @Miles INT= 5;
             DECLARE @HighLatitude FLOAT, @LowLatitude FLOAT, @HighLongitude FLOAT, @LowLongitude FLOAT, @StartLatitude FLOAT, @StartLongitude FLOAT, @LatitudeRange FLOAT, @LongitudeRange FLOAT;
		
		   IF @Zipcode IS NULL OR @Zipcode = '' OR @Zipcode = '0'
			 BEGIN
				 SELECT @Zipcode = ZM.ZIPCode
				 FROM RequirementMaster rm
					 INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
					 INNER JOIN AddressMaster AM WITH (NOLOCK) ON am.AddressID = RL.AddressID
					 INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON AM.ZIPCodeID = ZM.ZIPCodeID
					 INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
				 WHERE rm.RequirementID = @RequirementID
					  AND RST.StatusID = 1;
			 END


             IF(@Zipcode <> 0
                AND @Zipcode <> ''
                AND @ZipCode IS NOT NULL)
                 BEGIN
                     SELECT TOP 1 @StartLatitude = Latitude,
                                  @StartLongitude = Longitude
                     FROM Zipcodemaster WITH (NOLOCK)
                     WHERE ZipCode = @Zipcode;

                     SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);
                     SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;
                     SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);
                     SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;
                     SET @HighLongitude = (@StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165))));
                     SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;

                     IF OBJECT_ID('TEMPDB.DBO.#CandiSkill') IS NOT NULL
                         BEGIN
                             DROP TABLE #CandiSkill;
                         END;
                     

                     SELECT ROW_NUMBER() OVER(ORDER BY CM.CandidateID) RN,
                            CM.CandidateID,
                            CAST(REPLACE(CS.CandidateSkills,'""','"') AS VARCHAR(2000)) CandidateSkills INTO #CandiSkill
                     FROM vw_CandidateBasicDetail CM WITH (NOLOCK)
                          INNER JOIN dbo.[vw_CandidateSkills_FullTextSearch] CS WITH (NOLOCK) ON CS.CandidateID = CM.CandidateID
                     WHERE 
				 Exists (
						  SELECT 1 FROM CandidateTokenTxn CTT WITH (NOLOCK) WHERE CTT.CandidateID = CM.CandidateID
							 AND CTT.IsActive = 1 
				 ) 
				 AND NOT EXISTS
                     (
                         SELECT CandidateID
                         FROM vw_HiredCandidateList a
                         WHERE a.CandidateID = CM.CandidateID
                     )
                           AND NOT EXISTS
                     (
                         SELECT CandidateID
                         FROM [vw_FlagCandidateList] a1
                         WHERE a1.CandidateID = CM.CandidateID
                     )
                           AND CM.Longitude BETWEEN @LowLongitude AND @HighLongitude
                           AND CM.Latitude BETWEEN @LowLatitude AND @HighLatitude
                           AND (LTRIM(CS.CandidateSkills) <> '"'
                                AND CS.CandidateSkills IS NOT NULL);

  
                     --SELECT * FROM #CandiSkill


				 IF OBJECT_ID('TEMPDB.DBO.#CandidateIDs') IS NOT NULL
                         BEGIN
                             DROP TABLE #CandidateIDs;
                         END;

                     CREATE TABLE #CandidateIDs
                     (CandidateID INT NOT NULL,
                      SkillName   VARCHAR(2000) NULL
                     );


                     DECLARE @min INT= 1, @max INT=
                     (
                         SELECT COUNT(1)
                         FROM #CandiSkill
                     );
                     WHILE @min <= @max
                         BEGIN
                             DECLARE @Keyword VARCHAR(2000)= NULL, @CandidateID INT= 0;
                             SELECT @Keyword = CandidateSkills,
                                    @CandidateID = CandidateID
                             FROM #CandiSkill
                             WHERE RN = @min;
                             --Select rn,  CandidateSkills, CandidateID  FROM #CandiSkill WHERE RN = @min

                             BEGIN TRY  

                                 ---IF EXISTS(SELECT rm.RequirementID,rm.RequirementJobDescription, @CandidateID FROM DBO.RequirementMaster RM WITH(NOLOCK) 
                                 IF EXISTS
                                 (
                                     SELECT 1
                                     FROM DBO.RequirementMaster RM WITH (NOLOCK)
                                     WHERE rm.RequirementID = @RequirementID
                                           AND CONTAINS(RM.RequirementJobDescription, @Keyword)
                                 )
                                     BEGIN
                                         INSERT INTO #CandidateIDs
                                         (CandidateID,
                                          SkillName
                                         )
                                                SELECT @CandidateID,
                                                       @Keyword
                                                FROM DBO.RequirementMaster RM WITH (NOLOCK)
                                                WHERE rm.RequirementID = @RequirementID
                                                      AND CONTAINS(RM.RequirementJobDescription, @Keyword);
                                     END;
                                 SET @min = @min + 1;
                             END TRY
                             BEGIN CATCH
                                 SET @min = @min + 1;
                             END CATCH;
                         END;
  
                     INSERT INTO [dbo].RTNCloudNotification
                                              (IsSend,
                                               CandidateID,
                                               RequirementID,
                                               NotificationRequestDateTime,
                                               NotificationID
                                              )
                     SELECT 0,
                            CandidateID,
                            @RequirementID,
                            GETDATE(),
                            12
                     FROM #CandidateIDs
				    WHERE EXISTS(SELECT 1 FROM CandidateNotificationOnOff CN WITH(NOLOCK) WHERE CN.IsOn = 1 AND CN.CandidateID = #CandidateIDs.CandidateID)
				    ;
                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

