CREATE PROCEDURE [Beta_usp_IU_MoveToSourceAbled]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 04/074/2022
--move job to Souceabled for employer user
-- Beta_usp_IU_MoveToSourceAbled 45915
-- =============================================
-- Add the parameters for the stored procedure here		
	@RequirementID INT =0	
AS
BEGIN
	BEGIN TRY
			DECLARE @RequirementCode VARCHAR(150) = NULL,
					@ClientJobCode VARCHAR(100) = NULL,
					@JobTitleID INT = 0,
					@JobTypeID INT = 0,
					@ClientID INT = 0,
					@CategoryID INT = 0,
					@PositionsOpened INT = 0,
					@Slots INT = 0,
					@RequirementOpenDate DATETIME = NULL,
					@RequirementCloseTentativeDate DATETIME = NULL,
					@RequirementDuration VARCHAR(120) = NULL,
					@RequirementJobDescription VARCHAR(MAX) = NULL,
					@ActualRequirement VARCHAR(MAX) = NULL,
					@IsClientUpdated BIT = NULL,
					@IsDeleted BIT = NULL,
					@IsRequirementOpenDateASAP BIT = NULL,
					@CreatedOrModifiedBy INT = 0,
					@DueDate DATETIME = NULL,
					@TentativeDate DATETIME = NULL,
					@Address1 VARCHAR(200) = NULL,
					@Address2 VARCHAR(200) = NULL,
					@ZIPCode NVARCHAR(8) = NULL,
					@AddressID INT = 0,
					@RequirementMarketingNoteText VARCHAR(MAX) = NULL,
					@MandatorySkill1 VARCHAR(500) = NULL,
					@MandatorySkill2 VARCHAR(500) = NULL,
					@MandatorySkill3 VARCHAR(500) = NULL,
					@MandatorySkill4 VARCHAR(500) = NULL,

					@StatusID INT = 4,
					@VisaID INT = 0,
					
					@RequirementShiftTimingFrom VARCHAR(8) = NULL,
					@RequirementShiftTimingTo VARCHAR(8) = NULL,
					@RequirementSecondShiftTimingFrom VARCHAR(8) = NULL,
					@RequirementSecondShiftTimingTo VARCHAR(8) = NULL,
					@RequirementThirdShiftTimingFrom VARCHAR(8) = NULL,
					@RequirementThirdShiftTimingTo VARCHAR(8) = NULL,
					@RequirementHoursPerWeek NUMERIC(8, 2) = 0,
					@InterviewStartDate DATETIME = NULL,
					@InterviewEndDate DATETIME = NULL,
					@BillRateFromClient NUMERIC(9, 2) = 0,
					@PayRateToCandidate NUMERIC(9, 2) = 0,
					@PayRateTypeID INT = 0,
					@RequirementUpdateClientText VARCHAR(MAX) = NULL,
					@ClientContactTxnIDs VARCHAR(500) = NULL,
					@RequirementManager INT = NULL,
					@TeamLead INT = NULL,
					@ResourceCoordinator INT = NULL,
					@AccountManager INT = NULL,
					@IsTLApproved BIT = 0,
					@IsRCApproved BIT = 0,
					@ContractTypeIDs VARCHAR(MAX) = NULL,
					@HiringManagerIDs VARCHAR(MAX) = NULL,
					@SubClientIDs VARCHAR(MAX) = NULL,
					@SubjectLine VARCHAR(255) = NULL,
					@IsRAR BIT = 0,
					@IsVetsRequirement BIT = 0,
					@CompanyID INT = 1, --Added by Drashti on 30th May 2017
					@AssignToAllSupportAgency BIT = 0,
					@MailBodyAssignToAllSupportAgency VARCHAR(MAX) = NULL,
					@ReasonToReject VARCHAR(100) = NULL,
					@FileName VARCHAR(100) = NULL, --https://network.sourceabled.com/Feedback/EditByAnotherUser?feedbackId=12
					@FileContent VARCHAR(MAX) = NULL, --https://network.sourceabled.com/Feedback/EditByAnotherUser?feedbackId=12
					@FileType VARCHAR(100) = NULL, --https://network.sourceabled.com/Feedback/EditByAnotherUser?feedbackId=12
					@FileExtension VARCHAR(100) = NULL, --https://network.sourceabled.com/Feedback/EditByAnotherUser?feedbackId=12
					@RequirementFeedbackStatusMasterId INT = 0, -- added by Vaibhavi on 19 Jun 2020 - CAB 2982
					@Comment VARCHAR(500) = NULL, -- added by Vaibhavi on 19 Jun 2020 - CAB 2982
					@JobLevelID INT = 0,
					@IsNeurodiversity BIT = 0,
					@ManagedBy INT = 0,
					@DepartmentID INT = 0,
					@JobTypeTimeMasterId INT = 0,
					@TimeSheetEntryID INT = 0,
					@CostCenterNumber VARCHAR(100) = NULL,-- added by Vaibhavi on 13 Jan 2021 - Timesheet : request by gerald
					@IsNationwide BIT = NULL,
					@RecurringFrequency INT = NULL,
					@RemoteOptionTypeID INT = NULL,
					@ZIPCodeID INT = 0, -- added by Vaibhavi on 3 May 2021 - To allow same zipcode for multiple city in same state
					@BillRateFromClientCurrencyID AS INT = 1,
					@PayRateToCandidateCurrencyID AS INT = 1

			

			select TOP 1 @JobTitleID=SAJTM.JobTitleID 			
				From SourceAbled.dbo.JobTitleMAster SAJTM WITH(NOLOCK)
				INNER JOin JobTitleMAster JTM ON SAJTM.JobTitleText=JTM.JobTitleText
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.JobTitleID=JTM.JobTitleID
				WHERE RM.RequirementID=@RequirementID
			
			--@VisaID
			select TOP 1 @VisaID=SAJTM.VisaID 			
				From SourceAbled.dbo.VisaMaster SAJTM WITH(NOLOCK)
				INNER JOin VisaMaster JTM ON SAJTM.VisaName=JTM.VisaName
				INNER JOIN RequirementVisa RM WITH(NOLOCK)
					ON RM.VisaID=JTM.VisaID
				WHERE RM.RequirementID=@RequirementID
			--@JobTypeID
			select TOP 1 @JobTypeID=SAJTM.JobTypeID 
				From SourceAbled.dbo.JobTypeMaster SAJTM WITH(NOLOCK)
				INNER JOin JobTypeMaster JTM ON SAJTM.JobTypeText=JTM.JobTypeText
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.JobTypeID=JTM.JobTypeID
				WHERE RM.RequirementID=@RequirementID



			Select @ClientID=ATS.MappingClientID from ClientMaster CM WITH(NOLOCK)
			INNER JOIN ClientAtsTxn ats WITH(NOLOCK) 
				ON ATS.ClientID=CM.ClientID
			INNER JOIN  RequirementMaster RM WITH(NOLOCK) 
				ON RM.ClientID=CM.ClientID
			WHERE RM.RequirementID=@RequirementID
			


			SELECT Top 1 @CreatedOrModifiedBy=um.UserID
			FROM SourceAbled.dbo.ClientUserTxn A WITH(NOLOCK)
			INNER JOIN userMaster um on um.userID=A.UserID		
			WHERE A.ClientID=@ClientID AND um.RoleID=13


			SET @CreatedOrModifiedBy=6402
			--@CategoryID

			Select TOP 1 @CategoryID=SAJTM.CategoryID 
				From SourceAbled.dbo.CategoryMaster SAJTM WITH(NOLOCK)
				INNER JOin CategoryMaster JTM ON SAJTM.CategoryName=JTM.CategoryName
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.CategoryID=JTM.CategoryID
				WHERE RM.RequirementID=@RequirementID

					--st employer user based on client :@CreatedOrModifiedBy INT = 0,
			SElect 
				@RequirementCode=RequirementCode,
					@ClientJobCode=ClientJobcode,
					@PositionsOpened =PositionsOpened,
					@Slots=Slots,
					@RequirementOpenDate=RequirementOpenDate ,
					@RequirementCloseTentativeDate=RequirementCloseTentativeDate,
					@RequirementDuration=RequirementDuration,
					@RequirementJobDescription=RequirementJobDescription,
					@ActualRequirement=ActualRequirement,
					@IsClientUpdated=IsClientUpdated,
					@IsRequirementOpenDateASAP=IsRequirementOpenDateASAP,
					@DueDate=DueDate,
					@TentativeDate=TentativeDate,
					@SubjectLine=SubjectLine,
					@Address1=arr.Address1,
					@Address2=Arr.Address2,
					@ZIPCode=arr.Zipcode,
					@AddressID= 0
					
			 From RequirementMaster RM WITH(NOLOCK) 
			 LEFT JOIN RequirementLocation RL WITH(NOLOCK)
				ON RL.RequirementID=RM.RequirementID
			 Inner join Beta_vw_AddressDetail arr 
				ON arr.AddressID=RL.AddressID
			WHERE RM.RequirementID=@RequirementID

			Select 
				@MandatorySkill1=MandatorySkill1,
				@MandatorySkill2=MandatorySkill2,
				@MandatorySkill3=MandatorySkill3,
				@MandatorySkill4=MandatorySkill4
			From RequirementSkill WITH(NOLOCK) WHERE RequirementID=@RequirementID

			SELECT 
				@InterviewStartDate =InterviewStartDate,
				@InterviewEndDate =InterviewEndDate
			FROM [dbo].[RequirementInterviewDates] WITH(NOLOCK) WHERE RequirementID=@RequirementID

			Select 
				@RequirementShiftTimingFrom =RequirementShiftTimingFrom,
				@RequirementShiftTimingTo=RequirementShiftTimingTo,
				@RequirementHoursPerWeek=RequirementHoursPerWeek
			 From [dbo].[RequirementShiftTimings] WITH(NOLOCK) WHERE RequirementID=@RequirementID


			SELECT  @BillRateFromClient= BillRateFromClient,
					@PayRateToCandidate=PayRateToCandidate,
					@PayRateTypeID = PayRateTypeID
			FROM [dbo].[RequirementRate]  WITH(NOLOCK) WHERE RequirementID=@RequirementID


			IF(@JobTypeID=0)
				BEGIN
					SET @JobTypeID=1
				END
			IF(@JobTitleID=0)
				BEGIN
					INSERT INTO SourceAbled.dbo.JobTitleMAster(JobTitleText,CompanyID)
					SELECT JobTitleText,1 FROM JobTitleMAster JTM 
					INNER JOIN RequirementMaster RM WITH(NOLOCK)
						ON RM.JobTitleID=JTM.JobTitleID
					WHERE RM.RequirementID=@RequirementID
				
					SELECT TOP 1 @JobTitleID=SAJTM.JobTitleID 			
					From SourceAbled.dbo.JobTitleMAster SAJTM WITH(NOLOCK)
					INNER JOin JobTitleMAster JTM ON SAJTM.JobTitleText=JTM.JobTitleText
					INNER JOIN RequirementMaster RM WITH(NOLOCK)
						ON RM.JobTitleID=JTM.JobTitleID
					WHERE RM.RequirementID=@RequirementID
				END


			SELECT RequirementCode=@RequirementCode,
					ClientJobCode=@ClientJobcode,
					PositionsOpened=@PositionsOpened,
					Slots=@Slots,
					RequirementOpenDate=@RequirementOpenDate ,
					RequirementCloseTentativeDate=@RequirementCloseTentativeDate,
					RequirementDuration=@RequirementDuration,
					RequirementJobDescription=@RequirementJobDescription,
					ActualRequirement=@ActualRequirement,
					IsClientUpdated=@IsClientUpdated,
					IsRequirementOpenDateASAP=@IsRequirementOpenDateASAP,
					DueDate=@DueDate,
					TentativeDate=@TentativeDate,					
					Address1=@Address1,
					Address2=@Address2,
					ZIPCode=@Zipcode,
					AddressID= 0,
					MandatorySkill1=@MandatorySkill1,
					MandatorySkill2=@MandatorySkill2,
					MandatorySkill3=@MandatorySkill3,
					MandatorySkill4=@MandatorySkill4,
					BillRateFromClient= @BillRateFromClient,
					PayRateToCandidate=@PayRateToCandidate,
					PayRateTypeID=@PayRateTypeID,
					BillRateFromClientCurrencyID=@BillRateFromClientCurrencyID,
					PayRateToCandidateCurrencyID=@PayRateToCandidateCurrencyID,
					ClientID=@ClientID,
					JobTitleID=@JobTitleID,
					jobtypeID=@jobtypeID,
					VisaID=@VisaID

		SET @RequirementID=0
		
		SET @StatusID  = 4
		--Execute SA job create Store Procedure
		
		EXEC SourceAbled.[dbo].Usp_IU_RequirementDetail
			@RequirementID
			,@RequirementCode
			,@ClientJobCode
			,@JobTitleID
			,@JobTypeID
			,@ClientID
			,@CategoryID
			,@PositionsOpened
			,@Slots
			,@RequirementOpenDate
			,@RequirementCloseTentativeDate
			,@RequirementDuration
			,@RequirementJobDescription
			,@ActualRequirement 
			,@IsClientUpdated
			,@IsDeleted
			,@IsRequirementOpenDateASAP
			,@CreatedOrModifiedBy
			,@DueDate
			,@TentativeDate
			,@Address1
			,@Address2
			,@ZIPCode
			,@AddressID
			,@RequirementMarketingNoteText
			,@MandatorySkill1
			,@MandatorySkill2
			,@MandatorySkill3
			,@MandatorySkill4
			,@StatusID
			,@VisaID			
			,@RequirementShiftTimingFrom
			,@RequirementShiftTimingTo
			,@RequirementSecondShiftTimingFrom
			,@RequirementSecondShiftTimingTo
			,@RequirementThirdShiftTimingFrom
			,@RequirementThirdShiftTimingTo
			,@RequirementHoursPerWeek
			,@InterviewStartDate
			,@InterviewEndDate
			,@BillRateFromClient
			,@PayRateToCandidate
			,@PayRateTypeID
			,@RequirementUpdateClientText
			,@ClientContactTxnIDs
			,@RequirementManager
			,@TeamLead
			,@ResourceCoordinator
			,@AccountManager
			,@IsTLApproved
			,@IsRCApproved
			,@ContractTypeIDs
			,@HiringManagerIDs
			,@SubClientIDs 
			,@SubjectLine
			,@IsRAR
			,@IsVetsRequirement
			,@CompanyID
			,@AssignToAllSupportAgency
			,@MailBodyAssignToAllSupportAgency
			,@ReasonToReject
			,@FileName
			,@FileContent 
			,@FileType
			,@FileExtension
			,@RequirementFeedbackStatusMasterId
			,@Comment
			,@JobLevelID
			,@IsNeurodiversity
			,@ManagedBy
			,@DepartmentID
			,@JobTypeTimeMasterId
			,@TimeSheetEntryID 
			,@CostCenterNumber
			,@IsNationwide
			,@RecurringFrequency
			,@RemoteOptionTypeID
			,@ZIPCodeID
			,@BillRateFromClientCurrencyID
			,@PayRateToCandidateCurrencyID
	
	END TRY       
	BEGIN CATCH
			EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

