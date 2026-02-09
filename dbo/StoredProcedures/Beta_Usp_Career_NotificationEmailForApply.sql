
CREATE PROCEDURE [dbo].[Beta_Usp_Career_NotificationEmailForApply]
-- =============================================
-- Author:		Drashti Patel
-- Create date:	25th March 2019
-- Description:	Send Notification email on Candidate Apply
--EXEC [dbo].[Beta_Usp_Career_NotificationEmailForApply]1242510,'akil.dhilawala@rangam.com',46055,11,2420,1
-- =============================================
------------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1                            29-Dec-2023					  Kruti tur                     Added INSERT INTO [dbo].CloudNotification query to get notification count & data - 10137
--2                            17-Jan-2024					  Kruti tur                     Added TeamLead,AccountManager,Recruiter instead 55 static user id.
------------------------------------------------------------------------------------------------------
-- Add the parameters for the stored procedure here
@MailTo                       VARCHAR(1000) = NULL,
@MailCC                       VARCHAR(1000) = NULL,
@MailBCC                      VARCHAR(1000) = NULL,
@requirementID                INT           = 0,
@candidateID                  INT           = 0,
@IsWithRegister               BIT           = 0,
@RequirementCode              VARCHAR(250)  = NULL,
@CandidateName                VARCHAR(500)  = NULL,
@CompanyID                    INT           = 0,
@AutoGenratedSourceProsUserId INT           = 0,
@RequirementUrl			VARCHAR(1000) = NULL,
@CandidateUrl				VARCHAR(1000) = NULL
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
             DECLARE @EmailTemplateID INT= 82;
           
             DECLARE @EmailToCandidateID INT= 0, @EmailBody NVARCHAR(MAX)= '',
			 @JobTitle VARCHAR(500)= NULL,
			 @SourceProsUrl varchar(500);
			 select @SourceProsUrl=KeyValue from AppConfig where CompanyID=1 and KeyText='SiteURL' 

             IF( @RequirementCode  IS NOT NULL
                AND @RequirementCode  != ''
                AND @CandidateName  IS NOT NULL
                AND @CandidateName  != '')
                 BEGIN
                     BEGIN TRAN;
                     SELECT @EmailBody = TemplateFile
                     FROM TemplateMaster WITH (NOLOCK)
                     WHERE TemplateID = @EmailTemplateID;

						
                        SET @EmailBody = REPLACE(@EmailBody, '#RequirementUrl#', @SourceProsUrl+'/Requirement/Details/'+ ltrim(rtrim(str(@requirementID))));
					    SET @EmailBody = REPLACE(@EmailBody, '#CandidateUrl#', @SourceProsUrl+'/Candidate/Details/'+ ltrim(rtrim(str(@candidateID))));

					    SET @EmailBody = REPLACE(@EmailBody, '#RequirementCode#', ISNULL(@RequirementCode,''));
					    SET @EmailBody = REPLACE(@EmailBody, '#CandidateName#', ISNULL(@CandidateName,''));

                     INSERT INTO [dbo].[EmailToCandidate]
                     ([FromEmailID],
                      [EmailTo],
                      [EmailSubject],
                      [EmailBody],
                      [EmailSentDate],
                      [EmailSentTypeID],
                      [RequirementID],
                      [UserID],
                      [CompanyID]
                     )
                     VALUES
					(1,
					 @MailTo,
					    (
						   SELECT TemplateTitle
						   FROM TemplateMaster WITH (NOLOCK)
						   WHERE TemplateID = @EmailTemplateID
					    ),
					 @EmailBody,
					 GETDATE(),
					 1,
					 CASE WHEN @RequirementID > 0 THEN @RequirementID ELSE NULL END,
					 @AutoGenratedSourceProsUserId,
					 @CompanyID
				    );
                     SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');
                     IF(@EmailToCandidateID > 0
                        AND @CandidateID != 0)
                         BEGIN
  INSERT INTO [dbo].[EmailToCandidateTxn]
                             (
						   EmailToCandidateID,
						    CandidateID
                             )
                             VALUES
                             (
						   @EmailToCandidateID,
						    @CandidateID
                             );

					    IF(@MailCC IS NOT NULL AND @MailCC != '')
					    BEGIN
						  INSERT INTO [dbo].[EmailToCandidateCC]
						  (
							 EmailToCandidateID,
							  CCTo,
							  CompanyID
						  )
						  VALUES
						  (
							 @EmailToCandidateID,
							  @MailCC,
							  @CompanyID
						  );
					    END;

					    IF(@MailBCC IS NOT NULL AND @MailBCC != '')
					    BEGIN
						  INSERT INTO [dbo].[EmailToCandidateBCC]
						  (
							 EmailToCandidateID,
							 BCCTo,
							 CompanyID
						  )
						  VALUES
						  (
							 @EmailToCandidateID,
							 @MailBCC,
							 @CompanyID
						  );
					    END;
                             EXEC Beta_usp_IU_Replica_EmailToCandidate
                                  @EmailToCandidateID;
						  INSERT INTO [dbo].CloudNotification
						  (
						   IsSend,
						   UserID,
						   CandidateID,
						   CandidateName,
						   RequirementID,
						   RequirementCode,
						   NotificationRequestDateTime,
						   NotificationID
						  )
						  --VALUES
						  --(
						  --0,
						  --55,
						  --@candidateID,
						  --@CandidateName,
						  --@requirementID,
						  --@RequirementCode,
						  --GETDATE(),
						  --1
						  --)
						  	SELECT  0,TeamLead,@CandidateID,@CandidateName,@RequirementID,@RequirementCode,GETDATE(),1
							FROM RequirementUserTxn WITH(NOLOCK) WHERE RequirementID=@requirementID and TeamLead IS NOT NULL
						UNION ALL 
						SELECT  0,SDMID,@CandidateID
,@CandidateName,@RequirementID,@RequirementCode,GETDATE(),1
							FROM RequirementUserTxn WITH(NOLOCK) WHERE RequirementID=@requirementID and SDMID IS NOT NULL
							UNION ALL 
						SELECT 0,AccountManager,@CandidateID,@CandidateName,@RequirementID,@RequirementCode,GETDATE(),1
							FROM RequirementUserTxn WITH(NOLOCK)  WHERE RequirementID=@requirementID and AccountManager IS NOT NULL
						UNION ALL 
						SELECT   0,um.UserID,@CandidateID,@CandidateName,@RequirementID,@RequirementCode,GETDATE(),1 -- userid as recruiter
						FROM UserMaster UM WITH (NOLOCK)
						INNER JOIN UserCompanyTxn UCT WITH(NOLOCK) 
							on UCT.UserID=UM.UserID
						INNER JOIN FromEmailMaster FEM WITH(NOLOCK) 
							on fem.FromEmailID=Uct.FromEmailID and FEM.ClientAccountTypeID=1
						INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK)
							on rat.UserID=um.UserID and rat.IsRequirementAssignedActive=1
						Where um.IsActive=1 and RAT.RequirementID=@requirementID AND um.RoleID IN(8,35,36) and um.UserID IS NOT NULL
                         END;
                     COMMIT TRAN;
                     SELECT 1 AS 'Result';
                 END;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 ROLLBACK TRAN;
             EXEC uspErrorHandling;
             SELECT 0 AS 'Result';
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

