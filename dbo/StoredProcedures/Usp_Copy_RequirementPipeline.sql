
CREATE PROCEDURE [Usp_Copy_RequirementPipeline]
	/*
Author		:	Nikita	
Created ON.	:	20/7/2016
Description :	Create Requirement Pipeline for given actual requirement
				Task: 1467
				10=requirement status -opening soon
				Depends on sp:Usp_Requirement_GetDetails
							  Usp_IU_RequirementDetail
							  Usp_IU_RequirementOtherLocation
							  Usp_IU_RequirementSearchString
							  Usp_IU_RequirementComment
							  Usp_IU_RequirementPipeline

Parameter	:	exec [Usp_Copy_RequirementPipeline]
				@ActualRequirementID = 33147,
				@CreatedOrModifiedBy=66
				
*/
	(
	@ActualRequirementID INT = 0
	,@CreatedOrModifiedBy INT = 0
	)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		DECLARE @IsActivePipelineExist BIT = 0
				

		if exists( SELECT  1 	FROM RequirementPipeline rp WHERE rp.ActualRequirementID = @ActualRequirementID	)
		begin
			SELECT TOP 1 @IsActivePipelineExist = IsActive
			FROM RequirementPipeline rp
			INNER JOIN RequirementPipelineTxn rpt ON rpt.RequirementPipelineID = rp.RequirementPipelineID
			WHERE rp.ActualRequirementID = @ActualRequirementID 
			ORDER BY rpt.RequirementPipelineTxnID DESC
		end
		IF (@IsActivePipelineExist = 0)
		BEGIN
			--Requirement Details
			BEGIN
				Declare @OpeningSoon int=10

				DECLARE @PipelinedRequirementID INT = 0
					,@RequirementCode VARCHAR(150) = NULL
					,@ClientJobCode VARCHAR(100) = NULL
					,@JobTitleID INT = 0
					,@JobTypeID INT = 0
					,@ClientID INT = 0
					,@CategoryID INT = 0
					,@PositionsOpened INT = 0
					,@Slots INT = 0
					,@RequirementOpenDate DATETIME = NULL
					,@RequirementCloseTentativeDate DATETIME = NULL
					,@RequirementDuration VARCHAR(120) = NULL
					,@RequirementJobDescription VARCHAR(max) = NULL
					,@IsClientUpdated BIT = NULL
					,@IsRequirementOpenDateASAP BIT = NULL
					,@DueDate DATETIME = NULL
					,@Address1 VARCHAR(200) = NULL
					,@Address2 VARCHAR(200) = NULL
					,@ZIPCode NVARCHAR(15) = NULL
					,@ZIPCodeID INT = 0
					,@MandatorySkill1 VARCHAR(500) = NULL
					,@MandatorySkill2 VARCHAR(500) = NULL
					,@MandatorySkill3 VARCHAR(500) = NULL
					,@MandatorySkill4 VARCHAR(500) = NULL
					--,@StatusID INT = 0
					,@VisaID INT = 0
					,@RequirementShiftTimingFrom VARCHAR(8) = NULL
					,@RequirementShiftTimingTo VARCHAR(8) = NULL
					,@RequirementHoursPerWeek NUMERIC(8, 2) = 0
					,@InterviewStartDate DATETIME = NULL
					,@InterviewEndDate DATETIME = NULL
					,@BillRateFromClient NUMERIC(9, 2) = 0
					,@PayRateToCandidate NUMERIC(9, 2) = 0
					,@PayRateTypeID INT = 0
					,@RequirementUpdateClientText VARCHAR(max) = NULL
					,@ClientContactTxnIDs VARCHAR(500) = NULL
					,@RequirementManager INT = NULL
					,@TeamLead INT = NULL
					,@ResourceCoordinator INT = NULL
					,@AccountManager INT = NULL
					,@IsTLApproved BIT = 0
					,@IsRCApproved BIT = 0
					,@ContractTypeIDs VARCHAR(MAX) = NULL
					,@HiringManagerIDs VARCHAR(MAX) = NULL
					,@SubClientIDs VARCHAR(MAX) = NULL

				SELECT @RequirementCode = rm.RequirementCode + '-Pipeline'
					,@ClientJobCode = rm.ClientJobCode
					,@JobTitleID = rm.JobTitleID
					,@JobTypeID = rm.JobTypeID
					,@ClientID = rm.ClientID
					,@CategoryID = rm.CategoryID
					,@PositionsOpened = rm.PositionsOpened
					,@Slots = rm.Slots
					,@RequirementOpenDate = rm.RequirementOpenDate
					,@RequirementCloseTentativeDate = rm.RequirementCloseTentativeDate
					,@RequirementDuration = rm.RequirementDuration
					,@RequirementJobDescription = rm.RequirementJobDescription
					,@IsClientUpdated = rm.IsClientUpdated
					,@IsRequirementOpenDateASAP = rm.IsRequirementOpenDateASAP
					,@DueDate = rm.DueDate
					,@Address1 = am.Address1
					,@Address2 = am.Address2
					,@ZIPCode = zm.ZIPCode
					,@ZIPCodeID = zm.ZIPCodeID
					,@MandatorySkill1 = rs.MandatorySkill1
					,@MandatorySkill2 = rs.MandatorySkill2
					,@MandatorySkill3 = rs.MandatorySkill3
					,@MandatorySkill4 = rs.MandatorySkill4
					--,@StatusID = rstxn.StatusID
					,@VisaID = rvisa.VisaID
					,@RequirementShiftTimingFrom = rst.RequirementShiftTimingFrom
					,@RequirementShiftTimingTo = rst.RequirementShiftTimingTo
					,@RequirementHoursPerWeek = rst.RequirementHoursPerWeek
					,@InterviewStartDate = rid.InterviewStartDate
					,@InterviewEndDate = rid.InterviewEndDate
					,@BillRateFromClient = rate.BillRateFromClient
					,@PayRateToCandidate = rate.PayRateToCandidate
					,@PayRateTypeID = rate.PayRateTypeID
					,@RequirementUpdateClientText = ruc.RequirementUpdateClientText
					,@ClientContactTxnIDs = vms.ClientContactTxnID
					,@RequirementManager = rutxn.RequirementManager
					,@TeamLead = rutxn.TeamLead
					,@ResourceCoordinator = rutxn.ResourceCoordinator
					,@AccountManager = rutxn.AccountManager
					,@IsTLApproved = rutxn.IsTLApproved
					,@IsRCApproved = rutxn.IsRCApproved
					,@SubClientIDs = RSubC.SubClientID
					,@ContractTypeIDs = stuff((
							SELECT ',' + str(ContractTypeID)
							FROM RequirementContractTypeTxn WITH (NOLOCK)
							WHERE RequirementID = rm.RequirementID
							FOR XML path('')
							), 1, 1, '')
					,@HiringManagerIDs = stuff((
							SELECT ',' + str(ClientHiringManagerID)
							FROM RequirementHiringManagerTxn WITH (NOLOCK)
							WHERE RequirementID = rm.RequirementID
							FOR XML path('')
							), 1, 1, '')
				FROM RequirementMaster rm WITH (NOLOCK)
				LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID
				LEFT JOIN AddressMaster am WITH (NOLOCK) ON rl.AddressID = am.AddressID
				LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID
				LEFT JOIN RequirementShiftTimings rst WITH (NOLOCK) ON rst.RequirementID = rm.RequirementID
				LEFT JOIN RequirementInterviewDates rid WITH (NOLOCK) ON rid.RequirementID = rm.RequirementID
				LEFT JOIN RequirementSkill rs WITH (NOLOCK) ON rs.RequirementID = rm.RequirementID
			--	LEFT JOIN RequirementStatusTxn rstxn WITH (NOLOCK) ON rstxn.RequirementID = rm.RequirementID
				LEFT JOIN RequirementUserTxn rutxn WITH (NOLOCK) ON rutxn.RequirementID = rm.RequirementID
				LEFT JOIN RequirementUpdateClient ruc WITH (NOLOCK) ON ruc.RequirementID = rm.RequirementID
				LEFT JOIN RequirementVisa rvisa WITH (NOLOCK) ON rvisa.RequirementID = rm.RequirementID
				LEFT JOIN RequirementVMSManager vms WITH (NOLOCK) ON vms.RequirementID = rm.RequirementID
				LEFT JOIN RequirementRate rate WITH (NOLOCK) ON rate.RequirementID = rm.RequirementID
				LEFT JOIN RequirementSubClientTxn RSubC WITH (NOLOCK) ON RSubC.RequirementID = rm.RequirementID
				WHERE rm.RequirementID = @ActualRequirementID

				EXEC @PipelinedRequirementID = Usp_IU_RequirementDetail 0 --@RequirementID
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
					,NULL --@ActualRequirement
					,@IsClientUpdated
					,0 --@IsDeleted	
					,@IsRequirementOpenDateASAP
					,@CreatedOrModifiedBy
					,@DueDate
					,@Address1
					,@Address2
					,@ZIPCode
					,@ZIPCodeID
					,0 --@AddressID 
					,NULL --@RequirementMarketingNoteText	 
					,@MandatorySkill1
					,@MandatorySkill2
					,@MandatorySkill3
					,@MandatorySkill4
					,@OpeningSoon--@StatusID
					,@VisaID
					,@RequirementShiftTimingFrom
					,@RequirementShiftTimingTo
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
					,NULL --@SubjectLine	
			END

			IF (@PipelinedRequirementID <> 0)
			BEGIN
				--Requirement Other Location
				BEGIN
					SELECT ROW_NUMBER() OVER (
							ORDER BY rol.RequirementOtherLocationID
							) AS ID
						,am.Address1
						,zm.ZIPCode
						,zm.ZIPCodeID
						--,rol.StatusID
						,rol.ActualWorkOrderCode
						,rol.OtherLocationComment
					INTO #temp
					FROM RequirementOtherLocation rol WITH (NOLOCK)
					LEFT JOIN AddressMaster am WITH (NOLOCK) ON am.AddressID = rol.AddressID
					LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID
					WHERE RequirementID = @ActualRequirementID

					DECLARE @cnt INT = 0
						,@OtherLocationID INT = 0
						,@OtherAddress VARCHAR(200) = NULL
						,@OtherZIPCode NVARCHAR(15) = NULL
						,@OtherZIPCodeID INT = 0
						--,@OtherStatusID INT = 0
						,@ActualWorkOrderCode VARCHAR(150) = NULL
						,@OtherLocationComment VARCHAR(500) = NULL

					SELECT @cnt = Count(0)
					FROM #temp

					WHILE @cnt > 0
					BEGIN
						SELECT @OtherAddress = Address1
							,@OtherZIPCode = ZIPCode
							,@OtherZIPCodeID = ZIPCodeID
							--,@OtherStatusID = StatusID
							,@ActualWorkOrderCode = ActualWorkOrderCode
							,@OtherLocationComment = OtherLocationComment
						FROM #temp
						WHERE ID = @cnt

						EXEC Usp_IU_RequirementOtherLocation 0
							,@OtherAddress
							,@OtherZIPCode
							,@OtherZIPCodeID
							,@OpeningSoon--@OtherStatusID
							,@PipelinedRequirementID
							,@ActualWorkOrderCode
							,@OtherLocationComment
							,1

						SET @cnt = @cnt - 1
					END

					DELETE #temp
				END

				--Requirement Keyword
				BEGIN
					SELECT ROW_NUMBER() OVER (
							ORDER BY rs.RequirementSearchStringID
							) AS ID
						,RS.SearchString
						,Rs.UserID
					INTO #tempSearchString
					FROM RequirementSearchString RS
					WHERE RequirementID = @ActualRequirementID

					DECLARE @SearchString VARCHAR(1000) = NULL
						,@UserID INT = 0

					SELECT @cnt = Count(0)
					FROM #tempSearchString

					WHILE @cnt > 0
					BEGIN
						SELECT @SearchString = SearchString
							,@UserID = UserID
						FROM #tempSearchString
						WHERE ID = @cnt

						EXEC Usp_IU_RequirementSearchString 0 --@RequirementSearchStringID          	
							,@SearchString
							,@PipelinedRequirementID
							,@UserID
							,0 --@DeleteSearchStringID 
							,1 --@Flag

						SET @cnt = @cnt - 1
					END

					DELETE #tempSearchString
				END

				--Requirement Comment
				BEGIN
					SELECT ROW_NUMBER() OVER (
							ORDER BY rC.RequirementCommentID
							) AS ID
						,RC.Comment
						,RC.UserID
					INTO #tempComment
					FROM RequirementComment RC
					WHERE RequirementID = @ActualRequirementID

					DECLARE @Comment VARCHAR(max) = NULL

					SELECT @cnt = Count(0)
					FROM #tempComment

					WHILE @cnt > 0
					BEGIN
						SELECT @Comment = Comment
							,@UserID = UserID
						FROM #tempComment
						WHERE ID = @cnt

						EXEC Usp_IU_RequirementComment @Comment
							,@UserID
							,@PipelinedRequirementID
							,NULL --@DeleteCommentIDs 
							,1 --@Flag 

						SET @cnt = @cnt - 1
					END

					DELETE #tempComment
				END

				--Requirement Pipeline 
				BEGIN
					EXEC [Usp_IU_RequirementPipeline] @ActualRequirementID
						,@PipelinedRequirementID
						,1
						,@CreatedOrModifiedBy
				END
			END
		END
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

