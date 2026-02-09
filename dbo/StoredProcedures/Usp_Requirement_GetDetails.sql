




CREATE PROCEDURE [Usp_Requirement_GetDetails]
/*
Author		:	Haresh
Created ON.	:	10-Dec-2015
Description :	Get Requirement Display Details
				Task 1467 --nikita
Parameter	:	exec [Usp_Requirement_GetDetails]
				@RequirementID = 33558
---=======================================
Update By	:	Haresh Kyada
Update Date	: 07/16/2017
Desc		: BDMUserID in select with inner join table BusinessDevelopmentManagerUserTxn
---=======================================
Update By	:	Sandip Patel
Update Date	: 14 Jun 2018
Desc		: RequirementClientCategory in select with left join table RequirementCategoryDetail
*/
	@RequirementID INT = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		SELECT rm.RequirementID
			,rm.RequirementCode
			,DueDate = CASE 
				WHEN rm.DueDate IS NULL
					THEN ''
				ELSE CONVERT(VARCHAR(12), rm.DueDate, 101) +' '+ CONVERT(varchar(5), CONVERT(time,rm.DueDate))
				END
			,rm.ClientJobCode
			,rm.JobTitleID
			,rm.JobTypeID
			,rm.ClientID
			,cm.ClientAccountTypeID
			,rm.CategoryID
			,rm.PositionsOpened
			,rm.Slots
			,RequirementOpenDate = CASE 
				WHEN rm.RequirementOpenDate IS NULL
					THEN ''
				ELSE convert(VARCHAR(12), rm.RequirementOpenDate, 101)
				END
			,RequirementCloseTentativeDate = CASE 
				WHEN rm.RequirementCloseTentativeDate IS NULL
					THEN ''
				ELSE convert(VARCHAR(12), rm.RequirementCloseTentativeDate, 101)
				END
			,rm.RequirementDuration
			,rm.RequirementJobDescription
			,rm.ActualRequirement
			,rm.IsClientUpdated
			,rm.IsRequirementOpenDateASAP
			,rm.SubjectLine
			,jtm.JobTitleText
			,cm.ClientName
			,cm.IsSubmissionConfirmationRequired
			,rl.RequirementLocationID
			,rl.AddressID
			,am.Address1
			,am.Address2
			,am.ZIPCodeID
			,zm.ZIPCode
			,ctm.CityName
			,stm.StateName
			,stm.StateShortName
			,cttm.CountryName
			,cttm.CountryShortName
			,rst.RequirementShiftTimingFrom
			,rst.RequirementShiftTimingTo
			,rst.RequirementHoursPerWeek
			,InterviewStartDate = CASE 
				WHEN rid.InterviewStartDate IS NULL
					THEN ''
				ELSE convert(VARCHAR(12), rid.InterviewStartDate, 101)
				END
			,InterviewEndDate = CASE 
				WHEN rid.InterviewEndDate IS NULL
					THEN ''
				ELSE convert(VARCHAR(12), rid.InterviewEndDate, 101)
				END
			,rs.MandatorySkill1
			,rs.MandatorySkill2
			,rs.MandatorySkill3
			,rs.MandatorySkill3
			,rs.MandatorySkill4
			,rstxn.StatusID
			,stxn.StatusName
			,rutxn.AccountManager
			,rutxn.RequirementManager
			,rutxn.ResourceCoordinator
			,rutxn.TeamLead
			,rutxn.IsTLApproved
			,rutxn.IsRCApproved
			,ruc.RequirementUpdateClientText
			,rvisa.VisaID
			,VMSManagerID = vms.ClientContactTxnID
			,VMSEmail = cct.Email
			,VMSManagerName = cct.ClientContactName
			,VMSContactNumber = cct.ContactNumber
			,mnote.RequirementMarketingNoteText
			,rate.BillRateFromClient
			,rate.PayRateToCandidate
			,rate.PayRateTypeID
			,RSubC.SubClientID
			,CreatedDate = CASE 
				WHEN Rdate.CreatedDate IS NULL
					THEN ''
				ELSE convert(VARCHAR(12), Rdate.CreatedDate, 101)
				END
			,ModifiedDate = CASE 
				WHEN Rdate.ModifiedDate IS NULL
					THEN ''
				ELSE convert(VARCHAR(12), Rdate.ModifiedDate, 101)
				END
			,DiscountPercentage = (
				SELECT SUM(DiscountPercentage)
				FROM ClientDiscount WITH (NOLOCK)
				WHERE ClientID = cm.ClientID
				)
			,ContractTypeTxn = stuff((
					SELECT ',' + str(ContractTypeID)
					FROM RequirementContractTypeTxn WITH (NOLOCK)
					WHERE RequirementID = rm.RequirementID
					FOR XML path('')
					), 1, 1, '')
			,HiringManagerTxn = stuff((
					SELECT ',' + str(ClientHiringManagerID)
					FROM RequirementHiringManagerTxn WITH (NOLOCK)
					WHERE RequirementID = rm.RequirementID
					FOR XML path('')
					), 1, 1, '')
			,PipeLinedRequirementID=(Select top 1 case when rptxn.IsActive=1 then rptxn.PipeLinedRequirementID else null end
											from RequirementPipelineTxn rptxn with(nolock) 
										where rptxn.RequirementPipelineID =rp.RequirementPipelineID
										order by CreatedDate desc
									)
			,IsActivePipelined=(Select top 1 IsActive from 
								RequirementPipelineTxn rpt
								where rpt.PipeLinedRequirementID=@RequirementID
								order by CreatedDate desc
								)
			,RM.IsRAR
			,RM.IsVetsRequirement
			,BDM.BDMUserID
			,rm.FLSAClassificationID
			--,RequirementPipelineTxnID=pipeline.RequirementPipelineTxnID
			,RCD.RequirementClientCategory
			,mnote.ViewID as TemplateID
			,IsUnescortedNuclearAccess
			,IsExportControlRequirement
			,IsHeroBridgeRequirement
			,rm.IsJobPostInZipRecruiter
		FROM RequirementMaster rm WITH (NOLOCK)
		INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID
		INNER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID = rm.ClientID
		LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID
		LEFT JOIN AddressMaster am WITH (NOLOCK) ON rl.AddressID = am.AddressID
		LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID
		LEFT JOIN CityMaster ctm WITH (NOLOCK) ON ctm.CityID = zm.CityID
		LEFT JOIN StateMaster stm WITH (NOLOCK) ON stm.StateID = ctm.StateID
		LEFT JOIN CountryMaster cttm WITH (NOLOCK) ON stm.CountryID = cttm.CountryID
		LEFT JOIN RequirementShiftTimings rst WITH (NOLOCK) ON rst.RequirementID = rm.RequirementID
		LEFT JOIN RequirementInterviewDates rid WITH (NOLOCK) ON rid.RequirementID = rm.RequirementID
		LEFT JOIN RequirementSkill rs WITH (NOLOCK) ON rs.RequirementID = rm.RequirementID
		LEFT JOIN RequirementStatusTxn rstxn WITH (NOLOCK) ON rstxn.RequirementID = rm.RequirementID
		LEFT JOIN StatusMaster stxn WITH (NOLOCK) ON rstxn.StatusID = stxn.StatusID
		LEFT JOIN RequirementUserTxn rutxn WITH (NOLOCK) ON rutxn.RequirementID = rm.RequirementID
		LEFT JOIN RequirementUpdateClient ruc WITH (NOLOCK) ON ruc.RequirementID = rm.RequirementID
		LEFT JOIN RequirementVisa rvisa WITH (NOLOCK) ON rvisa.RequirementID = rm.RequirementID
		LEFT JOIN RequirementVMSManager vms WITH (NOLOCK) ON vms.RequirementID = rm.RequirementID
		LEFT JOIN ClientContactTxn cct WITH (NOLOCK) ON cct.ClientContactTxnID = vms.ClientContactTxnID
		LEFT JOIN RequirementMarketingNote mnote WITH (NOLOCK) ON mnote.RequirementID = rm.RequirementID
		LEFT JOIN RequirementRate rate WITH (NOLOCK) ON rate.RequirementID = rm.RequirementID
		LEFT JOIN RequirementDates Rdate WITH (NOLOCK) ON Rdate.RequirementID = rm.RequirementID
		LEFT JOIN RequirementSubClientTxn RSubC WITH (NOLOCK) ON RSubC.RequirementID = rm.RequirementID
		--For Actual Requirment
		LEFT JOIN RequirementPipeline rp with(nolock) on rp.ActualRequirementID=rm.RequirementID
		LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn BDM with(nolock) on bdm.RequirementID=rm.RequirementID
		LEFT JOIN RequirementCategoryDetail RCD WITH(NOLOCK) ON RCD.RequirementID = RM.RequirementID
		WHERE rm.RequirementID = @RequirementID

		EXEC Usp_Requirement_GetOtherLocation @RequirementID

		
			--exec Usp_Requirement_GetKeywords_Details @RequirementID
			--exec Usp_Requirement_GetComment_Details @RequirementID
		return @RequirementID --Task 1467
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

