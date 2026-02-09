


CREATE PROCEDURE [dbo].[Beta_Usp_IU_QBTimesheetReject]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 04-08-2020
	-- Description	: Insert or update Timesheet Approved or Not 
	-- Parameters	: Exec [Usp_IU_QBTimesheetReject]
	-- =============================================
	@QBTimesheetRejectTxnID INT = 0,
	@QBTimesheetID INT = 0,
	@IsReject Bit = 1,
	@RejectBy INT = 0,
	@Description varchar(500) = null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0 

		 IF  @QBTimesheetRejectTxnID = 0 
			BEGIN 
				IF ( NOT EXISTS ( SELECT 1 FROM QBTimesheetRejectTxn WITH (NOLOCK)
						WHERE  QBTimesheetID = @QBTimesheetID AND IsReject = 1 ))
					BEGIN
								 INSERT INTO [dbo].[QBTimesheetRejectTxn]
										([QBTimesheetID]
										,IsReject
										,RejectBy
										,RejectDate
										,Description										
										 )
								   VALUES
										(@QBTimesheetID
										,@IsReject
										,@RejectBy										
										,GETDATE()
										,@Description)

						SET @ID = IDENT_CURRENT('QBTimesheetRejectTxn')

			 DECLARE @EmailBodyCandidate NVARCHAR(MAX)= NULL;
			 
             DECLARE @EmailSubjects VARCHAR(1000)= NULL;

			 DECLARE @CandidateName VARCHAR(150)= NULL;
			 DECLARE @CandidateID INT= 0;
			 DECLARE @EmploymentMasterID INT= 0;
			 DECLARE @EmailToCan VARCHAR(1000)= NULL;
			 DECLARE @EmailCC VARCHAR(1000)= NULL;

			 Select @EmailBodyCandidate = TemplateFile from TemplateMaster WITH (NOLOCK)
			 WHERE TemplateTitle = 'TimeSheet Rejection Email'

			 SET @EmailSubjects = 'TimeSheet Reject Email';

			 SELECT @CandidateID = CM.CandidateID, @CandidateName = CM.FirstName , @EmailToCan = CM.Email,@EmploymentMasterID = QBT.EmploymentMasterID FROM QBTimesheet QBT WITH(NOLOCK)
			 INNER JOIN EmploymentMaster EM WITH(NOLOCK) ON EM.EmploymentMasterID = QBT.EmploymentMasterID
			 INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = EM.CandidateID
			 WHERE QBT.QBTimesheetID = @QBTimesheetID

			 SELECT TOP 1 @EmailCC = UM.UserEmail
					FROM EmploymentOfferAcceptedTXN eTXN WITH(NOLOCK)
						INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON eTXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
						INNER JOIN MultipleSelection MS WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
						INNER JOIN Selection S WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
						INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
						INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
						LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
						LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RUT.AccountManager
						WHERE eTXN.EmploymentMasterID = @EmploymentMasterID
						 
						SET @EmailCC = Concat(@EmailCC,';','rangamcares@rangam.com')

			 SET @EmailBodyCandidate=REPLACE(@EmailBodyCandidate,'#CandidateName#',ISNULL(@CandidateName,''))	
			 SET @EmailBodyCandidate=REPLACE(@EmailBodyCandidate,'#ReasonText#',ISNULL(@Description,''))	
			 

			 EXEC [dbo].[usp_IU_EmailToCandidate]
					  @FromEmailID = 1,
					  @EmailTo = @EmailToCan,
					  @CCTo = @EmailCC,
					  @EmailSubject = @EmailSubjects,
					  @EmailBody = @EmailBodyCandidate,
					  @EmailSentTypeID = 1,
					  @CandidateID = @CandidateID,
					  @RequirementID = NULL,
					  @UserID = @RejectBy,
					  @EmailReceiveFromSvcID = NULL,
					  @EmailStatusID = NULL,
					  @IsInstantMail = 0--,
					  --@CompanyID = 1
					  --,@ATTACH = null
					  
					END  
			END			

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

