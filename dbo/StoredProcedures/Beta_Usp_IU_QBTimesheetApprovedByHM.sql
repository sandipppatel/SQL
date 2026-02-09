

CREATE PROCEDURE [dbo].[Beta_Usp_IU_QBTimesheetApprovedByHM]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 30-07-2020
	-- Description	: Insert or update Timesheet Approved or Not 
	-- Parameters	: Exec [Usp_IU_QBTimesheetApprovedByHM]
	-- =============================================
	@QBTimesheetApprovedTxnID INT = 0,
	@QBTimesheetID INT = 0,
	@IsApproved Bit = 1,
	@ApprovedBy INT = 0,
	@Description varchar(500) = null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0 

		 IF  @QBTimesheetApprovedTxnID IS NOT NULL OR @QBTimesheetApprovedTxnID > 0 
			BEGIN
 
				IF ( NOT EXISTS ( SELECT 1 FROM QBTimesheetApprovedTxn WITH (NOLOCK)
						WHERE  QBTimesheetID = @QBTimesheetID AND IsApproved = @IsApproved
						))
					BEGIN
								 INSERT INTO [dbo].[QBTimesheetApprovedTxn]
										([QBTimesheetID]
										,[IsApproved]
										,[ApprovedBy]
										,[ApprovedDate]
										,[Description]
										 )
								   VALUES
										(@QBTimesheetID
										,@IsApproved
										,@ApprovedBy										
										,GETDATE()
										,@Description)

						SET @ID = IDENT_CURRENT('QBTimesheetApprovedTxn')

						 DECLARE @EmailBodyCandidate NVARCHAR(MAX)= NULL;
			 
						 DECLARE @EmailSubjects VARCHAR(1000)= NULL;

						 DECLARE @CandidateName VARCHAR(150)= NULL;
						 DECLARE @CandidateID INT= 0;
						 DECLARE @EmailToCan VARCHAR(1000)= NULL;
						 DECLARE @EmailBCC VARCHAR(1000)= NULL;

						 Select @EmailBodyCandidate = TemplateFile from TemplateMaster WITH (NOLOCK)
						 WHERE TemplateTitle = 'TimeSheet Approved Email'

						 SET @EmailSubjects = 'TimeSheet Approved Email';

						 SELECT @CandidateID = CM.CandidateID, @CandidateName = CM.FirstName , @EmailToCan = CM.Email FROM QBTimesheet QBT WITH(NOLOCK)
						 INNER JOIN EmploymentMaster EM WITH(NOLOCK) ON EM.EmploymentMasterID = QBT.EmploymentMasterID
						 INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = EM.CandidateID
						 WHERE QBT.QBTimesheetID = @QBTimesheetID

						 SET @EmailBCC = 'accounting@rangam.com;danielle@rangam.com';

						 SET @EmailBodyCandidate=REPLACE(@EmailBodyCandidate,'#CandidateName#',ISNULL(@CandidateName,''))	
						 SET @EmailBodyCandidate=REPLACE(@EmailBodyCandidate,'#ReasonText#',ISNULL(@Description,''))	
			 

						 EXEC [dbo].[usp_IU_EmailToCandidate]
								  @FromEmailID = 1,
								  @EmailTo = @EmailToCan,
								  @BCCTo = @EmailBCC,
								  @EmailSubject = @EmailSubjects,
								  @EmailBody = @EmailBodyCandidate,
								  @EmailSentTypeID = 1,
								  @CandidateID = @CandidateID,
								  @RequirementID = NULL,
								  @UserID = @ApprovedBy,
								  @EmailReceiveFromSvcID = NULL,
								  @EmailStatusID = NULL,
								  @IsInstantMail = 0								  
								  --,@ATTACH = null

					END
			ELSE
					BEGIN
				
						UPDATE [dbo].[QBTimesheetApprovedTxn]
						   SET [QBTimesheetID] = @QBTimesheetID
							 ,[IsApproved] =    @IsApproved
							 ,[ApprovedBy] =   @ApprovedBy					 
							 ,[ApprovedDate] = GETDATE()
							 ,[Description] = @Description
						WHERE  QBTimesheetID = @QBTimesheetID

						SELECT @ID = [QBTimesheetApprovedTxnID] FROM  [dbo].[QBTimesheetApprovedTxn] 
						WHERE  QBTimesheetID = @QBTimesheetID  AND IsApproved = @IsApproved

					END
  
			END			

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

