CREATE PROCEDURE [usp_Service_IU_ProfileCreationFromAttachmentEmailRcvSvr]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 25-12-2017
-- Description: Insert/update ProfileCreationFromAttachmentEmailRcvSvr

/*
Parameters	:	

Declare @Id int =0
Exec [usp_Service_IU_ProfileCreationFromAttachmentEmailRcvSvr]  2,660427,	1,@Id output

*/

-- =============================================
-- Add the parameters for the stored procedure here		
@ProfileCreationID     INT = 0,
@EmailReceiveFromSvcID INT = 0,
@IsProfileCreated      BIT = 0,
@CandidateID           INT = 0,
@IsExistOrNew          BIT = 0,
@ID                    INT OUTPUT
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;
             UPDATE [dbo].ProfileCreationFromAttachmentEmailRcvSvr
               SET
                   IsProfileCreated = @IsProfileCreated,
                   CandidateID = @CandidateID,
                   IsExistOrNew = @IsExistOrNew
             WHERE EmailReceiveFromSvcID = @EmailReceiveFromSvcID;
    
             --if new profile created then 
             --find open job code based on jobtitle from email subject and newly created profile zipcode in 25 miles radius 
             --move candidate on find job assessement
             IF(@IsExistOrNew = 1
                AND @CandidateID > 0)
                 BEGIN
                     --=update candidate protal 
                     DECLARE @portalID INT;
                     SELECT @portalID = PortalNameID
                     FROM ProfileCreationFromAttachmentEmailRcvSvr WITH (NOLOCK)
                     WHERE EmailReceiveFromSvcID = @EmailReceiveFromSvcID;
                     IF @portalID > 0
                         BEGIN
                             IF NOT EXISTS
                             (
                                 SELECT COUNT(0)
                                 FROM CandidatePortal WITH (NOLOCK)
                                 WHERE CandidateID = @CandidateID
                             )
                                 BEGIN
                                     INSERT INTO CandidatePortal
                                     (PortalName,
                                      PortalResumeID,
                                      CandidateID,
                                      CreatedBy,
                                      CreatedDate,
                                      PortalNameID,
                                      CompanyID
                                     )
                                            SELECT '',
                                                   NULL,
                                                   @CandidateID,
                                                   55,
                                                   GETDATE(),
                                                   @portalID,
                                                   1;
                                 END;
                             ELSE
                                 BEGIN
                                     UPDATE CandidatePortal
                                       SET
                                           PortalNameID = @portalID
                                     WHERE CandidateID = @CandidateID;
                                 END;
                         END;
                     DECLARE @StringValue VARCHAR(1000);
                     SELECT @StringValue = EmailSubject
                     FROM EmailReceiveFromSvcMaster WITH (NOLOCK)
                     WHERE EmailReceiveFromSvcID = @EmailReceiveFromSvcID;
                     DECLARE @JobTitleID INT= 0;
                     DECLARE @JobTitleText VARCHAR(200)= NULL, @RequirementCode VARCHAR(250)= NULL;
                     WITH SeparateWords(StringValue,
                                        Word,
                                        Position,
                                        RestOfLine)
                          AS(
                          SELECT @StringValue,
                                 CASE CHARINDEX(' ', @StringValue)
                                     WHEN 0
                                     THEN @StringValue
                                     ELSE LEFT(@StringValue, CHARINDEX(' ', @StringValue)-1)
                                 END,
                                 1,
                                 CASE CHARINDEX(' ', @StringValue)
                                     WHEN 0
                                     THEN ''
                                     ELSE RIGHT(@StringValue, LEN(@StringValue)-CHARINDEX(' ', @StringValue))
                                 END
                          UNION ALL
                          SELECT sw.StringValue,
                                 CASE CHARINDEX(' ', RestOfLine)
                                     WHEN 0
                                     THEN RestOfLine
                                     ELSE LEFT(RestOfLine, CHARINDEX(' ', RestOfLine)-1)
                                 END,
                                 Position + 1,
                                 CASE CHARINDEX(' ', RestOfLine)
                                     WHEN 0
                                     THEN ''
                                     ELSE RIGHT(RestOfLine, LEN(RestOfLine)-CHARINDEX(' ', RestOfLine))
                                 END
                          FROM SeparateWords AS sw
                          WHERE sw.RestOfLine != '')
                          SELECT @JobTitleText = STUFF(
                                                      (
                                                          SELECT ' '+Word
                                                          FROM SeparateWords sw1
                                                          WHERE Position >
                                                          (
                                                              SELECT MAX(Position)
                                                              FROM SeparateWords sw2
                                                              WHERE sw2.Word = 'FOR'
                                                          )
                                                                AND Position <
                                                          (
                                                              SELECT MAX(Position)
                                                              FROM SeparateWords sw2
                                                              WHERE sw2.Word = 'ON'
                                                          )
                                                          FOR XML PATH('')
                                                      ), 1, 1, ''),
                                 @RequirementCode =
                          (
                              SELECT Word
                              FROM SeparateWords
                              WHERE Position = 1
                          );
				------ Commented code as per hareshbhai request due to only for one requirement. Edit by Sandip on 15/02/2019
                     --SELECT TOP 1 @JobTitleID = JobTitleID
                     --FROM JobTitleMaster jtm WITH (NOLOCK)
                     --WHERE JobTitleText = @JobTitleText;
                     --IF @JobTitleID IS NULL
                     --   OR @JobTitleID = 0
                     --    BEGIN
                     --        SELECT @JobTitleID = JobTitleID
                     --        FROM RequirementMaster WITH (NOLOCK)
                     --        WHERE RequirementCode = @RequirementCode;
                     --    END;
                     CREATE TABLE #BasicSearchRequirement
                     (RequirementID INT,
                      ID            INT IDENTITY
                     );

				 ----Start -- ADD code as per hareshbhai request due to only for one requirement. Edit by Sandip on 15/02/2019
				 INSERT INTO #BasicSearchRequirement
                                            SELECT DISTINCT
                                                   RM.RequirementID
                                            FROM RequirementMaster RM WITH (NOLOCK)
                                                 INNER JOIN RequirementStatusTxn sTXN WITH (NOLOCK) ON sTXN.RequirementID = RM.RequirementID
                                            WHERE RM.RequirementCode = @RequirementCode
										  AND sTXN.StatusID = 1;

				----End ----------------------------------------------------------------------------------------------------------------------

				------ Commented code as per hareshbhai request due to only for one requirement. Edit by Sandip on 15/02/2019
                     --IF(@JobTitleID > 0)
                     --    BEGIN
                             --DECLARE @ZipcodeID INT= 0, @Miles INT= 50;
                             --DECLARE @HighLatitude FLOAT;
                             --DECLARE @LowLatitude FLOAT;
                             --DECLARE @HighLongitude FLOAT;
                             --DECLARE @LowLongitude FLOAT;
                             --DECLARE @StartLatitude FLOAT;
                             --DECLARE @StartLongitude FLOAT;
                             --DECLARE @LatitudeRange FLOAT;
                             --DECLARE @LongitudeRange FLOAT;
                             --SELECT @ZipcodeID = XM.ZIPCodeID,
                             --       @StartLatitude = XM.Latitude,
                             --       @StartLongitude = XM.Longitude
                             --FROM ZIPCodeMaster XM WITH (NOLOCK)
                             --     INNER JOIN AddressMaster AM WITH (NOLOCK) ON XM.ZIPCodeID = AM.ZIPCodeID
                             --     INNER JOIN CandidateContactTxn CCT WITH (NOLOCK) ON CCT.AddressID = AM.AddressID
                             --WHERE CCT.CandidateID = @CandidateID;

                             ----find job based on zipcode 
                             --IF(@ZipcodeID > 0)
                             --    BEGIN
                             --        --FIND OPEN REQ BASED ON XIPCODE RADIUS 25 MILES
                             --        SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);
                             --        SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;
                             --        SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);
                             --        SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;
                             --        SET @HighLongitude = (@StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165))));
                             --        SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;
                             --        INSERT INTO #BasicSearchRequirement
                             --               SELECT DISTINCT
                             --                      RM.RequirementID
                             --               FROM RequirementMaster RM WITH (NOLOCK)
                             --                    INNER JOIN RequirementStatusTxn sTXN WITH (NOLOCK) ON sTXN.RequirementID = RM.RequirementID
                             --                    LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                             --                    LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                             --                    LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                             --                    LEFT OUTER JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID = ZCM.CityID
                             --                    LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.StateID
                             --               WHERE zcm.Longitude BETWEEN @LowLongitude AND @HighLongitude
                             --                     AND ZCM.Latitude BETWEEN @LowLatitude AND @HighLatitude
                             --                     AND RM.JobTitleID = @JobTitleID
                             --                     AND sTXN.StatusID = 1;
                             --    END;
                             ----end of find job based on zipcode

					    

                             DECLARE @RequirementIDs VARCHAR(500);
                             DECLARE @CandidateIDs VARCHAR(500);
                             SET @CandidateIDs = STR(@CandidateID);
                             DECLARE @cnt INT= 0;
                             SELECT @cnt = COUNT(0)
                             FROM #BasicSearchRequirement;
                             IF(@cnt > 0)
                                 BEGIN
                                     DECLARE @Rmin INT= 1, @REQID INT= 0, @ClientAccountTypeID INT= 0;
                                     WHILE @Rmin <= @cnt
                                         BEGIN
                                             SELECT @REQID = T.RequirementID,
                                                    @ClientAccountTypeID = CM.ClientAccountTypeID
                                             FROM #BasicSearchRequirement T
                                                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON T.RequirementID = RM.RequirementID
                                                  INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                                             WHERE T.ID = @Rmin;
                                             DECLARE @cache TABLE
                                             (RequirementID                INT NULL,
                                              RequirementCode              VARCHAR(200),
                                              SubjectLine                  VARCHAR(500),
                                              JobTitleText                 VARCHAR(200),
                                              RequirementDuration          VARCHAR(200),
                                              RequirementJobDescription    VARCHAR(MAX),
                                              RequirementMarketingNoteText VARCHAR(MAX),
                                              BaseAddress                  VARCHAR(200),
                                              DisplayUserName              VARCHAR(200),
                                              DisplaySMTPName              VARCHAR(200),
                                              Extension                    VARCHAR(20),
                                              RoleName                     VARCHAR(200),
                                              RemainingSendEmail           VARCHAR(2000),
                                              RemainingCandidateIDs        VARCHAR(2000),
                                              SendEmail                    VARCHAR(2000),
                                              SendCandidateIDs             VARCHAR(2000),
                                              ServerName                   VARCHAR(200),
                                              Port                         INT,
                                              IsSSLRequired                BIT,
                                              ServerActive                 BIT,
                                              IsSMTPOrPOP3                 BIT,
                                              FromEmailID                  INT,
                                              UserName                     VARCHAR(200),
                                              UserEmail                    VARCHAR(255),
                                              Password                     VARCHAR(200),
                                              UserEmailActive              BIT,
                                              UserID                       INT
                                             );
                                             INSERT INTO @cache
                                             EXECUTE [Beta_usp_Assessment_Marketing_Note]
                                                     @REQID,
                                                     @CandidateIDs,
                                                     55,
                                                     @ClientAccountTypeID,
                                                     1;
                                             DECLARE @FromEmailID INT= 0, @EmailTo VARCHAR(MAX)= NULL, @EmailSubject VARCHAR(MAX)= NULL, @EmailBody VARCHAR(MAX)= NULL, @EmailSentTypeID INT= 0, @CandidateIDss VARCHAR(MAX)= NULL, @RequirementID INT= 0, @PriorityID INT= 0, @UserID INT= 0, @CompanyID TINYINT= 0;
                                             SELECT @FromEmailID = FromEmailID,
                                                    @EmailTo = RemainingSendEmail,
                                                    @EmailSubject = SubjectLine,
                                                    @EmailBody = RequirementMarketingNoteText,
                                                    @EmailSentTypeID = 2,
                                                    @CandidateIDss = RemainingCandidateIDs,
                                                    @RequirementID = RequirementID,
                                                    @PriorityID = 4,
                                                    @UserID = UserID,
                                                    @CompanyID = 1
                                             FROM @cache;
                                             EXEC Beta_Usp_IU_Assessment_With_Email
                                                  @FromEmailID,
                                                  @EmailTo,
                                                  @EmailSubject,
                                                  @EmailBody,
                                                  @EmailSentTypeID,
                                                  @CandidateIDss,
                                                  @RequirementID,
                                                  @PriorityID,
                                                  @UserID,
                                                  @CompanyID;
                                             SELECT @Rmin = @Rmin + 1,
                                                    @REQID = 0,
                                                    @ClientAccountTypeID = 0;
                                         END;
                                 END;
                             DROP TABLE #BasicSearchRequirement;
                         --END;
                 END;
             IF @IsExistOrNew = 1
                AND @EmailReceiveFromSvcID > 0
                 BEGIN
                     UPDATE CandidateMaster
                       SET
                           ProfileUpdatedOn = rm.EmailReceiveDate,
                           CreatedDate = rm.EmailReceiveDate
                     FROM EmailReceiveFromSvcMaster RM WITH (nolock)
                          INNER JOIN ProfileCreationFromAttachmentEmailRcvSvr PC WITH (NOLOCK) ON RM.EmailReceiveFromSvcID = PC.EmailReceiveFromSvcID
                     WHERE rm.EmailReceiveFromSvcID = @EmailReceiveFromSvcID
                           AND PC.CandidateID = CandidateMaster.CandidateID
                           AND pc.IsExistOrNew = 1;
                 END;
             IF(@EmailReceiveFromSvcID <> 0
                AND @EmailReceiveFromSvcID IS NOT NULL
                AND @CandidateID <> 0
                AND @CandidateID IS NOT NULL)
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM EmailReceiveFromSvcCandidate WITH (NOLOCK)
                           WHERE EmailReceiveFromSvcID = @EmailReceiveFromSvcID
                       ))
                         BEGIN
                             INSERT INTO [dbo].EmailReceiveFromSvcCandidate
                             (EmailReceiveFromSvcID,
                              CandidateID
                             )
                             VALUES
                             (@EmailReceiveFromSvcID,
                              @CandidateID
                             );
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].EmailReceiveFromSvcCandidate
                               SET
                                   CandidateID = @CandidateID
                             WHERE EmailReceiveFromSvcID = @EmailReceiveFromSvcID;
                         END;
                 END;
             SET @ID = @ProfileCreationID;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
             SELECT 0;
         END CATCH;
     END;

GO

