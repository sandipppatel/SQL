
CREATE PROCEDURE [Usp_SC_LinkedServer_PushRequirment]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 12 FEB  2024
-- Description: push RequirementDetail 
-- EXEC Usp_SC_LinkedServer_PushRequirment 47341
	@RequirementID INT =0
	
AS
BEGIN
	BEGIN TRY
			
		DECLARE @LinkID VARCHAR(36)=NULL
			,@ClientLinkID VARCHAR(36)=NULL
			,@RequirementCode	VARCHAR(150) = null
			,@ClientJobCode	VARCHAR(100) = null
			,@JobTitle VARCHAR(150)	=NULL
			,@JobType	VARCHAR(150)	=NULL
			,@Client	VARCHAR(150)	=NULL
			,@Category	VARCHAR(150)	=NULL
			,@PositionsOpened	INT	=0
			,@Slots	INT	=0
			,@RequirementOpenDate	DATETIME =null
			,@RequirementCloseTentativeDate	DATETIME	=null
			,@RequirementDuration	VARCHAR(120) =null
			,@RequirementJobDescription	VARCHAR(max) =null
			,@ActualRequirement	VARCHAR(max) =null
			,@IsClientUpdated	BIT	 =null	
			,@IsRequirementOpenDateASAP	BIT	=null
			,@DueDate DATETIME =null	
			,@IsRemoteLocation BIT=0	
			,@Address1 VARCHAR(200)=NULL
			,@Address2  VARCHAR(200)=NULL
			,@ZIPCode VARCHAR(20)=NULL
			,@ZIPCodeID VARCHAR(150)	=NULL
			,@Country VARCHAR(150)	=NULL
			,@MandatorySkill1	VARCHAR(500) =null
			,@MandatorySkill2	VARCHAR(500)=null
			,@MandatorySkill3	VARCHAR(500)=null
			,@MandatorySkill4	VARCHAR(500)=null	  
			,@Status VARCHAR(150)	=NULL 
			,@Visa VARCHAR(150)	=NULL
			,@InterviewStartDate	datetime =null
			,@InterviewEndDate	datetime  =null	  
			,@BillRateFromClient	NUMERIC(9,2) = 0
			,@PayRateToCandidate	NUMERIC(9,2) =0
			,@PayRateType VARCHAR(150)	=NULL
			,@IsTLApproved BIT =0		
			,@ContractTypeIDs VARCHAR(MAX) = null	
			,@IsRAR BIT = 0 
			,@IsVetsRequirement BIT = 0
			,@SkillIDStr varchar(255) = null	
			,@IsDeleted	BIT	=null
			,@FLSAClassification VARCHAR(150)	=NULL
			,@OverWriteKeywords VARCHAR(MAX)=NULL 
			,@RequirementClientCategory VARCHAR(500) = null
			,@IsUnescortedNuclearAccess BIT=NULL
			,@IsExportControlRequirement BIT=NULL
			,@IsHeroBridgeRequirement BIT=NULL
			,@RequirementUpdateClientText  VARCHAR(MAX) = null
			,@ClientJobTitle VARCHAR(250)=NULL
			,@IsJobPostInZipRecruiter BIT=NULL
			,@IsEmailToClientPartner BIT=NULL
			,@IsRequiredCFRCompliance BIT=NULL
			,@IsDOTPosition  BIT=NULL	
			,@ReasonForDeclination  VARCHAR(150)	=NULL
			,@StatusComment  VARCHAR(500) = null
			,@DSDID INT=0
			,@IntakeCallOrSpotlightCallNotes VARCHAR(MAX)=NULL
			,@Department VARCHAR(150)	=NULL
			,@TimeSheetEntry VARCHAR(150)	=NULL
			,@CostCenterNumber  VARCHAR(100) = null
			,@IsSkillUpdated bit  = 0
			,@MinPayRate decimal(9,2)  = 0
			,@MaxPayRate decimal(9,2)  = 0
			,@PayRateComments varchar(500) = null
			,@IsDisplayOnRangamSite BIT=NULL
			,@BillRateFromClientCurrencyID VARCHAR(150)	=NULL
			,@PayRateToCandidateCurrencyID VARCHAR(150)	=NULL
			,@RemoteOptionType VARCHAR(150)=NULL
			,@TentativeDate datetime  =null	  
			,@IsNeurodiversity BIT=NULL
			,@JobTypeTime  VARCHAR(150)=NULL
			,@IsNationwide  BIT=NULL
			,@RecurringFrequency INT=NULL
			,@IsGlobal  BIT=NULL
			,@Experience VARCHAR(150)=NULL

			IF(@RequirementID>0)
				BEGIN
					SELECT @LinkID=LinkID FROM RequirementMaster WITH(NOLOCK) WHERE RequirementID=@RequirementID
					IF(@LinkID IS NULL)
						BEGIN
							SET @LinkID=NEWID();
							UPDATE RequirementMaster SET LinkID=@LinkID WHERE RequirementID=@RequirementID 
						END
					select top 1 @RequirementCode=Rm.RequirementCode
						,@ClientJobCode=RM.ClientJobCode
						,@JobTitle =JTM.JobTitleText
						,@JobType=JT.JobTypeText	
						,@Client=CM.ClientName
						,@Category	=CAT.CategoryName
						,@PositionsOpened=RM.PositionsOpened	
						,@Slots	=RM.Slots
						,@RequirementOpenDate=RM.RequirementOpenDate
						,@RequirementCloseTentativeDate=rm.RequirementCloseTentativeDate
						,@RequirementDuration	=RM.RequirementDuration
						,@RequirementJobDescription	=rm.RequirementJobDescription
						,@ActualRequirement	=rm.ActualRequirement
						,@IsClientUpdated=rm.IsClientUpdated
						,@IsRequirementOpenDateASAP	=rm.IsRequirementOpenDateASAP
						,@DueDate =rm.DueDate
						,@IsRemoteLocation	=rm.IsRemoteLocation
						,@Address1 =AD.Address1
						,@Address2  =AD.Address2
						,@ZIPCode =AD.ZIPCode
						,@ZIPCodeID =AD.ZIPCodeID
						,@Country =AD.CountryName
						,@MandatorySkill1=rs.MandatorySkill1
						,@MandatorySkill2=rs.MandatorySkill2
						,@MandatorySkill3=rs.MandatorySkill3
						,@MandatorySkill4=rs.MandatorySkill4
						,@Status =stxn.StatusName
						,@Visa =vesa.VisaName
						,@InterviewStartDate=rid.InterviewStartDate	
						,@InterviewEndDate=rid.InterviewEndDate  
						,@BillRateFromClient=rate.BillRateFromClient
						,@PayRateToCandidate=rate.PayRateToCandidate
						,@MinPayRate =rate.MinPayRate
						,@MaxPayRate =rate.MaxPayRate
						,@PayRateComments=rate.PayRateComments 						
						,@BillRateFromClientCurrencyID=rate.BillRateFromClientCurrencyID
						,@PayRateToCandidateCurrencyID=rate.PayRateToCandidateCurrencyID
						,@PayRateType =PTM.PayRateTypeText
						,@IsTLApproved 	=1
						,@ContractTypeIDs =stuff((
								SELECT ',' + str(ContractTypeID)
								FROM RequirementContractTypeTxn WITH (NOLOCK)
								WHERE RequirementID = rm.RequirementID
								FOR XML path('')
								), 1, 1, '')
						,@IsRAR =rm.IsRAR
						,@IsVetsRequirement=rm.IsVetsRequirement
						,@IsDeleted	=rm.IsDeleted
						,@FLSAClassification=RM.FLSAClassificationID
						,@RequirementClientCategory=RCD.RequirementClientCategory
						,@IsUnescortedNuclearAccess =rm.IsUnescortedNuclearAccess
						,@IsExportControlRequirement=rm.IsExportControlRequirement
						,@IsHeroBridgeRequirement =rm.IsHeroBridgeRequirement
						,@RequirementUpdateClientText  =RUClient.RequirementUpdateClientText
						,@ClientJobTitle =rm.ClientJobTitle
						,@IsJobPostInZipRecruiter =rm.IsJobPostInZipRecruiter
						,@IsEmailToClientPartner =rm.IsEmailToClientPartner
						,@IsRequiredCFRCompliance =rm.IsRequiredCFRCompliance
						,@IsDOTPosition  =rm.IsDOTPosition
						,@ReasonForDeclination =RDM.ReasonForDeclinationText
						,@IntakeCallOrSpotlightCallNotes =RIC.IntakeCallOrSpotlightCallNotes
						,@Department =DM.DepartmentName
						,@IsDisplayOnRangamSite =rm.IsDisplayOnRangamSite
						,@RemoteOptionType=ROMT.DisplayText
						,@TimeSheetEntry=RM.TimeSheetEntryID
						,@TentativeDate=RM.TentativeDate
						,@IsNeurodiversity=RM.IsNeurodiversity
						,@JobTypeTime=JJ.JobTypeTimeText
						,@IsNationwide=RM.IsNationwide
						,@RecurringFrequency=RM.IsGlobal
						,@Experience =RM.Experience
						,@ClientLinkID=CM.LinkID
					FROM RequirementMaster RM WITH(NOLOCK) 
					LEFT JOIN RemoteOptionTypeMaster ROMT with(nolock)
						ON ROMT.RemoteOptionTypeID=RM.RemoteOptionTypeID
					LEFT JOIN JobTypeTimeMaster JJ with(nolock)
						ON JJ.JobTypeTimeMasterId=RM.JobTypeTimeMasterId
					LEFT JOIN JobTitleMaster JTM with(nolock)
						ON JTM.JobTitleID=RM.JobTitleID
					LEFT JOIN JobTypeMaster JT WITH(NOLOCK)
						ON JT.JobTypeID=RM.JobTypeID
					LEFT JOIN ClientMaster CM WITH(NOLOCK)
						ON CM.ClientID=RM.ClientID
					LEFT JOIN CategoryMaster CAT WITH(NOLOCK)
						ON CAT.CategoryID=RM.CategoryID
					LEFT JOIN RequirementLocation RL WITH(NOLOCK)
						ON RL.RequirementID=RM.RequirementID
					LEFT JOIN vw_SC_AddressDetail AD 
						ON AD.AddressID=RL.AddressID
					LEFT JOIN RequirementSkill rs WITH (NOLOCK) 
						ON rs.RequirementID = rm.RequirementID
					LEFT JOIN RequirementStatusTxn rstxn WITH (NOLOCK) 
						ON rstxn.RequirementID = rm.RequirementID
					LEFT JOIN StatusMaster stxn WITH (NOLOCK) 
						ON rstxn.StatusID = stxn.StatusID
					LEFT JOIN RequirementVisa rvisa WITH (NOLOCK) 
						ON rvisa.RequirementID = rm.RequirementID
					LEFT JOIN VisaMAster vesa WITH (NOLOCK) 
						ON vesa.VisaID = rvisa.VisaID
					LEFT JOIN RequirementUpdateClient ruc WITH (NOLOCK) 
						ON ruc.RequirementID = rm.RequirementID
					LEFT JOIN RequirementInterviewDates rid WITH (NOLOCK) 
						ON rid.RequirementID = rm.RequirementID
					LEFT JOIN RequirementRate rate WITH (NOLOCK) 
						ON rate.RequirementID = rm.RequirementID
					LEFT JOIN PayRateTypeMaster PTM WITH (NOLOCK) 
						ON PTM.PayRateTypeID = rate.PayRateTypeID
					LEFT JOIN RequirementCategoryDetail RCD WITH(NOLOCK)
						ON RCD.RequirementID=RM.RequirementID
					LEFT JOIN RequirementUpdateClient RUClient WITH(NOLOCK)
						ON RUC.RequirementID=RM.RequirementID
					LEFT JOIN ReasonForDeclinationMAster RDM WITH(NOLOCK)
						ON RDM.ReasonForDeclinationID=RM.ReasonForDeclinationID
					LEFT JOIN RequirementIntakeCallTxn RIC WITH(NOLOCK)
						ON RIC.RequirementID=RM.RequirementID
					LEFT JOIN DepartmentMAster DM WITH(NOLOCK)
						ON DM.DepartmentID=RM.DepartmentID
					WHERE RM.RequirementID=@RequirementID;
					
					SELECT @SkillIDStr=SkillsAddedID FROM RequirementSkills WITH(NOLOCK) WHERE RequirementID=@RequirementID;
					

					--select RequirementCode=@RequirementCode
					--	,JobTitleText=@JobTitle  
					--	,JobTypeText=@JobType 	
					--	,ClientName=@Client 
					--	,CategoryName=@Category	
					--	,PositionsOpened=@PositionsOpened 
					--	,Slots=@Slots	 
					--	,RequirementOpenDate=@RequirementOpenDate 
					--	,RequirementCloseTentativeDate=@RequirementCloseTentativeDate  
					--	,RequirementDuration=@RequirementDuration	  
					--	,RequirementJobDescription=@RequirementJobDescription	  
					--	,ActualRequirement=@ActualRequirement	  
					--	,IsClientUpdated=@IsClientUpdated  
					--	,IsRequirementOpenDateASAP=@IsRequirementOpenDateASAP	  
					--	,DueDate=@DueDate   
					--	,IsRemoteLocation=@IsRemoteLocation	  
					--	,Address1=@Address1   
					--	,Address2=@Address2    
					--	,ZIPCode=@ZIPCode   
					--	,ZIPCodeid=@ZIPCodeID   
					--	,CountryName=@Country 
					--	,MandatorySkill1=@MandatorySkill1  
					--	,MandatorySkill2=@MandatorySkill2  
					--	,MandatorySkill3=@MandatorySkill3  
					--	,MandatorySkill4=@MandatorySkill4  
					--	,StatusName=@Status   
					--	,VisaName=@Visa   
					--	,InterviewStartDate=@InterviewStartDate  	
					--	,InterviewEndDate=@InterviewEndDate    
					--	,BillRateFromClient=@BillRateFromClient  
					--	,PayRateToCandidate=@PayRateToCandidate  
					--	,MinPayRate=@MinPayRate   
					--	,MaxPayRate=@MaxPayRate   
					--	,PayRateComments=@PayRateComments   						
					--	,BillRateFromClientCurrencyID=@BillRateFromClientCurrencyID  
					--	,PayRateToCandidateCurrencyID=@PayRateToCandidateCurrencyID  
					--	,PayRateTypeText=@PayRateType   
					--	,IsTLApproved=@IsTLApproved 	  
					--	,ContractTypeIDs=@ContractTypeIDs  
					--	,IsRAR=@IsRAR   
					--	,IsVetsRequirement=@IsVetsRequirement  
					--	,IsDeleted=@IsDeleted	  
					--	,FLSAClassificationID=@FLSAClassification  
					--	,RequirementClientCategory=@RequirementClientCategory  
					--	,IsUnescortedNuclearAccess=@IsUnescortedNuclearAccess   
					--	,IsExportControlRequirement=@IsExportControlRequirement  
					--	,IsHeroBridgeRequirement=@IsHeroBridgeRequirement   
					--	,RequirementUpdateClientText=@RequirementUpdateClientText    
					--	,ClientJobTitle=@ClientJobTitle   
					--	,IsJobPostInZipRecruiter=@IsJobPostInZipRecruiter   
					--	,IsEmailToClientPartner=@IsEmailToClientPartner   
					--	,IsRequiredCFRCompliance=@IsRequiredCFRCompliance   
					--	,IsDOTPosition=@IsDOTPosition    
					--	,ReasonForDeclinationText=@ReasonForDeclination   
					--	,IntakeCallOrSpotlightCallNotes=@IntakeCallOrSpotlightCallNotes   
					--	,DepartmentName=@Department    
					--	,IsDisplayOnRangamSite=@IsDisplayOnRangamSite  




						
		  				DECLARE @IsLinked BIT,  
							@LinkedServerName NVARCHAR(100),  
							@DatabaseName NVARCHAR(100),  
							@TalentChannelID INT = 0;
		
						EXEC dbo.Usp_SC_LinkedServer_Existence  
						   @TalentChannelID = @TalentChannelID,
						   @IsLinked = @IsLinked OUTPUT,  
						   @LinkedServerName = @LinkedServerName OUTPUT,  
						   @DatabaseName = @DatabaseName OUTPUT,  
						   @StoredProcedureName = 'Usp_SC_LinkedServer_Pull_Requirment_Details'; 
					

						 DECLARE @Query NVARCHAR(MAX)=''

						
							IF (ISNULL(@IsLinked,0) = 1)
								BEGIN										
										SET @query = '  
										  EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Usp_SC_LinkedServer_Pull_Requirment_Details   
											@LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')+',
											@ClientLinkID = ' + ISNULL('N''' + @ClientLinkID + '''', 'NULL')+',
											@RequirementCode	= ' + ISNULL('N''' + @RequirementCode + '''', 'NULL')+',
											@ClientJobCode	= ' + ISNULL('N''' + @ClientJobCode + '''', 'NULL')+',
											@JobTitle = ' + ISNULL('N''' + @JobTitle + '''', 'NULL')+',
											@JobType	= ' + ISNULL('N''' + @JobType + '''', 'NULL')+',
											@Client	= ' + ISNULL('N''' + @Client + '''', 'NULL')+',
											@Category	= ' + ISNULL('N''' + @Category + '''', 'NULL')+',
											@PositionsOpened	= ' + ISNULL('N''' + CAST(@PositionsOpened AS VARCHAR(20)) + '''', 'NULL')+',
											@Slots	= ' + ISNULL('N''' + CAST(@Slots AS VARCHAR(20)) + '''', 'NULL')+', 
											@RequirementOpenDate	= ' + ISNULL('N''' + CAST(@RequirementOpenDate AS VARCHAR(20)) + '''', 'NULL')+', 
											@RequirementCloseTentativeDate	=' + ISNULL('N''' + CAST(@RequirementCloseTentativeDate AS VARCHAR(20)) + '''', 'NULL')+', 
											@RequirementDuration	= ' + ISNULL('N''' + @RequirementDuration + '''', 'NULL')+',											
											@IsClientUpdated=' + ISNULL('N''' + CAST(@IsClientUpdated AS VARCHAR(20)) + '''', 'NULL')+',
											@IsRequirementOpenDateASAP	= ' + ISNULL('N''' + CAST(@IsRequirementOpenDateASAP AS VARCHAR(20)) + '''', 'NULL')+',
											@DueDate = ' + ISNULL('N''' + CAST(@DueDate AS VARCHAR(20)) + '''', 'NULL')+',	
											@IsRemoteLocation = ' + ISNULL('N''' + CAST(@IsRemoteLocation AS VARCHAR(20)) + '''', 'NULL')+',
											@Address1	= ' + ISNULL('N''' + @Address1 + '''', 'NULL')+',
											@Address2	= ' + ISNULL('N''' + @Address2 + '''', 'NULL')+',
											@ZIPCode	= ' + ISNULL('N''' + @ZIPCode + '''', 'NULL')+',
											@ZIPCodeID = ' + ISNULL('N''' + CAST(@ZIPCodeID AS VARCHAR(20)) + '''', 'NULL')+',
											@Country	= ' + ISNULL('N''' + @Country + '''', 'NULL')+',
											@MandatorySkill1	= ' + ISNULL('N''' + @MandatorySkill1 + '''', 'NULL')+',
											@MandatorySkill2	= ' + ISNULL('N''' + @MandatorySkill2 + '''', 'NULL')+',
											@MandatorySkill3	= ' + ISNULL('N''' + @MandatorySkill3 + '''', 'NULL')+',
											@MandatorySkill4	= ' + ISNULL('N''' + @MandatorySkill4 + '''', 'NULL')+',  
											@Status = ' + ISNULL('N''' + @Status + '''', 'NULL')+',
											@Visa = ' + ISNULL('N''' + @Visa + '''', 'NULL')+',
											@InterviewStartDate	= ' + ISNULL('N''' + CAST(@InterviewStartDate AS VARCHAR(20)) + '''', 'NULL')+',
											@InterviewEndDate	= ' + ISNULL('N''' + CAST(@InterviewEndDate AS VARCHAR(20)) + '''', 'NULL')+',
											@BillRateFromClient	= ' + ISNULL('N''' + CAST(@BillRateFromClient AS VARCHAR(20)) + '''', 'NULL')+',
											@PayRateToCandidate	= ' + ISNULL('N''' + CAST(@PayRateToCandidate AS VARCHAR(20)) + '''', 'NULL')+', 
											@PayRateType = ' + ISNULL('N''' + @PayRateType + '''', 'NULL')+',
											@BillRateFromClientCurrencyID	= ' + ISNULL('N''' + CAST(@BillRateFromClientCurrencyID AS VARCHAR(20)) + '''', 'NULL')+', 
											@PayRateToCandidateCurrencyID	= ' + ISNULL('N''' + CAST(@PayRateToCandidateCurrencyID AS VARCHAR(20)) + '''', 'NULL')+', 
											@IsTLApproved = ' + ISNULL('N''' + CAST(@IsTLApproved AS VARCHAR(20)) + '''', 'NULL')+',	
											@ContractTypeIDs = ' + ISNULL('N''' + @ContractTypeIDs + '''', 'NULL')+',
											@IsRAR = ' + ISNULL('N''' + CAST(@IsRAR AS VARCHAR(20)) + '''', 'NULL')+',
											@IsVetsRequirement = ' + ISNULL('N''' + CAST(@IsVetsRequirement AS VARCHAR(20)) + '''', 'NULL')+', 
											@IsDeleted	= ' + ISNULL('N''' + CAST(@IsDeleted	 AS VARCHAR(20)) + '''', 'NULL')+',
											@FLSAClassification = ' + ISNULL('N''' + @FLSAClassification + '''', 'NULL')+',
											@OverWriteKeywords = ' + ISNULL('N''' + @OverWriteKeywords + '''', 'NULL')+', 
											@RequirementClientCategory = ' + ISNULL('N''' + @RequirementClientCategory + '''', 'NULL')+',
											@IsUnescortedNuclearAccess = ' + ISNULL('N''' + CAST(@IsUnescortedNuclearAccess AS VARCHAR(20)) + '''', 'NULL')+',
											@IsExportControlRequirement = ' + ISNULL('N''' + CAST(@IsExportControlRequirement AS VARCHAR(20)) + '''', 'NULL')+', 
											@IsHeroBridgeRequirement = ' + ISNULL('N''' + CAST(@IsHeroBridgeRequirement AS VARCHAR(20)) + '''', 'NULL')+',
											@RequirementUpdateClientText = ' + ISNULL('N''' + @RequirementUpdateClientText + '''', 'NULL')+',
											@ClientJobTitle = ' + ISNULL('N''' + @ClientJobTitle + '''', 'NULL')+',
											@IsJobPostInZipRecruiter = ' + ISNULL('N''' + CAST(@IsJobPostInZipRecruiter AS VARCHAR(20)) + '''', 'NULL')+', 
											@IsEmailToClientPartner = ' + ISNULL('N''' + CAST(@IsEmailToClientPartner  AS VARCHAR(20)) + '''', 'NULL')+',
											@IsRequiredCFRCompliance = ' + ISNULL('N''' + CAST(@IsRequiredCFRCompliance AS VARCHAR(20)) + '''', 'NULL')+',
											@IsDOTPosition  =' + ISNULL('N''' + CAST(@IsDOTPosition  AS VARCHAR(20)) + '''', 'NULL')+',	
											@ReasonForDeclination  = ' + ISNULL('N''' + @ReasonForDeclination + '''', 'NULL')+',
											@StatusComment  = ' + ISNULL('N''' + @StatusComment + '''', 'NULL')+',
											@DSDID = ' + ISNULL('N''' + CAST(@DSDID AS VARCHAR(20)) + '''', 'NULL')+',
											@IntakeCallOrSpotlightCallNotes= ' + ISNULL('N''' + @IntakeCallOrSpotlightCallNotes + '''', 'NULL')+',
											@Department = ' + ISNULL('N''' + @Department + '''', 'NULL')+',
											@TimeSheetEntry = ' + ISNULL('N''' + @TimeSheetEntry + '''', 'NULL')+',
											@CostCenterNumber  = ' + ISNULL('N''' + @CostCenterNumber + '''', 'NULL')+',
											@IsSkillUpdated = ' + ISNULL('N''' + CAST(@IsSkillUpdated AS VARCHAR(20)) + '''', 'NULL')+',
											@MinPayRate = ' + ISNULL('N''' + CAST(@MinPayRate AS VARCHAR(20)) + '''', 'NULL')+',
											@MaxPayRate = ' + ISNULL('N''' + CAST(@MaxPayRate AS VARCHAR(20)) + '''', 'NULL')+', 
											@PayRateComments = ' + ISNULL('N''' + @PayRateComments + '''', 'NULL')+',
											@IsDisplayOnRangamSite =  ' + ISNULL('N''' + CAST(@IsDisplayOnRangamSite AS VARCHAR(20)) + '''', 'NULL') +',
											@RemoteOptionType = ' + ISNULL('N''' + @RemoteOptionType + '''', 'NULL')+',
											@TentativeDate	= ' + ISNULL('N''' + CAST(@TentativeDate AS VARCHAR(20)) + '''', 'NULL')+',
											@IsNeurodiversity	= ' + ISNULL('N''' + CAST(@IsNeurodiversity AS VARCHAR(20)) + '''', 'NULL')+',
											@JobTypeTime	= ' + ISNULL('N''' + CAST(@JobTypeTime AS VARCHAR(20)) + '''', 'NULL')+',
											@IsNationwide	= ' + ISNULL('N''' + CAST(@IsNationwide AS VARCHAR(20)) + '''', 'NULL')+',
											@RecurringFrequency	= ' + ISNULL('N''' + CAST(@RecurringFrequency AS VARCHAR(20)) + '''', 'NULL')+',
											@IsGlobal	= ' + ISNULL('N''' + CAST(@IsGlobal AS VARCHAR(20)) + '''', 'NULL')+',
											@Experience	= ' + ISNULL('N''' + CAST(@Experience AS VARCHAR(20)) + '''', 'NULL')+',
											@SkillIDStr	= ' + ISNULL('N''' + CAST(@SkillIDStr AS VARCHAR(20)) + '''', 'NULL')
											
										Print @query  
					  
										EXEC sp_executesql @query;
										
										--update job desc
										SET @query=''
										SET @query = '  
											  EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Usp_SC_LinkedServer_Pull_Requirement_JobDesc   
												@LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')+',
												@RequirementJobDescription	= ' + ISNULL('N''' + @RequirementJobDescription + '''', 'NULL')+',
												@ActualRequirement	= ' + ISNULL('N''' + @ActualRequirement + '''', 'NULL')
										
										EXEC sp_executesql @query;
										

										DECLARE @Min INT=0
										DECLARE @Max INT=0

										--Shift Timeing
										SELECT RequirementShiftTimingID
											,RequirementShiftTimingFrom
											,RequirementShiftTimingTo
											,RequirementHoursPerWeek
											,ROW_NUMBER() OVER(ORDER BY RequirementShiftTimingID ASC) AS RowNum
											,LinkID=ISNULL(LinkID,NEWID())											
										INTO #TmpShift FROM RequirementShiftTimings WITH(NOLOCK) WHERE RequirementID=@RequirementID
										
										

										SELECT @Min=Min(RowNum),@Max=MAX(RowNum) FROM #TmpShift
										
										WHILE(@Min<=@Max)
											BEGIN
												DECLARE @RequirementShiftTimingID INT=NULL
												,@RequirementShiftTimingFrom VARCHAR(20)=NULL
												,@RequirementShiftTimingTo VARCHAR(20)=NULL
												,@RequirementHoursPerWeek numeric(8,2)=NULL
												,@ShiftLink VARCHAR(36)=NULL
												SELECT @RequirementShiftTimingID=RequirementShiftTimingID
													,@RequirementShiftTimingFrom=RequirementShiftTimingFrom
													,@RequirementShiftTimingTo=RequirementShiftTimingTo
													,@RequirementHoursPerWeek=RequirementHoursPerWeek
													,@ShiftLink=LinkID
												FROM  #TmpShift WHERE RowNum=@Min
												
												
												UPDATE RequirementShiftTimings SET LinkID=@ShiftLink
												WHERE RequirementShiftTimingID=@RequirementShiftTimingID
												
											
												SET @query=''
												SET @query = '  
													  EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Usp_SC_LinkedServer_Pull_RequirementShiftTimings   
														@LinkID = ' + ISNULL('N''' + @ShiftLink + '''', 'NULL')+',
														@RequirementShiftTimingFrom	= ' + ISNULL('N''' + @RequirementShiftTimingFrom + '''', 'NULL')+',
														@RequirementShiftTimingTo	= ' + ISNULL('N''' + @RequirementShiftTimingTo + '''', 'NULL')+',
														@RequirementHoursPerWeek = ' + ISNULL('N''' + CAST(@RequirementHoursPerWeek AS VARCHAR(20)) + '''', 'NULL')+', 
														@LinkRequirementID	= ' + ISNULL('N''' + @LinkID + '''', 'NULL')
												EXEC sp_executesql @query;
												
												SET @Min=@Min+1
											END

										DROP TABLE #TmpShift

										--Client Update Documents
									
										SELECT RequirementUpdateClientID
											,RequirementUpdateClientText
											,FileDocument
											,FileType
											,FileExtension
											,FileName
											,ROW_NUMBER() OVER(ORDER BY RequirementUpdateClientID ASC) AS RowNum
											,LinkID=ISNULL(LinkID,NEWID())
										INTO #TmpRequirementUpdateClient FROM RequirementUpdateClient WITH(NOLOCK) 
										WHERE RequirementID=@RequirementID
										
										
										SET @Min=NULL
										SET @Max=NULL
										SELECT @Min=Min(RowNum),@Max=MAX(RowNum) FROM #TmpRequirementUpdateClient
										
										--Find RequirementID from healthworks Database
										--======================
										DECLARE @ReqIDEH  INT,
											@RecordCheckQuery NVARCHAR(MAX)=NULL
										SET @RecordCheckQuery = 
											'SELECT @ReqIDEH=RequirementID  ' +
											'FROM [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].RequirementMaster '+
											'WHERE LinkID= @LinkID'

																				
										----print @RecordCheckQuery
												
										EXEC sp_executesql @RecordCheckQuery, N'@ReqIDEH INT output, @LinkID VARCHAR(36)', @ReqIDEH output, @LinkID					 
							

										WHILE(@Min<=@Max)
											BEGIN
												DECLARE @RequirementUpdateClientID INT=NULL
												,@RequirementUpdateClientTextss VARCHAR(MAX)=NULL
												,@FileDocument VARBINARY(MAX)=NULL
												,@FileType VARCHAR(255)=NULL
												,@FileExtension VARCHAR(10)=NULL
												,@FileName VARCHAR(300)=NULL
												,@RequirementUpdateClientLink VARCHAR(36)=NULL

												SELECT @RequirementUpdateClientID=RequirementUpdateClientID
													,@RequirementUpdateClientTextss=RequirementUpdateClientText
													,@FileDocument=FileDocument
													,@FileType=FileType
													,@FileExtension=@FileExtension
													,@FileName=FileName
													,@RequirementUpdateClientLink=LinkID
												FROM  #TmpRequirementUpdateClient WHERE RowNum=@Min
												
												DECLARE @TempLinkID VARCHAR(36)
												SELECT @TempLinkID=LinkID FROM RequirementUpdateClient WITH(NOLOCK) 
													WHERE RequirementUpdateClientID=@RequirementUpdateClientID
												IF(@TempLinkID IS NULL)
													BEGIN
														UPDATE RequirementUpdateClient SET LinkID=@RequirementUpdateClientLink
														WHERE RequirementUpdateClientID=@RequirementUpdateClientID
													END
												
												
												DECLARE @RecordCount  INT
													
												SET @RecordCheckQuery = 
												'SELECT @RecordCount=COUNT(1)  ' +
												'FROM [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].RequirementUpdateClient '+
												'WHERE LinkID= @RequirementUpdateClientLink'

																				
												--print @RecordCheckQuery
												
												EXEC sp_executesql @RecordCheckQuery, N'@RecordCount INT output, @RequirementUpdateClientLink VARCHAR(36)', @RecordCount output, @RequirementUpdateClientLink					 
							
												IF(@RecordCount=1)
													BEGIN
														DECLARE @DynamicSQL NVARCHAR(MAX)
														SET @DynamicSQL = '
															UPDATE [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].RequirementUpdateClient
															SET RequirementUpdateClientText=@RequirementUpdateClientTextss
																,FileDocument=@FileDocument
																,FileType=@FileType
																,FileExtension=@FileExtension
																,FileName=@FileName
															WHERE LinkID=@RequirementUpdateClientLink'
														print @DynamicSQL
														-- Execute the dynamic SQL
														EXEC sp_executesql @DynamicSQL, N'@RequirementUpdateClientTextss VARCHAR(MAX), @FileDocument VARBINARY(MAX), @FileType VARCHAR(300), @FileExtension VARCHAR(10), @FileName VARCHAR(255)', @RequirementUpdateClientTextss, @FileDocument, @FileType, @FileExtension,@FileName,@RequirementUpdateClientLink
													END
												ELSE
													BEGIN
														DECLARE @CompanyIDEH int=1
														SET @DynamicSQL=''
														SET @DynamicSQL = '
														INSERT INTO [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].RequirementUpdateClient
															(LinkID, RequirementUpdateClientText, FileDocument, FileType, FileExtension, FileName,CompanyID,RequirementID)
														VALUES
															(@RequirementUpdateClientLink, @RequirementUpdateClientTextss, @FileDocument, @FileType, @FileExtension, @FileName,@CompanyIDEH,@ReqIDEH)'

														PRINT @DynamicSQL

														-- Execute the dynamic SQL
														EXEC sp_executesql @DynamicSQL, N'
															@RequirementUpdateClientLink VARCHAR(36),
															@RequirementUpdateClientTextss VARCHAR(MAX),
															@FileDocument VARBINARY(MAX),
															@FileType VARCHAR(300),
															@FileExtension VARCHAR(10),
															@FileName VARCHAR(255),
															@CompanyIDEH INT
															,@ReqIDEH INT', 
															@RequirementUpdateClientLink, @RequirementUpdateClientTextss, @FileDocument, @FileType, @FileExtension, @FileName,@CompanyIDEH,@ReqIDEH
													END
												SET @Min=@Min+1
											END
										DROP TABLE #TmpRequirementUpdateClient

						END
					END
				
	END TRY       
	BEGIN CATCH
			EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

