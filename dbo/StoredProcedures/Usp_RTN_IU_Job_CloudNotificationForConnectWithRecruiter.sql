CREATE PROCEDURE [Usp_RTN_IU_Job_CloudNotificationForConnectWithRecruiter]

/*=============================================
	Author		: Sandip Patel
	Created On	: 19/03/2019
	Description	: It fetch candidate notification list whom want to connect with rangam recruiters.
	Select * from CloudNotification  Where NotificationID in (1)
	Parameters	: EXEC  [dbo].[Usp_RTN_IU_Job_CloudNotificationForConnectWithRecruiter]
Select * from CandidateMaster Where Email  like '%rtn@email.com%'
Select * from RequirementMAster Where RequirementCode like '%10414%'
DECLARE 
Change History 
NAME            DATE                   REASON
Sunil Jadhav   11/05/2022              CAB ID:7948 --Log Custom Message in table 
=============================================
*/

@CustomMessage VARCHAR(1000) = NULL, --'This is testing by amitbhai',
@CandidateID   INT           = 0, --1304868,
@RequirementID INT           = 0 --47110
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON
             DECLARE @Time DATETIME= DATEADD(MI, 1, GETDATE());
             IF OBJECT_ID('tempdb..#TempNotification') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempNotification;
                 END;
             DECLARE @CandidateName VARCHAR(250)= '', @CanEmail VARCHAR(200)= '', @EBody VARCHAR(MAX)= '', @ETo VARCHAR(200)= '';
             SELECT @CandidateName = ISNULL(CM.FirstName, '')+' '+ISNULL(CM.LastName, ''),
                    @CanEmail = Email
             FROM CandidateMaster CM WITH (NOLOCK)
             WHERE CandidateID = @CandidateID;
             SELECT TOP 1 @ETo = FEM.Email
             FROM UserMaster UM1 WITH (NOLOCK)
                  INNER JOIN RequirementUserTxn RUT1 WITH (NOLOCK) ON RUT1.TeamLead = UM1.UserID
                  INNER JOIN FROMEMAILMASTER FEM WITH (NOLOCK) ON FEM.USERID = UM1.USERID
             WHERE RUT1.[RequirementID] = @RequirementID;
             SELECT @EBody = TemplateFile
             FROM [dbo].[TemplateMaster] WITH (NOLOCK)
             WHERE TemplateID = 93;
             SET @EBody = REPLACE(REPLACE(REPLACE(REPLACE(@EBody, '#insert message here#', ISNULL(@CustomMessage, '--')), '#sender full name#', @CandidateName), '#sender email#', @CanEmail), '#RequirementCode#', ISNULL(
                                                                                                                                                                                                                          (
                                                                                                                                                                                                                              SELECT RequirementCode
                                                                                                                                                                                                                              FROM RequirementMaster WITH (NOLOCK)
                                                                                                                                                                                                                              WHERE RequirementID = @RequirementID
                                                                                                                                                                                                                          ), '--'));
             BEGIN TRANSACTION;
             ----------------  Only For TL
             SELECT DISTINCT
                    0 AS IsSend,
                    xx.UserId AS UserId,
                    @CandidateID AS CandidateID,
                    @CandidateName AS CandidateName,
                    RM.RequirementID,
                    RM.RequirementCode,
                    @Time AS NotificationRequestDateTime,
                    16 NotificationID,
                    ROW_NUMBER() OVER(ORDER BY RM.RequirementID) AS RNo
             INTO #TempNotification
             FROM RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                  CROSS APPLY
             (
                 SELECT UT.TokenID,
                        UT.UserId
                 FROM UserTokenTxn UT WITH (NOLOCK)
                      INNER JOIN UserMaster UM WITH (NOLOCK) ON UT.UserID = UM.UserID
                                                                AND um.IsActive = 1
                                                                AND (RUT.TeamLead = UM.UserID)
             ) xx
             WHERE RM.RequirementID = @RequirementID
                   AND NOT EXISTS
             (
                 SELECT 1
                 FROM CloudNotification CN
                 WHERE @CandidateID = CN.CandidateID
                       AND RM.RequirementID = cn.RequirementID
                       AND CN.UserID = xx.UserId
             );
             DECLARE @min INT= 1, @max INT=
             (
                 SELECT COUNT(1)
                 FROM #TempNotification
             );
             WHILE @min <= @max
                 BEGIN
                     DECLARE @CNID INT= 0;
                     INSERT INTO [dbo].CloudNotification
                     (IsSend,
                      UserID,
                      CandidateID,
                      CandidateName,
                      RequirementID,
                      RequirementCode,
                      NotificationRequestDateTime,
                      NotificationID
                     )
                            SELECT IsSend,
                                   UserID,
                                   CandidateID,
                                   CandidateName,
                                   RequirementID,
                                   RequirementCode,
                                   NotificationRequestDateTime,
                                   NotificationID
                            FROM #TempNotification WITH (NOLOCK)
                            WHERE RNo = @min;
                     SET @CNID = IDENT_CURRENT('CloudNotification');
                     SET @min = @min + 1;
                 END;
             DECLARE @EmailReceiveFromSvcID INT= 0;
             INSERT INTO EmailReceiveFromSvcMaster
             (EmailTo,
              EmailFrom,
              EmailSubject,
              EmailBody,
              BodyType,
              EmailActualDate,
              EmailReceiveDate,
              EmailFolderID,
              CompanyID
             )
             VALUES
             (@ETo,
              @CanEmail,
              @CandidateName+' wants to connect with you.',
              @EBody,
              1,
              GETDATE(),
              GETDATE(),
              43,
              1
             );
             SET @EmailReceiveFromSvcID = IDENT_CURRENT('EmailReceiveFromSvcMaster');
             INSERT INTO [dbo].[EmailReceiveFromSvcRequirement]
             ([EmailReceiveFromSvcID],
              [RequirementID],
              CompanyID
             )
             VALUES
             (@EmailReceiveFromSvcID,
              @RequirementID,
              1
             );
		    INSERT INTO [dbo].EmailReceiveFromSvcCandidate
             ([EmailReceiveFromSvcID],
              [CandidateID],
              CompanyID
             )
             VALUES
             (@EmailReceiveFromSvcID,
              @CandidateID,
              1
             );
             --SELECT @EmailReceiveFromSvcID AS EmailReceiveFromSvcID;
			 IF (@CustomMessage IS NOT NULL AND @CustomMessage != '')
			 BEGIN 
			       INSERT INTO dbo.ConnectWithRecruiterMessage(
			                                                     CustomMessage ,
														         CandidateID  , 
														         RequirementID ,
			 									                 MSGDate )

                                                    VALUES (
													         @CustomMessage,
													         @CandidateID , 
													         @RequirementID,
													         GETDATE()
													         )


              END
             COMMIT TRANSACTION;
             IF @@TRANCOUNT = 0
                 BEGIN
                     SELECT *
                     FROM DBO.UDF_GetSPStatusAndMessage(1, 216);
                 END;

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     ROLLBACK TRANSACTION;
                     SELECT *
                     FROM DBO.UDF_GetSPStatusAndMessage(1, 215);

                 END;
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

