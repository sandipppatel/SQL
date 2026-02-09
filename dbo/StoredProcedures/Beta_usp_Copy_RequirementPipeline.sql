
CREATE PROCEDURE [Beta_usp_Copy_RequirementPipeline]
--===================================================
	--Author		:	Haresh Kyada
	--Created ON.	:	31/10/2017
	--Description   :	Create Requirement Pipeline for given actual requirement
	--Parameter		:	exec [Beta_usp_Copy_RequirementPipeline] 1,49520,1
				
--=================================================
	(
	@CompanyID TINYINT=0,
	@ActualRequirementID INT = 0
	,@CreatedOrModifiedBy INT = 0
	)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DECLARE @IsActivePipelineExist BIT = 0
		IF EXISTS( SELECT 1 FROM RequirementPipeline rp 
				WHERE rp.ActualRequirementID = @ActualRequirementID And rp.CompanyID=@CompanyID	)
			BEGIN
				SELECT TOP 1 @IsActivePipelineExist = IsActive
				FROM RequirementPipeline rp
					INNER JOIN RequirementPipelineTxn rpt ON rpt.RequirementPipelineID = rp.RequirementPipelineID
				WHERE rp.ActualRequirementID = @ActualRequirementID 
					AND rpt.CompanyID=@CompanyID
				ORDER BY rpt.RequirementPipelineTxnID DESC
			END
		
		IF (@IsActivePipelineExist = 0)
			BEGIN
				--Requirement Details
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
					,@ZIPCodeID INT=0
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
					,@ClientContactTxnID INT = NULL
					,@RequirementManager INT = NULL
					,@TeamLead INT = NULL
					,@BDMUserID INT=NULL
					,@ResourceCoordinator INT = NULL
					,@AccountManager INT = NULL
					,@IsTLApproved BIT = 0
					,@IsRCApproved BIT = 0
					,@ContractTypeIDs VARCHAR(MAX) = NULL
					,@HiringManagerID INT=NULL
					,@SubClientID INT=NULL
					--,@CompanyID TINYINT=NULL
					,@IsRAR BIT = 0
					,@IsVetsRequirement	 BIT = 0
					,@FLSAClassificationID INT = 0 
					,@RequirementClientCategory VARCHAR(500) = NULL
					,@IsUnescortedNuclearAccess BIT=NULL
					,@IsExportControlRequirement BIT=NULL
					,@IsHeroBridgeRequirement BIT=NULL
					,@IsRemoteLocation BIT=NULL
					,@ClientJobTitle VARCHAR(250)=NULL					
					,@IsRequiredCFRCompliance BIT=NULL
					,@ReasonForDeclinationID INT = NULL
					,@StatusComment  VARCHAR(500) = null
					,@DSDID INT=0
					,@IntakeCallOrSpotlightCallNotes VARCHAR(MAX)=NULL
					,@DepartmentID INT=NULL
					,@TimeSheetEntryID INT=NULL --Added by Nehal
					,@CostCenterNumber  VARCHAR(100) = null --Added by Nehal


					declare @ATTACH as Beta_AttachmentType 
					,@ShiftTimings as Beta_RequirementShiftTimingsType 
