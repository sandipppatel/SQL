CREATE PROCEDURE [Beta_usp_Get_Hired_Employment] 
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 02/24/2019
-- Description	: Get Single Record of Employment
-- Parameters	: Exec [Beta_usp_Get_Hired_Employment] 1

--Modfied By Sweta Rana
--Modified Date : 29-01-2021
-- Profile Image for Hired Candidate	

--Modified By Sweta Rana
--Updated Date : April 19 2023
--Select Extension details				
-- =============================================
@EmploymentOATXNID INT=0
,@SelectionID INT=0
,@CompanyID TINYINT=0
AS
	BEGIN
		BEGIN TRY 
			SET NOCOUNT ON; 
			DECLARE @EmploymentID int=0
			SELECT @EmploymentID=E.EmploymentID from Employment E WITH (NOLOCK)
				WHERE E.EmploymentOATXNID=@EmploymentOATXNID AND E.CompanyID=@CompanyID

				DECLARE @EmploymentWCorLInsID INT=0
				SELECT @EmploymentWCorLInsID=EmploymentWCorLInsID FROM EmploymentWorkersCompORLiabilityIns EINS WITH(NOLOCK)
					WHERE EINS.EmploymentOATXNID=@EmploymentOATXNID AND EINS.CompanyID=@CompanyID

				DECLARE @EndDate DATETIME=NULL
				SELECT TOP 1 @EndDate=ED.EmploymentExpectedEndDate FROM EmploymentEnd ED WITH(NOLOCK) WHERE ED.EmploymentOATXNID=@EmploymentOATXNID AND CompanyID=@CompanyID
						ORDER BY ED.ModifiedDate DESC
				
			IF(@SelectionID<>0)
				BEGIN
					SELECT  S.SelectionID
					,S.CandidateID
					,S.RequirementID
					,Client.ClientAccountTypeID
					,ActionID=ms.ActionTaken
					,oam.OfferAcceptedID
					,AccountManagerID=RUT.AccountManager
					,RM.ClientID 
					,OAM.ContractTypeID
					,OPER.PerDiemAmount
					,EMP.EmploymentID
					,eoTXN.EmploymentOATXNID 
					,StartDate=CONVERT(VARCHAR(15),CASE WHEN EMP.EmploymentStartDate IS NULL THEN OAM.OfferAcceptedStartDate ELSE  EMP.EmploymentStartDate  END ,101)
					,EndDate=CONVERT(VARCHAR(15),CASE WHEN @EndDate IS NULL THEN OAM.OfferAcceptedEndDate ELSE  @EndDate END ,101)
					,OldDate=CONVERT(VARCHAR(15),CASE WHEN @EndDate IS NULL THEN OAM.OfferAcceptedEndDate ELSE  @EndDate END ,101)
					,EMP.IsEligibleForOT
					,EMP.IsBenefitsOffered
					,ISNULL(EMP.GenderID,CGT.GenderID) AS GenderID 	-- Shailesh Desai - 02 Jun 2023	
					,ISNULL(EMP.HumanRaceID,CRT.HumanRaceID) AS HumanRaceID 	-- Shailesh Desai - 02 Jun 2023						
					,PayRate=CASE WHEN EMP.PayRate IS NULL THEN OAM.PayRateToCandidate ELSE EMP.PayRate END
					,BillRate=CASE WHEN EMP.BillRate IS NULL THEN OAM.BillRateFromClient ELSE EMP.BillRate END 
					,PayRateTypeID=CASE WHEN EMP.PayRateTypeID IS NULL THEN OAM.PayRateTypeID ELSE EMP.PayRateTypeID END
					,EMP.CtoCPayRate

					,ConsultantWorkEmail=ED.WorkEmail
					,ConsultantWorkPhone=STUFF(STUFF(ED.WorkPhone, 4, 0, '-'), 8, 0, '-')
					,ConsultantWorkFax=STUFF(STUFF(ED.WorkFax, 4, 0, '-'), 8, 0, '-')
					,ConsultantWorkAddressID=ED.AddressID
					,ConsultantWorkLocation=ISNULL(EDA.Address1,REQADD.Address1)
					,ConsultantWorkZipcodeID=ISNULL(EDA.ZIPCodeID,REQADD.ZIPCodeID)
					,ConsultantWorkZipcode=ISNULL(EDA.ZIPCode,REQADD.ZIPCode)
					,ConsultantWorkBaseAddress=ISNULL(EDA.BaseAddress,REQADD.BaseAddress)
					,EVP.VendorPay
					,VendorID=CASE WHEN EVP.VendorID IS NULL THEN (SELECT TOP 1 VendorID FROM OfferAcceptedContractTXN WITH(NOLOCK)
								WHERE OfferAcceptedID=OAM.OfferAcceptedID AND VendorID IS NOT NULL
								AND SubContractTypeID in(2,4))--C2C AND EXIBITa
								ELSE 
									EVP.VendorID
								END
					,LiabilityInsuranceExpiry=CONVERT(VARCHAR(15),EWCL.LiabilityInsuranceExpiry ,101)
					,WorkersCompensationExpiry=CONVERT(VARCHAR(15),EWCL.WorkersCompensationExpiry,101)
					,EWCL.IsWCorLIChecked
					
					
					,EPSD.EmploymentProjectStatusMasterID
					,EPSD.ProjectStatusComment
					,ProjectStatusDate=CONVERT(VARCHAR(12),EPSD.ProjectStatusDate,101)
					,ESD.SupervisorName 
					,ESD.SupervisorEmail
					,SupervisorWorkPhone=STUFF(STUFF(ESD.SupervisorWorkPhone, 4, 0, '-'), 8, 0, '-')
					,SupervisorFax=STUFF(STUFF(ESD.SupervisorFax, 4, 0, '-'), 8, 0, '-')
					,AddressID=ESDA.AddressID  
					,SupervisorLocation=ESDA.Address1
					,SupervisorZIPCodeID=ESDA.ZIPCodeID
					,SupervisorZIPCode=ESDA.ZIPCode
					,SupervisorBaseAddress=ESDA.BaseAddress
					,StatusDate=ISNULL(CONVERT(VARCHAR(12),EPSD.ProjectStatusDate,101),'')
					
					--,EmployeeDocumentStartDate=CONVERT(VARCHAR(15),hcclist.StartDate,101)
					--,EmployeeDocumentEndDate=CONVERT(VARCHAR(15),hcclist.EndDate,101)
					--,EmployeeDocumentComment=hcclist.Comment
					--,EmailBoardingComment=hcclist.EmailBoardingComment
					--,hcclist.IsLoginCreated
					--,hcclist.IsFieldGlass
					--,hcclist.IsChecked
					--,hcclist.IsInsured
					--,hcclist.IsEverified
					--,hcclist.IsID
					,VisaID=CV.VisaID
					,CV.VisaNote
					,VisaExpiryDate=CONVERT(VARCHAR,NULLIF(CV.VisaExpiryDate,'') ,101)
					,JTM.JobTypeID
					,CPI.FileContent as ProfileFileContent
					,CPI.FileName as ProfileFileName
					,EMP.ShiftPreference	
					,EMP.EmploymentType	
					,EMP.IsExtensionReceived -- Added By Kruti
					,EMP.ExtensionReceivedOn  -- Added By Kruti
					,ISNULL(CMM.CountryID,1) AS CountryID
					,OADP.AssociateOID
					,OATADP.StatusID as ADPTerminateStatusID
					,OATADP.TerminateProcessToAdpTxnID
					,OATADP.PositionID as ADPPositionID
					FROM Selection S WITH(NOLOCK)
						INNER JOIN RequirementMaster RM WITH(NOLOCK) 
							ON RM.RequirementID=S.RequirementID
						LEFT JOIN RequirementLocation RL WITH(NOLOCK)
							ON RM.RequirementID=RL.RequirementID
						LEFT JOIN Beta_vw_AddressDetail REQADD WITH(NOLOCK)
							ON REQADD.AddressID=RL.AddressID

						INNER JOIN ClientMaster Client WITH(NOLOCK) 
							ON Client.ClientID=RM.ClientID
						LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)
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
						

						LEFT JOIN Beta_vw_AddressDetail EDA WITH(NOLOCK)
							ON EDA.AddressID=ED.AddressID
						
						LEFT JOIN EmploymentVendorPay EVP WITH(NOLOCK)
							ON EVP.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						LEFT JOIN EmploymentWorkersCompORLiabilityIns EWCL WITH(NOLOCK)
							ON EWCL.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						
						LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
							ON EPSD.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						LEFT JOIN EmploymentSupervisorDetail ESD WITH(NOLOCK)
							ON ESD.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						LEFT JOIN Beta_vw_AddressDetail ESDA WITH(NOLOCK)
							ON ESDA .AddressID=ESD.AddressID
													
						--LEFT JOIN HiredCandidateCHKList hcclist WITH(NOLOCK)
						--	ON hcclist.EmploymentOATXNID=eoTXN.EmploymentOATXNID

						LEFT JOIN CandidateVisa CV WITH(NOLOCK)
							ON CV.CandidateID = S.CandidateID
						  LEFT JOIN JobTypeMaster JTM ON RM.JobTypeID=JTM.JobTypeID

					 LEFT JOIN CandidateProfileImage CPI WITH (NOLOCK) ON CPI.CandidateID = S.CandidateID -- Sweta Rana - 29-01-2021
					 INNER JOIN CANDIDATEMASTER CMM WITH(NOLOCK) ON CMM.CandidateID = S.CandidateID
					 LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK) ON CGT.CandidateID = S.CandidateID	-- Shailesh Desai - 02 Jun 2023			
					 LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK) ON CRT.CandidateID = S.CandidateID -- Shailesh Desai - 02 Jun 2023	
					 LEFT JOIN OnboardProcessToAdpTxn OADP WITH(NOLOCK)
						ON OADP.OfferAcceptedID=OAM.OfferAcceptedID
					 LEFT JOIN TerminateProcessToAdpTxn OATADP WITH(NOLOCK)
						ON OATADP.OfferAcceptedID=OAM.OfferAcceptedID
					WHERE S.SelectionID=@SelectionID AND S.CompanyID=@CompanyID

					 --Rates
					 EXEC Beta_usp_GetAll_Employment_Rates @EmploymentOATXNID,@CompanyID

					 --Health Insurance
					 EXEC Beta_usp_GetAll_Employment_HealthInsurance @EmploymentOATXNID,@CompanyID

					 --Workers Compensation OR Liability Insurance Document
					 EXEC Beta_usp_GetAll_Employment_WorkersCompORLiabilityInsDocument @EmploymentWCorLInsID,@CompanyID

					 --ExtensionDetails  --Added By sweta Rana -- April 19 2023

					 EXEC Beta_usp_GetAll_Employment_Extension @EmploymentOATXNID,@CompanyID
			END
				
		END TRY
		BEGIN catch
			EXEC dbo.Usperrorhandling 
		END catch; 
	END

GO

