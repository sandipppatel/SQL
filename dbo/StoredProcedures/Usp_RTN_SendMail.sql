
CREATE PROCEDURE [dbo].[Usp_RTN_SendMail]
-- =============================================
-- Author		: SANDIP PATEL
-- Create date	: 08-02-2018
-- Description	: Email send to candidate's passed emailid, It is used for getting email verification and reset password.
-- Parameters	: Exec [Usp_RTN_SendMailForForgetPassword]  'sandippatel@rangam.com' 
-- =============================================
-- Add the parameters for the stored procedure here		
@EmailTo         VARCHAR(250) = NULL,
@EmailTemplateID INT          = 0,
@RequirementID   INT          = 0,
@CandidateID     INT          = 0
AS
     BEGIN
         BEGIN TRY
		 BEGIN TRANSACTION A
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;
             DECLARE @WebUrl VARCHAR(200)= NULL, @SiteURL VARCHAR(200)= NULL, @CompanyID INT= 1;
             SELECT @WebUrl = URLName
             FROM WebsiteURL WITH (NOLOCK)
             WHERE URLID = 6;
             SELECT @SiteURL = KeyValue
             FROM AppConfig
             WHERE KeyText = 'SiteURL'
                   AND CompanyID = @CompanyID;
             DECLARE @CreatedBy INT=
             (
                 SELECT TOP 1 UserID
                 FROM USerMaster
                 WHERE DisplayUserName = 'RTN'
             );
             IF EXISTS
             (
                 SELECT 1
                 FROM CandidateMaster WITH (NOLOCK)
                 WHERE CandidateID = @CandidateID
             )
                 BEGIN
                     DECLARE @EmailToCandidateID INT= 0, @RandEmailCode INT= 0, @EmailBody VARCHAR(MAX)= NULL, @CandidateName VARCHAR(100)= NULL, @JobTitleText VARCHAR(200)= NULL, @DisplayDetailAddress VARCHAR(200)= NULL, @RequirementCode VARCHAR(150)= NULL, @RecruiterName VARCHAR(150)= NULL, @RecruiterEmail VARCHAR(150)= NULL, @RecruiterPhone VARCHAR(50)= NULL, @RecruiterExtension VARCHAR(10)= NULL, @JobseekerEmail VARCHAR(150)= NULL;
                     SET @RandEmailCode = CAST(RAND() * 1000000 AS INT);
                     SELECT TOP 1 @CandidateName = CandidateName,
                                  @JobseekerEmail = Cm.Email,
                                 -- @DisplayDetailAddress = CONCAT(Cm.City+', '+cm.State, +' '+LTRIM(STR(ZipCode)))
								 @DisplayDetailAddress = CONCAT(Cm.City+', '+cm.State, +' '+LTRIM((ZipCode)))
                     FROM vw_CandidateBasicDetail CM WITH (NOLOCK)
                     WHERE CM.CandidateID = @CandidateID;
                     SELECT TOP 1 @JobTitleText = JTM.JobTitleText,
                                  @RequirementCode = RM.RequirementCode,
                                  @RecruiterName = um.DisplayUserName,
                                  @RecruiterEmail = um.UserEmail,
                                  @RecruiterPhone = UM.WorkPhone,
                                  @RecruiterExtension = UM.Extension
                     FROM RequirementMaster RM WITH (NOLOCK)
                          INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
                          LEFT JOIN RequirementAssignTxn RAT WITH (nolock) ON RAT.RequirementID = RM.RequirementID
                          LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAT.UserID
                     WHERE RM.RequirementID = @RequirementID;
                     BEGIN TRAN;
                     SELECT @EmailBody = TemplateFile
                     FROM TemplateMaster
                     WHERE TemplateID = @EmailTemplateID;
                     IF @EmailTemplateID = 64
                         BEGIN
                             SET @EmailBody = REPLACE(@EmailBody, '#JobCodeID#', CAST(@SiteURL AS VARCHAR(200))+'/Requirement/Details/'+ISNULL(LTRIM(STR(@RequirementID)), 0));
                             SET @EmailBody = REPLACE(@EmailBody, '#JobseekerNameID#', CAST(@SiteURL AS VARCHAR(200))+'/Candidate/Details/'+ISNULL(LTRIM(STR(@CandidateID)), 0));
                         END;
                     SET @EmailBody = REPLACE(REPLACE(REPLACE(REPLACE(@EmailBody, '#JobCode#', ISNULL(@RequirementCode, '')), '#JobseekerName#', RTRIM(LTRIM(ISNULL(@CandidateName, '')))), '#RangamURL#', @WebUrl), '#JobTitleText#', ISNULL(@JobTitleText, ''
));
                     SET @EmailBody = REPLACE(REPLACE(REPLACE(@EmailBody, '#JobseekerEmail#', @JobseekerEmail), '#CurrentDatetime#', GETDATE()), '#DisplayDetailAddress#', ISNULL(@DisplayDetailAddress, ''));
                     SET @EmailBody = REPLACE(REPLACE(REPLACE(@EmailBody, '#UserName#', ISNULL(@RecruiterName, '')), '#ExtNo#', ISNULL(@RecruiterExtension, '')), '#UserEmail#', ISNULL(@RecruiterEmail, ''));
                     INSERT INTO [dbo].[EmailToCandidate]
                     ([FromEmailID],
                      [EmailTo],
                      [EmailSubject],
                      [EmailBody],
                      [EmailSentDate],
                      [EmailSentTypeID],
                      [RequirementID],
                      [UserID]
                     )
                     VALUES
                     (
                     --(
                     --    SELECT TOP 1 FromEmailID
                     --    FROM FromEmailMaster
                     --    WHERE UserID = 55
                     --),
                     1,
                     @EmailTo,
                     (
                         SELECT TOP 1 CASE
                                          WHEN @EmailTemplateID IN(62, 61)
                                          THEN REPLACE(TemplateTitle, '#JobTitleText#', ISNULL(@JobTitleText, ''))
                                          ELSE TemplateTitle
                                      END
                         FROM TemplateMaster
                         WHERE TemplateID = @EmailTemplateID
                     ),
                     @EmailBody,
                     GETDATE(),
                     1,
                     (CASE
                          WHEN @RequirementID = 0
                          THEN NULL
                          ELSE @RequirementID
                      END),
                     @CreatedBy
                     );
                     COMMIT TRAN;
                     SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');
                     IF @EmailToCandidateID > 0
                         BEGIN
                             EXEC usp_IU_Replica_EmailToCandidate
                                  @EmailToCandidateID;
                             IF EXISTS
                             (
                                 SELECT 1
                                 FROM CandidateMaster WITH (NOLOCK)
                                 WHERE LTRIM(RTRIM(Email)) = LTRIM(RTRIM(@EmailTo))
                                       AND CandidateID = @CandidateID
                             )
                                 BEGIN
                                     INSERT INTO [dbo].[EmailToCandidateTxn]
                                     (EmailToCandidateID,
                                      CandidateID
                                     )
                                     VALUES
                                     (@EmailToCandidateID,
                                      @CandidateID
                                     );
                                 END;
                         END;
                 END;
             ELSE
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(0, 206);
                 END;
				 COMMIT TRANSACTION A
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     ROLLBACK TRANSACTION A;
                 END;
             SELECT *
             FROM dbo.UDF_GetSPStatusAndMessage(0, 15);
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

