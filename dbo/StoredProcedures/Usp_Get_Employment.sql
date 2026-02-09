
CREATE PROCEDURE [Usp_Get_Employment] 
		@EmploymentOATXNID INT=0
		,@SelectionID int=0

		--exec Usp_Get_Employment 2168,7033956
AS
	BEGIN
		BEGIN TRY 
			SET NOCOUNT ON; 
			DECLARE @EmploymentID int=0
			SELECT @EmploymentID=E.EmploymentID from Employment E WITH (NOLOCK)
				WHERE E.EmploymentOATXNID=@EmploymentOATXNID

				DECLARE @EmploymentWCorLInsID INT=0
				SELECT @EmploymentWCorLInsID=EmploymentWCorLInsID FROM EmploymentWorkersCompORLiabilityIns EINS WITH(NOLOCK)
					WHERE EINS.EmploymentOATXNID=@EmploymentOATXNID

				DECLARE @EndDate DATETIME=NULL
				SELECT TOP 1 @EndDate=ED.EmploymentExpectedEndDate FROM EmploymentEnd ED WITH(NOLOCK) WHERE ED.EmploymentOATXNID=@EmploymentOATXNID
						ORDER BY ED.ModifiedDate DESC
						
						 


			IF(@SelectionID<>0)
				BEGIN
					SELECT  S.SelectionID
					,S.CandidateID
					,S.RequirementID
					,AccountManagerID=RUT.AccountManager
					,RM.ClientID 
					,OAM.ContractTypeID
					,OPER.PerDiemAmount
					,EMP.EmploymentID
					,eoTXN.EmploymentOATXNID -- change made by nehal
					--,EMP.EmploymentOATXNID
					,StartDate=CONVERT(VARCHAR(15),CASE WHEN EMP.EmploymentStartDate IS NULL THEN OAM.OfferAcceptedStartDate ELSE  EMP.EmploymentStartDate  END ,101)
					,EndDate=CONVERT(VARCHAR(15),CASE WHEN @EndDate IS NULL THEN OAM.OfferAcceptedStartDate ELSE  @EndDate END ,101)
					,OldDate=CONVERT(VARCHAR(15),CASE WHEN @EndDate IS NULL THEN OAM.OfferAcceptedStartDate ELSE  @EndDate END ,101)
					,EMP.IsEligibleForOT
					,EMP.IsBenefitsOffered
					,EMP.GenderID
					,EMP.HumanRaceID
					,PayRate=CASE WHEN EMP.PayRate IS NULL THEN OAM.PayRateToCandidate ELSE EMP.PayRate END
					,BillRate=CASE WHEN EMP.BillRate IS NULL THEN OAM.BillRateFromClient ELSE EMP.BillRate END 
					,PayRateTypeID=CASE WHEN EMP.PayRateTypeID IS NULL THEN OAM.PayRateTypeID ELSE EMP.PayRateTypeID END
					,EMP.CtoCPayRate

					,ConsultantWorkEmail=ED.WorkEmail
					,ConsultantWorkPhone=stuff(stuff(ED.WorkPhone, 4, 0, '-'), 8, 0, '-')
					,ConsultantWorkFax=stuff(stuff(ED.WorkFax, 4, 0, '-'), 8, 0, '-')
					,ConsultantWorkAddressID=ED.AddressID  
					,ConsultantWorkLocation=EDA.Address1
					,ConsultantWorkZipcodeID=EDA.ZIPCodeID
					,ConsultantWorkZipcode=EDA.ZIPCode
					,ConsultantDisplayLocation=concat(nullif(EDA.CityName,''),+ ',' + EDA.StateShortName,+ ',' + EDCNT.CountryShortName)-- ISNULL(EDA.CityName,'')+','+ISNULL(EDA.StateShortName,'')
					,VendorPayRate=EVP.VendorPay --Changes made by Nehal
					,VendorID=CASE WHEN EVP.VendorID IS NULL THEN (SELECT TOP 1 VendorID FROM OfferAcceptedContractTXN WITH(NOLOCK)
								WHERE OfferAcceptedID=OAM.OfferAcceptedID and VendorID is not null
								and SubContractTypeID in(2,4))--C2C AND EXIBITa
								ELSE 
									EVP.VendorID
								END
					,LiabilityInsuranceExpiry=CONVERT(VARCHAR(15),EWCL.LiabilityInsuranceExpiry ,101)
					,WorkersCompensationExpiry=CONVERT(VARCHAR(15),EWCL.WorkersCompensationExpiry,101)
					,EWCL.IsWCorLIChecked
					
					--,EMHL.IsMedicalHlthIns
					--,MediclaTypeOfCoverageID=EMHL.HlthInsCoverage
					--,EmployeeMedicalContribution=EMHL.EmployeeContribution
					--,EmployerMedicalContribution=EMHL.EmployerContribution

					--,EDHL.IsDentalAndVisionHlthIns
					--,DentalTypeOfCoverageID=EDHL.HlthInsCoverage					
					--,EmployeeDentalContribution=EDHL.EmployeeContribution
					--,EmployerDentalContribution=EDHL.EmployerContribution
					--,IsHlthInsAccepted=CASE WHEN EMHL.IsHlthInsAccepted IS NULL THEN EDHL.IsHlthInsAccepted ELSE EMHL.IsHlthInsAccepted END 
					--,MonthlyWorkHours=CASE WHEN EMHL.MonthlyWorkingHrs IS NULL THEN EDHL.MonthlyWorkingHrs  ELSE EMHL.MonthlyWorkingHrs END 

					,EPSD.EmploymentProjectStatusMasterID
					,EPSD.ProjectStatusComment
					,ProjectStatusDate=CONVERT(VARCHAR(12),EPSD.ProjectStatusDate,101)
					,ESD.SupervisorName 
					,ESD.SupervisorEmail
					,SupervisorWorkPhone=stuff(stuff(ESD.SupervisorWorkPhone, 4, 0, '-'), 8, 0, '-')
					,SupervisorFax=stuff(stuff(ESD.SupervisorFax, 4, 0, '-'), 8, 0, '-')
					,AddressID=ESDA.AddressID  
					,SupervisorLocation=ESDA.Address1
					,ESDA.ZIPCodeID
					,ESDA.ZIPCode
					,SupervisorDisplayLocation=concat(nullif(ESDA.CityName,''),+ ',' + ESDA.StateShortName,+ ',' + ESDCNT.CountryShortName)--ISNULL(ESDA.CityName,'')+','+ISNULL(ESDA.StateShortName,'')
					,ISNULL(CONVERT(VARCHAR(12),EPSD.ProjectStatusDate,101),'') as StatusDate
					
					,EmployeeDocumentStartDate=CONVERT(VARCHAR(15),hcclist.StartDate,101)
					,EmployeeDocumentEndDate=CONVERT(VARCHAR(15),hcclist.EndDate,101)
					,EmployeeDocumentComment=hcclist.Comment
					,EmailBoardingComment=hcclist.EmailBoardingComment
					,hcclist.IsLoginCreated
					,hcclist.IsFieldGlass
					,hcclist.IsChecked
					,hcclist.IsInsured
					,hcclist.IsEverified
					,hcclist.IsID
					,ISNULL(CV.VisaID,0) AS VisaID
					,CONVERT(varchar,NULLIF(CV.VisaExpiryDate,'') ,101) as 'VisaExpiryDate'
					,ISNULL(CV.VisaNote,'-') AS VisaNote
					
					FROM Selection S WITH(NOLOCK)
						INNER JOIN RequirementMaster RM WITH(NOLOCK) 
							ON RM.RequirementID=S.RequirementID
						Left JOIN RequirementUserTxn RUT WITH(NOLOCK)
							ON RUT.RequirementID=RM.RequirementID
						INNER JOIN MultipleSelection MS WITH(NOLOCK)
							ON MS.SelectionID=S.SelectionID AND MS.ActionTaken=7
						INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK)
							ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
						INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)
							ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID
						LEFT JOIN OfferAcceptedPerDiem OPER WITH(NOLOCK)
							ON OPER.OfferAcceptedID=OAM.OfferAcceptedID
						LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)
							ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
						LEFT JOIN Employment EMP WITH(NOLOCK)
							ON EMP.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						LEFT JOIN EmploymentDetail ED WITH(NOLOCK)
							ON ED.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						LEFT JOIN vw_AddressDetail EDA WITH(NOLOCK)
							ON EDA.AddressID=ED.AddressID
						LEFT JOIN StateMaster EDSM WITH(NOLOCK)
							ON EDSM.StateID=EDA.StateID	
						LEFT JOIN CountryMaster EDCNT WITH(NOLOCK)
							ON EDCNT.CountryID=EDSM.CountryID					
						LEFT JOIN EmploymentVendorPay EVP WITH(NOLOCK)
							ON EVP.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						LEFT JOIN EmploymentWorkersCompORLiabilityIns EWCL WITH(NOLOCK)
							ON EWCL.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						
						--LEFT JOIN EmploymentMedicalHlthIns EMHL WITH(NOLOCK)
						--	ON EMHL.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						--LEFT JOIN EmploymentDentalAndVisionHlthIns EDHL WITH(NOLOCK)
						--	ON EDHL.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
							ON EPSD.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						LEFT JOIN EmploymentSupervisorDetail ESD WITH(NOLOCK)
							ON ESD.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						LEFT JOIN vw_AddressDetail ESDA WITH(NOLOCK)
							ON ESDA .AddressID=ESD.AddressID
						LEFT JOIN StateMaster ESDSM WITH(NOLOCK)
							ON ESDSM.StateID=ESDA.StateID	
						LEFT JOIN CountryMaster ESDCNT WITH(NOLOCK)
							ON ESDCNT.CountryID=ESDSM.CountryID	

						--LEFT JOIN EmploymentStatusTxn EStatus WITH(NOLOCK)
						--	ON EStatus.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						
						LEFT JOIN HiredCandidateCHKList hcclist WITH(NOLOCK)
							ON hcclist.EmploymentOATXNID=eoTXN.EmploymentOATXNID

						Left Join CandidateVisa CV WITH(NOLOCK)
							ON CV.CandidateID = S.CandidateID

					 WHERE S.SelectionID=@SelectionID
				
					SELECT VMS.VendorMailSentID
						,VMS.MailTo
						,VMS.[Subject]
						,VMS.MailFrom
						,SentDate=CONVERT(VARCHAR(10), VMS.SentDate, 101) 
                        + ' ' + CONVERT(VARCHAR(8), VMS.SentDate, 108)
						,VMS.MailBody						
					FROM VendorMailManage VMM WITH (NOLOCK)
							INNER JOIN VendorMailSent VMS WITH(NOLOCK) 
								ON VMM.VendorMailSentID=VMS.VendorMailSentID
					WHERE VMM.EmployeeID=@EmploymentID
				
					SELECT HCR.CandidateReviewID
						,HCR.ClientContactTxnID
						,HCR.EmployeeID
						,HCR.Performance
						,HCR.Punctuality
						,HCR.Skills
						,HCR.Strengths
						,HCR.Attention
						,HCR.Comments
						,HCR.CreatedDate
					FROM HiredCandidateReview HCR WITH(NOLOCK) 
					WHERE HCR.EmployeeID=@EmploymentID

					SELECT  ER.EmploymentRateID
						,IsExempt=CASE WHEN ER.IsExempt=1 THEN 'Yes' ELSE 'No' END
						,ER.ExemptBillRateFromClient
						,ER.ExemptPayRateToCandidate
						,ER.ExemptOverTimeRate
						,ER.PayRateTypeID
						,PT.PayRateTypeText
						,EffectiveStartDate=CONVERT(VARCHAR(15),ER.EffectiveStartDate,101) 
						,EffectiveEndDate=CONVERT(VARCHAR(15),ER.EffectiveEndDate,101)
						 FROM EmploymentRate ER WITH(NOLOCK) 
							INNER JOIN PayRateTypeMaster PT WITH(NOLOCK)
								ON PT.PayRateTypeID=ER.PayRateTypeID
						 WHERE ER.EmploymentOATXNID=@EmploymentOATXNID

					SELECT  EDOC.DocumentID
						,EDOC.EmploymentWCorLInsID
						,EDOC.DocumentName
						,EDOC.DocumentFile
						,EDOC.DocumentExtension
						,EDOC.DocumentType 
					FROM EmploymentWorkersCompORLiabilityInsDocument EDOC WITH(NOLOCK) 
					WHERE EDOC.EmploymentWCorLInsID=@EmploymentWCorLInsID

					SELECT  RateIncreaseRequestID
							,EmploymentOATXNID
							,ContractorName
							,SupplierName
							,CurrentManager
							,CurrentRate
							,RequestedRate
							,RateIncreasePercentage
							,LastRateIncreaseDate=ISNULL(CONVERT(VARCHAR(15),LastRateIncreaseDate,101),'')
							,Comments
							,ModifiedDateByCandidate=ISNULL(CONVERT(VARCHAR(15),ModifiedDateByCandidate,101),'')
							,ApprovedOn=ISNULL(CONVERT(VARCHAR(15),ApprovedOn,101),'')
							,SendMailToAccountMgr
							,ApprovedBy
							,RateIncreaseStatus
						 FROM RateIncreaseRequest WITH(NOLOCK) 
							WHERE EmploymentOATXNID=@EmploymentOATXNID

					-- START Added by Nehal T 03/31/2016--
					SELECT  ER.EmploymentHealthInsuranceID
							,HIM.HealthInsuranceName
							,CAST (IsInsured AS INT) as IsInsuredHI--=CASE WHEN ER.IsInsured=1 THEN 1 ELSE 0 END
							,HICT.TypeOfCoverage				
							,StartDate=CONVERT(VARCHAR(15),ER.StartDate,101) 
							,EndDate=CONVERT(VARCHAR(15),ER.EndDate,101)
							,EHIM.MembershipID
							,EHICO.CostToCompany
							,EHICO.OutOfPocket
							,EHICO.CostToCompanyRateTypeID
							,EHICO.OutOfPocketRateTypeID
							,EHIC.Comments
						FROM EmploymentHealthInsurance ER WITH(NOLOCK)
								INNER JOIN HealthInsuranceMaster HIM WITH (NOLOCK) 
								ON HIM.HealthInsuranceID = ER.HealthInsuranceID
								INNER JOIN HealthInsuranceCoverageType HICT WITH (NOLOCK)
								ON HICT.HealthInsuranceCoverageTypeID = ER.HealthInsuranceCoverageTypeID
								LEFT JOIN EmploymentHealthInsuranceMembership EHIM WITH(NOLOCK)
								ON EHIM.EmploymentHealthInsuranceID = ER.EmploymentHealthInsuranceID
								LEFT JOIN EmploymentHealthInsuranceComment EHIC WITH(NOLOCK)
								ON EHIC.EmploymentHealthInsuranceID = ER.EmploymentHealthInsuranceID
								LEFT JOIN EmploymentHealthInsuranceCost EHICO WITH(NOLOCK)
								ON EHICO.EmploymentHealthInsuranceID = ER.EmploymentHealthInsuranceID						
						WHERE ER.EmploymentOATXNID=@EmploymentOATXNID
					--END--
				
			END
			
				
		END TRY
		BEGIN catch
			EXEC dbo.Usperrorhandling 
		END catch; 
	END

GO