DECLARE
@ActualRequirement VARCHAR(max) =null
,@AddressID INT =0 
,@SDMID INT = 0  
,@SubjectLine VARCHAR(500)=NULL  
,@SkillIDStr varchar(255) = null 
,@IsDeleted BIT =null    
,@OverWriteKeywords VARCHAR(MAX)=NULL 
,@IsJobPostInZipRecruiter BIT=NULL        
,@IsEmailToClientPartner BIT=NULL 
,@IsDOTPosition  BIT=NULL
,@CountryID INT = 0         
,@IsSkillUpdated bit  = 0        
,@MinPayRate decimal(9,2)  = 0        
,@MaxPayRate decimal(9,2)  = 0        
,@PayRateComments varchar(500) = null        
,@IsDisplayOnRangamSite BIT=NULL        
,@RecruitingManager INT = 0        
,@RecruitingLead INT = 0        
,@DirectorFulfillmentID INT = 0        
,@RequirementCloseStatusID INT = 0        
,@TentativeDate DATETIME=NULL    
,@RequirementFeedbackStatusMasterId INT = 0    
,@Comments VARCHAR(500)=NULL     
,@ReasonToReject VARCHAR(100) = NULL    
,@RemoteOptionTypeID INT=NULL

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
					,@ZIPCodeID=ZM.ZIPCodeID
					,@IsRemoteLocation=RM.IsRemoteLocation

					,@MandatorySkill1 = rs.MandatorySkill1
					,@MandatorySkill2 = rs.MandatorySkill2
					,@MandatorySkill3 = rs.MandatorySkill3
					,@MandatorySkill4 = rs.MandatorySkill4
					--,@StatusID = rstxn.StatusID
					,@VisaID = rvisa.VisaID
					--,@RequirementShiftTimingFrom = rst.RequirementShiftTimingFrom
					--,@RequirementShiftTimingTo = rst.RequirementShiftTimingTo
					--,@RequirementHoursPerWeek = rst.RequirementHoursPerWeek
					,@InterviewStartDate = rid.InterviewStartDate
					,@InterviewEndDate = rid.InterviewEndDate
					,@BillRateFromClient = rate.BillRateFromClient
					,@PayRateToCandidate = rate.PayRateToCandidate
					,@PayRateTypeID = rate.PayRateTypeID
					,@RequirementUpdateClientText = ruc.RequirementUpdateClientText
					,@ClientContactTxnID = vms.ClientContactTxnID
					,@RequirementManager = rutxn.RequirementManager
					,@TeamLead = rutxn.TeamLead
					,@ResourceCoordinator = rutxn.ResourceCoordinator
					,@AccountManager = rutxn.AccountManager
					,@BDMUserID=bdmtxn.BDMUserID
					,@IsTLApproved = rutxn.IsTLApproved
					,@IsRCApproved = rutxn.IsRCApproved
					,@SubClientID = RSubC.SubClientID
					,@ContractTypeIDs = stuff((
							SELECT ',' + str(ContractTypeID)
							FROM RequirementContractTypeTxn WITH (NOLOCK)
							WHERE RequirementID = rm.RequirementID
							FOR XML path('')
							), 1, 1, '')
					,@HiringManagerID = (SELECT TOP 1  ClientHiringManagerID
							FROM RequirementHiringManagerTxn WITH (NOLOCK)
							WHERE RequirementID = rm.RequirementID)							
					--,@CompanyID=RM.CompanyID
					,@IsRAR=rm.IsRAR
					,@IsVetsRequirement=rm.IsVetsRequirement
					,@FLSAClassificationID=rm.FLSAClassificationID
					,@RequirementClientCategory=RCD.RequirementClientCategory
					,@IsUnescortedNuclearAccess=RM.IsUnescortedNuclearAccess
					,@IsExportControlRequirement=RM.IsExportControlRequirement 
					,@IsHeroBridgeRequirement=RM.IsHeroBridgeRequirement
					,@ClientJobTitle=RM.ClientJobTitle
					,@IsRequiredCFRCompliance=rm.IsRequiredCFRCompliance
					,@IntakeCallOrSpotlightCallNotes=inc.IntakeCallOrSpotlightCallNotes
					,@DepartmentID=RM.DepartmentID
					,@DSDID=rutxn.DSDID
					,@ReasonForDeclinationID=RM.ReasonForDeclinationID
					,@TimeSheetEntryID = RM.TimeSheetEntryID --Added by Nehal
					,@CostCenterNumber = RM.CostCenterNumber --Added by Nehal
				FROM RequirementMaster rm WITH (NOLOCK)
				LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID
				LEFT JOIN AddressMaster am WITH (NOLOCK) ON rl.AddressID = am.AddressID
				LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID
				LEFT JOIN RequirementShiftTimings rst WITH (NOLOCK) ON rst.RequirementID = rm.RequirementID
				LEFT JOIN RequirementInterviewDates rid WITH (NOLOCK) ON rid.RequirementID = rm.RequirementID
				LEFT JOIN RequirementSkill rs WITH (NOLOCK) ON rs.RequirementID = rm.RequirementID
			--	LEFT JOIN RequirementStatusTxn rstxn WITH (NOLOCK) ON rstxn.RequirementID = rm.RequirementID
				LEFT JOIN RequirementUserTxn rutxn WITH (NOLOCK) ON rutxn.RequirementID = rm.RequirementID
				LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn bdmtxn WITH (NOLOCK) ON bdmtxn.RequirementID = rm.RequirementID
				LEFT JOIN RequirementUpdateClient ruc WITH (NOLOCK) ON ruc.RequirementID = rm.RequirementID
				LEFT JOIN RequirementVisa rvisa WITH (NOLOCK) ON rvisa.RequirementID = rm.RequirementID
				LEFT JOIN RequirementVMSManager vms WITH (NOLOCK) ON vms.RequirementID = rm.RequirementID
				LEFT JOIN RequirementRate rate WITH (NOLOCK) ON rate.RequirementID = rm.RequirementID
				LEFT JOIN RequirementSubClientTxn RSubC WITH (NOLOCK) ON RSubC.RequirementID = rm.RequirementID
				LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) ON RCD.RequirementID = rm.RequirementID
				LEFT JOIN RequirementIntakeCallTxn inc WITH (NOLOCK) ON inc.RequirementID = rm.RequirementID
				WHERE rm.RequirementID = @ActualRequirementID
					and rm.CompanyID=@CompanyID




