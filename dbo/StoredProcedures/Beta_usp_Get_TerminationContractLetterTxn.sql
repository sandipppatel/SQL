CREATE PROCEDURE [Beta_usp_Get_TerminationContractLetterTxn]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 07/30/2020
	--exec Beta_usp_Get_TerminationContractLetterTxn 10890771,1
	-- =============================================
@SelectionID INT=0
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		--Wed 8/18/2021 11:14 AM Haresh Kyada
		--We have approval form the onboarding team for the contract documents and the effective date must be 08/19/2021.
		--The termination letter for everyone hired after this date must be new else it must be the old one.
		--date is below updated based on above comment
		DECLARE @DateBeforeNewLetter Date=CAST('2020-09-02' AS DATE) 

		
		DECLARE @EmploymentProjectStatusMasterID INT=0
		declare @EmploymentOATXNID int=0
		DECLARE @LetterText VARCHAR(MAX)=NULL
		DECLARE @EmploymentStartDate DATE
		
		SELECT @EmploymentProjectStatusMasterID=EPSD.EmploymentProjectStatusMasterID,@EmploymentOATXNID=eoTXN.EmploymentOATXNID,
			@EmploymentStartDate=CAST(E.EmploymentStartDate as date)		
		FROM Selection S WITH(NOLOCK)
			INNER JOIN MultipleSelection MS WITH(NOLOCK)
				ON MS.SelectionID=S.SelectionID AND MS.ActionTaken=7
			INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK)
				ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
			INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)
				ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID
			LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)
				ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
			LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
				ON EPSD.EmploymentOATXNID=eoTXN.EmploymentOATXNID	
			LEFT JOIN Employment E WITH(NOLOCK) ON eoTXN.EmploymentOATXNID=E.EmploymentOATXNID
			WHERE S.SelectionID= @SelectionID AND S.CompanyID=@CompanyID
		PRINT(@EmploymentStartDate)
		IF(@EmploymentProjectStatusMasterID=3 )--project completed
			BEGIN
				SELECT @LetterText=ViewContent  FROM ViewMaster WITH(NOLOCK) WHERE CompanyID=@CompanyID AND ViewPath='/Views/MailTemplate/ContactCompletionLetter_New.cshtml'
			END
		ELSE IF(@EmploymentProjectStatusMasterID=8) --terminated
			BEGIN
				IF(@EmploymentStartDate< @DateBeforeNewLetter)
					BEGIN
						SELECT @LetterText=ViewContent  FROM ViewMaster WITH(NOLOCK) WHERE CompanyID=@CompanyID AND ViewPath='/Views/MailTemplate/ControctTerminationLetter.cshtml'
					END
				ELSE
					BEGIN
						SELECT @LetterText=ViewContent  FROM ViewMaster WITH(NOLOCK) WHERE CompanyID=@CompanyID AND ViewPath='/Views/MailTemplate/ContrctTerminationLetter_new.cshtml'
					END
			END
		
		DECLARE @EndDate DATETIME=NULL
		SELECT TOP 1 @EndDate=ED.EmploymentExpectedEndDate FROM EmploymentEnd ED WITH(NOLOCK) WHERE ED.EmploymentOATXNID=@EmploymentOATXNID AND CompanyID=@CompanyID
		ORDER BY ED.ModifiedDate DESC
		
		SELECT TerminatonID
			,ContractName=ISNULL(cand.FirstName,'')+'_'+ISNULL(cand.LastName,'')
			,S.SelectionID
			,EPSD.EmploymentProjectStatusMasterID
			,S.CompanyID
			,client.ClientAccountTypeID
			,Oam.OfferAcceptedID
			,S.CandidateID 
			,S.RequirementID
			,Ms.ActionTaken as ActionID
			,eoTXN.EmploymentOATXNID 
			--,CandidateLocation=AD.Address1
			--,AD.ZIPCodeID	
			--,AD.ZIPCode
			--,BaseAddress=AD.BaseAddress
			--,AD.StateName
			--,Ad.CityName
			,LetterText=CASE WHEN ISNULL(TC.TerminatonID,0)>0 AND TC.EmploymentProjectStatusMasterID=@EmploymentProjectStatusMasterID THEN TC.LetterText 
			ELSE 
				Replace(
					Replace(
						Replace(
							Replace(
								Replace(
									Replace(
										Replace(
											Replace(@LetterText,'#Date#',convert(varchar(15),getdate(),101))
										,'#CandidateName#',ISNULL(cand.FirstName,'')+' '+ISNULL(cand.LastName,''))
									,'#CandidateAddress#',ISNULL(AD.Address1,''))					
								,'#BaseAddress#',ISNULL(AD.BaseAddress,''))
							,'#TerminationDate#',convert(varchar(15),@EndDate,101))
						,'#StartDate#',CONVERT(varchar(7),emp.EmploymentStartDate ,107))
					,'#StartYear#',datepart(year,emp.EmploymentStartDate))
				,'#EmploymentStartDate#',convert(varchar(15),emp.EmploymentStartDate,101))
				
				
			END
			,EmailSentDate=CONVERT(VARCHAR(30), WTC.EmailSentDate, 101)
			,UMC.DisplayUserName as CreatedByUser
			,UMM.DisplayUserName as ModifiedByUser
			,FORMAT(TC.CreatedDate,'MM/dd/yyyy hh:mm tt')as CreatedDate
			,FORMAT(TC.ModifiedDate,'MM/dd/yyyy hh:mm tt')as ModifiedDate
		FROM Selection S WITH(NOLOCK)
			LEFT JOIN  TerminationContractLetterTxn TC WITH(NOLOCK) ON TC.SelectionID=S.SelectionID			
			LEFT JOIN UserMaster UMC WITH(NOLOCK) ON UMC.UserID=TC.CreatedBy
			LEFT JOIN UserMaster UMM WITH(NOLOCK) ON UMM.UserID=TC.ModifiedBy
			LEFT Join EmailToCandidate WTC WITH(NOLOCK) ON WTC.EmailToCandidateID=TC.EmailToCandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK) 
				ON RM.RequirementID=S.RequirementID
			LEFT JOIN RequirementLocation RL WITH(NOLOCK)
				ON RM.RequirementID=RL.RequirementID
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
			LEFT JOIN dbo.CandidateMaster cand WITH (NOLOCK)
				ON cand.CandidateID=s.CandidateID
			LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)
				ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
			LEFT JOIN Employment emp WITH(NOLOCK)
				ON emp.EmploymentOATXNID=eoTXN.EmploymentOATXNID
			LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
				ON EPSD.EmploymentOATXNID=eoTXN.EmploymentOATXNID
			LEFT JOIN dbo.CandidateContactTxn cct WITH (NOLOCK) ON CCT.CandidateID = cand.CandidateID
			LEFT JOIN dbo.Beta_vw_AddressDetail AD ON AD.AddressID = cct.AddressID
		WHERE S.SelectionID= @SelectionID AND S.CompanyID=@CompanyID
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

