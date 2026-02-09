

CREATE PROCEDURE [dbo].[Beta_Usp_IU_EmployeeTimeOff]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 10 - JAN - 2019
-- Description	: Insert or update Employee TimeOff Details
-- =============================================
@EmployeeTimeOffID INT =0,
@EmploymentOATXNID INT=0,
@EmailTo VARCHAR(1000)= NULL,
@EmailBcc VARCHAR(1000)= NULL,
@EmailBody NVARCHAR(max)=NULL,
@EmailSubject VARCHAR(max)=NULL,
@CreatedOrModifiedBy INT=0,
@CompanyID TINYINT = 0,
@EmailCc VARCHAR(1000)= NULL

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			
			Insert Into EmployeeTimeOff(
						EmploymentOATXNID
						,EmailTo
						,EmailBcc
						,EmailSubject
						,EmailBody						
						,CreatedBy
						,CreatedDate
						,CompanyID	
						,EmailCc					
						)
					Values(@EmploymentOATXNID
						,@EmailTo
						,@EmailBcc
						,@EmailSubject
						,@EmailBody						
						,@CreatedOrModifiedBy
						,GETDATE()
						,@CompanyID
						,@EmailCc)

		SET @ID = IDENT_CURRENT('EmployeeTimeOff')


		IF(@ID > 0)
			BEGIN

			 Declare @RoleID INT = 0,@FromEmailID INT = 0,@FromEmail varchar(50) = NULL;

			 SELECT @RoleID = RoleID From UserMaster
			 WHERE UserID = @CreatedOrModifiedBy

			 IF(@RoleID = 23)
			 BEGIN
				SELECT @FromEmailID = FromEmailID From FromEmailMaster
				WHERE UserID = @CreatedOrModifiedBy
			 END
			 ELSE 
			 BEGIN
				SELECT @FromEmailID = FromEmailID From FromEmailMaster
				WHERE Email = 'rangamcares@rangam.com' AND UserID is NULL
			 END

			 --Added By sweta rana -- Temporary solution , 2 User Donna and Mandy their default email was set to rangamcares@rangam.com
			 -- due to above condition , the entry in email to candidate failed
			 IF(@FromEmailID=0 AND @RoleID=23)
			 BEGIN
				SELECT @FromEmailID = FromEmailID From FromEmailMaster
				WHERE Email = 'rangamcares@rangam.com' AND UserID is NULL
			 END

			 
             --Email body
             DECLARE @EmailBodyCandidate NVARCHAR(MAX)= NULL;
			 --Replace above values in Email Body
             DECLARE @EmailSubjects VARCHAR(1000)= NULL;

			 DECLARE @CandidateName VARCHAR(150)= NULL;
			 DECLARE @CandidateID INT= 0;
			 DECLARE @EmailToCan VARCHAR(1000)= NULL;
			 DECLARE @RequirementID INT= 0;

			 DECLARE @Date VARCHAR(50)= GETDATE();
			 DECLARE @AMNo VARCHAR(150)= NULL;
             
			 SELECT @EmailBodyCandidate = ViewContent
             FROM ViewMaster WITH (NOLOCK)
             WHERE ViewPath = '/Views/MailTemplate/RangamCaresDelayedCandidate.cshtml'
             AND CompanyID = @CompanyID;

			 SET @EmailSubjects = 'TimeOff Notification Email';
			
			 SELECT TOP 1 --@EmploymentOATXNID = eTXN.EmploymentOATXNID,
					@CandidateID = CM.CandidateID,
                    @RequirementID = RM.RequirementID,
                    @CandidateName = NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''),
                    --@CandidateFName = FirstName,
                    --@RequirementCode = ISNULL(rm.RequirementCode, '--'),                   
                    @EmailToCan = CM.Email,
					@AMNo = CASE WHEN UM.CellPhone IS NULL THEN UM.WorkPhone ELSE UM.CellPhone END
					FROM EmploymentOfferAcceptedTXN eTXN WITH(NOLOCK)
						INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON eTXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
						INNER JOIN MultipleSelection MS WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
						INNER JOIN Selection S WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
						INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
						INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
						LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
						LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RUT.AccountManager
						WHERE eTXN.EmploymentOATXNID = @EmploymentOATXNID
						 AND S.CompanyID = @CompanyID;
				
				SET @EmailBodyCandidate=REPLACE(@EmailBodyCandidate,'#CandidateName#',ISNULL(@CandidateName,''))	

				Declare @ATTACH AS Beta_AttachmentType;
				
				EXEC [dbo].[Beta_usp_IU_EmailToCandidate]
					  @FromEmailID = @FromEmailID,
					  @EmailTo = @EmailToCan,
					  @EmailSubject = @EmailSubjects,
					  @EmailBody = @EmailBodyCandidate,
					  @EmailSentTypeID = 1,
					  @CandidateID = @CandidateID,
					  @RequirementID = NULL,
					  @UserID = @CreatedOrModifiedBy,
					  @EmailReceiveFromSvcID = NULL,
					  @EmailStatusID = NULL,
					  @IsInstantMail = 0,
					  @CompanyID = @CompanyID,
					  @ATTACH = @ATTACH;

				Declare @SMSText VARCHAR(150)= '#CandidateName# is taking time off';
				SET @SMSText=REPLACE(@SMSText,'#CandidateName#',ISNULL(@CandidateName,''))


				IF(@AMNo IS NOT NULL AND @AMNo <> '')
				BEGIN
					EXEC [dbo].[Beta_usp_I_SMSMaster]
						 @SMSID  = 0
						,@SMSStatus  = 0
						,@SentDateTime  = @Date
						,@SMSBody  = @SMSText
						,@SMSNumber  = @AMNo
						,@CandidateID  = @CandidateID
						,@RequirementID  = @RequirementID
						,@UserID  = @CreatedOrModifiedBy
						,@ActionID  = 0
						,@CompanyID = @CompanyID
				END

			END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