EXEC  Beta_Usp_IU_RequirementDetail 
 @RequirementID  =@PipelinedRequirementID        
 ,@RequirementCode  = @RequirementCode        
 ,@ClientJobCode  = @ClientJobCode        
 ,@JobTitleID  =@JobTitleID        
 ,@JobTypeID  =@JobTypeID        
 ,@ClientID  =@ClientID        
 ,@CategoryID  =@CategoryID        
 ,@PositionsOpened  =@PositionsOpened        
 ,@Slots  =@Slots        
 ,@RequirementOpenDate  =@RequirementOpenDate        
 ,@RequirementCloseTentativeDate  =@RequirementCloseTentativeDate        
 ,@RequirementDuration  =@RequirementDuration        
 ,@RequirementJobDescription  =@RequirementJobDescription        
 ,@ActualRequirement  =@ActualRequirement  
 ,@IsClientUpdated   =@IsClientUpdated        
 ,@IsRequirementOpenDateASAP  =@IsRequirementOpenDateASAP        
 ,@DueDate  =@DueDate                 
 ,@IsRemoteLocation =@IsRemoteLocation         
 ,@Address1 =@Address1        
 ,@Address2  =@Address2        
 ,@ZIPCode =@ZIPCode        
 ,@ZIPCodeID  = @ZIPCodeID        
 ,@AddressID  =@AddressID        
 ,@MandatorySkill1 = @MandatorySkill1   
 ,@MandatorySkill2 =@MandatorySkill2   
 ,@MandatorySkill3 =@MandatorySkill3   
 ,@MandatorySkill4 =@MandatorySkill4   
 ,@StatusID  =@OpeningSoon           
 ,@VisaID  = @VisaID                
 ,@InterviewStartDate  =@InterviewStartDate        
 ,@InterviewEndDate   =@InterviewEndDate                  
 ,@BillRateFromClient  = @BillRateFromClient        
 ,@PayRateToCandidate  =@PayRateToCandidate        
 ,@PayRateTypeID   =@PayRateTypeID                       
 ,@ClientContactTxnID  = @ClientContactTxnID                
 ,@RequirementManager  = @RequirementManager        
 ,@ResourceCoordinator   =@ResourceCoordinator        
 ,@TeamLead  =@TeamLead         
 ,@AccountManager  =@AccountManager        
 ,@BDMUserID =@BDMUserID        
 ,@SDMID  = @SDMID        
 ,@IsTLApproved  =@IsTLApproved                        
 ,@ContractTypeIDs  = @ContractTypeIDs         
 ,@HiringManagerID  = @HiringManagerID         
 ,@SubClientID = @SubClientID        
 ,@SubjectLine =@SubjectLine        
 ,@IsRAR  = @IsRAR         
 ,@IsVetsRequirement  = @IsVetsRequirement        
 ,@SkillIDStr = @SkillIDStr        
 ,@IsDeleted  =@IsDeleted        
 ,@CreatedOrModifiedBy =@CreatedOrModifiedBy        
 ,@FLSAClassificationID  = @FLSAClassificationID         
 ,@OverWriteKeywords =@OverWriteKeywords         
 ,@RequirementClientCategory  = @RequirementClientCategory        
 ,@IsUnescortedNuclearAccess =@IsUnescortedNuclearAccess        
 ,@IsExportControlRequirement =@IsExportControlRequirement        
 ,@IsHeroBridgeRequirement =@IsHeroBridgeRequirement        
 ,@RequirementUpdateClientText   = @RequirementUpdateClientText        
 ,@ClientJobTitle =@ClientJobTitle        
 ,@IsJobPostInZipRecruiter =@IsJobPostInZipRecruiter        
 ,@IsEmailToClientPartner =@IsEmailToClientPartner        
 ,@IsRequiredCFRCompliance =@IsRequiredCFRCompliance        
 ,@CompanyID =@CompanyID    
 ,@IsDOTPosition  =@IsDOTPosition        
 ,@ATTACH =@ATTACH        
 ,@ShiftTimings =@ShiftTimings         
 ,@ReasonForDeclinationID  = @ReasonForDeclinationID        
 ,@StatusComment   = @StatusComment        
 ,@DSDID =@DSDID        
 ,@IntakeCallOrSpotlightCallNotes =@IntakeCallOrSpotlightCallNotes        
 ,@DepartmentID =@DepartmentID        
 ,@TimeSheetEntryID =@TimeSheetEntryID        
 ,@CostCenterNumber  = @CostCenterNumber 
 ,@CountryID  = @CountryID         
 ,@IsSkillUpdated   = @IsSkillUpdated        
 ,@MinPayRate = @MinPayRate        
 ,@MaxPayRate  = @MaxPayRate        
 ,@PayRateComments = @PayRateComments        
 ,@IsDisplayOnRangamSite =@IsDisplayOnRangamSite        
 ,@RecruitingManager  = @RecruitingManager        
 ,@RecruitingLead  = @RecruitingLead        
 ,@DirectorFulfillmentID  = @DirectorFulfillmentID        
 ,@RequirementCloseStatusID  = @RequirementCloseStatusID        
 ,@TentativeDate =@TentativeDate    
 ,@RequirementFeedbackStatusMasterId  = @RequirementFeedbackStatusMasterId    
 ,@Comment =@Comments     
 ,@ReasonToReject  = @ReasonToReject    
 ,@RemoteOptionTypeID =@RemoteOptionTypeID

			select @PipelinedRequirementID as PipelinedRequirementID
			print @PipelinedRequirementID
			IF (@PipelinedRequirementID <> 0)
				BEGIN
					--point Calulation
					--DECLARE @SubjectLine VARCHAR(500)

					SELECT @SubjectLine=RequirementCode +'-'+jtm.JobTitleText FROM RequirementMaster RM WITH(NOLOCK) 
					inner join JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
					WHERE RequirementID=@PipelinedRequirementID
					UPDATE RequirementMaster SET SubjectLine=@SubjectLine WHERE RequirementID=@PipelinedRequirementID

				EXEC Beta_usp_IU_RequirementPointCalc @CompanyID, @PipelinedRequirementID
				--Requirement Other Location
					SELECT ROW_NUMBER() OVER (ORDER BY rol.RequirementOtherLocationID) AS ID
						,am.Address1
						,zm.ZIPCode
						,zm.ZIPCodeID						
						,rol.ActualWorkOrderCode
						,rol.OtherLocationComment
					INTO #temp
						FROM RequirementOtherLocation rol WITH (NOLOCK)
							LEFT JOIN AddressMaster am WITH (NOLOCK) 
								ON am.AddressID = rol.AddressID
							LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) 
								ON zm.ZIPCodeID = am.ZIPCodeID
						WHERE RequirementID = @ActualRequirementID

					DECLARE @cnt INT = 0
						,@OtherLocationID INT = 0
						,@OtherAddress VARCHAR(200) = NULL
						,@OtherZIPCode NVARCHAR(15) = NULL
						,@OtherZIPCodeID INT= NULL						
						,@ActualWorkOrderCode VARCHAR(150) = NULL
						,@OtherLocationComment VARCHAR(500) = NULL

					SELECT @cnt = Count(0)
					FROM #temp

					WHILE @cnt > 0
						BEGIN
							SELECT @OtherAddress = Address1
								,@OtherZIPCode = ZIPCode
								,@OtherZIPCodeID= ZIPCodeID
								,@ActualWorkOrderCode = ActualWorkOrderCode
								,@OtherLocationComment = OtherLocationComment
							FROM #temp
							WHERE ID = @cnt
							EXEC Beta_Usp_IU_RequirementOtherLocation 0,
								@OtherAddress
								,@OtherZIPCode
								,@OtherZIPCodeID
								,@OpeningSoon
								,@PipelinedRequirementID
								,@ActualWorkOrderCode
								,@OtherLocationComment
								,@CompanyID
							SET @cnt = @cnt - 1
						END

					DELETE #temp
				
					--Requirement Keyword
					SELECT ROW_NUMBER() OVER (ORDER BY rs.RequirementSearchStringID) AS ID
						,RS.SearchString
						,Rs.UserID
					INTO #tempSearchString
						FROM RequirementSearchString RS
						WHERE RequirementID = @ActualRequirementID
					
					DECLARE @SearchString VARCHAR(1000) = NULL,@UserID INT = 0

					SELECT @cnt = Count(0) FROM #tempSearchString

					WHILE @cnt > 0
						BEGIN
							SELECT @SearchString = SearchString,@UserID = UserID
							FROM #tempSearchString
								WHERE ID = @cnt
							EXEC Beta_Usp_IU_RequirementSearchString 0 --@RequirementSearchStringID          	
								,@SearchString
								,@PipelinedRequirementID
								,@UserID
								,@CompanyID
							SET @cnt = @cnt - 1
						END
					DELETE #tempSearchString
					
					--Requirement Comment
					SELECT ROW_NUMBER() OVER (ORDER BY rC.RequirementCommentID) AS ID
						,RC.Comment
						,RC.UserID
					INTO #tempComment
						FROM RequirementComment RC
							WHERE RequirementID = @ActualRequirementID
					
					DECLARE @Comment VARCHAR(max) = NULL

					SELECT @cnt = Count(0)FROM #tempComment
					
					WHILE @cnt > 0
						BEGIN
							SELECT @Comment = Comment ,@UserID = UserID 
								FROM #tempComment
							WHERE ID = @cnt
							
							EXEC Beta_Usp_IU_RequirementComment @Comment
								,@UserID
								,@PipelinedRequirementID
								,@CompanyID
							SET @cnt = @cnt - 1
						END
					DELETE #tempComment
				
					--Requirement Pipeline 	
					--shift timeing

					--Requirement Comment
					INSERT INTO RequirementShiftTimings(RequirementShiftTimingFrom,RequirementShiftTimingTo,RequirementHoursPerWeek,RequirementID,CompanyID)
					SELECT RequirementShiftTimingFrom,RequirementShiftTimingTo,RequirementHoursPerWeek,@PipelinedRequirementID,CompanyID
					FROM RequirementShiftTimings RC
						WHERE RequirementID = @ActualRequirementID
					


					EXEC [Beta_Usp_IU_RequirementPipeline] @ActualRequirementID
						,@PipelinedRequirementID
						,1
						,@CreatedOrModifiedBy
						,@CompanyID
				
			END
			SELECT @PipelinedRequirementID
			--print'@PipelinedRequirementID -' + @PipelinedRequirementID
		END
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

