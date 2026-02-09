
CREATE PROCEDURE [dbo].[Beta_usp_Get_OfferAccepted_BackGroundCheck]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 23-01-2019
-- Description: Get background check details
-- Parameters	:	Exec [Beta_usp_Get_OfferAccepted_BackGroundCheck] 1,3172
--Revised: by Kunal Adhikari on 28 June 2023 - Added Code to tune the Procedure and Removed unused tables in stored Procedure

--Update History :-
------------------------------------------------------------------------------------------------------
--SrNo. UpdatedDate           UpdatedBy            Description
--1.    09-APR-2024			  Shailesh Desai       Added Condition for get Details of Current Requirement Hire to Fix Error of SSN not display After Save(Stephanie Boelter Request).
--2.    22-July-2025		  Shailesh Desai       Date format For BackGroundClearanceDate
-- =============================================
-- DECLARE 
@CompanyID TINYINT=1
,@OfferAcceptedID INT =0	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		

			SELECT ROW_NUMBER() OVER (PARTITION BY  S.CandidateID,apc.CompanyID  ORDER BY MS.MultipleSelectionID DESC) RowNum
			,S.CandidateID
			,HBDC.ApplicableSSN
			,apc.AlternatePointOfContactID			 
			,apc.ContactName
			,apc.ContactNumber
			,apc.Email
			,apc.RelationshipOfContact 			 
			into #previous from Selection S WITH(NOLOCK)
				inner join MultipleSelection MS WITH(NOLOCK) 
					ON MS.SelectionID=S.SelectionID
				inner join OfferAcceptedTXN oTxn WITH(NOLOCK) 
					on oTxn.MultipleSelectionID=Ms.MultipleSelectionID
				LEFT JOIN HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK)
					ON oTxn.OfferAcceptedID=HBDC.OfferAcceptedID
				LEFT JOIN AlternatePointOfContact APC WITH(NOLOCK)
					ON APC.BackgroundAndDrugCheckID=HBDC.BackgroundAndDrugCheckID
				inner join (
					SELECT S.CandidateID FROM Selection S WITH(NOLOCK)
					INNER JOIN MultipleSelection MS WITH(NOLOCK) 
						ON MS.SelectionID=S.SelectionID
					inner join OfferAcceptedTXN oTxn WITH(NOLOCK) 
						on oTxn.MultipleSelectionID=Ms.MultipleSelectionID
					LEFT JOIN HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK)
						ON oTxn.OfferAcceptedID=HBDC.OfferAcceptedID
					LEFT JOIN AlternatePointOfContact APC WITH(NOLOCK)
						on APC.BackgroundAndDrugCheckID=HBDC.BackgroundAndDrugCheckID
					where oTxn.OfferAcceptedID=@OfferAcceptedID ) offer
						on offer.CandidateID=s.CandidateID 
						and oTxn.OfferAcceptedID=@OfferAcceptedID -- Added Condition for get Details of Current Requirement Hire

 



		SELECT 
			HBDC.BackgroundAndDrugCheckID
			,APC.ApplicableSSN
			,HBDC.HiringBackgroundAndDrugCheckStatus 
			,SendMailByUser
			,SendMailDate=convert(varchar(12),SendMailDate,101)
			,SendMailUserName=um.DisplayUserName
			,HBDC.BackgroundAndDrugCheckID
			,HBDC.BackgroundComment
			,convert(varchar(12),HBDC.BackGroundClearanceDate,101) AS BackGroundClearanceDate
			,OAM.OfferAcceptedID
			,OAM.ContractTypeID
			,DT.DrugSpecimenNumber
			,DT.DrugTestComment
			,DT.LaboratoryName

			,NI.IsRegisteredNurse
			,NI.LicenseNumber
			,LicenseExpirationDate=CASE WHEN NI.LicenseExpirationDate = '1900-01-01 00:00:00.000' THEN '' 
					ELSE convert(varchar(15),NI.LicenseExpirationDate,101)  
				END 
	
			,ETI.IsEquipmentNeeded
			,ETI.EquipmentDetail

			,PTD.PassthroughDetails
			,AWO.ActualWorkOrderText


			,ContractorContactEmail=COMContact.ContactEmail
			,ContractorContactName=COMContact.ContactName
			,ContractorDesignation=COMContact.Designation
			,ContractorContactNumber=COMContact.ContactNumber

			,ContractorCompanyName=CCOM.CandidateCompanyName
			,ContractorCompanyContactNumber=CCOM.CompanyContactNumber
			,ContractorCompanyEIN=CCOM.CompanyEIN	
			,ContractorAddress=CCOM.Address1
			,ContractorZipcode=ComZM.ZIPCode
			,ContractorZipcodeID=ComZM.ZIPCodeID
			,ContractorFullAddress=ComZM.MainAddress
				


			,ATC.IsAdmittedToCrime
			,CRAddress=ATC.Address1
			,CRZipCode=CRIMEZM.ZIPCode
			,CRZipCodeID=ATC.ZIPCodeID 
			,CRFullAddress=CRIMEZM.MainAddress 

			,AlternateName=APC.ContactName 
			,AlternateEmail=APC.Email
			,AlternateContact=APC.ContactNumber
			,RelationShip=APC.RelationshipOfContact
	
			--candidatde details
			,S.CandidateID				
			,CAND.Prefix
			,CAND.FirstName
			,CAND.MiddleName
			,CAND.LastName
			,CAND.Email
			,CAND.Mobile
			,CAND.Home
			,CAND.Work
			,BirthDate= CASE WHEN DATEPART(year,cand.Birthdate) in(1904,1900) THEN CONVERT(VARCHAR(5), cand.Birthdate, 101)
				ELSE CONVERT(VARCHAR(10), cand.Birthdate, 101) END  -- updated by : Haresh -- for remove the default year from birthdate
			--,BirthDate= CONVERT(VARCHAR, NULLIF(cand.Birthdate, ''), 101)
			,CandidateAddressID=candAD.AddressID
			,CandidateAddress1=candAD.Address1
			,CandidateAddress2=candAD.Address2
			,CandidateZIPCode=candAD.ZIPCode
			,CandidateMainAddress=candAD.MainAddress
			,redu.IsGraduate
			,redu.DegreeName
			,redu.InstitutionName
			,redu.EducationDetails
			,redu.PassingYear
			,EduMajor=redu.Major
			,EduMinor=redu.Minor
			,InsAddress=redu.Address1
			,InsZipcodeID=redu.ZIPCodeID
			,InsFullAddress=reduAD.MainAddress
			,InsZipcode=reduAD.ZIPCode
			,redu.MedicalDegree
			
			--requirement details
			,S.RequirementID	
			,rm.RequirementCode
			,DueDate = CASE 
				WHEN rm.DueDate IS NULL
					THEN ''
				ELSE CONVERT(VARCHAR(12), rm.DueDate, 101) +' '+ CONVERT(varchar(5), CONVERT(time,rm.DueDate))
				END
			,rm.ClientJobCode
			,rm.JobTitleID
			,jtm.JobTitleText
			,rm.JobTypeID
			,rm.ClientID
			,cm.ClientName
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
			,rm.IsRequirementOpenDateASAP
			,rm.SubjectLine
	
	
			,rl.RequirementLocationID
			,am.Address1
			,am.Address2
			,am.ZIPCodeID
			,am.ZIPCode
			,am.CityName
			,am.StateName
			,am.StateShortName
			,am.CountryName
			,am.CountryShortName
			,AM.MainAddress
			,AM.FullAddress
	
			,VMSManagerID = vms.ClientContactTxnID
			,VMSEmail = cct.Email
			,VMSManagerName = cct.ClientContactName
			,VMSContactNumber = cct.ContactNumber
			,IsEmailSubscribe=CCT.IsEmailSubscribe

			,OAM.BillRateFromClient
			,OAM.PayRateToCandidate
			,OAM.ActualBillRate
			,OAM.PayRateTypeID
			,OAM.OverTimeBillRate
			,OAM.Comment
			,OAM.OfferAcceptedStartDate
			,OAM.OfferAcceptedEndDate
			,HiringStatus=CASE WHEN OAM.HiringStatusID=1  THEN 1 ELSE 0 END
			,RSubC.SubClientID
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
			,HiringManagerID = (SELECT TOP 1 ClientHiringManagerID
					FROM RequirementHiringManagerTxn WITH (NOLOCK)
					WHERE RequirementID = rm.RequirementID)
			
			,IsRemoteLocation
			,RM.ClientJobTitle
			,DOTPosition=CASE WHEN IsDOTPosition=1 THEN 1 
				WHEN IsDOTPosition=0 THEN 2
				ELSE 0 END
			,s.SelectionID
			,ms.ActionTaken as ActionID
			
			,IsSunshine=(SELECT CASE WHEN COUNT(0) > 0 THEN 1 ELSE 0 END AS [Value]FROM CandidateFlag WITH(NOLOCK) where  CandidateID=S.CandidateID and FlagID= 22)
			,OAM.IsWorkingOffsiteOrOnSite as IsworkingOffsiteOrOnsite
			,EoTxn.EmploymentOATXNID
			,IsSendRegularUpdatesToVms=vms.IsSendRegularUpdatesToVms
			,RM.CountryID
		FROM OfferAcceptedMaster OAM WITH(NOLOCK)
		
		LEFT JOIN HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK)
			ON OAM.OfferAcceptedID=HBDC.OfferAcceptedID
		
		LEFT JOIN DrugTest DT WITH(NOLOCK) 
			ON DT.BackgroundAndDrugCheckID=HBDC.BackgroundAndDrugCheckID

		LEFT JOIN NursingInformation NI WITH(NOLOCK)
			ON NI.BackgroundAndDrugCheckID=HBDC.BackgroundAndDrugCheckID

		LEFT JOIN EquipmentTrackingInformation ETI WITH(NOLOCK)
			ON ETI.BackgroundAndDrugCheckID=HBDC.BackgroundAndDrugCheckID

		LEFT JOIN PassthroughDetail PTD WITH(NOLOCK)
			ON PTD .BackgroundAndDrugCheckID=HBDC.BackgroundAndDrugCheckID
		LEFT JOIN ActualWorkOrder AWO WITH(NOLOCK)
			ON AWO.BackgroundAndDrugCheckID=HBDC.BackgroundAndDrugCheckID

		LEFT JOIN CandidateCompany CCOM WITH(NOLOCK)
			ON CCOM .BackgroundAndDrugCheckID=HBDC.BackgroundAndDrugCheckID
		LEFT JOIN CandidateCompanyContact COMContact WITH(NOLOCK)
			ON COMContact.CandidateCompanyID=CCOM.CandidateCompanyID
		LEFT JOIN Beta_vw_ZipcodeDetail ComZM WITH(NOLOCK) 
			ON ComZM.ZIPCodeID=CCOM.ZIPCodeID

		LEFT JOIN AdmittedToCrime ATC WITH(NOLOCK)
			ON atc.BackgroundAndDrugCheckID=HBDC.BackgroundAndDrugCheckID
		LEFT JOIN Beta_vw_ZipcodeDetail CRIMEZM WITH(NOLOCK) 
			ON CRIMEZM.ZIPCodeID=ATC.ZIPCodeID

		

		LEFT JOIN UserMaster UM WITH(NOLOCK)
			ON um.UserID= HBDC.SendMailByUser

		INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
			ON oTxn.OfferAcceptedID=OAM.OfferAcceptedID
		Inner Join EmploymentOfferAcceptedTXN EoTxn WITH(NOLOCK)
			ON EoTxn.OfferAcceptedTXNID = oTxn.OfferAcceptedTXNID
		INNER JOIN MultipleSelection MS WITH(NOLOCK)
			ON MS.MultipleSelectionID=oTxn.MultipleSelectionID
		INNER JOIN Selection S WITH(NOLOCK)
			ON s.SelectionID=MS.SelectionID
		INNER JOIN #previous APC on APC.CandidateID=S.CandidateID  and APC.RowNum=1
		
		--LEFT JOIN AlternatePointOfContact APC WITH(NOLOCK)
		--	on APC.BackgroundAndDrugCheckID=HBDC.BackgroundAndDrugCheckID							
		LEFT JOIN dbo.CandidateMaster cand WITH (NOLOCK)
			ON s.CandidateID=cand.CandidateID
        LEFT JOIN dbo.CandidateContactTxn Candcct WITH (NOLOCK) ON Candcct.CandidateID = cand.CandidateID
        LEFT JOIN dbo.Beta_vw_AddressDetail candAD ON candAD.AddressID = Candcct.AddressID
        LEFT JOIN dbo.CandidateResume cr WITH (NOLOCK) ON cr.CandidateID = cand.CandidateID
        --LEFT JOIN dbo.ResumeExperiences re WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID   --commented by kunal
        --LEFT OUTER JOIN dbo.ExperienceDetail ed WITH (NOLOCK) ON ed.ExperiencesID = re.ExperiencesID  --commented by kunal
        --LEFT OUTER JOIN dbo.ExperienceJobTitle ejt WITH (NOLOCK) ON ejt.ExperienceDetailID = ed.ExperienceDetailID --commented by kunal
        --LEFT OUTER JOIN dbo.JobTitleMaster jm WITH (NOLOCK) ON jm.JobTitleID = ejt.JobTitleID   --commented by kunal
        LEFT JOIN dbo.ResumeEducation redu WITH (NOLOCK) ON redu.ResumeID = cr.ResumeID
        LEFT JOIN dbo.Beta_vw_ZipcodeDetail reduAD ON reduAD.ZIPCodeID = redu.ZIPCodeID

		LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
			ON RM.RequirementID=S.RequirementID
		LEFT OUTER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID
		LEFT OUTER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID = rm.ClientID
		LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID
		LEFT OUTER JOIN Beta_vw_AddressDetail am WITH (NOLOCK) ON rl.AddressID = am.AddressID
		LEFT OUTER JOIN RequirementVMSManager vms WITH (NOLOCK) ON vms.RequirementID = rm.RequirementID
		LEFT OUTER JOIN ClientContactTxn cct WITH (NOLOCK) ON cct.ClientContactTxnID = vms.ClientContactTxnID
		--LEFT OUTER JOIN RequirementRate rate WITH (NOLOCK) ON rate.RequirementID = rm.RequirementID
		--LEFT OUTER JOIN RequirementDates Rdate WITH (NOLOCK) ON Rdate.RequirementID = rm.RequirementID  --commented by kunal
		LEFT OUTER JOIN RequirementSubClientTxn RSubC WITH (NOLOCK) ON RSubC.RequirementID = rm.RequirementID
		WHERE OAM.OfferAcceptedID=@OfferAcceptedID AND OAM.CompanyID=@CompanyID
		OPTION(RECOMPILE)

		DECLARE @CandidateID INT=0
		SELECT @CandidateID=S.CandidateID
		FROM  OfferAcceptedTXN oTxn WITH(NOLOCK)
		INNER JOIN MultipleSelection MS WITH(NOLOCK)
			ON MS.MultipleSelectionID=oTxn.MultipleSelectionID
		INNER JOIN Selection S WITH(NOLOCK)
			ON s.SelectionID=MS.SelectionID
		WHERE oTxn.OfferAcceptedID=@OfferAcceptedID 
			AND oTxn.CompanyID=@CompanyID

		EXEC Beta_usp_GetAll_Candidate_Reference @CompanyID=@CompanyID,@CandidateID=@CandidateID

		EXEC Beta_usp_GetAll_Candidate_PastEmployment @CompanyID=@CompanyID,@CandidateID=@CandidateID

		DECLARE @EmploymentOATXNID INT = 0;

		SET @EmploymentOATXNID = (SELECT EoTxn.EmploymentOATXNID FROM OfferAcceptedTXN oTxn WITH(NOLOCK)			
									Inner Join EmploymentOfferAcceptedTXN EoTxn WITH(NOLOCK)
									ON EoTxn.OfferAcceptedTXNID = oTxn.OfferAcceptedTXNID
									WHERE oTxn.OfferAcceptedID = @OfferAcceptedID);
		--Health Insurance
		EXEC Beta_usp_GetAll_Employment_HealthInsurance @EmploymentOATXNID,@CompanyID

		DROP TABLE #previous
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

