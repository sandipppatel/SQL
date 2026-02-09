

CREATE PROCEDURE [usp_Get_OfferAccepted] 
/*
TFS added 
comment modified-haresh - 07/05/20108
Author		:	Nehal
Created ON.	:	01/19/2015
Description :	Get Offer Accepted Master data 
Parameter	:	exec [usp_Get_OfferAccepted] 6136
					--Will provide you param soon   
IQueryable<OfferAcceptedMaster> pds = PersistSvr<OfferAcceptedMaster>.SearchBy(p => p.OfferAcceptedID == ID)
                .Include(s => s.OfferAcceptedTXNs)
                //.Include(s => s.OfferAcceptedTXNs.Select(ss => ss.EmploymentOfferAcceptedTXNs))
                .Include(s => s.PayRateTypeMaster)
                .Include(s => s.HiringStatusMaster)
                .Include(s => s.ContractTypeMaster)
                .Include(s => s.OfferAcceptedPerDiems)
                .Include(s => s.OfferAcceptedTXNs.Select(ms => ms.MultipleSelection.Selection))
                .Include(s => s.OfferAcceptedTXNs.Select(ms => ms.MultipleSelection.Selection.CandidateMaster))
                .Include(s => s.OfferAcceptedTXNs.Select(ms => ms.MultipleSelection.Selection.CandidateMaster.CandidateContactTxns.Select(ds => ds.AddressMaster.ZIPCodeMaster.CityMaster.StateMaster)))
                .Include(s => s.OfferAcceptedTXNs.Select(ms => ms.MultipleSelection.Selection.RequirementMaster))
                .Include(s => s.OfferAcceptedTXNs.Select(ms => ms.MultipleSelection.Selection.RequirementMaster.RequirementLocations.Select(sd => sd.AddressMaster.ZIPCodeMaster.CityMaster.StateMaster)))
                .Include(s => s.OfferAcceptedTXNs.Select(ms => ms.MultipleSelection.Selection.RequirementMaster.JobTitleMaster))
                .Include(s => s.OfferAcceptedContractTXNs);
				oam.OfferAcceptedTXNs.FirstOrDefault().EmploymentOfferAcceptedTXNs.FirstOrDefault().EmploymentOATXNID;
*/
 @OfferAcceptedID INT = 0
 ,@SelectionID INT =0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		IF(@OfferAcceptedID <> 0) 			
			BEGIN
				SELECT OAM.OfferAcceptedID,
						OfferAcceptedStartDate=CONVERT(VARCHAR(12),OAM.OfferAcceptedStartDate,101),
						OfferAcceptedEndDate=CONVERT(VARCHAR(12),OAM.OfferAcceptedEndDate,101),
						OAM.BillRateFromClient,
						OAM.PayRateToCandidate,
						OAM.PayRateTypeID,
						OAM.HiringStatusID,
						OAM.ContractTypeID,
						OAM.ModifiedBy AS 'CreatedOrModifiedBy',
						OfferAcceptedComment=OAM.Comment,
						OAT.OfferAcceptedTXNID,
						RM.ClientID,						
						OfferAcceptedPerDiems=OAPD.PerDiemAmount ,
						S.CandidateID,
						S.RequirementID,
						S.SelectionID,
						IsFirstTimeHire=OAM.HiringStatusID,
						--ORT.OfferReceivedTXNID,
						--ORI.BillRateFromClient AS 'BRFromOfferReceived',
						--ORI.PayRateToCandidate AS 'PRFromOfferReceived',
						--ORI.PayRateTypeID AS 'PRTypeFromOfferReceived',
						--ORI.OfferReceivedStartDate AS 'StartDateFromOR',
						--ORI.OfferReceivedEndDate AS 'EndDateFromOR',
						--STXN.SubmissionTXNID,
						--SMST.PayRateToCandidate AS 'PRFromSubmission',
						--SMST.PayRateTypeID AS 'PRTypeFromSubmission',
						EOAT.EmploymentOATXNID
						,CLM.ClientName
						,ClientDivisionID = ISNULL((Select Top 1 ClientDivisionID From UserClientChecks Where OfferAcceptedID = @OfferAcceptedID And ClientDivisionID IS NOT NULL),0)						
						,CAT.ClientAccountTypeID
				FROM [dbo].OfferAcceptedMaster OAM WITH (NOLOCK)
					LEFT OUTER JOIN [dbo].OfferAcceptedTXN OAT WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					LEFT OUTER JOIN [dbo].EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
					--LEFT OUTER JOIN [dbo].PayRateTypeMaster PRTM WITH (NOLOCK) ON OAM.PayRateTypeID = PRTM.PayRateTypeID
					--LEFT OUTER JOIN [dbo].HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
					--LEFT OUTER JOIN [dbo].ContractTypeMaster CTM WITH (NOLOCK) ON OAM.ContractTypeID = CTM.ContractTypeID
					LEFT OUTER JOIN [dbo].OfferAcceptedPerDiem OAPD WITH (NOLOCK) ON OAPD.OfferAcceptedID = OAM.OfferAcceptedID
					LEFT OUTER JOIN [dbo].OfferAcceptedContractTXN OACC WITH (NOLOCK) ON OAM.OfferAcceptedID = OACC.OfferAcceptedID
					LEFT OUTER JOIN [dbo].MultipleSelection MS WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					
					INNER JOIN [dbo].Selection S WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
					
					INNER JOIN [dbo].CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
					--LEFT OUTER JOIN [dbo].CandidateContactTxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.CandidateID
					--LEFT OUTER JOIN [dbo].AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CCT.AddressID
					--LEFT OUTER JOIN [dbo].ZIPCodeMaster ZCM WITH (NOLOCK) ON ZCM.ZIPCodeID = AM.ZIPCodeID
					--LEFT OUTER JOIN [dbo].CityMaster CIM WITH (NOLOCK) ON CIM.CityID = ZCM.CityID
					--LEFT OUTER JOIN [dbo].StateMaster SM WITH (NOLOCK) ON SM.StateID= CIM.StateID

					INNER JOIN [dbo].RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
					--LEFT OUTER JOIN [dbo].RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
					--LEFT OUTER JOIN [dbo].AddressMaster AM1 WITH (NOLOCK) ON AM1.AddressID = RL.AddressID
					--LEFT OUTER JOIN [dbo].ZIPCodeMaster ZCM1 WITH (NOLOCK) ON ZCM1.ZIPCodeID = AM1.ZIPCodeID
					--LEFT OUTER JOIN [dbo].CityMaster CIM1 WITH (NOLOCK) ON CIM1.CityID = ZCM1.CityID
					--LEFT OUTER JOIN [dbo].StateMaster SM1 WITH (NOLOCK) ON SM1.StateID= CIM1.StateID
					--INNER JOIN [dbo].JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID

					--LEFT OUTER JOIN [dbo].OfferReceivedTXN ORT WITH (NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID
					--LEFT OUTER JOIN [dbo].OfferReceivedMaster ORM WITH (NOLOCK) ON ORT.OfferReceivedID = ORM.OfferReceivedID
					--LEFT OUTER JOIN [dbo].OfferReceivedInformation ORI WITH (NOLOCK) ON ORM.OfferReceivedID = ORI.OfferReceivedID

					--LEFT OUTER JOIN [dbo].SubmissionTXN STXN WITH (NOLOCK) ON STXN.MultipleSelectionID = MS.MultipleSelectionID
					--LEFT OUTER JOIN [dbo].SubmissionMaster SMST WITH (NOLOCK) ON STXN.SubmissionID = SMST.SubmissionID
					INNER JOIN ClientMaster CLM  WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
					LEFT JOIN ClientAccountType CAT WITH (NOLOCK) ON CAT.ClientAccountTypeID = CLM.ClientAccountTypeID						

				WHERE OAM.OfferAcceptedID = @OfferAcceptedID


				SELECT OAC.Comments,UM.DisplayUserName as CommentedBy,OAC.CreatedDate FROM OfferAcceptedCommentTxn OAC WITH(NOLOCK) 
				INNER JOIN UserMaster UM WITH(NOLOCK)
					ON UM.UserID=OAC.CreatedBy
				WHERE OAC.OfferAcceptedID=@OfferAcceptedID
				ORDER BY OAC.CreatedDate DESC
					
			END
		ELSE IF (@SelectionID<>0)
			BEGIN
					SELECT 
						S.CandidateID,
						S.RequirementID,
						S.SelectionID,
						IsFirstTimeHire=0,
						OfferAcceptedStartDate=CONVERT(VARCHAR(12),OfferReceived.OfferReceivedStartDate,101),
						OfferAcceptedEndDate=CONVERT(VARCHAR(12),OfferReceived.OfferReceivedEndDate,101),
						BillRateFromClient=ISNULL(OfferReceived.BillRateFromClient,SMST.BillRateFromClient),
						PayRateToCandidate=ISNULL(OfferReceived.PayRateToCandidate,SMST.PayRateToCandidate),
						PayRateTypeID=ISNULL(OfferReceived.PayRateTypeID,SMST.PayRateTypeID),
						CAT.ClientAccountTypeID						
					FROM [dbo].Selection S WITH (NOLOCK) 
						LEFT JOIN 
						(
						SELECT SS.SelectionID,ORI.BillRateFromClient,ORI.PayRateToCandidate,ORI.PayRateTypeID,
							ORI.OfferReceivedStartDate,ORI.OfferReceivedEndDate
						FROM  [dbo].OfferReceivedTXN ORT WITH (NOLOCK) 
						INNER JOIN MultipleSelection MS WITH (NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID
						INNER JOIN SingleSelection SS WITH (NOLOCK)  on SS.SelectionID=ms.SelectionID -- join was wrong, SS.SelectionID=ms.MultipleSelectionID , now it's corrected.
						AND MS.ActionTaken=6
						INNER JOIN [dbo].OfferReceivedMaster ORM WITH (NOLOCK) ON ORT.OfferReceivedID = ORM.OfferReceivedID
						INNER JOIN  [dbo].OfferReceivedInformation ORI WITH (NOLOCK) ON ORM.OfferReceivedID = ORI.OfferReceivedID
						WHERE MS.ActionTaken=6
						) OfferReceived  on OfferReceived.SelectionID=S.SelectionID
					INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID= S.SelectionID
					INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
					INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
					LEFT JOIN ClientAccountType CAT WITH (NOLOCK) ON CAT.ClientAccountTypeID = CLM.ClientAccountTypeID
					LEFT OUTER JOIN [dbo].SubmissionTXN STXN WITH (NOLOCK) ON STXN.MultipleSelectionID = MS.MultipleSelectionID
					LEFT OUTER JOIN [dbo].SubmissionMaster SMST WITH (NOLOCK) ON STXN.SubmissionID = SMST.SubmissionID
					WHERE s.SelectionID= @SelectionID AND MS.ActionTaken=3
			END

	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

